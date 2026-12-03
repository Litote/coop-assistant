package coop.assistant.server.auth

import coop.assistant.server.Limits
import coop.assistant.server.api.ApiException
import coop.assistant.server.odoo.OdooDatabase
import coop.assistant.server.odoo.Partner
import coop.assistant.server.store.AppStore
import io.ktor.http.HttpStatusCode
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.time.Clock

/** The member behind a valid device token. */
class Member(val userId: Int, val tokenHash: ByteArray, val partner: Partner)

/**
 * Logs members in with their Odoo login and password, and recognises their
 * device tokens afterwards.
 *
 * Only cooperators, and the people associated with one, may log in. Every call
 * checks again, against the copy of the day, that the account still exists, is
 * active, has the same login and still belongs to a cooperator.
 */
class Authenticator(
    private val odoo: OdooDatabase,
    private val store: AppStore,
    private val throttle: LoginThrottle,
    private val clock: Clock,
    private val limits: Limits,
) {
    suspend fun login(login: String, password: String, deviceName: String, address: String): String {
        if (throttle.isBlocked(address, login)) {
            throw invalidCredentials("Too many failed attempts, try again later.")
        }
        val user = odoo.userByLogin(login)?.takeIf { it.active }
        val passwordMatches = withContext(Dispatchers.Default) {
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
        val token = Tokens.generate()
        val now = clock.instant()
        store.createToken(Tokens.hash(token), user.id, user.login, deviceName, now, now + limits.tokenValidity)
        return token
    }

    /** The member owning [authorization] (an `Authorization` header), or `401`. */
    suspend fun authenticate(authorization: String?): Member {
        val (scheme, token) = authorization?.trim()?.split(' ', limit = 2)?.takeIf { it.size == 2 } ?: throw unauthorized()
        if (!scheme.equals("Bearer", ignoreCase = true) || token.isBlank()) throw unauthorized()
        val hash = Tokens.hash(token.trim())
        val stored = store.findToken(hash, clock.instant()) ?: throw unauthorized()
        val user = odoo.user(stored.userId)?.takeIf { it.active && it.login == stored.login } ?: throw unauthorized()
        val partner = odoo.partner(user.partnerId)?.takeIf(Partner::mayUseApp) ?: throw unauthorized()
        return Member(user.id, hash, partner)
    }

    suspend fun logout(member: Member) {
        store.deleteToken(member.tokenHash)
    }

    private fun invalidCredentials(message: String) = ApiException(HttpStatusCode.Unauthorized, "INVALID_CREDENTIALS", message)

    private fun unauthorized() = ApiException(HttpStatusCode.Unauthorized, "UNAUTHORIZED", "Missing or invalid token.")
}
