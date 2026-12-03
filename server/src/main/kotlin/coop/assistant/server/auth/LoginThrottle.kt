package coop.assistant.server.auth

import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.util.concurrent.ConcurrentHashMap

/**
 * Slows down password guessing, in place of Odoo's login cooldown (which the
 * dump does not carry): after [maxFailures] failed logins within [window] from
 * one address, or on one login, further attempts are refused until the window
 * has passed. In memory: the server runs as a single instance.
 */
class LoginThrottle(
    private val clock: Clock,
    private val maxFailures: Int = 5,
    private val window: Duration = Duration.ofMinutes(1),
    private val maxFailuresPerLogin: Int = 10,
    private val loginWindow: Duration = Duration.ofMinutes(10),
) {
    private val failures = ConcurrentHashMap<String, ArrayDeque<Instant>>()

    fun isBlocked(
        address: String,
        login: String,
    ): Boolean = count(addressKey(address), window) >= maxFailures || count(loginKey(login), loginWindow) >= maxFailuresPerLogin

    fun recordFailure(
        address: String,
        login: String,
    ) {
        record(addressKey(address))
        record(loginKey(login))
    }

    fun recordSuccess(login: String) {
        failures.remove(loginKey(login))
    }

    private fun count(
        key: String,
        within: Duration,
    ): Int {
        val since = clock.instant() - within
        val times = failures[key] ?: return 0
        synchronized(times) {
            times.removeAll { it < since }
            return times.size
        }
    }

    private fun record(key: String) {
        val times = failures.computeIfAbsent(key) { ArrayDeque() }
        synchronized(times) { times.addLast(clock.instant()) }
        if (failures.size > MAX_KEYS) prune()
    }

    /** Drops keys whose failures are all older than the longest window. */
    private fun prune() {
        val since = clock.instant() - maxOf(window, loginWindow)
        failures.entries.removeIf { (_, times) -> synchronized(times) { times.all { it < since } } }
    }

    private fun addressKey(address: String) = "ip:$address"

    private fun loginKey(login: String) = "login:${login.lowercase()}"

    private companion object {
        const val MAX_KEYS = 10_000
    }
}
