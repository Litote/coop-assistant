package coop.assistant.server.odoo

import coop.assistant.server.api.ApiException
import coop.assistant.server.db.bool
import coop.assistant.server.db.date
import coop.assistant.server.db.dateTime
import coop.assistant.server.db.decimal
import coop.assistant.server.db.intOrNull
import coop.assistant.server.db.query
import coop.assistant.server.db.queryOne
import coop.assistant.server.db.withConnection
import io.ktor.http.HttpStatusCode
import org.slf4j.LoggerFactory
import java.math.BigDecimal
import java.sql.Connection
import java.sql.SQLException
import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import java.time.LocalDateTime
import javax.sql.DataSource

data class OdooUser(
    val id: Int,
    val login: String,
    val active: Boolean,
    val passwordHash: String?,
    val partnerId: Int,
)

data class Partner(
    val id: Int,
    val name: String,
    val email: String?,
    val lang: String?,
    val barcodeBase: Int?,
    val isMember: Boolean,
    val isAssociated: Boolean,
    val parentId: Int?,
) {
    /** Cooperators, and the people associated with one, may use the app. */
    val mayUseApp: Boolean get() = isMember || isAssociated

    /** The cooperator whose household this partner belongs to. */
    val householdHeadId: Int get() = if (isAssociated && parentId != null) parentId else id
}

data class Company(
    val id: Int,
    val name: String,
    val currencyRounding: BigDecimal,
    val roundGlobally: Boolean,
)

data class PurchaseLine(
    val id: Int,
    val orderId: Int,
    val date: LocalDateTime,
    val orderRef: String,
    val buyer: String?,
    val productId: Int,
    val productName: String,
    val barcode: String?,
    val uom: String,
    val qty: BigDecimal,
    val totalIncl: BigDecimal,
    /** As in the catalogue: the till's category, else the product's. */
    val category: String,
    val templateId: Int,
)

data class ProductKey(
    val key: Key,
    val inCatalogue: Boolean,
)

/** Where one household stood in one month, among the [households] that shopped then. */
data class MonthRank(
    val month: LocalDate,
    val households: Int,
    val amountRank: Int,
    val ordersRank: Int,
)

/** Where one household stood over a period, among the [households] that shopped then. */
data class PeriodRank(
    val households: Int,
    val amountRank: Int,
    val ordersRank: Int,
)

/** Where a member stands with their shifts, from `res_partner`. */
data class ShiftSituation(
    val state: String?,
    /** `standard` (a regular team) or `ftop` (the flying team). */
    val team: String?,
    val teamPoints: BigDecimal,
    val advancePoints: BigDecimal,
    val alertEnd: LocalDate?,
    val delayEnd: LocalDate?,
)

data class Shift(
    val id: Int,
    val name: String,
    val start: LocalDateTime,
    val end: LocalDateTime,
    val exchangePending: Boolean,
)

data class ProductRow(
    val id: Int,
    val templateId: Int,
    val name: String,
    val barcode: String?,
    val category: String,
    val uom: String,
    val listPrice: BigDecimal,
    /** Of one unit, in kilograms; `null` when not filled in or in an unknown unit. */
    val weight: BigDecimal?,
    /** Of one unit, in litres; `null` when not filled in or in an unknown unit. */
    val volume: BigDecimal?,
    val created: LocalDate?,
)

/** A fixed price of the point of sale's pricelist, on a variant or on a template. */
data class FixedPrice(
    val productId: Int?,
    val templateId: Int?,
    val price: BigDecimal,
)

data class Attachment(
    val id: Int,
    val storeFname: String?,
    val checksum: String?,
    val mimetype: String?,
)

/**
 * Read-only access to the nightly copy of the Odoo 12 database.
 *
 * Every query is plain SQL on Odoo 12's schema; translated names come from
 * `ir_translation` in the member's language, falling back on the stored value
 * as Odoo does.
 */
class OdooDatabase(
    private val dataSource: DataSource,
    private val clock: Clock,
) {
    private val log = LoggerFactory.getLogger(OdooDatabase::class.java)

    @Volatile
    private var checkedAt: Instant = Instant.MIN

    /** The last answer of [lastChange], and when it was read. */
    @Volatile
    private var lastChange: Pair<Instant, LocalDateTime?> = Instant.MIN to null

    /**
     * Fails with `503` while the copy is missing (being restored) or is not an
     * Odoo 12 database. The answer is kept for a few seconds.
     */
    suspend fun ensureAvailable() {
        if (Duration.between(checkedAt, clock.instant()) < AVAILABILITY_TTL) return
        val version =
            try {
                dataSource.withConnection { db ->
                    db.queryOne("SELECT latest_version FROM ir_module_module WHERE name = 'base' AND state = 'installed'") {
                        it.getString(1)
                    }
                }
            } catch (e: SQLException) {
                log.warn("Odoo database unavailable: {}", e.message)
                throw unavailable()
            }
        if (!version.orEmpty().startsWith("12.0.")) {
            log.error("Unsupported Odoo database: base module version {}", version)
            throw unavailable()
        }
        checkedAt = clock.instant()
    }

    suspend fun company(): Company =
        dataSource.withConnection { db ->
            db.queryOne(
                """
            SELECT c.id, c.name, c.tax_calculation_rounding_method, cur.rounding
              FROM res_company c
              JOIN res_currency cur ON cur.id = c.currency_id
             ORDER BY c.id
             LIMIT 1
            """,
            ) {
                Company(
                    id = it.getInt("id"),
                    name = it.getString("name"),
                    currencyRounding = it.decimal("rounding").takeIf { r -> r.signum() > 0 } ?: BigDecimal("0.01"),
                    roundGlobally = it.getString("tax_calculation_rounding_method") == "round_globally",
                )
            } ?: throw unavailable()
        }

    suspend fun userByLogin(login: String): OdooUser? =
        dataSource.withConnection { db ->
            db.queryOne("SELECT id, login, active, password, partner_id FROM res_users WHERE login = ?", login, map = ::user)
        }

    suspend fun user(id: Int): OdooUser? =
        dataSource.withConnection { db ->
            db.queryOne("SELECT id, login, active, password, partner_id FROM res_users WHERE id = ?", id, map = ::user)
        }

    private fun user(row: java.sql.ResultSet) =
        OdooUser(
            id = row.getInt("id"),
            login = row.getString("login"),
            active = row.bool("active"),
            passwordHash = row.getString("password"),
            partnerId = row.getInt("partner_id"),
        )

    suspend fun partner(id: Int): Partner? =
        dataSource.withConnection { db ->
            db.queryOne(
                """
            SELECT id, name, email, lang, barcode_base, is_member, is_associated_people, parent_id
              FROM res_partner
             WHERE id = ?
            """,
                id,
            ) {
                Partner(
                    id = it.getInt("id"),
                    name = it.getString("name").orEmpty(),
                    email = it.getString("email")?.trim()?.ifEmpty { null },
                    lang = it.getString("lang"),
                    barcodeBase = it.intOrNull("barcode_base")?.takeIf { number -> number != 0 },
                    isMember = it.bool("is_member"),
                    isAssociated = it.bool("is_associated_people"),
                    parentId = it.intOrNull("parent_id"),
                )
            }
        }

    /** The household's partners: the cooperator [headId] and the people associated with them. */
    suspend fun household(headId: Int): List<Int> =
        dataSource.withConnection { db ->
            db.query(
                "SELECT id FROM res_partner WHERE id = ? OR (parent_id = ? AND is_associated_people) ORDER BY id",
                headId,
                headId,
            ) { it.getInt(1) }
        }

    /**
     * Each month since [since] in which household [headId] shopped: its rank by
     * amount paid and by number of tickets among every household that shopped
     * that month (1 = the most), months in [zone]. Months with fewer than
     * [minHouseholds] households are left out. Nothing about the others leaves.
     */
    suspend fun householdRanks(
        headId: Int,
        since: LocalDateTime,
        zone: String,
        minHouseholds: Int,
    ): List<MonthRank> =
        dataSource.withConnection { db ->
            db.query(
                """
                WITH tickets AS (
                    SELECT CASE WHEN p.is_associated_people AND p.parent_id IS NOT NULL THEN p.parent_id ELSE p.id END
                               AS household,
                           date_trunc('month', (o.date_order AT TIME ZONE 'UTC') AT TIME ZONE ?)::date AS month,
                           o.amount_total
                      FROM pos_order o
                      JOIN res_partner p ON p.id = o.partner_id
                     WHERE o.state = ANY(?)
                       AND o.date_order >= ?
                ), households AS (
                    SELECT household, month, SUM(amount_total) AS amount, COUNT(*) AS tickets
                      FROM tickets
                     GROUP BY household, month
                ), ranked AS (
                    SELECT household, month,
                           COUNT(*) OVER (PARTITION BY month) AS households,
                           RANK() OVER (PARTITION BY month ORDER BY amount DESC) AS amount_rank,
                           RANK() OVER (PARTITION BY month ORDER BY tickets DESC) AS tickets_rank
                      FROM households
                )
                SELECT month, households, amount_rank, tickets_rank
                  FROM ranked
                 WHERE household = ? AND households >= ?
                 ORDER BY month
                """,
                zone,
                PAID_STATES,
                since,
                headId,
                minHouseholds,
            ) {
                MonthRank(
                    month = it.getDate("month").toLocalDate(),
                    households = it.getInt("households"),
                    amountRank = it.getInt("amount_rank"),
                    ordersRank = it.getInt("tickets_rank"),
                )
            }
        }

    /**
     * Where household [headId] stood since [since], by amount paid and by number
     * of tickets, among every household that shopped since then; `null` when it
     * did not shop or fewer than [minHouseholds] did.
     */
    suspend fun householdRankSince(
        headId: Int,
        since: LocalDateTime,
        minHouseholds: Int,
    ): PeriodRank? =
        dataSource.withConnection { db ->
            db.queryOne(
                """
                WITH households AS (
                    SELECT CASE WHEN p.is_associated_people AND p.parent_id IS NOT NULL THEN p.parent_id ELSE p.id END
                               AS household,
                           SUM(o.amount_total) AS amount, COUNT(*) AS tickets
                      FROM pos_order o
                      JOIN res_partner p ON p.id = o.partner_id
                     WHERE o.state = ANY(?)
                       AND o.date_order >= ?
                     GROUP BY 1
                ), ranked AS (
                    SELECT household,
                           COUNT(*) OVER () AS households,
                           RANK() OVER (ORDER BY amount DESC) AS amount_rank,
                           RANK() OVER (ORDER BY tickets DESC) AS tickets_rank
                      FROM households
                )
                SELECT households, amount_rank, tickets_rank
                  FROM ranked
                 WHERE household = ? AND households >= ?
                """,
                PAID_STATES,
                since,
                headId,
                minHouseholds,
            ) {
                PeriodRank(
                    households = it.getInt("households"),
                    amountRank = it.getInt("amount_rank"),
                    ordersRank = it.getInt("tickets_rank"),
                )
            }
        }

    /**
     * Whether the copy has shifts (`coop_shift`) that the server's role may read:
     * every column of [SHIFT_COLUMNS], as the modules' versions and the grants vary.
     */
    suspend fun hasShifts(): Boolean =
        dataSource.withConnection { db ->
            db.queryOne(
                """
                SELECT COUNT(*)
                  FROM unnest(?) AS needed(name)
                  JOIN pg_attribute a ON a.attrelid = to_regclass('public.' || split_part(needed.name, '.', 1))
                                     AND a.attname = split_part(needed.name, '.', 2)
                                     AND NOT a.attisdropped
                 WHERE has_column_privilege(a.attrelid, a.attnum, 'SELECT')
                """,
                SHIFT_COLUMNS,
            ) { it.getInt(1) } == SHIFT_COLUMNS.size
        }

    /** The columns read are `coop_membership`'s and `coop_shift`'s: only when [hasShifts]. */
    suspend fun shiftSituation(partnerId: Int): ShiftSituation? =
        dataSource.withConnection { db ->
            db.queryOne(
                """
                SELECT cooperative_state, shift_type, final_standard_point, final_ftop_point, date_alert_stop, date_delay_stop
                  FROM res_partner
                 WHERE id = ?
                """,
                partnerId,
            ) {
                ShiftSituation(
                    state = it.getString("cooperative_state"),
                    team = it.getString("shift_type"),
                    teamPoints = it.decimal("final_standard_point"),
                    advancePoints = it.decimal("final_ftop_point"),
                    alertEnd = it.date("date_alert_stop"),
                    delayEnd = it.date("date_delay_stop"),
                )
            }
        }

    /**
     * The shifts not over at [now] that [partnerId] is expected at, soonest first.
     *
     * A `waiting` registration is either offered for exchange (the member is
     * still expected) or covered by a leave: the latter is left out. Technical
     * registrations only hold the flying team's members, who have no fixed shift.
     */
    suspend fun upcomingShifts(
        partnerId: Int,
        now: LocalDateTime,
    ): List<Shift> =
        dataSource.withConnection { db ->
            db.query(
                """
                SELECT r.id, s.name, s.date_begin, s.date_end,
                       COALESCE(r.exchange_state = 'in_progress', FALSE) AS exchange_pending
                  FROM shift_registration r
                  JOIN shift_shift s ON s.id = r.shift_id
                 WHERE r.partner_id = ?
                   AND s.date_begin IS NOT NULL
                   AND s.date_end > ?
                   AND (r.state IN ('open', 'draft', 'replacing') OR (r.state = 'waiting' AND r.exchange_state = 'in_progress'))
                   AND NOT COALESCE(r.is_technical, FALSE)
                   AND COALESCE(s.active, TRUE)
                   AND s.state <> 'cancel'
                 ORDER BY s.date_begin, r.id
                """,
                partnerId,
                now,
            ) {
                Shift(
                    id = it.getInt("id"),
                    name = it.getString("name"),
                    start = it.getObject("date_begin", LocalDateTime::class.java),
                    end = it.getObject("date_end", LocalDateTime::class.java),
                    exchangePending = it.bool("exchange_pending"),
                )
            }
        }

    /**
     * The last change the copy knows of, to tell how old it is: only when [hasShifts].
     * It scans whole tables for a value that changes once a night: kept for a while.
     */
    suspend fun lastChange(): LocalDateTime? {
        val (readAt, known) = lastChange
        if (Duration.between(readAt, clock.instant()) < LAST_CHANGE_TTL) return known
        val changed =
            dataSource.withConnection { db ->
                db.queryOne(
                    """
                    SELECT GREATEST((SELECT MAX(write_date) FROM res_partner),
                                    (SELECT MAX(write_date) FROM shift_registration),
                                    (SELECT MAX(write_date) FROM pos_order)) AS changed
                    """,
                ) { it.dateTime("changed") }
            }
        lastChange = clock.instant() to changed
        return changed
    }

    /** Paid tickets of [partnerIds] since [since], after [after] in (change date, id) order. */
    suspend fun purchaseOrders(
        partnerIds: List<Int>,
        since: LocalDateTime,
        after: Key,
        limit: Int,
    ): List<Key> =
        dataSource.withConnection { db ->
            db.query(
                """
                SELECT id, changed
                  FROM (SELECT id, COALESCE(write_date, create_date, $EPOCH) AS changed
                          FROM pos_order
                         WHERE partner_id = ANY(?)
                           AND state = ANY(?)
                           AND date_order >= ?) o
                 WHERE (changed, id) > (?, ?)
                 ORDER BY changed, id
                 LIMIT ?
                """,
                partnerIds,
                PAID_STATES,
                since,
                after.changed,
                after.id,
                limit,
            ) { Key(it.dateTime("changed")!!, it.getInt("id")) }
        }

    suspend fun purchaseLines(
        orderIds: List<Int>,
        lang: String?,
    ): List<PurchaseLine> =
        dataSource.withConnection { db ->
            db.query(
                """
            SELECT l.id, l.order_id, o.date_order, l.product_id, pt.id AS template_id, l.qty, l.price_subtotal_incl, pp.barcode,
                   COALESCE(NULLIF(o.pos_reference, ''), o.name) AS order_ref, buyer.name AS buyer,
                   COALESCE(NULLIF(tn.value, ''), pt.name) AS product_name,
                   COALESCE(NULLIF(tu.value, ''), u.name) AS uom,
                   COALESCE(NULLIF(tc.value, ''), pc.name, categ.name) AS category
              FROM pos_order_line l
              JOIN pos_order o ON o.id = l.order_id
              JOIN product_product pp ON pp.id = l.product_id
              JOIN product_template pt ON pt.id = pp.product_tmpl_id
              JOIN product_category categ ON categ.id = pt.categ_id
              JOIN uom_uom u ON u.id = pt.uom_id
              LEFT JOIN pos_category pc ON pc.id = pt.pos_categ_id
              LEFT JOIN res_partner buyer ON buyer.id = o.partner_id
              ${translationJoin("tn", "product.template,name", "pt.id")}
              ${translationJoin("tu", "uom.uom,name", "u.id")}
              ${translationJoin("tc", "pos.category,name", "pc.id")}
             WHERE l.order_id = ANY(?)
             ORDER BY l.id
            """,
                lang,
                lang,
                lang,
                orderIds,
            ) {
                PurchaseLine(
                    id = it.getInt("id"),
                    orderId = it.getInt("order_id"),
                    date = it.dateTime("date_order")!!,
                    orderRef = it.getString("order_ref"),
                    buyer = it.getString("buyer"),
                    productId = it.getInt("product_id"),
                    productName = it.getString("product_name"),
                    barcode = it.getString("barcode")?.takeIf(String::isNotEmpty),
                    uom = it.getString("uom"),
                    qty = it.decimal("qty"),
                    totalIncl = it.decimal("price_subtotal_incl"),
                    category = it.getString("category"),
                    templateId = it.getInt("template_id"),
                )
            }
        }

    /** The point of sale's pricelist (the first active point of sale's). */
    suspend fun posPricelistId(): Int? =
        dataSource.withConnection { db ->
            db.queryOne("SELECT pricelist_id FROM pos_config WHERE COALESCE(active, TRUE) ORDER BY id LIMIT 1") { it.getInt(1) }
        }

    /**
     * Products after [after] in (change date, id) order. The change date is the
     * latest write date of the variant, the template, their fixed prices, their sales
     * and, when [withStock], their stock.
     * [onlyCatalogue] restricts to what the till sells (a first sync).
     */
    suspend fun productKeys(
        after: Key,
        companyId: Int,
        pricelistId: Int?,
        onlyCatalogue: Boolean,
        withStock: Boolean,
        limit: Int,
    ): List<ProductKey> =
        dataSource.withConnection { db ->
            db.query(
                """
                SELECT id, changed, in_catalogue
                  FROM (SELECT pp.id,
                               GREATEST(COALESCE(pp.write_date, $EPOCH), COALESCE(pt.write_date, $EPOCH),
                                        COALESCE(price_t.changed, $EPOCH), COALESCE(price_v.changed, $EPOCH),
                                        COALESCE(sale.changed, $EPOCH), ${if (withStock) "COALESCE(quant.changed, $EPOCH)" else EPOCH}) AS changed,
                               ($IN_CATALOGUE) AS in_catalogue
                          FROM product_product pp
                          JOIN product_template pt ON pt.id = pp.product_tmpl_id
                          LEFT JOIN (SELECT product_tmpl_id, MAX(write_date) AS changed FROM product_pricelist_item
                                      WHERE pricelist_id = ? AND applied_on = '1_product' GROUP BY product_tmpl_id) price_t
                                 ON price_t.product_tmpl_id = pt.id
                          LEFT JOIN (SELECT product_id, MAX(write_date) AS changed FROM product_pricelist_item
                                      WHERE pricelist_id = ? AND applied_on = '0_product_variant' GROUP BY product_id) price_v
                                 ON price_v.product_id = pp.id
                          -- Sales and stock moves before the cursor do not change what comes after it.
                          LEFT JOIN (SELECT l.product_id, MAX(o.write_date) AS changed
                                       FROM pos_order o JOIN pos_order_line l ON l.order_id = o.id
                                      WHERE o.write_date >= ? AND $IS_SALE GROUP BY l.product_id) sale
                                 ON sale.product_id = pp.id
                          ${if (withStock) QUANT_CHANGES_JOIN else ""}
                         WHERE pt.company_id IS NULL OR pt.company_id = ?) p
                 WHERE (changed, id) > (?, ?)
                   AND (NOT ? OR in_catalogue)
                 ORDER BY changed, id
                 LIMIT ?
                """,
                pricelistId,
                pricelistId,
                *listOfNotNull(after.changed, PAID_STATES, after.changed.takeIf { withStock }).toTypedArray(),
                companyId,
                after.changed,
                after.id,
                onlyCatalogue,
                limit,
            ) { ProductKey(Key(it.dateTime("changed")!!, it.getInt("id")), it.bool("in_catalogue")) }
        }

    suspend fun products(
        ids: List<Int>,
        lang: String?,
    ): List<ProductRow> =
        dataSource.withConnection { db ->
            val sized = hasSizeUnits(db)
            db.query(
                """
            SELECT pp.id, pt.id AS template_id, pp.barcode, pt.list_price, pp.create_date::date AS created,
                   ${if (sized) SIZES else NO_SIZES},
                   COALESCE(NULLIF(tn.value, ''), pt.name) AS name,
                   COALESCE(NULLIF(tc.value, ''), pc.name, categ.name) AS category,
                   COALESCE(NULLIF(tu.value, ''), u.name) AS uom
              FROM product_product pp
              JOIN product_template pt ON pt.id = pp.product_tmpl_id
              JOIN product_category categ ON categ.id = pt.categ_id
              JOIN uom_uom u ON u.id = pt.uom_id
              ${if (sized) SIZE_UNIT_JOINS else ""}
              LEFT JOIN pos_category pc ON pc.id = pt.pos_categ_id
              ${translationJoin("tn", "product.template,name", "pt.id")}
              ${translationJoin("tc", "pos.category,name", "pc.id")}
              ${translationJoin("tu", "uom.uom,name", "u.id")}
             WHERE pp.id = ANY(?)
            """,
                lang,
                lang,
                lang,
                ids,
            ) {
                ProductRow(
                    id = it.getInt("id"),
                    templateId = it.getInt("template_id"),
                    name = it.getString("name"),
                    barcode = it.getString("barcode")?.takeIf(String::isNotEmpty),
                    category = it.getString("category"),
                    uom = it.getString("uom"),
                    listPrice = it.decimal("list_price"),
                    weight = it.getBigDecimal("weight"),
                    volume = it.getBigDecimal("volume"),
                    created = it.date("created"),
                )
            }
        }

    /** The day each product was last sold, to anyone (returns aside). */
    suspend fun lastSales(
        productIds: Collection<Int>,
        companyId: Int,
    ): Map<Int, LocalDate> =
        dataSource
            .withConnection { db ->
                db.query(
                    """
                    SELECT l.product_id, MAX(o.date_order)::date AS last_sale
                      FROM pos_order_line l
                      JOIN pos_order o ON o.id = l.order_id
                     WHERE l.product_id = ANY(?) AND o.company_id = ? AND $IS_SALE
                     GROUP BY l.product_id
                    """,
                    productIds,
                    companyId,
                    PAID_STATES,
                ) { it.getInt("product_id") to it.date("last_sale") }
            }.mapNotNull { (id, day) -> day?.let { id to it } }
            .toMap()

    /** Whether the server's role may read the stock (see deploy/grant-readonly.sql). */
    suspend fun isStockReadable(): Boolean =
        dataSource.withConnection { db ->
            db.queryOne(
                """
                SELECT COALESCE(has_table_privilege(to_regclass('stock_quant'), 'SELECT')
                                AND has_table_privilege(to_regclass('stock_location'), 'SELECT'), FALSE)
                """,
            ) { it.getBoolean(1) } == true
        }

    /** Quantity on hand of the products whose stock Odoo tracks, zero included. */
    suspend fun stocks(
        productIds: Collection<Int>,
        companyId: Int,
    ): Map<Int, BigDecimal> =
        dataSource
            .withConnection { db ->
                db.query(
                    """
                    SELECT pp.id, COALESCE(SUM(q.quantity), 0)::numeric AS stock
                      FROM product_product pp
                      JOIN product_template pt ON pt.id = pp.product_tmpl_id AND pt.type = 'product'
                      LEFT JOIN (stock_quant q
                                 JOIN stock_location sl ON sl.id = q.location_id AND sl.usage = 'internal' AND sl.company_id = ?)
                             ON q.product_id = pp.id
                     WHERE pp.id = ANY(?)
                     GROUP BY pp.id
                    """,
                    companyId,
                    productIds,
                ) { it.getInt("id") to it.decimal("stock") }
            }.toMap()

    /**
     * Whether products say the units of their weight and volume: both columns come
     * from the module product_logistics_uom. Asked each time, as the copy is replaced
     * under the running server.
     */
    private fun hasSizeUnits(db: Connection): Boolean =
        db
            .query(
                """
            SELECT 1
              FROM pg_attribute
             WHERE attrelid = 'product_template'::regclass
               AND attname IN ('weight_uom_id', 'volume_uom_id')
               AND NOT attisdropped
            """,
            ) { it.getInt(1) }
            .size == 2

    /**
     * The labels in use the app knows, by id; archived ones included, as they stay
     * on their products. None when the copy has no labels, or when the server's
     * role may not read them (see deploy/grant-readonly.sql): the rest still works.
     */
    suspend fun productLabels(names: LabelNames): Map<Int, ProductLabel> =
        try {
            dataSource
                .withConnection { db ->
                    db.query(
                        "SELECT id, name FROM product_label WHERE id IN (SELECT product_label_id FROM product_label_product_rel)",
                    ) { it.getInt("id") to names.kindOf(it.getString("name")) }
                }.mapNotNull { (id, kind) -> kind?.let { id to it } }
                .toMap()
        } catch (e: SQLException) {
            if (e.sqlState !in LABELS_UNREADABLE) throw e
            log.warn("Product labels cannot be read, none is served: {}", e.message)
            emptyMap()
        }

    /** The labels of each template among [labels] (see [productLabels]). */
    suspend fun templateLabels(
        templateIds: Collection<Int>,
        labels: Map<Int, ProductLabel>,
    ): Map<Int, Set<ProductLabel>> {
        if (templateIds.isEmpty() || labels.isEmpty()) return emptyMap()
        return dataSource
            .withConnection { db ->
                db.query(
                    """
                    SELECT product_template_id, product_label_id
                      FROM product_label_product_rel
                     WHERE product_template_id = ANY(?) AND product_label_id = ANY(?)
                    """,
                    templateIds.toSet(),
                    labels.keys,
                ) { it.getInt(1) to labels.getValue(it.getInt(2)) }
            }.groupBy({ it.first }, { it.second })
            .mapValues { it.value.toSortedSet() }
    }

    /** Active taxes of the company, with their children for group taxes. */
    suspend fun taxes(companyId: Int): Map<Int, Tax> =
        dataSource.withConnection { db ->
            val children =
                db
                    .query(
                        """
            SELECT r.parent_tax, r.child_tax
              FROM account_tax_filiation_rel r
              JOIN account_tax child ON child.id = r.child_tax
             WHERE COALESCE(child.active, TRUE)
            """,
                    ) { it.getInt(1) to it.getInt(2) }
                    .groupBy({ it.first }, { it.second })
            db
                .query(
                    """
            SELECT id, amount_type, amount, price_include, include_base_amount, sequence
              FROM account_tax
             WHERE company_id = ? AND COALESCE(active, TRUE)
            """,
                    companyId,
                ) {
                    val id = it.getInt("id")
                    Tax(
                        id = id,
                        amountType = it.getString("amount_type"),
                        amount = it.decimal("amount"),
                        priceInclude = it.bool("price_include"),
                        includeBaseAmount = it.bool("include_base_amount"),
                        sequence = it.getInt("sequence"),
                        childIds = children[id].orEmpty(),
                    )
                }.associateBy(Tax::id)
        }

    /** Sale taxes of each template: `product_taxes_rel` links templates, not variants. */
    suspend fun templateTaxes(templateIds: Collection<Int>): Map<Int, List<Int>> =
        dataSource.withConnection { db ->
            db
                .query("SELECT prod_id, tax_id FROM product_taxes_rel WHERE prod_id = ANY(?)", templateIds.toList()) {
                    it.getInt(1) to it.getInt(2)
                }.groupBy({ it.first }, { it.second })
        }

    /** Fixed prices of [pricelistId] valid on [day] for a quantity of one, variant rules first. */
    suspend fun fixedPrices(
        pricelistId: Int,
        productIds: Collection<Int>,
        templateIds: Collection<Int>,
        day: LocalDate,
    ): List<FixedPrice> =
        dataSource.withConnection { db ->
            db.query(
                """
                SELECT product_id, product_tmpl_id, applied_on, fixed_price
                  FROM product_pricelist_item
                 WHERE pricelist_id = ?
                   AND compute_price = 'fixed'
                   AND ((applied_on = '0_product_variant' AND product_id = ANY(?))
                     OR (applied_on = '1_product' AND product_tmpl_id = ANY(?)))
                   AND COALESCE(min_quantity, 0) <= 1
                   AND (date_start IS NULL OR date_start <= ?)
                   AND (date_end IS NULL OR date_end >= ?)
                 ORDER BY applied_on, min_quantity DESC NULLS LAST, id
                """,
                pricelistId,
                productIds.toList(),
                templateIds.toList(),
                day,
                day,
            ) {
                val onVariant = it.getString("applied_on") == "0_product_variant"
                FixedPrice(
                    productId = if (onVariant) it.intOrNull("product_id") else null,
                    templateId = if (onVariant) null else it.intOrNull("product_tmpl_id"),
                    price = it.decimal("fixed_price"),
                )
            }
        }

    /**
     * Rules of [pricelistId] this server does not apply (anything but fixed
     * prices on a product, and the plain "public price" global rule).
     */
    suspend fun unsupportedPricelistRules(pricelistId: Int): Int =
        dataSource.withConnection { db ->
            db.queryOne(
                """
            SELECT COUNT(*)
              FROM product_pricelist_item
             WHERE pricelist_id = ?
               AND NOT (compute_price = 'fixed' AND applied_on IN ('0_product_variant', '1_product'))
               AND NOT (compute_price = 'formula' AND base = 'list_price' AND applied_on = '3_global'
                        AND COALESCE(price_discount, 0) = 0 AND COALESCE(price_surcharge, 0) = 0
                        AND COALESCE(price_round, 0) = 0)
            """,
                pricelistId,
            ) { it.getInt(1) } ?: 0
        }

    /** Ids among [productIds] that have a picture, their own or their template's. */
    suspend fun productsWithImage(products: Collection<ProductRow>): Set<Int> =
        dataSource.withConnection { db ->
            val pictured =
                db
                    .query(
                        """
            SELECT res_model, res_id
              FROM ir_attachment
             WHERE (res_model = 'product.product' AND res_field = 'image_variant' AND res_id = ANY(?))
                OR (res_model = 'product.template' AND res_field = 'image' AND res_id = ANY(?))
            """,
                        products.map(ProductRow::id),
                        products.map(ProductRow::templateId),
                    ) { it.getString(1) to it.getInt(2) }
                    .toSet()
            products
                .filter { ("product.product" to it.id) in pictured || ("product.template" to it.templateId) in pictured }
                .map(ProductRow::id)
                .toSet()
        }

    /** The full-size picture of a product sold at the till: the variant's, else the template's. */
    suspend fun productImage(productId: Int): Attachment? =
        dataSource.withConnection { db ->
            val templateId =
                db.queryOne(
                    """
            SELECT pt.id
              FROM product_product pp
              JOIN product_template pt ON pt.id = pp.product_tmpl_id
             WHERE pp.id = ? AND pt.available_in_pos AND pt.sale_ok
            """,
                    productId,
                ) { it.getInt(1) } ?: return@withConnection null
            db.queryOne(
                """
            SELECT id, store_fname, checksum, mimetype
              FROM ir_attachment
             WHERE (res_model = 'product.product' AND res_field = 'image_variant' AND res_id = ?)
                OR (res_model = 'product.template' AND res_field = 'image' AND res_id = ?)
             ORDER BY res_model = 'product.product' DESC, id DESC
             LIMIT 1
            """,
                productId,
                templateId,
            ) { Attachment(it.getInt("id"), it.getString("store_fname"), it.getString("checksum"), it.getString("mimetype")) }
        }

    /** Content of an attachment kept in the database: Odoo 12 stores it base64-encoded in `db_datas`. */
    suspend fun attachmentData(attachmentId: Int): ByteArray? =
        dataSource
            .withConnection { db ->
                db.queryOne("SELECT db_datas FROM ir_attachment WHERE id = ?", attachmentId) { it.getBytes(1) }
            }?.let { encoded ->
                try {
                    java.util.Base64
                        .getMimeDecoder()
                        .decode(encoded)
                } catch (_: IllegalArgumentException) {
                    null
                }
            }

    private fun unavailable() =
        ApiException(HttpStatusCode.ServiceUnavailable, "SERVICE_UNAVAILABLE", "The cooperative's data is being updated, try again later.")

    private companion object {
        val AVAILABILITY_TTL: Duration = Duration.ofSeconds(30)
        val LAST_CHANGE_TTL: Duration = Duration.ofMinutes(10)

        /** What [shiftSituation], [upcomingShifts] and [lastChange] read, apart from Odoo's own columns. */
        val SHIFT_COLUMNS =
            listOf(
                "res_partner.cooperative_state",
                "res_partner.shift_type",
                "res_partner.final_standard_point",
                "res_partner.final_ftop_point",
                "res_partner.date_alert_stop",
                "res_partner.date_delay_stop",
                "shift_registration.id",
                "shift_registration.partner_id",
                "shift_registration.shift_id",
                "shift_registration.state",
                "shift_registration.exchange_state",
                "shift_registration.is_technical",
                "shift_registration.write_date",
                "shift_shift.id",
                "shift_shift.name",
                "shift_shift.date_begin",
                "shift_shift.date_end",
                "shift_shift.state",
                "shift_shift.active",
            )
        val PAID_STATES = listOf("paid", "done", "invoiced")

        /** A line that sold something, of a ticket in one of the states given: `l` is the line, `o` its order. */
        const val IS_SALE = "l.qty > 0 AND o.state = ANY(?)"

        /**
         * In any location: Odoo deletes the shop's emptied quant, but the one the goods
         * went to (customers, inventory loss…) is written at the same time.
         */
        const val QUANT_CHANGES_JOIN =
            "LEFT JOIN (SELECT product_id, MAX(write_date) AS changed FROM stock_quant " +
                "WHERE write_date >= ? GROUP BY product_id) quant ON quant.product_id = pp.id"

        /** PostgreSQL's `undefined_table` and `insufficient_privilege`. */
        val LABELS_UNREADABLE = setOf("42P01", "42501")

        const val SIZES =
            "ROUND(NULLIF(pt.weight, 0) / COALESCE(wu.factor, 1), 6) AS weight, " +
                "ROUND(NULLIF(pt.volume, 0) / COALESCE(vu.factor, 1), 6) AS volume"
        const val NO_SIZES = "NULL::numeric AS weight, NULL::numeric AS volume"
        const val SIZE_UNIT_JOINS =
            "LEFT JOIN uom_uom wu ON wu.id = pt.weight_uom_id LEFT JOIN uom_uom vu ON vu.id = pt.volume_uom_id"
        const val EPOCH = "TIMESTAMP '1970-01-01'"

        /** What makes a product part of the shop's catalogue. */
        const val IN_CATALOGUE =
            "COALESCE(pp.active, FALSE) AND COALESCE(pt.active, FALSE) AND COALESCE(pt.available_in_pos, FALSE) AND COALESCE(pt.sale_ok, FALSE)"

        /** The translation of a model field in the language bound to the next parameter. */
        fun translationJoin(
            alias: String,
            field: String,
            resId: String,
        ) = "LEFT JOIN ir_translation $alias ON $alias.type = 'model' AND $alias.name = '$field' " +
            "AND $alias.res_id = $resId AND $alias.lang = ?"
    }
}
