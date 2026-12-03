package coop.assistant.server.odoo

import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode

/** An `account.tax` row, as `compute_all` uses it. */
data class Tax(
    val id: Int,
    val amountType: String,
    val amount: BigDecimal,
    val priceInclude: Boolean,
    val includeBaseAmount: Boolean,
    val sequence: Int,
    /** Children of a `group` tax (`account_tax_filiation_rel`), active ones only. */
    val childIds: List<Int> = emptyList(),
)

/**
 * Odoo 12's `account.tax.compute_all`, for a quantity of one, as the point of
 * sale computes a product's price taxes included.
 *
 * Taxes apply in (sequence, id) order. Supported types: `percent`, `fixed`,
 * `division` and `group`; `price_include` and `include_base_amount` are honoured.
 * Amounts are rounded to the currency's [rounding] per tax, or carried with five
 * extra digits when the company rounds globally, as Odoo does.
 */
class TaxCalculator(
    private val taxes: Map<Int, Tax>,
    private val rounding: BigDecimal,
    private val roundGlobally: Boolean,
) {
    private val decimals = rounding.stripTrailingZeros().scale().coerceAtLeast(0)

    /** The price of one unit at [priceUnit] with the taxes [taxIds] (unknown or inactive ones skipped). */
    fun totalIncluded(
        priceUnit: BigDecimal,
        taxIds: Collection<Int>,
    ): BigDecimal {
        val start = roundTo(priceUnit, if (roundGlobally) decimals + 5 else decimals)
        return currencyRound(computeAll(taxIds.mapNotNull(taxes::get), Totals(start, start, start)).included)
    }

    private data class Totals(
        val excluded: BigDecimal,
        val included: BigDecimal,
        val base: BigDecimal,
    )

    private fun computeAll(
        applied: List<Tax>,
        start: Totals,
    ): Totals {
        var excluded = start.excluded
        var included = start.included
        var base = start.base
        for (tax in applied.sortedWith(compareBy(Tax::sequence, Tax::id))) {
            if (tax.amountType == "group") {
                val children = computeAll(tax.childIds.mapNotNull(taxes::get), Totals(excluded, included, base))
                // Odoo rounds the children's totals (the `round` context is not set).
                excluded = currencyRound(children.excluded)
                included = currencyRound(children.included)
                if (tax.includeBaseAmount) base = children.base
                continue
            }
            val amount = roundTax(amountOf(tax, base))
            if (tax.priceInclude) {
                excluded -= amount
                base -= amount
            } else {
                included += amount
            }
            if (tax.includeBaseAmount) base += amount
        }
        return Totals(excluded, included, base)
    }

    /** `account.tax._compute_amount` for a quantity of one. */
    private fun amountOf(
        tax: Tax,
        base: BigDecimal,
    ): BigDecimal {
        val rate = tax.amount.divide(HUNDRED, MATH)
        return when {
            tax.amountType == "fixed" -> if (base.signum() < 0) tax.amount.negate() else tax.amount
            tax.amountType == "percent" && !tax.priceInclude -> base.multiply(rate, MATH)
            tax.amountType == "division" && tax.priceInclude -> base.multiply(rate, MATH)
            tax.amountType == "percent" -> base - base.divide(BigDecimal.ONE + rate, MATH)
            tax.amountType == "division" -> base.divide(BigDecimal.ONE - rate, MATH) - base
            else -> BigDecimal.ZERO
        }
    }

    private fun roundTax(amount: BigDecimal) = if (roundGlobally) roundTo(amount, decimals + 5) else currencyRound(amount)

    /** Odoo's `float_round` with the currency's rounding, half away from zero. */
    private fun currencyRound(value: BigDecimal): BigDecimal =
        value.divide(rounding, 0, RoundingMode.HALF_UP).multiply(rounding).stripTrailingZeros()

    private fun roundTo(
        value: BigDecimal,
        digits: Int,
    ) = value.setScale(digits, RoundingMode.HALF_UP)

    private companion object {
        val HUNDRED = BigDecimal(100)
        val MATH = MathContext.DECIMAL128
    }
}
