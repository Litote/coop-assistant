package coop.assistant.server.db

import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.math.BigDecimal
import java.sql.Connection
import java.sql.PreparedStatement
import java.sql.ResultSet
import java.time.LocalDate
import java.time.LocalDateTime
import javax.sql.DataSource

/** Runs [block] on a pooled connection, off the request threads ([dispatcher]). */
suspend fun <T> DataSource.withConnection(
    dispatcher: CoroutineDispatcher = Dispatchers.IO,
    block: (Connection) -> T,
): T = withContext(dispatcher) { connection.use(block) }

/** Runs [block] in a transaction: committed when it returns, rolled back when it throws. */
fun <T> Connection.transaction(block: () -> T): T {
    autoCommit = false
    try {
        return block().also { commit() }
    } catch (e: Throwable) {
        rollback()
        throw e
    } finally {
        autoCommit = true
    }
}

/** Runs [sql] with positional [params] and maps every row. */
fun <T> Connection.query(
    sql: String,
    vararg params: Any?,
    map: (ResultSet) -> T,
): List<T> =
    prepareStatement(sql).use { statement ->
        statement.bind(params)
        statement.executeQuery().use { rows ->
            buildList { while (rows.next()) add(map(rows)) }
        }
    }

fun <T> Connection.queryOne(
    sql: String,
    vararg params: Any?,
    map: (ResultSet) -> T,
): T? = query(sql, *params, map = map).firstOrNull()

fun Connection.update(
    sql: String,
    vararg params: Any?,
): Int =
    prepareStatement(sql).use { statement ->
        statement.bind(params)
        statement.executeUpdate()
    }

private fun PreparedStatement.bind(params: Array<out Any?>) {
    params.forEachIndexed { index, value ->
        val position = index + 1
        when (value) {
            is IntArray -> setArray(position, connection.createArrayOf("integer", value.toTypedArray()))
            is Collection<*> -> setArray(position, connection.createArrayOf(arrayType(value), value.toTypedArray()))
            else -> setObject(position, value)
        }
    }
}

private fun arrayType(values: Collection<*>): String =
    when (values.firstOrNull()) {
        is String -> "varchar"
        is Long -> "bigint"
        else -> "integer"
    }

fun ResultSet.intOrNull(column: String): Int? = getInt(column).takeUnless { wasNull() }

fun ResultSet.stringOrNull(column: String): String? = getString(column)

fun ResultSet.decimal(column: String): BigDecimal = getBigDecimal(column) ?: BigDecimal.ZERO

fun ResultSet.dateTime(column: String): LocalDateTime? = getObject(column, LocalDateTime::class.java)

fun ResultSet.date(column: String): LocalDate? = getObject(column, LocalDate::class.java)

fun ResultSet.bool(column: String): Boolean = getBoolean(column)
