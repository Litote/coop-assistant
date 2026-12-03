package coop.assistant.server.auth

import java.security.MessageDigest
import java.util.Base64
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec

/**
 * Checks a password against the hash Odoo 12 stores in `res_users.password`:
 * passlib's `pbkdf2_sha512` format, `$pbkdf2-sha512$<rounds>$<salt>$<checksum>`,
 * salt and checksum in passlib's "adapted base64" (`.` for `+`, no padding).
 *
 * Any other format (passlib's `plaintext`, an empty column…) never matches.
 */
object Passlib {
    private const val PREFIX = "\$pbkdf2-sha512\$"
    private const val KEY_LENGTH = 64

    /** Odoo 12's default number of rounds, spent on unknown logins too. */
    private const val DECOY_ROUNDS = 25_000
    private val decoySalt = ByteArray(16).also { java.security.SecureRandom().nextBytes(it) }

    fun verify(
        password: String,
        hash: String?,
    ): Boolean {
        if (password.isEmpty()) return false
        val parsed = hash?.let(::parse) ?: return false
        val computed = pbkdf2Sha512(password.toByteArray(Charsets.UTF_8), parsed.salt, parsed.rounds, parsed.checksum.size)
        return MessageDigest.isEqual(computed, parsed.checksum)
    }

    /** Spends the time of a real check, so that response times do not reveal which logins exist. */
    fun verifyDecoy(password: String) {
        pbkdf2Sha512(password.ifEmpty { " " }.toByteArray(Charsets.UTF_8), decoySalt, DECOY_ROUNDS, KEY_LENGTH)
    }

    private class Parsed(
        val rounds: Int,
        val salt: ByteArray,
        val checksum: ByteArray,
    )

    private fun parse(hash: String): Parsed? {
        if (!hash.startsWith(PREFIX)) return null
        val parts = hash.removePrefix(PREFIX).split('$')
        if (parts.size != 3) return null
        val rounds = parts[0].toIntOrNull()?.takeIf { it in 1..10_000_000 } ?: return null
        val salt = ab64Decode(parts[1]) ?: return null
        val checksum = ab64Decode(parts[2])?.takeIf { it.size == KEY_LENGTH } ?: return null
        return Parsed(rounds, salt, checksum)
    }

    private fun ab64Decode(text: String): ByteArray? =
        try {
            Base64.getDecoder().decode(text.replace('.', '+').let { it + "=".repeat((4 - it.length % 4) % 4) })
        } catch (_: IllegalArgumentException) {
            null
        }

    /** PBKDF2 (RFC 8018) with HMAC-SHA512, on the password's raw bytes. */
    internal fun pbkdf2Sha512(
        password: ByteArray,
        salt: ByteArray,
        rounds: Int,
        length: Int,
    ): ByteArray {
        // Callers never pass an empty password, which JCE refuses as a key.
        val mac = Mac.getInstance("HmacSHA512").apply { init(SecretKeySpec(password, "HmacSHA512")) }
        val output = ByteArray(length)
        var block = 1
        var offset = 0
        while (offset < length) {
            mac.update(salt)
            mac.update(byteArrayOf((block ushr 24).toByte(), (block ushr 16).toByte(), (block ushr 8).toByte(), block.toByte()))
            var u = mac.doFinal()
            val t = u.copyOf()
            repeat(rounds - 1) {
                u = mac.doFinal(u)
                for (i in t.indices) t[i] = (t[i].toInt() xor u[i].toInt()).toByte()
            }
            t.copyInto(output, offset, 0, minOf(t.size, length - offset))
            offset += t.size
            block++
        }
        return output
    }
}
