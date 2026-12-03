package coop.assistant.server.integration

import coop.assistant.server.DatabaseConfig
import org.testcontainers.postgresql.PostgreSQLContainer
import org.testcontainers.utility.MountableFile
import java.sql.Connection
import java.sql.DriverManager
import java.time.LocalDateTime

/**
 * One PostgreSQL 12 for the whole test run, holding:
 * - `odoo`: the fixture written by a real Odoo 12 (odoo12-fixture/make-fixture.sh);
 * - `store`: the server's own database, emptied before each test.
 */
object OdooFixture {
    private val container: PostgreSQLContainer =
        PostgreSQLContainer("postgres:12")
            .withDatabaseName("odoo")
            .withUsername("test")
            .withPassword("test")
            .also { it.start() }

    init {
        container.copyFileToContainer(MountableFile.forClasspathResource("odoo12-fixture.sql"), "/tmp/fixture.sql")
        psql("odoo", "-q", "-f", "/tmp/fixture.sql")
        psql("postgres", "-c", "CREATE DATABASE store")
        psql("postgres", "-c", "CREATE DATABASE empty")
    }

    private fun psql(
        database: String,
        vararg args: String,
    ) {
        val result = container.execInContainer("psql", "-v", "ON_ERROR_STOP=1", "-U", "test", "-d", database, *args)
        check(result.exitCode == 0) { "psql failed: ${result.stderr}" }
    }

    private fun url(database: String) = container.jdbcUrl.replace("/odoo?", "/$database?").replace(Regex("/odoo$"), "/$database")

    val odoo = DatabaseConfig(url("odoo"), "test", "test")
    val store = DatabaseConfig(url("store"), "test", "test")

    /** A PostgreSQL database without Odoo in it, as while the copy is being restored. */
    val notOdoo = DatabaseConfig(url("empty"), "test", "test")

    /** When the fixture was made: the tests' "now" is shortly after. */
    val generatedAt: LocalDateTime =
        odooConnection().use { db ->
            db.createStatement().executeQuery("SELECT generated_at FROM fixture_meta").use {
                it.next()
                it.getObject(1, LocalDateTime::class.java)
            }
        }

    /** Price taxes included that Odoo 12 computed for each product. */
    val expectedPrices: Map<Int, Double> =
        odooConnection().use { db ->
            db.createStatement().executeQuery("SELECT product_id, price_incl FROM fixture_expected_price").use {
                buildMap { while (it.next()) put(it.getInt(1), it.getBigDecimal(2).toDouble()) }
            }
        }

    /** A writable connection to the Odoo fixture, for tests simulating a change in Odoo. */
    fun odooConnection(): Connection = DriverManager.getConnection(odoo.url, odoo.user, odoo.password)

    fun storeConnection(): Connection = DriverManager.getConnection(store.url, store.user, store.password)

    fun productId(barcode: String): Int =
        odooConnection().use { db ->
            db.prepareStatement("SELECT id FROM product_product WHERE barcode = ?").use { statement ->
                statement.setString(1, barcode)
                statement.executeQuery().use {
                    it.next()
                    it.getInt(1)
                }
            }
        }
}
