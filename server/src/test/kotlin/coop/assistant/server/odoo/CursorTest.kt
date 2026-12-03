package coop.assistant.server.odoo

import java.time.LocalDateTime
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class CursorTest {
    @Test
    fun `reads the Odoo module's cursors`() {
        // base64.urlsafe_b64encode(b"2026-05-14T17:30:00.123456|42|2026-05-14T18:00:00") in Python.
        val cursor = Cursor.decode("MjAyNi0wNS0xNFQxNzozMDowMC4xMjM0NTZ8NDJ8MjAyNi0wNS0xNFQxODowMDowMA==")
        assertEquals(
            Cursor(Key(LocalDateTime.parse("2026-05-14T17:30:00.123456"), 42), LocalDateTime.parse("2026-05-14T18:00:00")),
            cursor,
        )
    }

    @Test
    fun `writes dates as Python's isoformat`() {
        val cursor = Cursor(Key(LocalDateTime.parse("2026-05-14T17:30"), 42), scope = "ab12")
        assertEquals(
            "2026-05-14T17:30:00|42||ab12",
            String(
                java.util.Base64
                    .getUrlDecoder()
                    .decode(cursor.encode()),
            ),
        )
        assertEquals(cursor, Cursor.decode(cursor.encode()))
        assertEquals(
            "0001-01-01T00:00:00|0||",
            String(
                java.util.Base64
                    .getUrlDecoder()
                    .decode(Cursor(Key.START).encode()),
            ),
        )
    }

    @Test
    fun `round-trips microseconds`() {
        val cursor = Cursor(Key(LocalDateTime.parse("2026-05-14T17:30:00.000001"), 7), LocalDateTime.parse("2026-05-14T18:00:00.5"))
        assertEquals(cursor, Cursor.decode(cursor.encode()))
    }

    @Test
    fun `rejects what is not a cursor`() {
        assertNull(Cursor.decode("not base64!"))
        assertNull(
            Cursor.decode(
                java.util.Base64
                    .getUrlEncoder()
                    .encodeToString("a|b|c".toByteArray()),
            ),
        )
        assertNull(
            Cursor.decode(
                java.util.Base64
                    .getUrlEncoder()
                    .encodeToString("2026-05-14T17:30:00|x|".toByteArray()),
            ),
        )
        assertNull(
            Cursor.decode(
                java.util.Base64
                    .getUrlEncoder()
                    .encodeToString("2026-05-14T17:30:00".toByteArray()),
            ),
        )
    }
}
