package coop.assistant.server.odoo

import java.time.LocalDateTime
import java.time.format.DateTimeFormatter
import java.time.format.DateTimeParseException
import java.util.Base64

/** A keyset position: records are served ordered by (change date, id). */
data class Key(
    val changed: LocalDateTime,
    val id: Int,
) {
    companion object {
        /** Before any record (Python's `datetime.min`, as in the Odoo module). */
        val START = Key(LocalDateTime.of(1, 1, 1, 0, 0), 0)
    }
}

/**
 * Opaque sync cursor, laid out like the Odoo module's:
 * base64url(`<changed>|<id>|<bootstrap start>|<scope>`).
 *
 * [bootstrapStart] marks a first sync still in progress, and when it began.
 * [scope] fingerprints what the cursor was computed for (the partners whose
 * purchases were served, and the history window): a cursor for another scope is
 * restarted from scratch.
 */
data class Cursor(
    val key: Key,
    val bootstrapStart: LocalDateTime? = null,
    val scope: String = "",
) {
    fun encode(): String {
        val raw = "${iso(key.changed)}|${key.id}|${bootstrapStart?.let(::iso).orEmpty()}|$scope"
        return Base64.getUrlEncoder().encodeToString(raw.toByteArray(Charsets.UTF_8))
    }

    companion object {
        /** The cursor, or `null` when [text] is not one. */
        fun decode(text: String): Cursor? =
            try {
                val parts = String(Base64.getUrlDecoder().decode(text), Charsets.UTF_8).split('|')
                if (parts.size !in 3..4) {
                    null
                } else {
                    Cursor(
                        key = Key(LocalDateTime.parse(parts[0]), parts[1].toInt()),
                        bootstrapStart = parts[2].takeIf(String::isNotEmpty)?.let(LocalDateTime::parse),
                        scope = parts.getOrElse(3) { "" },
                    )
                }
            } catch (_: IllegalArgumentException) {
                null
            } catch (_: DateTimeParseException) {
                null
            }

        private val SECONDS = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss")
        private val MICROSECONDS = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss.SSSSSS")

        /** Python's `datetime.isoformat()`: seconds always, microseconds when any. */
        private fun iso(value: LocalDateTime): String =
            if (value.nano == 0) SECONDS.format(value) else MICROSECONDS.format(value.withNano(value.nano / 1000 * 1000))
    }
}
