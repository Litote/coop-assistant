package coop.assistant.server.store

import coop.assistant.server.db.query
import coop.assistant.server.db.queryOne
import coop.assistant.server.db.update
import coop.assistant.server.db.withConnection
import org.flywaydb.core.Flyway
import java.time.Instant
import java.time.OffsetDateTime
import java.time.ZoneOffset
import javax.sql.DataSource

data class StoredToken(val userId: Int, val login: String)

/** The server's own database: device tokens and purchase history consents. */
class AppStore(private val dataSource: DataSource) {
    fun migrate() {
        Flyway.configure().dataSource(dataSource).load().migrate()
    }

    suspend fun createToken(hash: ByteArray, userId: Int, login: String, deviceName: String, now: Instant, expiresAt: Instant) {
        dataSource.withConnection { db ->
            db.update(
                """
                INSERT INTO device_token (token_hash, user_id, login, device_name, created_at, expires_at)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                hash,
                userId,
                login,
                deviceName,
                now.utc(),
                expiresAt.utc(),
            )
        }
    }

    /** The token's owner, unless the token is unknown or expired. */
    suspend fun findToken(hash: ByteArray, now: Instant): StoredToken? = dataSource.withConnection { db ->
        db.queryOne("SELECT user_id, login FROM device_token WHERE token_hash = ? AND expires_at > ?", hash, now.utc()) {
            StoredToken(it.getInt("user_id"), it.getString("login"))
        }
    }

    suspend fun deleteToken(hash: ByteArray) {
        dataSource.withConnection { db -> db.update("DELETE FROM device_token WHERE token_hash = ?", hash) }
    }

    suspend fun deleteExpiredTokens(now: Instant): Int =
        dataSource.withConnection { db -> db.update("DELETE FROM device_token WHERE expires_at <= ?", now.utc()) }

    /** Partners among [partnerIds] who enabled their purchase history. */
    suspend fun consenting(partnerIds: Collection<Int>): Set<Int> = dataSource.withConnection { db ->
        db.query("SELECT partner_id FROM purchase_consent WHERE enabled AND partner_id = ANY(?)", partnerIds.toList()) {
            it.getInt(1)
        }.toSet()
    }

    suspend fun setConsent(partnerId: Int, enabled: Boolean, now: Instant) {
        dataSource.withConnection { db ->
            db.update(
                """
                INSERT INTO purchase_consent (partner_id, enabled, changed_at) VALUES (?, ?, ?)
                ON CONFLICT (partner_id) DO UPDATE SET enabled = excluded.enabled, changed_at = excluded.changed_at
                 WHERE purchase_consent.enabled IS DISTINCT FROM excluded.enabled
                """,
                partnerId,
                enabled,
                now.utc(),
            )
        }
    }

    private fun Instant.utc(): OffsetDateTime = atOffset(ZoneOffset.UTC)
}
