package coop.assistant.server.auth

import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.time.ZoneId
import java.time.ZoneOffset
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class LoginThrottleTest {
    private class MutableClock(
        var now: Instant,
    ) : Clock() {
        override fun getZone(): ZoneId = ZoneOffset.UTC

        override fun withZone(zone: ZoneId) = this

        override fun instant() = now
    }

    private val clock = MutableClock(Instant.parse("2026-12-01T10:00:00Z"))
    private val throttle = LoginThrottle(clock)

    @Test
    fun `blocks an address after five failures within a minute, then lets it go`() {
        repeat(5) { throttle.recordFailure("192.0.2.1", "user$it@example.org") }
        assertTrue(throttle.isBlocked("192.0.2.1", "someone@example.org"))
        assertFalse(throttle.isBlocked("192.0.2.2", "someone@example.org"))
        clock.now += Duration.ofSeconds(61)
        assertFalse(throttle.isBlocked("192.0.2.1", "someone@example.org"))
    }

    @Test
    fun `blocks a login guessed from many addresses, whatever its case`() {
        repeat(10) { throttle.recordFailure("192.0.2.$it", "Alice@example.org") }
        assertTrue(throttle.isBlocked("198.51.100.1", "alice@example.org"))
        clock.now += Duration.ofMinutes(11)
        assertFalse(throttle.isBlocked("198.51.100.1", "alice@example.org"))
    }

    @Test
    fun `a successful login clears the login's failures`() {
        repeat(4) { throttle.recordFailure("192.0.2.$it", "alice@example.org") }
        throttle.recordSuccess("alice@example.org")
        repeat(6) { throttle.recordFailure("198.51.100.$it", "alice@example.org") }
        assertFalse(throttle.isBlocked("203.0.113.1", "alice@example.org"))
    }
}
