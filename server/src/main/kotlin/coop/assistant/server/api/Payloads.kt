package coop.assistant.server.api

import io.ktor.http.HttpStatusCode
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

/** An error answered as `{"error": {"code", "message"}}` (docs/api.md). */
class ApiException(
    val status: HttpStatusCode,
    val code: String,
    override val message: String,
) : RuntimeException(message)

@Serializable
data class ErrorBody(
    val error: ErrorDetail,
)

@Serializable
data class ErrorDetail(
    val code: String,
    val message: String,
)

@Serializable
data class Discovery(
    val name: String,
    @SerialName("api_version") val apiVersion: Int,
    @SerialName("api_base") val apiBase: String,
    @SerialName("module_version") val moduleVersion: String,
    val features: List<String>,
    /** Server only: the commit the server was built from, null for a local build. */
    @SerialName("server_commit") val serverCommit: String? = null,
)

@Serializable
data class TokenBody(
    val token: String,
)

/** The answer to a correct password when a code was sent by email. */
@Serializable
data class CodeRequiredBody(
    @SerialName("code_required") val codeRequired: Boolean,
    val challenge: String,
    /** The address the code was sent to, masked (`a•••@example.org`). */
    val email: String,
)

@Serializable
data class MeBody(
    val name: String,
    @SerialName("member_number") val memberNumber: String?,
    @SerialName("purchase_history_consent") val purchaseHistoryConsent: Boolean,
)

@Serializable
data class PurchaseLineBody(
    val id: Int,
    @SerialName("order_id") val orderId: Int,
    val date: String,
    @SerialName("order_ref") val orderRef: String,
    val buyer: String?,
    @SerialName("product_id") val productId: Int,
    @SerialName("product_name") val productName: String,
    val barcode: String?,
    val uom: String,
    val qty: Double,
    @SerialName("total_incl") val totalIncl: Double,
    val category: String,
    /** The product's, as in [ProductBody.labels]. */
    val labels: List<String>,
)

@Serializable
data class MonthRankBody(
    /** `YYYY-MM`, in the cooperative's time zone. */
    val month: String,
    val households: Int,
    @SerialName("amount_rank") val amountRank: Int,
    @SerialName("orders_rank") val ordersRank: Int,
)

@Serializable
data class PeriodRankBody(
    val households: Int,
    @SerialName("amount_rank") val amountRank: Int,
    @SerialName("orders_rank") val ordersRank: Int,
)

@Serializable
data class RankingBody(
    val months: List<MonthRankBody>,
    /** The last twelve months, rolling. */
    @SerialName("last_year") val lastYear: PeriodRankBody?,
)

@Serializable
data class ShiftBody(
    val id: Int,
    val name: String,
    val start: String,
    val end: String,
    /** Offered for exchange, not taken yet: the member is still expected. */
    @SerialName("exchange_pending") val exchangePending: Boolean,
)

@Serializable
data class ShiftPointsBody(
    /** Null for a member of the flying team, who has no regular team. */
    val team: Double?,
    val advance: Double,
)

@Serializable
data class ShiftsBody(
    /** The last change known to the copy, UTC. */
    @SerialName("updated_at") val updatedAt: String?,
    val status: String?,
    /** The day an alert or a delay ends in a suspension. */
    @SerialName("status_until") val statusUntil: String?,
    val points: ShiftPointsBody?,
    val shifts: List<ShiftBody>,
)

@Serializable
data class PurchasesBody(
    val lines: List<PurchaseLineBody>,
    @SerialName("next_cursor") val nextCursor: String?,
    @SerialName("has_more") val hasMore: Boolean,
)

@Serializable
data class ProductBody(
    val id: Int,
    val name: String,
    val barcode: String?,
    val category: String,
    val uom: String,
    @SerialName("price_incl") val priceIncl: Double,
    @SerialName("has_image") val hasImage: Boolean,
    val active: Boolean,
    /** `organic`, `local`. */
    val labels: List<String>,
    /** Of one `uom`, in kilograms. */
    val weight: Double?,
    /** Of one `uom`, in litres. */
    val volume: Double?,
    /** The day (UTC) it was created in Odoo. */
    val created: String?,
    /** The day (UTC) the shop last sold it. */
    @SerialName("last_sale") val lastSale: String?,
    /** On hand, in `uom`. */
    val stock: Double?,
)

@Serializable
data class ProductsBody(
    val products: List<ProductBody>,
    @SerialName("next_cursor") val nextCursor: String?,
    @SerialName("has_more") val hasMore: Boolean,
)

@Serializable
class EmptyBody
