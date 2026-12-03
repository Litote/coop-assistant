package coop.assistant.server

import com.zaxxer.hikari.HikariConfig
import com.zaxxer.hikari.HikariDataSource
import coop.assistant.server.odoo.OdooDatabase
import coop.assistant.server.store.AppStore
import io.ktor.server.engine.embeddedServer
import io.ktor.server.netty.Netty
import kotlinx.coroutines.runBlocking
import org.slf4j.LoggerFactory
import java.time.Clock
import java.time.Duration
import java.util.Timer
import kotlin.concurrent.fixedRateTimer

fun dataSource(
    config: DatabaseConfig,
    name: String,
    readOnly: Boolean,
): HikariDataSource =
    HikariDataSource(
        HikariConfig().apply {
            poolName = name
            jdbcUrl = config.url
            username = config.user
            password = config.password
            isReadOnly = readOnly
            maximumPoolSize = 10
            // The Odoo copy is replaced every night: never fail at start-up because it is missing.
            initializationFailTimeout = -1
            connectionTimeout = Duration.ofSeconds(5).toMillis()
        },
    )

fun main() {
    System.setProperty("java.awt.headless", "true")
    val log = LoggerFactory.getLogger("coop.assistant.server")
    val config = ServerConfig.fromEnvironment()
    val clock = Clock.systemUTC()
    val store = AppStore(dataSource(config.store, "store", readOnly = false)).also(AppStore::migrate)
    val odoo = OdooDatabase(dataSource(config.odoo, "odoo", readOnly = true), clock)
    val services = Services(odoo, store, config, clock, BuildInfo.VERSION, commit = BuildInfo.COMMIT)
    warnAboutPricelist(odoo, log)
    if (config.smtp == null) {
        log.warn("SMTP_HOST is not set: members log in with their password alone, without a code sent by email")
    }
    val cleanup: Timer =
        fixedRateTimer("expired-tokens", daemon = true, period = Duration.ofHours(6).toMillis()) {
            runBlocking { store.deleteExpiredTokens(clock.instant()) }
        }
    log.info(
        "coop-assistant server {} ({}) listening on {}:{}",
        BuildInfo.VERSION,
        BuildInfo.COMMIT ?: "local",
        config.host,
        config.port,
    )
    embeddedServer(Netty, host = config.host, port = config.port) { coopApi(services) }.start(wait = true)
    cleanup.cancel()
}

/** Pricelist rules the server does not apply would make its prices wrong: say so. */
private fun warnAboutPricelist(
    odoo: OdooDatabase,
    log: org.slf4j.Logger,
) = runBlocking {
    try {
        val pricelistId = odoo.posPricelistId() ?: return@runBlocking
        val unsupported = odoo.unsupportedPricelistRules(pricelistId)
        if (unsupported > 0) {
            log.warn(
                "{} rule(s) of the point of sale's pricelist {} are not applied: prices may differ from the till",
                unsupported,
                pricelistId,
            )
        }
    } catch (e: java.sql.SQLException) {
        log.warn("Could not check the pricelist: {}", e.message)
    }
}
