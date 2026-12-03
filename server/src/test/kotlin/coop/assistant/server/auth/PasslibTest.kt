package coop.assistant.server.auth

import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class PasslibTest {
    // Generated with Python's hashlib and passlib's adapted base64 (note the '.').
    private val hash =
        "\$pbkdf2-sha512\$1000\$MDEyMzQ1Njc4OWFiY2RlZg\$" +
            "QJH.T7fzygz1jFqsIcgGL6S1clfi0ufrjBpz2IpFNL5ivk494ANbpPXGc1MSqGRqFJeQDr2zYxn4Yr0rUh3lAw"

    @Test
    fun `PBKDF2-HMAC-SHA512 matches the reference vector`() {
        val expected =
            "867f70cf1ade02cff3752599a3a53dc4af34c7a669815ae5d513554e1c8cf252" +
                "c02d470a285a0501bad999bfe943c08f050235d7d68b1da55e63f73b60a57fce"
        val derived = Passlib.pbkdf2Sha512("password".toByteArray(), "salt".toByteArray(), 1, 64)
        assertContentEquals(expected.chunked(2).map { it.toInt(16).toByte() }.toByteArray(), derived)
    }

    @Test
    fun `accepts the right password, encoded in UTF-8`() {
        assertTrue(Passlib.verify("mot de passe é", hash))
    }

    @Test
    fun `rejects a wrong password`() {
        assertFalse(Passlib.verify("mot de passe e", hash))
        assertFalse(Passlib.verify("", hash))
    }

    @Test
    fun `rejects any other format`() {
        assertFalse(Passlib.verify("secret", "secret"))
        assertFalse(Passlib.verify("secret", null))
        assertFalse(Passlib.verify("secret", ""))
        assertFalse(Passlib.verify("mot de passe é", hash.replace("pbkdf2-sha512", "pbkdf2-sha256")))
        assertFalse(Passlib.verify("mot de passe é", hash.dropLast(4)))
        assertFalse(Passlib.verify("mot de passe é", "\$pbkdf2-sha512\$x\$abc\$def"))
    }
}
