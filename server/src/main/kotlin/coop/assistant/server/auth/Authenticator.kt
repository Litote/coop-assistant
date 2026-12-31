package coop.assistant.server.auth

import coop.assistant.server.Limits
import coop.assistant.server.api.ApiException
import coop.assistant.server.mail.LoginCodeMail
import coop.assistant.server.mail.MailException
import coop.assistant.server.mail.Mailer
import coop.assistant.server.odoo.OdooDatabase
import coop.assistant.server.odoo.OdooUser
import coop.assistant.server.odoo.Partner
import coop.assistant.server.store.AppStore
import coop.assistant.server.store.NewChallenge
import io.ktor.http.HttpStatusCode
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.slf4j.LoggerFactory
import java.security.MessageDigest
import java.security.SecureRandom
import java.time.Clock

/** The member behind a valid device token. */
class Member(
    val userId: Int,
    val tokenHash: ByteArray,
    val partner: Partner,
)

/** What a correct password gives: a token, or a code to enter first. */
sealed interface LoginResult {
    class Token(
        val token: String,
    ) : LoginResult

    /** A code was sent to [maskedEmail]; it is entered with [challenge]. */
    class CodeRequired(
        val challenge: String,
        val maskedEmail: String,
    ) : LoginResult
}

/**
 * Logs members in with their Odoo login and password, and recognises their
 * device tokens afterwards.
 *
 * With a [mailer], the password is not enough: a code is sent to the member's
 * email address in Odoo (the partner's, else the login when it is an address),
 * and the token is issued only for that code ([verify]).
 *
 * Only cooperators, and the people associated with one, may log in. Every call
 * checks again, against the copy of the day, that the account still exists, is
 * active, has the same login and password, and still belongs to a cooperator.
 */
class Authenticator(
    private val odoo: OdooDatabase,
    private val store: AppStore,
    private val throttle: LoginThrottle,
    private val clock: Clock,
    private val limits: Limits,
    private val mailer: Mailer? = null,
    /** Runs the password hashing, off the request threads. */
    private val hashing: CoroutineDispatcher = Dispatchers.Default,
) {
    private val log = LoggerFactory.getLogger(Authenticator::class.java)
    private val random = SecureRandom()

    suspend fun login(
        login: String,
        password: String,
        deviceName: String,
        address: String,
    ): LoginResult {
        if (throttle.isBlocked(address, login)) {
            throw invalidCredentials("Too many failed attempts, try again later.")
        }
        val user = odoo.userByLogin(login)?.takeIf { it.active }
        val passwordMatches =
            withContext(hashing) {
                if (user == null) {
                    Passlib.verifyDecoy(password)
                    false
                } else {
                    Passlib.verify(password, user.passwordHash)
                }
            }
        if (user == null || !passwordMatches) {
            throttle.recordFailure(address, login)
            throw invalidCredentials("Wrong login or password.")
        }
        throttle.recordSuccess(login)
        val partner = odoo.partner(user.partnerId)
        if (partner == null || !partner.mayUseApp) {
            throw ApiException(HttpStatusCode.Forbidden, "NOT_A_MEMBER", "Only cooperators and their associated people may use the app.")
        }
        if (mailer == null) return LoginResult.Token(issueToken(user, deviceName))
        return sendCode(mailer, user.id, user.login, partner, deviceName)
    }

    /** Exchanges the emailed [code] of [challenge] for a device token. */
    suspend fun verify(
        challenge: String,
        code: String,
        address: String,
    ): String {
        if (throttle.isBlocked(address, "")) {
            throw ApiException(HttpStatusCode.Unauthorized, "INVALID_CODE", "Too many failed attempts, try again later.")
        }
        val idHash = Tokens.hash(challenge)
        val stored =
            store.attemptChallenge(idHash, clock.instant())
                ?: throw codeExpired("This code has expired. Log in again to receive a new one.")
        // A cancelled code is kept: it still counts among the codes sent (see createChallenge).
        if (stored.attempts > limits.loginCodeAttempts) {
            throw codeExpired("Too many wrong codes. Log in again to receive a new one.")
        }
        if (!MessageDigest.isEqual(codeHash(challenge, code.trim()), stored.codeHash)) {
            throttle.recordFailure(address, stored.login)
            if (stored.attempts >= limits.loginCodeAttempts) {
                throw codeExpired("Too many wrong codes. Log in again to receive a new one.")
            }
            throw ApiException(HttpStatusCode.Unauthorized, "INVALID_CODE", "Wrong code.")
        }
        // Used once: a concurrent call with the same code gets nothing.
        if (!store.deleteChallenge(idHash)) throw codeExpired("This code has already been used.")
        val user =
            odoo.user(stored.userId)?.takeIf { it.active && it.login == stored.login }
                ?: throw codeExpired("This account has changed. Log in again.")
        if (odoo.partner(user.partnerId)?.mayUseApp != true) {
            throw ApiException(HttpStatusCode.Forbidden, "NOT_A_MEMBER", "Only cooperators and their associated people may use the app.")
        }
        return issueToken(user, stored.deviceName)
    }

    private suspend fun sendCode(
        mailer: Mailer,
        userId: Int,
        login: String,
        partner: Partner,
        deviceName: String,
    ): LoginResult.CodeRequired {
        val email =
            listOfNotNull(partner.email, login).firstOrNull(::isEmailAddress)
                ?: throw ApiException(
                    HttpStatusCode.Forbidden,
                    "NO_EMAIL",
                    "No email address is known for this account: ask the cooperative to add one.",
                )
        val now = clock.instant()
        val challenge = Tokens.generate()
        val code = (random.nextInt(CODE_RANGE)).toString().padStart(CODE_LENGTH, '0')
        val idHash = Tokens.hash(challenge)
        val created =
            store.createChallenge(
                NewChallenge(
                    idHash = idHash,
                    codeHash = codeHash(challenge, code),
                    userId = userId,
                    login = login,
                    deviceName = deviceName,
                    createdAt = now,
                    expiresAt = now + limits.loginCodeValidity,
                ),
                forgetBefore = now - maxOf(limits.loginCodeWindow, limits.loginCodeValidity),
                countSince = now - limits.loginCodeWindow,
                maxCount = limits.loginCodesPerWindow,
            )
        if (!created) {
            throw ApiException(HttpStatusCode.TooManyRequests, "TOO_MANY_CODES", "Too many codes sent, try again in a few minutes.")
        }
        val coopName = odoo.company().name
        try {
            mailer.send(
                to = email,
                subject = LoginCodeMail.subject(partner.lang, coopName),
                text = LoginCodeMail.text(partner.lang, coopName, code, limits.loginCodeValidity.toMinutes()),
            )
        } catch (e: MailException) {
            log.error("Login code not sent to user {}: {}", userId, e.message)
            store.deleteChallenge(idHash)
            throw ApiException(HttpStatusCode.ServiceUnavailable, "MAIL_UNAVAILABLE", "The code could not be sent, try again later.")
        }
        return LoginResult.CodeRequired(challenge, maskEmail(email))
    }

    private suspend fun issueToken(
        user: OdooUser,
        deviceName: String,
    ): String {
        val token = Tokens.generate()
        val now = clock.instant()
        store.createToken(Tokens.hash(token), user.id, user.login, passwordFingerprint(user), deviceName, now, now + limits.tokenValidity)
        return token
    }

    private fun codeHash(
        challenge: String,
        code: String,
    ): ByteArray = Tokens.hash("$challenge:$code")

    private fun codeExpired(message: String) = ApiException(HttpStatusCode.Unauthorized, "CODE_EXPIRED", message)

    /** The member owning [authorization] (an `Authorization` header), or `401`. */
    suspend fun authenticate(authorization: String?): Member {
        val (scheme, token) = authorization?.trim()?.split(' ', limit = 2)?.takeIf { it.size == 2 } ?: throw unauthorized()
        if (!scheme.equals("Bearer", ignoreCase = true) || token.isBlank()) throw unauthorized()
        val hash = Tokens.hash(token.trim())
        val stored = store.findToken(hash, clock.instant()) ?: throw unauthorized()
        val user = odoo.user(stored.userId)?.takeIf { it.active && it.login == stored.login } ?: throw unauthorized()
        val fingerprint = passwordFingerprint(user) ?: throw unauthorized()
        if (stored.passwordFingerprint == null) {
            store.setPasswordFingerprint(hash, fingerprint)
        } else if (!MessageDigest.isEqual(stored.passwordFingerprint, fingerprint)) {
            throw unauthorized()
        }
        val partner = odoo.partner(user.partnerId)?.takeIf(Partner::mayUseApp) ?: throw unauthorized()
        return Member(user.id, hash, partner)
    }

    /** Changes with the account's password; `null` when it has none. */
    private fun passwordFingerprint(user: OdooUser): ByteArray? = user.passwordHash?.let(Tokens::hash)

    suspend fun logout(member: Member) {
        store.deleteToken(member.tokenHash)
    }

    private fun invalidCredentials(message: String) = ApiException(HttpStatusCode.Unauthorized, "INVALID_CREDENTIALS", message)

    private fun unauthorized() = ApiException(HttpStatusCode.Unauthorized, "UNAUTHORIZED", "Missing or invalid token.")

    companion object {
        private const val CODE_LENGTH = 6
        private const val CODE_RANGE = 1_000_000

        private val EMAIL = Regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")

        fun isEmailAddress(value: String) = EMAIL.matches(value)

        /** `alice@example.org` → `a•••@example.org`: enough to recognise one's own address. */
        fun maskEmail(email: String): String {
            val at = email.lastIndexOf('@')
            return email.take(1) + "•••" + email.substring(at)
        }
    }
}
