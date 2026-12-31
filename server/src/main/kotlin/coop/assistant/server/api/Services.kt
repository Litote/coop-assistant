package coop.assistant.server.api

import coop.assistant.server.Limits
import coop.assistant.server.auth.Member
import coop.assistant.server.odoo.Cursor
import coop.assistant.server.odoo.Key
import coop.assistant.server.odoo.LabelNames
import coop.assistant.server.odoo.OdooDatabase
import coop.assistant.server.odoo.ProductLabel
import coop.assistant.server.odoo.ProductRow
import coop.assistant.server.odoo.ShiftSituation
import coop.assistant.server.odoo.TaxCalculator
import coop.assistant.server.store.AppStore
import io.ktor.http.HttpStatusCode
import java.math.BigDecimal
import java.security.MessageDigest
import java.time.Clock
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.ZoneOffset
import java.time.format.DateTimeFormatter

private fun invalidCursor() = ApiException(HttpStatusCode.BadRequest, "INVALID_CURSOR", "Unknown cursor.")

private val ODOO_DATETIME: DateTimeFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss")

/** The final position a cursor may point to: [key], held back by the safety margin. */
private fun settled(
    key: Key,
    now: LocalDateTime,
    limits: Limits,
): Key {
    val limit = now - limits.cursorSafetyMargin
    return if (key.changed <= limit) key else Key(limit, 0)
}

private fun fingerprint(text: String): String =
    MessageDigest
        .getInstance("SHA-256")
        .digest(text.toByteArray())
        .take(8)
        .joinToString("") { "%02x".format(it) }

/** Says which [labels] (by id) a cursor was computed for. */
private fun labelScope(labels: Map<Int, ProductLabel>): String =
    labels.toSortedMap().entries.joinToString(",") { (id, label) -> "$id:${label.code}" }

/**
 * Changes with the fields a product is served with: a cursor computed for others starts
 * over, or the products already synced would never get the new ones.
 */
private const val CATALOGUE_FIELDS = "created,last_sale,stock"

private fun Set<ProductLabel>?.codes(): List<String> = orEmpty().map(ProductLabel::code)

/** `/me` and the purchase history consent. */
class MemberService(
    private val store: AppStore,
    private val clock: Clock,
) {
    suspend fun me(member: Member): MeBody =
        MeBody(
            name = member.partner.name,
            memberNumber = member.partner.barcodeBase?.toString(),
            purchaseHistoryConsent = member.partner.id in store.consenting(listOf(member.partner.id)),
        )

    suspend fun setConsent(
        member: Member,
        enabled: Boolean,
    ): MeBody {
        store.setConsent(member.partner.id, enabled, clock.instant())
        return me(member)
    }
}

/**
 * The household's point-of-sale purchases.
 *
 * A household is a cooperator and the people associated with them. Each
 * member's tickets are shared with the others only once that member enabled
 * their own purchase history; the reader must have enabled theirs.
 */
class PurchaseService(
    private val odoo: OdooDatabase,
    private val store: AppStore,
    private val clock: Clock,
    private val limits: Limits,
    private val labelNames: LabelNames,
) {
    suspend fun purchases(
        member: Member,
        cursorText: String?,
    ): PurchasesBody {
        val household = odoo.household(member.partner.householdHeadId).toSet() + member.partner.id
        val partners = store.consenting(household).sorted()
        if (member.partner.id !in partners) {
            throw ApiException(HttpStatusCode.Forbidden, "CONSENT_REQUIRED", "Purchase history is not enabled for this member.")
        }
        val labels = odoo.productLabels(labelNames)
        val scope = fingerprint("${partners.joinToString(",")};${limits.purchaseHistoryMonths};${labelScope(labels)}")
        val received = cursorText?.let { Cursor.decode(it) ?: throw invalidCursor() }
        // A cursor computed for other partners (someone joined or left the
        // household, or changed their consent), another history window or other
        // labels restarts the history: what they bring would otherwise never
        // be served. Lines are upserted by id.
        val after = received?.takeIf { it.scope == scope }?.key ?: Key.START
        val now = LocalDateTime.now(clock.withZone(ZoneOffset.UTC))
        val orders = odoo.purchaseOrders(partners, now.minusMonths(limits.purchaseHistoryMonths), after, limits.purchasePageOrders + 1)
        val hasMore = orders.size > limits.purchasePageOrders
        val page = orders.take(limits.purchasePageOrders)
        val nextCursor =
            when {
                page.isEmpty() -> received?.let { Cursor(after, scope = scope).encode() }
                hasMore -> Cursor(page.last(), scope = scope).encode()
                else -> Cursor(settled(page.last(), now, limits), scope = scope).encode()
            }
        val position = page.withIndex().associate { (index, key) -> key.id to index }
        val lines = if (page.isEmpty()) emptyList() else odoo.purchaseLines(page.map(Key::id), member.partner.lang)
        val labelsOf = odoo.templateLabels(lines.map { it.templateId }, labels)
        return PurchasesBody(
            lines =
                lines.sortedWith(compareBy({ position.getValue(it.orderId) }, { it.id })).map {
                    PurchaseLineBody(
                        id = it.id,
                        orderId = it.orderId,
                        date = ODOO_DATETIME.format(it.date),
                        orderRef = it.orderRef,
                        buyer = it.buyer,
                        productId = it.productId,
                        productName = it.productName,
                        barcode = it.barcode,
                        uom = it.uom,
                        qty = it.qty.toDouble(),
                        totalIncl = it.totalIncl.toDouble(),
                        category = it.category,
                        labels = labelsOf[it.templateId].codes(),
                    )
                },
            nextCursor = nextCursor,
            hasMore = hasMore,
        )
    }
}

/** The products sold at the till, with their public price taxes included. */
class CatalogueService(
    private val odoo: OdooDatabase,
    private val clock: Clock,
    private val limits: Limits,
    private val labelNames: LabelNames,
) {
    suspend fun products(
        member: Member,
        cursorText: String?,
    ): ProductsBody {
        val now = LocalDateTime.now(clock.withZone(ZoneOffset.UTC))
        val labels = odoo.productLabels(labelNames)
        val stockReadable = odoo.isStockReadable()
        val scope = fingerprint("$CATALOGUE_FIELDS;$stockReadable;${labelScope(labels)}")
        val received = cursorText?.let { Cursor.decode(it) ?: throw invalidCursor() }
        val cursor =
            when {
                received == null -> Cursor(Key.START, bootstrapStart = now)

                // Computed for other labels or fields, or without the stock: everything
                // is served again, products out of the catalogue included since the app
                // may still hold them.
                received.scope != scope -> Cursor(Key.START)

                else -> received
            }
        val company = odoo.company()
        val pricelistId = odoo.posPricelistId()
        // A first sync (all its pages) lists the catalogue only; afterwards,
        // products that left it are served too (inactive) so the app drops them.
        val rows =
            odoo.productKeys(cursor.key, company.id, pricelistId, cursor.bootstrapStart != null, stockReadable, limits.productPageSize + 1)
        val hasMore = rows.size > limits.productPageSize
        val page = rows.take(limits.productPageSize)
        val last = page.lastOrNull()?.key ?: cursor.key
        val nextCursor =
            when {
                hasMore -> Cursor(last, cursor.bootstrapStart, scope).encode()

                // First sync complete: from now on, serve what changed since it began.
                cursor.bootstrapStart != null -> Cursor(Key(cursor.bootstrapStart - limits.cursorSafetyMargin, 0), scope = scope).encode()

                page.isNotEmpty() -> Cursor(settled(last, now, limits), scope = scope).encode()

                else -> cursorText
            }
        val products = odoo.products(page.map { it.key.id }, member.partner.lang).associateBy { it.id }
        val labelsOf = odoo.templateLabels(products.values.map(ProductRow::templateId), labels)
        val withImage = odoo.productsWithImage(products.values)
        val lastSales = odoo.lastSales(products.keys, company.id)
        val stocks = if (stockReadable) odoo.stocks(products.keys, company.id) else emptyMap()
        val calculator = TaxCalculator(odoo.taxes(company.id), company.currencyRounding, company.roundGlobally)
        val priced = prices(products.values, pricelistId, now.toLocalDate(), calculator)
        return ProductsBody(
            products =
                page.mapNotNull { row ->
                    val product = products[row.key.id] ?: return@mapNotNull null
                    ProductBody(
                        id = product.id,
                        name = product.name,
                        barcode = product.barcode,
                        category = product.category,
                        uom = product.uom,
                        priceIncl = priced.getValue(product.id).toDouble(),
                        hasImage = product.id in withImage,
                        active = row.inCatalogue,
                        labels = labelsOf[product.templateId].codes(),
                        weight = product.weight?.toDouble(),
                        volume = product.volume?.toDouble(),
                        created = product.created?.toString(),
                        lastSale = lastSales[product.id]?.toString(),
                        stock = stocks[product.id]?.toDouble(),
                    )
                },
            nextCursor = nextCursor,
            hasMore = hasMore,
        )
    }

    /** Public price of one unit, taxes included: the pricelist's fixed price if any, else the list price. */
    private suspend fun prices(
        products: Collection<ProductRow>,
        pricelistId: Int?,
        day: LocalDate,
        calculator: TaxCalculator,
    ): Map<Int, BigDecimal> {
        if (products.isEmpty()) return emptyMap()
        val templateIds = products.map(ProductRow::templateId).toSet()
        val taxes = odoo.templateTaxes(templateIds)
        val fixed = pricelistId?.let { odoo.fixedPrices(it, products.map(ProductRow::id), templateIds, day) }.orEmpty()
        return products.associate { product ->
            // Variant rules come first, as in Odoo's pricelists.
            val price =
                fixed.firstOrNull { it.productId == product.id }?.price
                    ?: fixed.firstOrNull { it.templateId == product.templateId }?.price
                    ?: product.listPrice
            product.id to calculator.totalIncluded(price, taxes[product.templateId].orEmpty())
        }
    }
}

/**
 * Where the member's household stands each month among every household that
 * shopped, by amount paid and by number of tickets. Only its own ranks and the
 * number of households leave; the reader must have enabled their purchase history.
 */
class RankingService(
    private val odoo: OdooDatabase,
    private val store: AppStore,
    private val clock: Clock,
    private val limits: Limits,
) {
    suspend fun ranking(member: Member): RankingBody {
        if (member.partner.id !in store.consenting(listOf(member.partner.id))) {
            throw ApiException(HttpStatusCode.Forbidden, "CONSENT_REQUIRED", "Purchase history is not enabled for this member.")
        }
        val now = LocalDateTime.now(clock.withZone(ZoneOffset.UTC))
        val ranks =
            odoo.householdRanks(
                member.partner.householdHeadId,
                now.minusMonths(limits.purchaseHistoryMonths),
                limits.timeZone,
                limits.rankingMinHouseholds,
            )
        val lastYear =
            odoo.householdRankSince(
                member.partner.householdHeadId,
                now.minusYears(1),
                limits.rankingMinHouseholds,
            )
        return RankingBody(
            lastYear = lastYear?.let { PeriodRankBody(it.households, it.amountRank, it.ordersRank) },
            months =
                ranks.map {
                    MonthRankBody(
                        month = MONTH.format(it.month),
                        households = it.households,
                        amountRank = it.amountRank,
                        ordersRank = it.ordersRank,
                    )
                },
        )
    }

    private companion object {
        val MONTH: DateTimeFormatter = DateTimeFormatter.ofPattern("yyyy-MM")
    }
}

/**
 * The member's upcoming shifts, points and status. Leaves are never told: a
 * member on leave and an exempted one get the same status, and the shifts a
 * leave covers are left out by [OdooDatabase.upcomingShifts].
 */
class ShiftService(
    private val odoo: OdooDatabase,
    private val clock: Clock,
) {
    suspend fun shifts(member: Member): ShiftsBody {
        if (!odoo.hasShifts()) {
            throw ApiException(HttpStatusCode.NotFound, "NOT_FOUND", "This cooperative's shifts are not available.")
        }
        val situation = odoo.shiftSituation(member.partner.id)
        val shifts = odoo.upcomingShifts(member.partner.id, LocalDateTime.now(clock.withZone(ZoneOffset.UTC)))
        return ShiftsBody(
            updatedAt = odoo.lastChange()?.let(ODOO_DATETIME::format),
            status = STATUSES[situation?.state],
            statusUntil =
                when (situation?.state) {
                    "alert" -> situation.alertEnd
                    "delay" -> situation.delayEnd
                    else -> null
                }?.toString(),
            points = situation?.takeUnless { member.partner.isAssociated }?.let(::points),
            shifts =
                shifts.map {
                    ShiftBody(
                        id = it.id,
                        name = it.name,
                        start = ODOO_DATETIME.format(it.start),
                        end = ODOO_DATETIME.format(it.end),
                        exchangePending = it.exchangePending,
                    )
                },
        )
    }

    /** `null` for who has no team: Odoo gives them meaningless counters. */
    private fun points(situation: ShiftSituation): ShiftPointsBody? =
        when (situation.team.takeUnless { situation.state == "not_concerned" }) {
            "standard" -> ShiftPointsBody(situation.teamPoints.toDouble(), situation.advancePoints.toDouble())
            "ftop" -> ShiftPointsBody(team = null, advance = situation.advancePoints.toDouble())
            else -> null
        }

    private companion object {
        /** `res_partner.cooperative_state` as the API gives it; any other state is served as unknown. */
        val STATUSES =
            mapOf(
                "up_to_date" to "up_to_date",
                "alert" to "alert",
                "delay" to "delay",
                "suspended" to "suspended",
                "unsubscribed" to "unsubscribed",
                "blocked" to "contact_office",
                "unpayed" to "contact_office",
                "vacation" to "no_shift_due",
                "exempted" to "no_shift_due",
            )
    }
}
