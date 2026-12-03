package coop.assistant.server.auth

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class EmailAddressTest {
    @Test
    fun `recognises an address`() {
        assertTrue(Authenticator.isEmailAddress("alice@example.org"))
        assertFalse(Authenticator.isEmailAddress("alice"))
        assertFalse(Authenticator.isEmailAddress("alice@localhost"))
        assertFalse(Authenticator.isEmailAddress("a b@example.org"))
    }

    @Test
    fun `masks all but the first letter of the name`() {
        assertEquals("j•••@example.org", Authenticator.maskEmail("jean.dupont@example.org"))
    }
}
