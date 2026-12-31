package coop.assistant.server

import coop.assistant.server.api.ApiException
import coop.assistant.server.api.CatalogueService
import coop.assistant.server.api.CodeRequiredBody
import coop.assistant.server.api.Discovery
import coop.assistant.server.api.EmptyBody
import coop.assistant.server.api.ErrorBody
import coop.assistant.server.api.ErrorDetail
import coop.assistant.server.api.MemberService
import coop.assistant.server.api.PurchaseService
import coop.assistant.server.api.RankingService
import coop.assistant.server.api.ShiftService
import coop.assistant.server.api.TokenBody
import coop.assistant.server.auth.Authenticator
import coop.assistant.server.auth.LoginResult
import coop.assistant.server.auth.LoginThrottle
import coop.assistant.server.auth.Member
import coop.assistant.server.images.ProductImages
import coop.assistant.server.mail.Mailer
import coop.assistant.server.mail.SmtpMailer
import coop.assistant.server.odoo.OdooDatabase
import coop.assistant.server.store.AppStore
import io.ktor.http.ContentType
import io.ktor.http.HttpHeaders
import io.ktor.http.HttpMethod
import io.ktor.http.HttpStatusCode
import io.ktor.serialization.kotlinx.json.json
import io.ktor.server.application.Application
import io.ktor.server.application.ApplicationCall
import io.ktor.server.application.install
import io.ktor.server.plugins.PayloadTooLargeException
import io.ktor.server.plugins.bodylimit.RequestBodyLimit
import io.ktor.server.plugins.contentnegotiation.ContentNegotiation
import io.ktor.server.plugins.cors.routing.CORS
import io.ktor.server.plugins.statuspages.StatusPages
import io.ktor.server.request.receiveText
import io.ktor.server.response.header
import io.ktor.server.response.respond
import io.ktor.server.response.respondBytes
import io.ktor.server.routing.get
import io.ktor.server.routing.post
import io.ktor.server.routing.routing
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.booleanOrNull
import kotlinx.serialization.json.contentOrNull
import org.slf4j.LoggerFactory
import java.time.Clock

const val API_VERSION = 1
const val API_BASE = "/coop_app/v1"

/** The longest request body read, in bytes: the largest legitimate one is a login. */
const val MAX_BODY_BYTES = 16L * 1024

/** Everything the routes need; built by [main], or by the tests. */
class Services(
    val odoo: OdooDatabase,
    val store: AppStore,
    val config: ServerConfig,
    val clock: Clock,
    val version: String,
    /** Sends the login codes; by default through [ServerConfig.smtp], none without it. */
    val mailer: Mailer? = config.smtp?.let(::SmtpMailer),
    /** Short SHA of the built commit; null when unknown (local build). */
    val commit: String? = null,
) {
    val authenticator = Authenticator(odoo, store, LoginThrottle(clock), clock, config.limits, mailer)
    val members = MemberService(store, clock)
    val purchases = PurchaseService(odoo, store, clock, config.limits, config.labels)
    val ranking = RankingService(odoo, store, clock, config.limits)
    val shifts = ShiftService(odoo, clock)
    val catalogue = CatalogueService(odoo, clock, config.limits, config.labels)
    val images = ProductImages(odoo, config.filestoreDir, config.imageCacheDir)
}

/** The `coop_shopping_api` contract (docs/api.md), served from the Odoo 12 copy. */
fun Application.coopApi(services: Services) {
    val log = LoggerFactory.getLogger("coop.assistant.server")
    install(ContentNegotiation) {
        json(Json { explicitNulls = true })
    }
    // The API never uses cookies: any origin may call it (the web app is hosted elsewhere).
    install(CORS) {
        anyHost()
        allowMethod(HttpMethod.Get)
        allowMethod(HttpMethod.Post)
        allowHeader(HttpHeaders.Authorization)
        allowHeader(HttpHeaders.ContentType)
        allowNonSimpleContentTypes = true
    }
    // Ktor reads a body whole, whatever its size: without a limit, anyone could exhaust the memory.
    install(RequestBodyLimit) {
        bodyLimit { MAX_BODY_BYTES }
    }
    install(StatusPages) {
        exception<ApiException> { call, e -> call.respond(e.status, ErrorBody(ErrorDetail(e.code, e.message))) }
        exception<PayloadTooLargeException> { call, _ ->
            call.respond(HttpStatusCode.PayloadTooLarge, ErrorBody(ErrorDetail("PAYLOAD_TOO_LARGE", "The request body is too large.")))
        }
        exception<Throwable> { call, e ->
            log.error("Unexpected error on {}", call.request.local.uri, e)
            call.respond(HttpStatusCode.InternalServerError, ErrorBody(ErrorDetail("INTERNAL_ERROR", "Unexpected error.")))
        }
        status(HttpStatusCode.NotFound) { call, status ->
            call.respond(status, ErrorBody(ErrorDetail("NOT_FOUND", "Not found.")))
        }
        status(HttpStatusCode.MethodNotAllowed) { call, status ->
            call.respond(status, ErrorBody(ErrorDetail("METHOD_NOT_ALLOWED", "Method not allowed.")))
        }
    }

    val odoo = services.odoo

    // Plain functions, not extensions: ApplicationCall is a CoroutineScope, and a suspending extension of
    // a scope mixes two ways of running coroutines.
    suspend fun memberOf(call: ApplicationCall): Member {
        odoo.ensureAvailable()
        return services.authenticator.authenticate(call.request.headers[HttpHeaders.Authorization])
    }

    routing {
        get("/.well-known/coop-app.json") {
            odoo.ensureAvailable()
            call.respond(
                Discovery(
                    name = odoo.company().name,
                    apiVersion = API_VERSION,
                    apiBase = API_BASE,
                    moduleVersion = services.version,
                    serverCommit = services.commit,
                    features =
                        listOfNotNull(
                            "purchases",
                            "products",
                            "ranking",
                            "shifts".takeIf { odoo.hasShifts() },
                            "email_code".takeIf { services.mailer != null },
                        ),
                ),
            )
        }

        post("$API_BASE/login") {
            odoo.ensureAvailable()
            val body = jsonBodyOf(call)
            val login = body?.string("login")
            val password = body?.string("password")
            if (login.isNullOrEmpty() || password.isNullOrEmpty()) {
                throw ApiException(HttpStatusCode.BadRequest, "INVALID_PAYLOAD", "login and password are required.")
            }
            val device =
                body
                    .string("device_name")
                    ?.trim()
                    ?.take(services.config.limits.maxDeviceName)
                    .orEmpty()
            when (
                val result =
                    services.authenticator.login(
                        login,
                        password,
                        device.ifEmpty { "device" },
                        call.clientAddress(services.config),
                    )
            ) {
                is LoginResult.Token -> {
                    call.respond(TokenBody(result.token))
                }

                is LoginResult.CodeRequired -> {
                    call.respond(
                        CodeRequiredBody(codeRequired = true, challenge = result.challenge, email = result.maskedEmail),
                    )
                }
            }
        }

        post("$API_BASE/login/verify") {
            odoo.ensureAvailable()
            val body = jsonBodyOf(call)
            val challenge = body?.string("challenge")
            val code = body?.string("code")
            if (challenge.isNullOrEmpty() || code.isNullOrEmpty()) {
                throw ApiException(HttpStatusCode.BadRequest, "INVALID_PAYLOAD", "challenge and code are required.")
            }
            call.respond(TokenBody(services.authenticator.verify(challenge, code, call.clientAddress(services.config))))
        }

        post("$API_BASE/logout") {
            services.authenticator.logout(memberOf(call))
            call.respond(EmptyBody())
        }

        get("$API_BASE/me") {
            call.respond(services.members.me(memberOf(call)))
        }

        post("$API_BASE/me/consent") {
            val member = memberOf(call)
            val enabled =
                (jsonBodyOf(call)?.get("purchase_history") as? JsonPrimitive)?.takeIf { !it.isString }?.booleanOrNull
                    ?: throw ApiException(HttpStatusCode.BadRequest, "INVALID_PAYLOAD", "purchase_history (boolean) is required.")
            call.respond(services.members.setConsent(member, enabled))
        }

        get("$API_BASE/me/shifts") {
            call.respond(services.shifts.shifts(memberOf(call)))
        }

        get("$API_BASE/purchases") {
            val member = memberOf(call)
            call.respond(services.purchases.purchases(member, call.request.queryParameters["cursor"]?.ifEmpty { null }))
        }

        get("$API_BASE/purchases/ranking") {
            call.respond(services.ranking.ranking(memberOf(call)))
        }

        get("$API_BASE/products") {
            val member = memberOf(call)
            call.respond(services.catalogue.products(member, call.request.queryParameters["cursor"]?.ifEmpty { null }))
        }

        get("$API_BASE/products/{id}/image") {
            memberOf(call)
            val notFound = ApiException(HttpStatusCode.NotFound, "NOT_FOUND", "No image for this product.")
            val productId = call.parameters["id"]?.toIntOrNull() ?: throw notFound
            val image = services.images.image(productId) ?: throw notFound
            image.etag?.let { call.response.header(HttpHeaders.ETag, "\"$it\"") }
            call.response.header(HttpHeaders.CacheControl, "private, max-age=86400")
            call.respondBytes(image.bytes, ContentType.parse(image.contentType))
        }
    }
}

/** The request body as a JSON object, or `null` when it is not one. */
private suspend fun jsonBodyOf(call: ApplicationCall): JsonObject? =
    try {
        Json.parseToJsonElement(call.receiveText().ifBlank { "{}" }) as? JsonObject
    } catch (_: kotlinx.serialization.SerializationException) {
        null
    }

private fun JsonObject.string(name: String): String? = (get(name) as? JsonPrimitive)?.takeIf { it.isString }?.contentOrNull

/**
 * The member's address: the peer's, or the one stated in `X-Forwarded-For`
 * when the peer is the trusted reverse proxy (which appends the client last).
 */
private fun ApplicationCall.clientAddress(config: ServerConfig): String {
    val peer = request.local.remoteAddress
    val forwarded =
        request.headers["X-Forwarded-For"]
            ?.split(',')
            ?.lastOrNull()
            ?.trim()
    return if (peer in config.trustedProxies && !forwarded.isNullOrEmpty()) forwarded else peer
}
