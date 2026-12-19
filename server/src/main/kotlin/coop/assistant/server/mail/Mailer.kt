package coop.assistant.server.mail

import coop.assistant.server.SmtpConfig
import jakarta.mail.Message
import jakarta.mail.MessagingException
import jakarta.mail.Session
import jakarta.mail.Transport
import jakarta.mail.internet.InternetAddress
import jakarta.mail.internet.MimeMessage
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.util.Properties

/** Sends plain text emails. */
fun interface Mailer {
    /** @throws MailException when the message could not be handed to the mail server. */
    suspend fun send(
        to: String,
        subject: String,
        text: String,
    )
}

class MailException(
    message: String,
    cause: Throwable? = null,
) : Exception(message, cause)

/** Sends through an SMTP server with authentication (SSL on port 465, STARTTLS otherwise). */
class SmtpMailer(
    private val config: SmtpConfig,
    /** Runs the blocking SMTP exchange, off the request threads. */
    private val io: CoroutineDispatcher = Dispatchers.IO,
) : Mailer {
    private val session: Session =
        Session.getInstance(
            Properties().apply {
                put("mail.smtp.host", config.host)
                put("mail.smtp.port", config.port.toString())
                put("mail.smtp.auth", "true")
                if (config.port == 465) {
                    put("mail.smtp.ssl.enable", "true")
                } else {
                    put("mail.smtp.starttls.enable", "true")
                    put("mail.smtp.starttls.required", "true")
                }
                put("mail.smtp.ssl.checkserveridentity", "true")
                put("mail.smtp.connectiontimeout", TIMEOUT_MS)
                put("mail.smtp.timeout", TIMEOUT_MS)
                put("mail.smtp.writetimeout", TIMEOUT_MS)
            },
        )

    override suspend fun send(
        to: String,
        subject: String,
        text: String,
    ) = withContext(io) {
        try {
            val message =
                MimeMessage(session).apply {
                    setFrom(InternetAddress(config.from))
                    setRecipients(Message.RecipientType.TO, InternetAddress.parse(to, true))
                    setSubject(subject, "UTF-8")
                    setText(text, "UTF-8")
                }
            Transport.send(message, config.user, config.password)
        } catch (e: MessagingException) {
            throw MailException("Could not send the email: ${e.message}", e)
        }
    }

    private companion object {
        const val TIMEOUT_MS = "15000"
    }
}

/** The email carrying a login code, in French for French speakers, in English otherwise. */
object LoginCodeMail {
    fun subject(
        lang: String?,
        coopName: String,
    ): String = if (lang.isFrench()) "Votre code de connexion – $coopName" else "Your login code – $coopName"

    fun text(
        lang: String?,
        coopName: String,
        code: String,
        validityMinutes: Long,
    ): String =
        if (lang.isFrench()) {
            """
            Bonjour,

            Votre code pour vous connecter à l'assistant de courses de $coopName :

                $code

            Il est valable $validityMinutes minutes.

            Si vous n'avez pas demandé ce code, quelqu'un connaît votre mot de passe :
            changez-le dans Odoo, ou prévenez la coopérative.
            """.trimIndent()
        } else {
            """
            Hello,

            Your code to log in to the $coopName shopping assistant:

                $code

            It is valid for $validityMinutes minutes.

            If you did not ask for this code, someone knows your password:
            change it in Odoo, or tell the cooperative.
            """.trimIndent()
        }

    private fun String?.isFrench() = this?.startsWith("fr") == true
}
