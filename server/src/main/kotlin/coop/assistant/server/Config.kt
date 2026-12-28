package coop.assistant.server

import coop.assistant.server.odoo.LabelNames
import java.nio.file.Path
import java.time.Duration

/** Connection to one PostgreSQL database. */
data class DatabaseConfig(
    val url: String,
    val user: String,
    val password: String,
)

/** The mailbox that sends login codes. Port 465 is SMTP over SSL; any other port uses STARTTLS. */
data class SmtpConfig(
    val host: String,
    val port: Int,
    val user: String,
    val password: String,
    val from: String,
) {
    override fun toString() = "SmtpConfig(host=$host, port=$port, user=$user, from=$from)"
}

/** The loopback addresses: where the server listens, and the proxies it trusts, by default. */
private const val LOOPBACK_V4 = "127.0.0.1"
private val LOOPBACK = setOf(LOOPBACK_V4, "0:0:0:0:0:0:0:1")

data class ServerConfig(
    /** The nightly copy of the Odoo 12 database, read only. */
    val odoo: DatabaseConfig,
    /** The server's own database: device tokens and consents. */
    val store: DatabaseConfig,
    val host: String = LOOPBACK_V4,
    val port: Int = 8080,
    /** Odoo's filestore for this database: the folder holding the `ab/abcdef…` files. */
    val filestoreDir: Path? = null,
    /** Where resized product pictures are kept. */
    val imageCacheDir: Path? = null,
    /** Peers allowed to state the client address in `X-Forwarded-For` (the reverse proxy). */
    val trustedProxies: Set<String> = LOOPBACK,
    /** Sends a code by email at each login; `null` issues the token on the password alone. */
    val smtp: SmtpConfig? = null,
    /** Which Odoo product labels mean organic, and local. */
    val labels: LabelNames = LabelNames(),
    val limits: Limits = Limits(),
) {
    companion object {
        /** Reads the configuration from environment variables (see the server README). */
        fun fromEnvironment(env: Map<String, String> = System.getenv()): ServerConfig {
            fun required(name: String) =
                env[name]?.takeIf { it.isNotBlank() }
                    ?: error("Environment variable $name is required")

            fun names(name: String): Set<String>? =
                env[name]
                    ?.split(',')
                    ?.map(String::trim)
                    ?.filter(String::isNotEmpty)
                    ?.toSet()
            val defaultLabels = LabelNames()
            return ServerConfig(
                odoo = DatabaseConfig(required("ODOO_DB_URL"), required("ODOO_DB_USER"), required("ODOO_DB_PASSWORD")),
                store = DatabaseConfig(required("STORE_DB_URL"), required("STORE_DB_USER"), required("STORE_DB_PASSWORD")),
                host = env["SERVER_HOST"] ?: LOOPBACK_V4,
                port = env["SERVER_PORT"]?.toInt() ?: 8080,
                filestoreDir = env["ODOO_FILESTORE_DIR"]?.takeIf { it.isNotBlank() }?.let(Path::of),
                imageCacheDir = env["IMAGE_CACHE_DIR"]?.takeIf { it.isNotBlank() }?.let(Path::of),
                trustedProxies = names("TRUSTED_PROXIES") ?: LOOPBACK,
                labels =
                    LabelNames(
                        organic = names("ORGANIC_LABELS") ?: defaultLabels.organic,
                        local = names("LOCAL_LABELS") ?: defaultLabels.local,
                    ),
                smtp =
                    env["SMTP_HOST"]?.takeIf { it.isNotBlank() }?.let { host ->
                        val user = required("SMTP_USER")
                        SmtpConfig(
                            host = host,
                            port = env["SMTP_PORT"]?.toInt() ?: 465,
                            user = user,
                            password = required("SMTP_PASSWORD"),
                            from = env["MAIL_FROM"]?.takeIf { it.isNotBlank() } ?: user,
                        )
                    },
            )
        }
    }
}

/** Values of the API contract, adjustable only for tests. */
data class Limits(
    val tokenValidity: Duration = Duration.ofDays(365),
    val purchaseHistoryMonths: Long = 60,
    /** A month's ranking is served only among at least this many households. */
    val rankingMinHouseholds: Int = 20,
    /** The cooperative's time zone, where a month begins and ends. */
    val timeZone: String = "Europe/Paris",
    val purchasePageOrders: Int = 100,
    val productPageSize: Int = 500,
    /** Final cursors stay this far behind the clock, so a late commit is never missed. */
    val cursorSafetyMargin: Duration = Duration.ofMinutes(5),
    val maxDeviceName: Int = 60,
    /** How long a login code sent by email may be entered. */
    val loginCodeValidity: Duration = Duration.ofMinutes(10),
    /** Wrong codes after which the code is cancelled. */
    val loginCodeAttempts: Int = 5,
    /** Codes sent to one account within [loginCodeWindow], at most. */
    val loginCodesPerWindow: Int = 3,
    val loginCodeWindow: Duration = Duration.ofMinutes(15),
)
