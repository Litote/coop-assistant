package coop.assistant.server.odoo

/** What the app shows and filters of a product's labels; [code] is the API's value. */
enum class ProductLabel(
    val code: String,
) {
    ORGANIC("organic"),
    LOCAL("local"),
}

/** The names (`product_label.name`, whatever the case) the cooperative gives each kind of label. */
data class LabelNames(
    val organic: Set<String> = setOf("Eurofeuille", "EurofeuilleLogo", "EuroLogo", "EuroLogo_small"),
    val local: Set<String> = setOf("Local", "Local_small"),
) {
    /** The kind of label [name] is, or `null` for a label the app does not know. */
    fun kindOf(name: String): ProductLabel? =
        when {
            organic.any { it.equals(name.trim(), ignoreCase = true) } -> ProductLabel.ORGANIC
            local.any { it.equals(name.trim(), ignoreCase = true) } -> ProductLabel.LOCAL
            else -> null
        }
}
