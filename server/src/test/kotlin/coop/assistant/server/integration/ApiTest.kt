package coop.assistant.server.integration

import coop.assistant.server.DatabaseConfig
import coop.assistant.server.Limits
import coop.assistant.server.MAX_BODY_BYTES
import coop.assistant.server.ServerConfig
import coop.assistant.server.Services
import coop.assistant.server.coopApi
import coop.assistant.server.dataSource
import coop.assistant.server.mail.MailException
import coop.assistant.server.mail.Mailer
import coop.assistant.server.odoo.LabelNames
import coop.assistant.server.odoo.OdooDatabase
import coop.assistant.server.store.AppStore
import io.ktor.client.HttpClient
import io.ktor.client.request.get
import io.ktor.client.request.header
import io.ktor.client.request.options
import io.ktor.client.request.post
import io.ktor.client.request.setBody
import io.ktor.client.statement.HttpResponse
import io.ktor.client.statement.bodyAsBytes
import io.ktor.client.statement.bodyAsText
import io.ktor.http.ContentType
import io.ktor.http.HttpHeaders
import io.ktor.http.HttpStatusCode
import io.ktor.http.contentType
import io.ktor.server.testing.ApplicationTestBuilder
import io.ktor.server.testing.testApplication
import io.ktor.utils.io.ByteReadChannel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.coroutineScope
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.double
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import java.nio.file.Files
import java.nio.file.Path
import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.time.ZoneId
import java.time.ZoneOffset
import javax.imageio.ImageIO
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotEquals
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

private const val API = "/coop_app/v1"
private const val PASSWORD = "coop-password-1"

/** The whole API, served from the Odoo 12 fixture. */
class ApiTest {
    private val fixture = OdooFixture
    private val clock = Clock.fixed(fixture.generatedAt.plusHours(1).toInstant(ZoneOffset.UTC), ZoneOffset.UTC)
    private val cacheDir: Path = Files.createTempDirectory("image-cache")
    private val filestoreDir: Path = Files.createTempDirectory("filestore")

    private fun config(odoo: DatabaseConfig = fixture.odoo) =
        ServerConfig(
            odoo = odoo,
            store = fixture.store,
            filestoreDir = filestoreDir,
            imageCacheDir = cacheDir,
            trustedProxies = setOf("localhost", "127.0.0.1"),
            // Small pages, so that every test goes through paging.
            limits = Limits(purchasePageOrders = 3, productPageSize = 4),
        )

    /** Fresh services (and login throttle) for each test, on pools shared by all tests. */
    private fun services(
        config: ServerConfig = config(),
        mailer: Mailer? = null,
        clock: Clock = this.clock,
    ): Services {
        val odoo = if (config.odoo == fixture.odoo) odooDatabase(clock) else OdooDatabase(notOdooPool, clock)
        return Services(odoo, store, config, clock, "test", mailer, commit = "abc1234")
    }

    private val services by lazy { services() }

    private companion object {
        val ODOO_DATETIME = Regex("""\d{4}-\d\d-\d\d \d\d:\d\d:\d\d""")
        val odooPool by lazy { dataSource(OdooFixture.odoo, "odoo", readOnly = true) }
        val notOdooPool by lazy { dataSource(OdooFixture.notOdoo, "not-odoo", readOnly = true) }
        val store by lazy { AppStore(dataSource(OdooFixture.store, "store", readOnly = false)).also(AppStore::migrate) }

        fun odooDatabase(clock: Clock) = OdooDatabase(odooPool, clock)
    }

    private fun api(test: suspend ApplicationTestBuilder.() -> Unit) =
        testApplication {
            application { coopApi(services) }
            test()
        }

    @BeforeTest
    fun emptyStore() {
        store.migrate()
        fixture.storeConnection().use { it.createStatement().execute("TRUNCATE device_token, purchase_consent, login_challenge") }
    }

    // --- helpers -------------------------------------------------------------

    private suspend fun HttpResponse.json(): JsonObject = Json.parseToJsonElement(bodyAsText()).jsonObject

    private suspend fun HttpResponse.errorCode(): String = json()["error"]!!.jsonObject["code"]!!.jsonPrimitive.content

    private val JsonElement.text: String? get() = if (this is JsonNull) null else jsonPrimitive.content

    private suspend fun HttpClient.login(
        login: String,
        password: String = PASSWORD,
        address: String? = null,
    ): HttpResponse =
        post("$API/login") {
            contentType(ContentType.Application.Json)
            address?.let { header("X-Forwarded-For", it) }
            setBody("""{"login": "$login", "password": "$password", "device_name": "Test phone"}""")
        }

    private suspend fun HttpClient.token(login: String): String {
        val response = login(login)
        assertEquals(HttpStatusCode.OK, response.status, response.bodyAsText())
        return response.json()["token"]!!.jsonPrimitive.content
    }

    private suspend fun HttpClient.call(
        path: String,
        token: String?,
        body: String? = null,
    ): HttpResponse {
        val block: io.ktor.client.request.HttpRequestBuilder.() -> Unit = {
            token?.let { header(HttpHeaders.Authorization, "Bearer $it") }
            body?.let {
                contentType(ContentType.Application.Json)
                setBody(it)
            }
        }
        return if (body == null && !path.endsWith("logout")) get("$API$path", block) else post("$API$path", block)
    }

    private suspend fun HttpClient.consent(
        token: String,
        enabled: Boolean = true,
    ) {
        assertEquals(HttpStatusCode.OK, call("/me/consent", token, """{"purchase_history": $enabled}""").status)
    }

    /** Every page of [path], following the cursors from [cursor]; returns the items and the last cursor. */
    private suspend fun HttpClient.sync(
        path: String,
        token: String,
        items: String,
        cursor: String? = null,
    ): Pair<List<JsonObject>, String?> {
        val collected = mutableListOf<JsonObject>()
        var next = cursor
        do {
            val response = call(path + (next?.let { "?cursor=$it" } ?: ""), token)
            assertEquals(HttpStatusCode.OK, response.status, response.bodyAsText())
            val body = response.json()
            collected += body[items]!!.jsonArray.map { it.jsonObject }
            next = body["next_cursor"]!!.text
        } while (body["has_more"]!!.jsonPrimitive.boolean)
        return collected to next
    }

    // --- discovery -----------------------------------------------------------

    @Test
    fun `discovery describes the cooperative and the API`() =
        api {
            val body = client.get("/.well-known/coop-app.json").json()
            assertEquals("Ma Coop (test)", body["name"]!!.text)
            assertEquals(1, body["api_version"]!!.jsonPrimitive.int)
            assertEquals("/coop_app/v1", body["api_base"]!!.text)
            assertEquals("test", body["module_version"]!!.text)
            assertEquals("abc1234", body["server_commit"]!!.text)
            assertEquals(listOf("purchases", "products", "ranking", "shifts"), body["features"]!!.jsonArray.map { it.text })
        }

    @Test
    fun `answers 503 while the copy is not an Odoo 12 database`() =
        testApplication {
            application { coopApi(services(config(odoo = fixture.notOdoo))) }
            val response = client.get("/.well-known/coop-app.json")
            assertEquals(HttpStatusCode.ServiceUnavailable, response.status)
            assertEquals("SERVICE_UNAVAILABLE", response.errorCode())
        }

    @Test
    fun `any origin may call the API`() =
        api {
            val response = client.get("/.well-known/coop-app.json") { header(HttpHeaders.Origin, "https://app.example") }
            assertEquals("*", response.headers[HttpHeaders.AccessControlAllowOrigin])
            val preflight =
                client.options("$API/me") {
                    header(HttpHeaders.Origin, "https://app.example")
                    header(HttpHeaders.AccessControlRequestMethod, "GET")
                    header(HttpHeaders.AccessControlRequestHeaders, "authorization")
                }
            assertEquals(HttpStatusCode.OK, preflight.status)
            assertEquals("*", preflight.headers[HttpHeaders.AccessControlAllowOrigin])
            assertTrue(preflight.headers[HttpHeaders.AccessControlAllowHeaders].orEmpty().contains("Authorization", ignoreCase = true))
        }

    // --- authentication ------------------------------------------------------

    @Test
    fun `a cooperator logs in with their Odoo password`() =
        api {
            val token = client.token("alice@example.org")
            assertEquals(HttpStatusCode.OK, client.call("/me", token).status)
        }

    @Test
    fun `a person associated with a cooperator may log in`() =
        api {
            client.token("arthur@example.org")
        }

    @Test
    fun `wrong credentials are refused alike`() =
        api {
            for (response in listOf(
                client.login("alice@example.org", "wrong"),
                client.login("nobody@example.org"),
                client.login("eve@example.org"), // archived account
                client.login("ALICE@example.org"), // logins are exact, as in Odoo 12
            )) {
                assertEquals(HttpStatusCode.Unauthorized, response.status)
                assertEquals("INVALID_CREDENTIALS", response.errorCode())
            }
        }

    @Test
    fun `someone who is not a cooperator is refused`() =
        api {
            val response = client.login("dan@example.org")
            assertEquals(HttpStatusCode.Forbidden, response.status)
            assertEquals("NOT_A_MEMBER", response.errorCode())
        }

    @Test
    fun `a malformed login request is refused`() =
        api {
            for (body in listOf("""{"login": "alice@example.org"}""", """{"login": 3, "password": "x"}""", "not json", "[]")) {
                val response =
                    client.post("$API/login") {
                        contentType(ContentType.Application.Json)
                        setBody(body)
                    }
                assertEquals(HttpStatusCode.BadRequest, response.status, body)
                assertEquals("INVALID_PAYLOAD", response.errorCode())
            }
        }

    @Test
    fun `repeated failures from one address are throttled, behind the proxy too`() =
        api {
            repeat(5) { client.login("alice@example.org", "wrong", address = "192.0.2.10") }
            val blocked = client.login("alice@example.org", address = "192.0.2.10")
            assertEquals(HttpStatusCode.Unauthorized, blocked.status)
            assertEquals(HttpStatusCode.OK, client.login("alice@example.org", address = "192.0.2.11").status)
        }

    // --- code sent by email ---------------------------------------------------

    /** Keeps the emails instead of sending them; fails while [down]. */
    private class RecordingMailer : Mailer {
        class Mail(
            val to: String,
            val subject: String,
            val text: String,
        )

        val sent = mutableListOf<Mail>()
        var down = false

        override suspend fun send(
            to: String,
            subject: String,
            text: String,
        ) {
            if (down) throw MailException("mail server unreachable")
            sent += Mail(to, subject, text)
        }

        fun lastCode(): String = Regex("""\b\d{6}\b""").find(sent.last().text)!!.value
    }

    private class MovableClock(
        var now: Instant,
    ) : Clock() {
        override fun getZone(): ZoneId = ZoneOffset.UTC

        override fun withZone(zone: ZoneId?): Clock = this

        override fun instant(): Instant = now
    }

    private fun withCode(
        mailer: RecordingMailer = RecordingMailer(),
        clock: Clock = this.clock,
        test: suspend ApplicationTestBuilder.(RecordingMailer) -> Unit,
    ) = testApplication {
        application { coopApi(services(mailer = mailer, clock = clock)) }
        test(mailer)
    }

    private suspend fun HttpClient.verify(
        challenge: String,
        code: String,
        address: String? = null,
    ): HttpResponse =
        post("$API/login/verify") {
            contentType(ContentType.Application.Json)
            address?.let { header("X-Forwarded-For", it) }
            setBody("""{"challenge": "$challenge", "code": "$code"}""")
        }

    /** Logs in and returns the challenge of the code just sent. */
    private suspend fun HttpClient.challenge(login: String): String {
        val response = login(login)
        assertEquals(HttpStatusCode.OK, response.status, response.bodyAsText())
        return response.json()["challenge"]!!.jsonPrimitive.content
    }

    @Test
    fun `with a mailer, discovery lists the email code`() =
        withCode {
            val features =
                client
                    .get("/.well-known/coop-app.json")
                    .json()["features"]!!
                    .jsonArray
                    .map { it.text }
            assertTrue("email_code" in features)
        }

    @Test
    fun `the password alone gives no token, the emailed code does`() =
        withCode { mailer ->
            val response = client.login("alice@example.org")
            assertEquals(HttpStatusCode.OK, response.status, response.bodyAsText())
            val body = response.json()
            assertNull(body["token"])
            assertTrue(body["code_required"]!!.jsonPrimitive.boolean)
            assertEquals("a•••@example.org", body["email"]!!.text)
            // The fixture's partners have no email: the login, an address, is used.
            assertEquals("alice@example.org", mailer.sent.single().to)
            assertTrue(
                mailer.sent
                    .single()
                    .subject
                    .contains("Ma Coop (test)"),
            )

            val challenge = body["challenge"]!!.jsonPrimitive.content
            val verified = client.verify(challenge, mailer.lastCode())
            assertEquals(HttpStatusCode.OK, verified.status, verified.bodyAsText())
            val token = verified.json()["token"]!!.jsonPrimitive.content
            assertEquals(HttpStatusCode.OK, client.call("/me", token).status)

            // A code is used once.
            val again = client.verify(challenge, mailer.lastCode())
            assertEquals(HttpStatusCode.Unauthorized, again.status)
            assertEquals("CODE_EXPIRED", again.errorCode())
        }

    @Test
    fun `wrong credentials are refused before any code is sent`() =
        withCode { mailer ->
            assertEquals("INVALID_CREDENTIALS", client.login("alice@example.org", "wrong").errorCode())
            assertEquals("NOT_A_MEMBER", client.login("dan@example.org").errorCode())
            assertTrue(mailer.sent.isEmpty())
        }

    @Test
    fun `a wrong code is refused, and five cancel the code`() =
        withCode { mailer ->
            val challenge = client.challenge("alice@example.org")
            val wrong = if (mailer.lastCode() == "000000") "000001" else "000000"
            repeat(4) { attempt ->
                val response = client.verify(challenge, wrong, address = "192.0.2.${20 + attempt}")
                assertEquals(HttpStatusCode.Unauthorized, response.status)
                assertEquals("INVALID_CODE", response.errorCode())
            }
            assertEquals("CODE_EXPIRED", client.verify(challenge, wrong, address = "192.0.2.30").errorCode())
            assertEquals("CODE_EXPIRED", client.verify(challenge, mailer.lastCode(), address = "192.0.2.31").errorCode())
        }

    @Test
    fun `a code expires after ten minutes`() {
        val clock = MovableClock(clock.instant())
        withCode(clock = clock) { mailer ->
            val challenge = client.challenge("alice@example.org")
            clock.now += Duration.ofMinutes(10)
            val response = client.verify(challenge, mailer.lastCode())
            assertEquals(HttpStatusCode.Unauthorized, response.status)
            assertEquals("CODE_EXPIRED", response.errorCode())
        }
    }

    @Test
    fun `at most three codes are sent in fifteen minutes`() {
        val clock = MovableClock(clock.instant())
        withCode(clock = clock) { mailer ->
            repeat(3) { client.challenge("alice@example.org") }
            val fourth = client.login("alice@example.org")
            assertEquals(HttpStatusCode.TooManyRequests, fourth.status)
            assertEquals("TOO_MANY_CODES", fourth.errorCode())
            assertEquals(3, mailer.sent.size)
            // Another account is not affected, and the limit passes.
            client.challenge("arthur@example.org")
            clock.now += Duration.ofMinutes(15)
            client.challenge("alice@example.org")
        }
    }

    @Test
    fun `codes cancelled by wrong attempts still count towards the three sent`() =
        withCode { mailer ->
            repeat(3) { round ->
                val challenge = client.challenge("alice@example.org")
                val wrong = if (mailer.lastCode() == "000000") "000001" else "000000"
                repeat(5) { attempt -> client.verify(challenge, wrong, address = "192.0.2.${40 + 5 * round + attempt}") }
            }
            assertEquals("TOO_MANY_CODES", client.login("alice@example.org").errorCode())
            assertEquals(3, mailer.sent.size)
        }

    @Test
    fun `logins at the same time do not get more than three codes`() =
        withCode {
            val statuses =
                coroutineScope {
                    List(12) { async(Dispatchers.IO) { client.login("alice@example.org").status } }.awaitAll()
                }
            assertEquals(3, statuses.count { it == HttpStatusCode.OK })
            assertEquals(9, statuses.count { it == HttpStatusCode.TooManyRequests })
        }

    @Test
    fun `a code that could not be sent is reported and not counted`() =
        withCode { mailer ->
            mailer.down = true
            repeat(4) {
                val response = client.login("alice@example.org")
                assertEquals(HttpStatusCode.ServiceUnavailable, response.status)
                assertEquals("MAIL_UNAVAILABLE", response.errorCode())
            }
            mailer.down = false
            client.challenge("alice@example.org")
        }

    @Test
    fun `a malformed code request is refused`() =
        withCode {
            for (body in listOf("""{"challenge": "x"}""", """{"challenge": "x", "code": 123456}""", "not json")) {
                val response =
                    client.post("$API/login/verify") {
                        contentType(ContentType.Application.Json)
                        setBody(body)
                    }
                assertEquals(HttpStatusCode.BadRequest, response.status, body)
                assertEquals("INVALID_PAYLOAD", response.errorCode())
            }
        }

    @Test
    fun `a body over the size limit is refused, whatever it holds`() =
        api {
            val limit = MAX_BODY_BYTES.toInt()

            suspend fun loginPadded(
                size: Int,
                streamed: Boolean,
            ): HttpResponse {
                val body = """{"login": "alice@example.org", "password": "$PASSWORD"}""".padEnd(size)
                return client.post("$API/login") {
                    contentType(ContentType.Application.Json)
                    // A channel has no Content-Length: the size is only known by reading it.
                    setBody(if (streamed) ByteReadChannel(body) else body)
                }
            }
            for (streamed in listOf(false, true)) {
                assertEquals(HttpStatusCode.OK, loginPadded(limit, streamed).status)
                val tooLarge = loginPadded(limit + 1, streamed)
                assertEquals(HttpStatusCode.PayloadTooLarge, tooLarge.status, "streamed: $streamed")
                assertEquals("PAYLOAD_TOO_LARGE", tooLarge.errorCode())
            }
        }

    @Test
    fun `every other route needs a valid token`() =
        api {
            for (path in listOf("/me", "/me/shifts", "/purchases", "/products", "/products/1/image")) {
                for (token in listOf(null, "not-a-token")) {
                    val response = client.call(path, token)
                    assertEquals(HttpStatusCode.Unauthorized, response.status, path)
                    assertEquals("UNAUTHORIZED", response.errorCode())
                }
            }
        }

    @Test
    fun `logout revokes the token used, not the others`() =
        api {
            val phone = client.token("alice@example.org")
            val tablet = client.token("alice@example.org")
            assertEquals(HttpStatusCode.OK, client.call("/logout", phone).status)
            assertEquals(HttpStatusCode.Unauthorized, client.call("/me", phone).status)
            assertEquals(HttpStatusCode.OK, client.call("/me", tablet).status)
        }

    @Test
    fun `a token stops working when the account changes in the next copy`() =
        api {
            val token = client.token("bob@example.org")
            fixture.odooConnection().use { db ->
                db.createStatement().execute("UPDATE res_users SET login = 'robert@example.org' WHERE login = 'bob@example.org'")
                try {
                    assertEquals(HttpStatusCode.Unauthorized, client.call("/me", token).status)
                } finally {
                    db.createStatement().execute("UPDATE res_users SET login = 'bob@example.org' WHERE login = 'robert@example.org'")
                }
                db.createStatement().execute("UPDATE res_partner SET is_member = FALSE WHERE name = 'Bob'")
                try {
                    assertEquals(HttpStatusCode.Unauthorized, client.call("/me", token).status)
                } finally {
                    db.createStatement().execute("UPDATE res_partner SET is_member = TRUE WHERE name = 'Bob'")
                }
            }
            assertEquals(HttpStatusCode.OK, client.call("/me", token).status)
        }

    /** Runs [test] with Bob's password changed: Alice's hash, of the same password with another salt. */
    private suspend fun withBobsPasswordChanged(test: suspend () -> Unit) {
        val hash =
            fixture.odooConnection().use { db ->
                db.createStatement().executeQuery("SELECT password FROM res_users WHERE login = 'bob@example.org'").use {
                    it.next()
                    it.getString(1)
                }
            }
        withOdooChange(
            "UPDATE res_users SET password = (SELECT password FROM res_users WHERE login = 'alice@example.org') " +
                "WHERE login = 'bob@example.org'",
            "UPDATE res_users SET password = '$hash' WHERE login = 'bob@example.org'",
            test,
        )
    }

    @Test
    fun `changing the password revokes the tokens of the account, not those of others`() =
        api {
            val phone = client.token("bob@example.org")
            val tablet = client.token("bob@example.org")
            val alice = client.token("alice@example.org")
            withBobsPasswordChanged {
                for (token in listOf(phone, tablet)) {
                    val response = client.call("/me", token)
                    assertEquals(HttpStatusCode.Unauthorized, response.status)
                    assertEquals("UNAUTHORIZED", response.errorCode())
                }
                assertEquals(HttpStatusCode.OK, client.call("/me", alice).status)
                assertEquals(HttpStatusCode.OK, client.call("/me", client.token("bob@example.org")).status)
            }
        }

    @Test
    fun `a token is refused once its account has no password`() =
        api {
            val token = client.token("bob@example.org")
            withBobsPasswordChanged {
                fixture.odooConnection().use {
                    it.createStatement().execute("UPDATE res_users SET password = NULL WHERE login = 'bob@example.org'")
                }
                assertEquals(HttpStatusCode.Unauthorized, client.call("/me", token).status)
            }
        }

    @Test
    fun `a token issued before passwords were tracked still works, until the next change`() =
        api {
            val token = client.token("bob@example.org")
            fixture.storeConnection().use { it.createStatement().execute("UPDATE device_token SET password_fingerprint = NULL") }
            assertEquals(HttpStatusCode.OK, client.call("/me", token).status)
            withBobsPasswordChanged {
                assertEquals(HttpStatusCode.Unauthorized, client.call("/me", token).status)
            }
        }

    // --- member --------------------------------------------------------------

    @Test
    fun `me gives the name, the member number and the consent`() =
        api {
            val token = client.token("alice@example.org")
            val me = client.call("/me", token).json()
            assertEquals("Alice", me["name"]!!.text)
            assertEquals("1001", me["member_number"]!!.text)
            assertFalse(me["purchase_history_consent"]!!.jsonPrimitive.boolean)
            val enabled = client.call("/me/consent", token, """{"purchase_history": true}""").json()
            assertTrue(enabled["purchase_history_consent"]!!.jsonPrimitive.boolean)
            assertTrue(
                client
                    .call("/me", token)
                    .json()["purchase_history_consent"]!!
                    .jsonPrimitive.boolean,
            )
            val invalid = client.call("/me/consent", token, """{"purchase_history": "yes"}""")
            assertEquals(HttpStatusCode.BadRequest, invalid.status)
            assertEquals("INVALID_PAYLOAD", invalid.errorCode())
        }

    // --- shifts --------------------------------------------------------------

    @Test
    fun `the shifts are the ones the member is still expected at, soonest first`() =
        api {
            val body = client.call("/me/shifts", client.token("alice@example.org")).json()
            assertEquals(setOf("updated_at", "status", "status_until", "points", "shifts"), body.keys)
            val shifts = body["shifts"]!!.jsonArray.map { it.jsonObject }
            // The one under way, the one offered for exchange and the next one: not the past, cancelled,
            // replaced ones, nor the one a leave covers.
            assertEquals(listOf("BLun-now", "CLun-offered", "DLun-next"), shifts.map { it["name"]!!.text })
            assertEquals(listOf(false, true, false), shifts.map { it["exchange_pending"]!!.jsonPrimitive.boolean })
            for (shift in shifts) {
                assertEquals(setOf("id", "name", "start", "end", "exchange_pending"), shift.keys)
                assertTrue(ODOO_DATETIME.matches(shift["start"]!!.text!!))
                assertTrue(shift["start"]!!.text!! < shift["end"]!!.text!!)
            }
        }

    @Test
    fun `the shifts come with the points, the status and the age of the copy`() =
        api {
            val body = client.call("/me/shifts", client.token("alice@example.org")).json()
            assertEquals("alert", body["status"]!!.text)
            assertEquals(
                fixture.generatedAt
                    .toLocalDate()
                    .plusDays(20)
                    .toString(),
                body["status_until"]!!.text,
            )
            val points = body["points"]!!.jsonObject
            assertEquals(-1.0, points["team"]!!.jsonPrimitive.double)
            assertEquals(2.0, points["advance"]!!.jsonPrimitive.double)
            assertTrue(ODOO_DATETIME.matches(body["updated_at"]!!.text!!))
        }

    @Test
    fun `a member of the flying team on leave gets their own shifts, and no word of the leave`() =
        api {
            val response = client.call("/me/shifts", client.token("bob@example.org"))
            val body = response.json()
            assertEquals(listOf("BSam-extra"), body["shifts"]!!.jsonArray.map { it.jsonObject["name"]!!.text })
            assertEquals("no_shift_due", body["status"]!!.text)
            assertNull(body["status_until"]!!.text)
            assertNull(body["points"]!!.jsonObject["team"]!!.text)
            assertEquals(
                3.0,
                body["points"]!!
                    .jsonObject["advance"]!!
                    .jsonPrimitive.double,
            )
            assertFalse("vacation" in response.bodyAsText())
        }

    @Test
    fun `an associated person does not get the cooperator's shifts`() =
        api {
            val body = client.call("/me/shifts", client.token("arthur@example.org")).json()
            assertEquals(0, body["shifts"]!!.jsonArray.size)
            assertNull(body["status"]!!.text)
            assertEquals(JsonNull, body["points"])
        }

    @Test
    fun `who has no team gets no points, whatever Odoo computes for them`() =
        api {
            // As in a real database: an associated person has a team type, a status and counters.
            withOdooChange(
                "UPDATE res_partner SET shift_type = 'standard', cooperative_state = 'up_to_date' WHERE name = 'Arthur'",
                "UPDATE res_partner SET shift_type = NULL, cooperative_state = NULL WHERE name = 'Arthur'",
            ) {
                val body = client.call("/me/shifts", client.token("arthur@example.org")).json()
                assertEquals("up_to_date", body["status"]!!.text)
                assertEquals(JsonNull, body["points"])
            }
            withOdooChange(
                "UPDATE res_partner SET cooperative_state = 'not_concerned' WHERE name = 'Alice'",
                "UPDATE res_partner SET cooperative_state = 'alert' WHERE name = 'Alice'",
            ) {
                assertEquals(JsonNull, client.call("/me/shifts", client.token("alice@example.org")).json()["points"])
            }
        }

    @Test
    fun `the age of the copy is read again only after a while`() =
        api {
            val moving = MovableClock(clock.instant())
            val odoo = odooDatabase(moving)
            val first = assertNotNull(odoo.lastChange())
            val table = "UPDATE shift_registration SET write_date = write_date"
            withOdooChange("$table + interval '400 days'", "$table - interval '400 days'") {
                assertEquals(first, odoo.lastChange())
                moving.now += Duration.ofMinutes(11)
                assertTrue(assertNotNull(odoo.lastChange()) > first)
            }
        }

    @Test
    fun `a column missing from the copy only turns the shifts off`() =
        api {
            val grants = Files.readString(Path.of("deploy/grant-readonly.sql"))
            for ((table, column) in listOf("shift_registration" to "exchange_state", "res_partner" to "date_delay_stop")) {
                withOdooChange(
                    "CREATE ROLE coop_app_reader LOGIN PASSWORD 'reader'; ALTER TABLE $table RENAME $column TO gone",
                    "DROP OWNED BY coop_app_reader; DROP ROLE coop_app_reader; ALTER TABLE $table RENAME gone TO $column",
                ) {
                    // The nightly restore stops at the first error.
                    fixture.odooConnection().use { it.createStatement().execute(grants) }
                    dataSource(fixture.odoo.copy(user = "coop_app_reader", password = "reader"), "reader", readOnly = true).use {
                        val odoo = OdooDatabase(it, clock)
                        assertFalse(odoo.hasShifts(), column)
                        assertNotNull(odoo.company())
                    }
                }
            }
        }

    @Test
    fun `the deployed grants are enough to serve the shifts, and without them the feature is off`() {
        fixture.odooConnection().use { db ->
            db.createStatement().execute("CREATE ROLE coop_app_reader LOGIN PASSWORD 'reader'")
            db.createStatement().execute(Files.readString(Path.of("deploy/grant-readonly.sql")))
        }
        val reader = fixture.odoo.copy(user = "coop_app_reader", password = "reader")
        try {
            dataSource(reader, "reader", readOnly = true).use { pool ->
                val services = Services(OdooDatabase(pool, clock), store, config(), clock, "test")
                testApplication {
                    application { coopApi(services) }
                    val token = client.token("alice@example.org")
                    assertEquals(
                        3,
                        client
                            .call("/me/shifts", token)
                            .json()["shifts"]!!
                            .jsonArray.size,
                    )

                    // The server updated before the grants: everything else goes on.
                    fixture.odooConnection().use { db ->
                        db
                            .createStatement()
                            .execute("DROP OWNED BY coop_app_reader; " + grantsWithoutShifts())
                    }
                    val features =
                        client
                            .get("/.well-known/coop-app.json")
                            .json()["features"]!!
                            .jsonArray
                            .map { it.text }
                    assertEquals(listOf("purchases", "products", "ranking"), features)
                    val refused = client.call("/me/shifts", token)
                    assertEquals(HttpStatusCode.NotFound, refused.status)
                    assertEquals("NOT_FOUND", refused.errorCode())
                }
            }
        } finally {
            fixture.odooConnection().use { db ->
                db.createStatement().execute("DROP OWNED BY coop_app_reader; DROP ROLE coop_app_reader")
            }
        }
    }

    /** Runs [test] with the fixture changed by [change], put back by [undo]. */
    private suspend fun withOdooChange(
        change: String,
        undo: String,
        test: suspend () -> Unit,
    ) {
        fixture.odooConnection().use { it.createStatement().execute(change) }
        try {
            test()
        } finally {
            fixture.odooConnection().use { it.createStatement().execute(undo) }
        }
    }

    /** The deployed grants as they were before the shifts. */
    private fun grantsWithoutShifts(): String = Files.readString(Path.of("deploy/grant-readonly.sql")).substringBefore("DO $$")

    // --- purchases -----------------------------------------------------------

    @Test
    fun `purchases need the member's consent`() =
        api {
            val token = client.token("alice@example.org")
            val response = client.call("/purchases", token)
            assertEquals(HttpStatusCode.Forbidden, response.status)
            assertEquals("CONSENT_REQUIRED", response.errorCode())
        }

    @Test
    fun `purchases are the paid tickets of the last five years`() =
        api {
            val token = client.token("alice@example.org")
            client.consent(token)
            val (lines, _) = client.sync("/purchases", token, "lines")
            // Four paid tickets: the draft, the cancelled and the 2000-day-old ones are left out.
            assertEquals(4, lines.map { it["order_id"]!!.jsonPrimitive.int }.toSet().size)
            assertEquals(9, lines.size)
            val coffee = lines.first { it["barcode"]!!.text == "3760000000017" }
            assertEquals("Café moulu 250g", coffee["product_name"]!!.text)
            // The category the catalogue gives the product, for each line.
            val catalogue = client.sync("/products", token, "products").first
            for (line in lines) {
                val product = catalogue.singleOrNull { it["id"] == line["product_id"] } ?: continue
                assertEquals(product["category"]!!.text, line["category"]!!.text)
            }
            assertTrue(lines.all { !it["category"]!!.text.isNullOrEmpty() })
            assertEquals(4.9, coffee["total_incl"]!!.jsonPrimitive.double)
            assertTrue(ODOO_DATETIME.matches(coffee["date"]!!.text!!))
            val carrots = lines.first { it["product_name"]!!.text == "Carottes" }
            assertNull(carrots["barcode"]!!.text)
            assertEquals("kg", carrots["uom"]!!.text)
            assertEquals(0.75, carrots["qty"]!!.jsonPrimitive.double)
            val returned = lines.single { it["qty"]!!.jsonPrimitive.double < 0 }
            assertEquals(-1.25, returned["total_incl"]!!.jsonPrimitive.double)
        }

    @Test
    fun `the household shares the purchases of the members who consented`() =
        api {
            val alice = client.token("alice@example.org")
            val arthur = client.token("arthur@example.org")
            client.consent(alice)
            val (aliceAlone, cursor) = client.sync("/purchases", alice, "lines")
            assertEquals(4, aliceAlone.map { it["order_id"] }.toSet().size)

            // Arthur consents: Alice's next sync starts over to include his older tickets.
            client.consent(arthur)
            val (household, _) = client.sync("/purchases", alice, "lines", cursor)
            assertEquals(6, household.map { it["order_id"] }.toSet().size)
            // Each ticket says whose it is, and its reference as printed by the till.
            assertEquals(setOf("Alice", "Arthur"), household.map { it["buyer"]!!.text }.toSet())
            assertEquals(6, household.map { it["order_ref"]!!.text }.toSet().size)
            assertTrue(
                household.all { line ->
                    household.filter { it["order_id"] == line["order_id"] }.all {
                        it["order_ref"] ==
                            line["order_ref"]
                    }
                },
            )
            val (arthurView, _) = client.sync("/purchases", arthur, "lines")
            assertEquals(household.map { it["id"] }.toSet(), arthurView.map { it["id"] }.toSet())

            // Bob's associate Zoé never consented (she has no account): only Bob's own tickets.
            val bob = client.token("bob@example.org")
            client.consent(bob)
            val (bobLines, _) = client.sync("/purchases", bob, "lines")
            assertEquals(8, bobLines.size)
            assertTrue(bobLines.none { it["product_name"]!!.text == "Miel 500g" })
        }

    @Test
    fun `a cursor computed for another history window starts over`() {
        val narrow = services(config().copy(limits = config().limits.copy(purchaseHistoryMonths = 1)))
        var token = ""
        var cursor: String? = null
        testApplication {
            application { coopApi(narrow) }
            token = client.token("bob@example.org")
            client.consent(token)
            val (recent, last) = client.sync("/purchases", token, "lines")
            assertTrue(recent.size < 8, "a one-month window leaves older tickets out")
            cursor = last
        }
        // The window widens: the next sync serves the whole history again.
        api {
            val (all, _) = client.sync("/purchases", token, "lines", cursor)
            assertEquals(8, all.size)
        }
    }

    @Test
    fun `the ranking places the household among every household, and nothing more`() {
        // The fixture has a handful of households: lower the threshold to see ranks.
        val everyone = services(config().copy(limits = config().limits.copy(rankingMinHouseholds = 1)))
        testApplication {
            application { coopApi(everyone) }
            val alice = client.token("alice@example.org")
            assertEquals("CONSENT_REQUIRED", client.call("/purchases/ranking", alice).errorCode())
            client.consent(alice)
            val body = client.call("/purchases/ranking", alice).json()
            assertEquals(setOf("months", "last_year"), body.keys)
            val year = body["last_year"]!!.jsonObject
            assertEquals(setOf("households", "amount_rank", "orders_rank"), year.keys)
            assertTrue(year["amount_rank"]!!.jsonPrimitive.int in 1..year["households"]!!.jsonPrimitive.int)
            val months = body["months"]!!.jsonArray.map { it.jsonObject }
            assertTrue(months.isNotEmpty())
            for (month in months) {
                assertEquals(setOf("month", "households", "amount_rank", "orders_rank"), month.keys)
                assertTrue(Regex("""\d{4}-\d\d""").matches(month["month"]!!.text!!))
                val households = month["households"]!!.jsonPrimitive.int
                assertTrue(month["amount_rank"]!!.jsonPrimitive.int in 1..households)
                assertTrue(month["orders_rank"]!!.jsonPrimitive.int in 1..households)
            }
            // Arthur is in Alice's household: the same ranks.
            val arthur = client.token("arthur@example.org")
            client.consent(arthur)
            assertEquals(body, client.call("/purchases/ranking", arthur).json())
        }
    }

    @Test
    fun `no ranking among too few households`() =
        api {
            val alice = client.token("alice@example.org")
            client.consent(alice)
            val body = client.call("/purchases/ranking", alice).json()
            assertEquals(0, body["months"]!!.jsonArray.size)
            assertEquals(JsonNull, body["last_year"])
        }

    @Test
    fun `a member who withdraws consent is no longer shared`() =
        api {
            val alice = client.token("alice@example.org")
            val arthur = client.token("arthur@example.org")
            client.consent(alice)
            client.consent(arthur)
            client.consent(arthur, enabled = false)
            val (lines, _) = client.sync("/purchases", alice, "lines")
            assertEquals(4, lines.map { it["order_id"] }.toSet().size)
            assertEquals("CONSENT_REQUIRED", client.call("/purchases", arthur).errorCode())
        }

    @Test
    fun `an incremental sync serves only what changed`() =
        api {
            val bob = client.token("bob@example.org")
            client.consent(bob)
            val (all, cursor) = client.sync("/purchases", bob, "lines")
            assertEquals(8, all.size)
            val again = client.call("/purchases?cursor=$cursor", bob).json()
            assertEquals(0, again["lines"]!!.jsonArray.size)
            assertEquals(cursor, again["next_cursor"]!!.text)
            assertFalse(again["has_more"]!!.jsonPrimitive.boolean)
            val invalid = client.call("/purchases?cursor=garbage", bob)
            assertEquals(HttpStatusCode.BadRequest, invalid.status)
            assertEquals("INVALID_CURSOR", invalid.errorCode())
        }

    // --- products ------------------------------------------------------------

    @Test
    fun `the catalogue lists what the till sells, at Odoo's price`() =
        api {
            val token = client.token("alice@example.org")
            val (products, cursor) = client.sync("/products", token, "products")
            val byBarcode = products.associateBy { it["barcode"]!!.text }
            assertNotNull(cursor)
            for (left in listOf("3760000000178", "3760000000185", "3760000000192")) {
                assertFalse(left in byBarcode, "$left should not be listed")
            }
            val coffee = byBarcode.getValue("3760000000017")
            assertEquals("Café moulu 250g", coffee["name"]!!.text)
            assertEquals("Épicerie", coffee["category"]!!.text)
            assertTrue(coffee["has_image"]!!.jsonPrimitive.boolean)
            assertTrue(coffee["active"]!!.jsonPrimitive.boolean)
            assertEquals("Household", byBarcode.getValue("3760000000086")["category"]!!.text)
            assertFalse(byBarcode.getValue("3760000000086")["has_image"]!!.jsonPrimitive.boolean)
            assertEquals("kg", products.single { it["name"]!!.text == "Carottes" }["uom"]!!.text)

            val listed = products.associate { it["id"]!!.jsonPrimitive.int to it["price_incl"]!!.jsonPrimitive.double }
            val expected = fixture.expectedPrices.filterKeys { it in listed }
            assertEquals(9, expected.size)
            assertEquals(expected, listed.filterKeys { it in expected })
        }

    @Test
    fun `a product leaving the catalogue is served inactive to the next sync`() =
        api {
            val token = client.token("alice@example.org")
            val (_, cursor) = client.sync("/products", token, "products")
            val jam = fixture.productId("3760000000161")
            fixture.odooConnection().use { db ->
                val update =
                    "UPDATE product_template SET available_in_pos = ?, write_date = ? " +
                        "WHERE id = (SELECT product_tmpl_id FROM product_product WHERE id = $jam)"

                fun set(
                    available: Boolean,
                    at: java.time.LocalDateTime,
                ) = db.prepareStatement(update).use {
                    it.setBoolean(1, available)
                    it.setObject(2, at)
                    it.executeUpdate()
                }
                val original = fixture.generatedAt
                // After the cursor of the first sync (which began an hour after the fixture).
                set(false, fixture.generatedAt.plusMinutes(58))
                try {
                    val (changed, _) = client.sync("/products", token, "products", cursor)
                    val served = changed.single { it["id"]!!.jsonPrimitive.int == jam }
                    assertFalse(served["active"]!!.jsonPrimitive.boolean)
                } finally {
                    set(true, original)
                }
            }
        }

    private fun JsonObject.labels(): List<String?> = getValue("labels").jsonArray.map { it.text }

    @Test
    fun `products carry their labels, their weight in kilograms and their volume in litres`() =
        api {
            val token = client.token("alice@example.org")
            val products = client.sync("/products", token, "products").first.associateBy { it["barcode"]!!.text }
            val coffee = products.getValue("3760000000017")
            assertEquals(listOf<String?>("organic"), coffee.labels(), "the shop's own logo is not served")
            assertEquals(0.25, coffee["weight"]!!.jsonPrimitive.double)
            assertEquals(JsonNull, coffee["volume"])
            val milk = products.getValue("3760000000031")
            assertEquals(listOf<String?>("organic", "local"), milk.labels(), "an archived label stays on its products")
            assertEquals(1.0, milk["volume"]!!.jsonPrimitive.double)
            assertEquals(JsonNull, milk["weight"])
            // Filled in as 500 g in Odoo.
            assertEquals(0.5, products.getValue("3760000000154")["weight"]!!.jsonPrimitive.double)
            assertEquals(emptyList(), products.getValue("3760000000147").labels())
        }

    @Test
    fun `products carry the days of their creation and last sale, and their stock`() =
        api {
            val token = client.token("alice@example.org")
            val products = client.sync("/products", token, "products").first.associateBy { it["barcode"]!!.text }

            fun soldDaysAgo(days: Long) =
                fixture.generatedAt
                    .minusDays(days)
                    .toLocalDate()
                    .toString()
            val milk = products.getValue("3760000000031")
            assertEquals(soldDaysAgo(6), milk["last_sale"]!!.text, "another member's ticket counts, a later return does not")
            assertEquals(12.5, milk["stock"]!!.jsonPrimitive.double, "the internal locations only")
            assertEquals(soldDaysAgo(0), milk["created"]!!.text)
            val soap = products.getValue("3760000000147")
            assertEquals(soldDaysAgo(15), soap["last_sale"]!!.text, "a cancelled ticket does not count")
            assertEquals(JsonNull, soap["stock"], "not tracked")
            val jam = products.getValue("3760000000161")
            assertEquals(JsonNull, jam["last_sale"])
            assertEquals(-3.0, jam["stock"]!!.jsonPrimitive.double)
            assertEquals(0.0, products.getValue("3760000000154")["stock"]!!.jsonPrimitive.double, "tracked, none left")
        }

    @Test
    fun `a sale and a stock move serve the product again`() =
        api {
            val token = client.token("alice@example.org")
            val (_, cursor) = client.sync("/products", token, "products")
            val wine = fixture.productId("3760000000130")
            val jam = fixture.productId("3760000000161")
            val later = fixture.generatedAt.plusMinutes(58)

            fun touch(
                table: String,
                condition: String,
                at: java.time.LocalDateTime,
            ) = fixture.odooConnection().use { db ->
                db.prepareStatement("UPDATE $table SET write_date = ? WHERE $condition").use {
                    it.setObject(1, at)
                    it.executeUpdate()
                }
            }
            val wineOrders = "state = 'done' AND id IN (SELECT order_id FROM pos_order_line WHERE product_id = $wine)"
            touch("pos_order", wineOrders, later)
            touch("stock_quant", "product_id = $jam", later)
            try {
                val (changed, _) = client.sync("/products", token, "products", cursor)
                assertEquals(setOf(wine, jam), changed.map { it["id"]!!.jsonPrimitive.int }.toSet())
            } finally {
                touch("pos_order", wineOrders, fixture.generatedAt)
                touch("stock_quant", "product_id = $jam", fixture.generatedAt)
            }
        }

    @Test
    fun `without the stock, the rest is served, and everything again once it is there`() {
        fun rename(
            from: String,
            to: String,
        ) = fixture.odooConnection().use { it.createStatement().execute("ALTER TABLE $from RENAME TO $to") }
        api {
            val token = client.token("alice@example.org")
            rename("stock_quant", "stock_quant_away")
            val cursor =
                try {
                    val (products, last) = client.sync("/products", token, "products")
                    assertTrue(products.isNotEmpty() && products.all { it["stock"] == JsonNull })
                    assertTrue(products.any { it["last_sale"] != JsonNull })
                    last
                } finally {
                    rename("stock_quant_away", "stock_quant")
                }
            val again = client.sync("/products", token, "products", cursor).first
            assertEquals(12.5, again.single { it["barcode"]!!.text == "3760000000031" }["stock"]!!.jsonPrimitive.double)
        }
    }

    @Test
    fun `purchase lines carry the labels of their product`() =
        api {
            val token = client.token("alice@example.org")
            client.consent(token)
            val lines = client.sync("/purchases", token, "lines").first.associateBy { it["product_name"]!!.text }
            assertEquals(listOf<String?>("organic", "local"), lines.getValue("Lait demi-écrémé 1L").labels())
            assertEquals(emptyList(), lines.getValue("Carottes").labels())
        }

    @Test
    fun `cursors computed for other labels start over`() {
        val renamed = services(config().copy(labels = LabelNames(organic = setOf("chaudronlogo"))))
        var token = ""
        var products: String? = null
        var purchases: String? = null
        testApplication {
            application { coopApi(renamed) }
            token = client.token("alice@example.org")
            client.consent(token)
            val (catalogue, last) = client.sync("/products", token, "products")
            assertEquals(listOf<String?>("organic"), catalogue.single { it["barcode"]!!.text == "3760000000147" }.labels())
            products = last
            purchases = client.sync("/purchases", token, "lines").second
        }
        api {
            val (catalogue, cursor) = client.sync("/products", token, "products", products)
            val soap = catalogue.single { it["barcode"]!!.text == "3760000000147" }
            assertEquals(emptyList(), soap.labels())
            // The app may still hold a product withdrawn in the meantime.
            assertFalse(catalogue.single { it["barcode"]!!.text == "3760000000178" }["active"]!!.jsonPrimitive.boolean)
            assertEquals(emptyList(), client.sync("/products", token, "products", cursor).first)
            assertEquals(9, client.sync("/purchases", token, "lines", purchases).first.size)
        }
    }

    @Test
    fun `without the right to read the labels, the rest is still served`() =
        try {
            fixture.odooConnection().use { it.createStatement().execute("ALTER TABLE product_label RENAME TO product_label_away") }
            api {
                val token = client.token("alice@example.org")
                client.consent(token)
                val (products, _) = client.sync("/products", token, "products")
                assertTrue(products.isNotEmpty() && products.all { it.labels().isEmpty() })
                assertEquals(9, client.sync("/purchases", token, "lines").first.size)
            }
        } finally {
            fixture.odooConnection().use { it.createStatement().execute("ALTER TABLE product_label_away RENAME TO product_label") }
        }

    @Test
    fun `without the module that gives their units, weights and volumes are left out`() {
        fun rename(
            from: String,
            to: String,
        ) = fixture.odooConnection().use {
            it.createStatement().execute("ALTER TABLE product_template RENAME COLUMN $from TO $to")
        }
        rename("volume_uom_id", "volume_uom_id_away")
        try {
            api {
                val (products, _) = client.sync("/products", client.token("alice@example.org"), "products")
                assertTrue(products.isNotEmpty() && products.all { it["weight"] == JsonNull && it["volume"] == JsonNull })
            }
        } finally {
            rename("volume_uom_id_away", "volume_uom_id")
        }
    }

    @Test
    fun `an invalid product cursor is refused`() =
        api {
            val token = client.token("alice@example.org")
            val response = client.call("/products?cursor=garbage", token)
            assertEquals(HttpStatusCode.BadRequest, response.status)
            assertEquals("INVALID_CURSOR", response.errorCode())
        }

    // --- images --------------------------------------------------------------

    @Test
    fun `a product picture is scaled down to 256 px and cached`() =
        api {
            val token = client.token("alice@example.org")
            val coffee = fixture.productId("3760000000017")
            val response = client.call("/products/$coffee/image", token)
            assertEquals(HttpStatusCode.OK, response.status)
            assertEquals(ContentType.Image.PNG, response.contentType()?.withoutParameters())
            val image = ImageIO.read(response.bodyAsBytes().inputStream())
            assertEquals(256 to 171, image.width to image.height)
            assertEquals(1, Files.list(cacheDir).count())
            assertEquals(HttpStatusCode.OK, client.call("/products/$coffee/image", token).status)

            val milk = ImageIO.read(client.call("/products/${fixture.productId("3760000000031")}/image", token).bodyAsBytes().inputStream())
            assertEquals(40 to 40, milk.width to milk.height, "never enlarged")
        }

    @Test
    fun `pictures may come from the filestore`() =
        api {
            val token = client.token("alice@example.org")
            val milk = fixture.productId("3760000000031")
            val name = "ab/ab" + "0".repeat(38)
            Files.createDirectories(filestoreDir.resolve("ab"))
            val png =
                java.io
                    .ByteArrayOutputStream()
                    .also {
                        ImageIO.write(java.awt.image.BufferedImage(300, 600, java.awt.image.BufferedImage.TYPE_INT_RGB), "png", it)
                    }.toByteArray()
            Files.write(filestoreDir.resolve(name), png)
            fixture.odooConnection().use { db ->
                val update =
                    "UPDATE ir_attachment SET store_fname = ?, checksum = ? WHERE res_model = 'product.template' AND res_field = 'image' " +
                        "AND res_id = (SELECT product_tmpl_id FROM product_product WHERE id = $milk)"
                val original =
                    db
                        .createStatement()
                        .executeQuery(
                            "SELECT checksum FROM ir_attachment WHERE res_model = 'product.template' AND res_field = 'image' " +
                                "AND res_id = (SELECT product_tmpl_id FROM product_product WHERE id = $milk)",
                        ).use {
                            it.next()
                            it.getString(1)
                        }
                db.prepareStatement(update).use {
                    it.setString(1, name)
                    it.setString(2, "1".repeat(40))
                    it.executeUpdate()
                }
                try {
                    val image = ImageIO.read(client.call("/products/$milk/image", token).bodyAsBytes().inputStream())
                    assertEquals(128 to 256, image.width to image.height)
                } finally {
                    db.prepareStatement(update).use {
                        it.setString(1, null)
                        it.setString(2, original)
                        it.executeUpdate()
                    }
                }
            }
        }

    @Test
    fun `no picture, no product or a product off the till answer 404`() =
        api {
            val token = client.token("alice@example.org")
            for (path in listOf(
                "3760000000086",
                "3760000000178",
            ).map { "/products/${fixture.productId(it)}/image" } + "/products/999999/image") {
                val response = client.call(path, token)
                assertEquals(HttpStatusCode.NotFound, response.status, path)
                assertEquals("NOT_FOUND", response.errorCode())
            }
            assertNotEquals(HttpStatusCode.OK, client.call("/products/abc/image", token).status)
        }
}
