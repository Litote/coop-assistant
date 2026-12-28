package coop.assistant.server

import coop.assistant.server.odoo.LabelNames
import coop.assistant.server.odoo.ProductLabel
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class ConfigTest {
    private val required =
        listOf("ODOO_DB_URL", "ODOO_DB_USER", "ODOO_DB_PASSWORD", "STORE_DB_URL", "STORE_DB_USER", "STORE_DB_PASSWORD")
            .associateWith { "x" }

    @Test
    fun `lists are read from comma separated variables, with defaults`() {
        val defaults = ServerConfig.fromEnvironment(required)
        assertEquals(LabelNames(), defaults.labels)
        assertEquals(setOf("127.0.0.1", "0:0:0:0:0:0:0:1"), defaults.trustedProxies)

        val config =
            ServerConfig.fromEnvironment(
                required + mapOf("TRUSTED_PROXIES" to "172.30.0.10", "ORGANIC_LABELS" to "Bio, AB", "LOCAL_LABELS" to "IDF"),
            )
        assertEquals(LabelNames(organic = setOf("Bio", "AB"), local = setOf("IDF")), config.labels)
        assertEquals(setOf("172.30.0.10"), config.trustedProxies)
    }

    @Test
    fun `labels are recognised whatever the case, others are not`() {
        val names = LabelNames()
        assertEquals(ProductLabel.ORGANIC, names.kindOf("eurologo_small"))
        assertEquals(ProductLabel.LOCAL, names.kindOf("Local_small "))
        assertNull(names.kindOf("chaudronLogo"))
    }
}
