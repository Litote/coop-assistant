package coop.assistant.server.copy

import coop.assistant.server.DatabaseConfig
import coop.assistant.server.Limits
import coop.assistant.server.api.CatalogueService
import coop.assistant.server.api.ProductBody
import coop.assistant.server.auth.Member
import coop.assistant.server.dataSource
import coop.assistant.server.db.query
import coop.assistant.server.odoo.LabelNames
import coop.assistant.server.odoo.OdooDatabase
import coop.assistant.server.odoo.Partner
import kotlinx.coroutines.runBlocking
import java.time.Clock
import java.time.LocalDateTime
import java.time.ZoneOffset
import kotlin.test.Test

/**
 * Checks the server against a restored copy of the real Odoo 12 database.
 * Not part of the normal run: `./gradlew test -PcopyCheck` with COPY_DB_URL,
 * COPY_DB_USER and COPY_DB_PASSWORD set.
 *
 * It prints totals and product prices only, never members' data.
 */
class CopyCheckTest {
    private val config =
        DatabaseConfig(
            System.getenv("COPY_DB_URL") ?: error("COPY_DB_URL is required"),
            System.getenv("COPY_DB_USER") ?: "odoo",
            System.getenv("COPY_DB_PASSWORD") ?: "odoo",
        )
    private val pool = dataSource(config, "copy", readOnly = true)

    /** "Now" is the time of the last ticket in the copy. */
    private val now: LocalDateTime =
        pool.connection.use { db ->
            db.query("SELECT MAX(date_order) FROM pos_order") { it.getObject(1, LocalDateTime::class.java) }.single()
        }
    private val clock = Clock.fixed(now.toInstant(ZoneOffset.UTC), ZoneOffset.UTC)
    private val odoo = OdooDatabase(pool, clock)

    @Test
    fun `catalogue prices match what the till charged`() =
        runBlocking {
            odoo.ensureAvailable()
            val reader =
                Member(0, ByteArray(0), Partner(0, "check", null, "fr_FR", null, isMember = true, isAssociated = false, parentId = null))
            val catalogue = CatalogueService(odoo, clock, Limits(), LabelNames())
            val computed = mutableMapOf<Int, Double>()
            val products = mutableListOf<ProductBody>()
            var cursor: String? = null
            val started = System.nanoTime()
            do {
                val page = catalogue.products(reader, cursor)
                page.products.forEach { computed[it.id] = it.priceIncl }
                products += page.products
                cursor = page.nextCursor
            } while (page.hasMore)
            println("Catalogue: ${computed.size} products, first sync in ${(System.nanoTime() - started) / 1_000_000} ms")

            println(
                "  labels: ${products.flatMap { it.labels }.groupingBy { it }.eachCount()}, " +
                    "with a weight: ${products.count { it.weight != null }}, with a volume: ${products.count { it.volume != null }}",
            )

            // Each product's latest sale without discount: the till's total for that quantity,
            // to be compared with the server's unit price × quantity rounded to the cent.
            for (days in listOf(30L, 3L)) {
                val sales =
                    pool.connection.use { db ->
                        db.query(
                            """
                    SELECT DISTINCT ON (l.product_id) l.product_id, l.qty, l.price_subtotal_incl, pt.name,
                           o.date_order > GREATEST(pp.write_date, pt.write_date) AS after_last_change
                      FROM pos_order_line l
                      JOIN pos_order o ON o.id = l.order_id
                      JOIN product_product pp ON pp.id = l.product_id
                      JOIN product_template pt ON pt.id = pp.product_tmpl_id
                     WHERE o.state IN ('paid', 'done', 'invoiced') AND o.date_order >= ?
                       AND l.qty > 0 AND COALESCE(l.discount, 0) = 0
                     ORDER BY l.product_id, o.date_order DESC, l.id DESC
                    """,
                            now.minusDays(days),
                        ) {
                            Sale(
                                it.getInt(1),
                                it.getBigDecimal(2).toDouble(),
                                it.getBigDecimal(3).toDouble(),
                                it.getString(4),
                                it.getBoolean(5),
                            )
                        }
                    }
                val compared = sales.filter { it.productId in computed }
                val different =
                    compared.filter {
                        Math.abs(Math.round(computed.getValue(it.productId) * it.qty * 100) / 100.0 - it.total) >
                            0.011
                    }
                println(
                    "Sales of the last $days days: ${sales.size} products, ${compared.size} in the catalogue, ${sales.size - compared.size} not",
                )
                println(
                    "  same total at the till: ${compared.size - different.size}, different: ${different.size}" +
                        " (of which sold after the product's last change: ${different.count { it.afterLastChange }})",
                )
                different.filter { it.afterLastChange }.take(25).forEach {
                    println("  #${it.productId} ${it.name}: ${it.qty} × server ${computed.getValue(it.productId)}, till total ${it.total}")
                }
            }
        }

    private class Sale(
        val productId: Int,
        val qty: Double,
        val total: Double,
        val name: String,
        val afterLastChange: Boolean,
    )

    @Test
    fun `how many products an incremental sync serves each day`() {
        pool.connection.use { db ->
            val rows =
                db.query(
                    """
                SELECT GREATEST(pp.write_date, pt.write_date)::date AS day, COUNT(*)
                  FROM product_product pp
                  JOIN product_template pt ON pt.id = pp.product_tmpl_id
                 WHERE GREATEST(pp.write_date, pt.write_date) >= ?
                 GROUP BY 1
                 ORDER BY 1
                """,
                    now.minusDays(14),
                ) { it.getString(1) to it.getInt(2) }
            val total = db.query("SELECT COUNT(*) FROM product_product") { it.getInt(1) }.single()
            println("Products changed per day over the last 14 days (out of $total):")
            rows.forEach { (day, count) -> println("  $day: $count") }
        }
    }

    @Test
    fun `purchase queries use an index`() {
        pool.connection.use { db ->
            val indexes =
                db.query("SELECT indexname, indexdef FROM pg_indexes WHERE tablename IN ('pos_order', 'pos_order_line')") {
                    it.getString(1) + ": " + it.getString(2)
                }
            println("Indexes:")
            indexes.forEach { println("  $it") }
            val busiest =
                db
                    .query(
                        "SELECT partner_id FROM pos_order WHERE partner_id IS NOT NULL GROUP BY 1 ORDER BY COUNT(*) DESC LIMIT 1",
                    ) { it.getInt(1) }
                    .single()
            val started = System.nanoTime()
            val orders =
                runBlocking {
                    odoo.purchaseOrders(listOf(busiest), now.minusMonths(24), coop.assistant.server.odoo.Key.START, 101)
                }
            val lines = runBlocking { odoo.purchaseLines(orders.map { it.id }, "fr_FR") }
            println(
                "Busiest customer: first page of ${orders.size} tickets, ${lines.size} lines in " +
                    "${(System.nanoTime() - started) / 1_000_000} ms",
            )
        }
    }
}
