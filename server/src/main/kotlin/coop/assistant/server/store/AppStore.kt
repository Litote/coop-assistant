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

data class StoredToken(
    val userId: Int,
    val login: String,
)

/** A login waiting for its emailed code; [attempts] counts this one. */
class StoredChallenge(
    val userId: Int,
    val login: String,
    val deviceName: String,
    val codeHash: ByteArray,
    val attempts: Int,
)

/** The server's own database: device tokens and purchase history consents. */
class AppStore(
    private val dataSource: DataSource,
) {
    fun migrate() {
        Flyway
            .configure()
            .dataSource(dataSource)
            .load()
            .migrate()
    }

    suspend fun createToken(
        hash: ByteArray,
        userId: Int,
        login: String,
        deviceName: String,
        now: Instant,
        expiresAt: Instant,
    ) {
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
    suspend fun findToken(
        hash: ByteArray,
        now: Instant,
    ): StoredToken? =
        dataSource.withConnection { db ->
            db.queryOne("SELECT user_id, login FROM device_token WHERE token_hash = ? AND expires_at > ?", hash, now.utc()) {
                StoredToken(it.getInt("user_id"), it.getString("login"))
            }
        }

    suspend fun deleteToken(hash: ByteArray) {
        dataSource.withConnection { db -> db.update("DELETE FROM device_token WHERE token_hash = ?", hash) }
    }

    suspend fun deleteExpiredTokens(now: Instant): Int =
        dataSource.withConnection { db -> db.update("DELETE FROM device_token WHERE expires_at <= ?", now.utc()) }

    /** Records a login waiting for its code, and forgets the challenges older than [forgetBefore]. */
    suspend fun createChallenge(
        challenge: NewChallenge,
        forgetBefore: Instant,
    ) {
        dataSource.withConnection { db ->
            db.update("DELETE FROM login_challenge WHERE created_at < ?", forgetBefore.utc())
            db.update(
                """
                INSERT INTO login_challenge (id_hash, code_hash, user_id, login, device_name, created_at, expires_at)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """,
                challenge.idHash,
                challenge.codeHash,
                challenge.userId,
                challenge.login,
                challenge.deviceName,
                challenge.createdAt.utc(),
                challenge.expiresAt.utc(),
            )
        }
    }

    /** Challenges created for [userId] after [since], expired or not. */
    suspend fun countChallenges(
        userId: Int,
        since: Instant,
    ): Int =
        dataSource.withConnection { db ->
            db.queryOne("SELECT count(*) FROM login_challenge WHERE user_id = ? AND created_at > ?", userId, since.utc()) { it.getInt(1) }!!
        }

    /** Counts one more attempt on a challenge that has not expired, and returns it; `null` if there is none. */
    suspend fun attemptChallenge(
        idHash: ByteArray,
        now: Instant,
    ): StoredChallenge? =
        dataSource.withConnection { db ->
            db.queryOne(
                """
            UPDATE login_challenge SET attempts = attempts + 1
             WHERE id_hash = ? AND expires_at > ?
            RETURNING user_id, login, device_name, code_hash, attempts
            """,
                idHash,
                now.utc(),
            ) {
                StoredChallenge(
                    it.getInt("user_id"),
                    it.getString("login"),
                    it.getString("device_name"),
                    it.getBytes("code_hash"),
                    it.getInt("attempts"),
                )
            }
        }

    /** Deletes a challenge; `false` if it was already gone (used by a concurrent call). */
    suspend fun deleteChallenge(idHash: ByteArray): Boolean =
        dataSource.withConnection { db -> db.update("DELETE FROM login_challenge WHERE id_hash = ?", idHash) == 1 }

    /** Partners among [partnerIds] who enabled their purchase history. */
    suspend fun consenting(partnerIds: Collection<Int>): Set<Int> =
        dataSource.withConnection { db ->
            db
                .query("SELECT partner_id FROM purchase_consent WHERE enabled AND partner_id = ANY(?)", partnerIds.toList()) {
                    it.getInt(1)
                }.toSet()
        }

    suspend fun setConsent(
        partnerId: Int,
        enabled: Boolean,
        now: Instant,
    ) {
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

/** A login waiting for the code sent by email, as [AppStore.createChallenge] records it. */
class NewChallenge(
    val idHash: ByteArray,
    val codeHash: ByteArray,
    val userId: Int,
    val login: String,
    val deviceName: String,
    val createdAt: Instant,
    val expiresAt: Instant,
)
