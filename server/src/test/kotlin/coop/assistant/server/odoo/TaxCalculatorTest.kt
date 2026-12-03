package coop.assistant.server.odoo

import java.math.BigDecimal
import kotlin.test.Test
import kotlin.test.assertEquals

class TaxCalculatorTest {
    private fun tax(
        id: Int,
        type: String,
        amount: String,
        included: Boolean = false,
        affectsBase: Boolean = false,
        sequence: Int = 1,
        children: List<Int> = emptyList(),
    ) = Tax(id, type, BigDecimal(amount), included, affectsBase, sequence, children)

    private val taxes =
        listOf(
            tax(1, "percent", "5.5", included = true),
            tax(2, "percent", "20", sequence = 2),
            tax(3, "fixed", "0.10", affectsBase = true, sequence = 1),
            tax(4, "percent", "10", sequence = 2),
            tax(5, "fixed", "0.05", sequence = 3),
            tax(6, "group", "0", children = listOf(4, 5)),
            tax(7, "division", "10"),
            tax(8, "division", "10", included = true),
            tax(9, "percent", "20", included = true, affectsBase = true, sequence = 0),
        ).associateBy(Tax::id)

    private val perTax = TaxCalculator(taxes, BigDecimal("0.01"), roundGlobally = false)

    private fun price(
        calculator: TaxCalculator,
        price: String,
        vararg taxIds: Int,
    ) = calculator.totalIncluded(BigDecimal(price), taxIds.toList()).toPlainString()

    @Test
    fun `a tax included in the price leaves it unchanged`() {
        assertEquals("4.9", price(perTax, "4.90", 1))
    }

    @Test
    fun `a tax excluded from the price is added`() {
        assertEquals("8.4", price(perTax, "7.00", 2))
    }

    @Test
    fun `a fixed tax affecting the base is taxed by the next one`() {
        // (0.50 + 0.10) × 1.2, as Odoo 12 computed it for the fixture.
        assertEquals("0.72", price(perTax, "0.50", 2, 3))
    }

    @Test
    fun `a group applies its children in sequence`() {
        assertEquals("8.85", price(perTax, "8.00", 6))
    }

    @Test
    fun `division taxes`() {
        assertEquals("3", price(perTax, "2.70", 7))
        assertEquals("2.7", price(perTax, "2.70", 8))
    }

    @Test
    fun `an included tax affecting the base, then an excluded one`() {
        // 12.00 includes 2.00 of tax 9; the base stays 12.00 for tax 2: 12.00 + 2.40.
        assertEquals("14.4", price(perTax, "12.00", 9, 2))
    }

    @Test
    fun `unknown taxes (inactive, another company) are ignored`() {
        assertEquals("3", price(perTax, "3.00", 1, 99))
        assertEquals("3", price(perTax, "3.00"))
    }

    @Test
    fun `rounding per tax or globally`() {
        val global = TaxCalculator(taxes, BigDecimal("0.01"), roundGlobally = true)
        // 0.333 × 20 % = 0.0666: per tax, 0.07 is added; globally the total is rounded once.
        assertEquals("0.4", price(perTax, "0.333", 2))
        assertEquals("0.4", price(global, "0.333", 2))
        assertEquals("0.41", price(perTax, "0.335", 2))
    }
}
