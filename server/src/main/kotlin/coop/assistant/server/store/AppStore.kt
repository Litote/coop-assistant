package coop.assistant.server.store

import coop.assistant.server.db.query
import coop.assistant.server.db.queryOne
import coop.assistant.server.db.transaction
import coop.assistant.server.db.update
import coop.assistant.server.db.withConnection
import org.flywaydb.core.Flyway
import java.time.Instant
import java.time.OffsetDateTime
import java.time.ZoneOffset
import javax.sql.DataSource

class StoredToken(
    val userId: Int,
    val login: String,
    /** Of the password the token was issued for; `null` for a token older than this check. */
    val passwordFingerprint: ByteArray?,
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
        passwordFingerprint: ByteArray?,
        deviceName: String,
        now: Instant,
        expiresAt: Instant,
    ) {
        dataSource.withConnection { db ->
            db.update(
                """
                INSERT INTO device_token (token_hash, user_id, login, password_fingerprint, device_name, created_at, expires_at)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """,
                hash,
                userId,
                login,
                passwordFingerprint,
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
            db.queryOne(
                "SELECT user_id, login, password_fingerprint FROM device_token WHERE token_hash = ? AND expires_at > ?",
                hash,
                now.utc(),
            ) {
                StoredToken(it.getInt("user_id"), it.getString("login"), it.getBytes("password_fingerprint"))
            }
        }

    /** Ties a token issued before passwords were tracked to the current one. */
    suspend fun setPasswordFingerprint(
        hash: ByteArray,
        fingerprint: ByteArray,
    ) {
        dataSource.withConnection { db ->
            db.update(
                "UPDATE device_token SET password_fingerprint = ? WHERE token_hash = ? AND password_fingerprint IS NULL",
                fingerprint,
                hash,
            )
        }
    }

    suspend fun deleteToken(hash: ByteArray) {
        dataSource.withConnection { db -> db.update("DELETE FROM device_token WHERE token_hash = ?", hash) }
    }

    suspend fun deleteExpiredTokens(now: Instant): Int =
        dataSource.withConnection { db -> db.update("DELETE FROM device_token WHERE expires_at <= ?", now.utc()) }

    /**
     * Records a login waiting for its code, and forgets the challenges older than [forgetBefore].
     *
     * `false`, recording nothing, when the user already has [maxCount] challenges created after
     * [countSince], expired and cancelled ones included. Logins of one user wait for each other,
     * so that simultaneous ones cannot all pass the count.
     */
    suspend fun createChallenge(
        challenge: NewChallenge,
        forgetBefore: Instant,
        countSince: Instant,
        maxCount: Int,
    ): Boolean =
        dataSource.withConnection { db ->
            db.transaction {
                // Released at the end of the transaction.
                db.query("SELECT pg_advisory_xact_lock(?, ?)", CHALLENGE_LOCK, challenge.userId) {}
                db.update("DELETE FROM login_challenge WHERE created_at < ?", forgetBefore.utc())
                val count =
                    db.queryOne(
                        "SELECT count(*) FROM login_challenge WHERE user_id = ? AND created_at > ?",
                        challenge.userId,
                        countSince.utc(),
                    ) { it.getInt(1) } ?: 0
                if (count >= maxCount) return@transaction false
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
                true
            }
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

    private companion object {
        /** First key of the advisory locks taken on a user's challenges; the second is the user's id. */
        const val CHALLENGE_LOCK = 1
    }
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
