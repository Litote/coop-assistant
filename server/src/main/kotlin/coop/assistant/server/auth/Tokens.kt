package coop.assistant.server.auth

import java.security.MessageDigest
import java.security.SecureRandom
import java.util.Base64

/** Device tokens: random, sent as `Authorization: Bearer`, stored only as a SHA-256 hash. */
object Tokens {
    private val random = SecureRandom()

    fun generate(): String {
        val bytes = ByteArray(32).also(random::nextBytes)
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes)
    }

    fun hash(token: String): ByteArray = MessageDigest.getInstance("SHA-256").digest(token.toByteArray(Charsets.UTF_8))
}
