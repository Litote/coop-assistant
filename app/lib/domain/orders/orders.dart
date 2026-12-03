import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/shopping/shopping_list.dart';

/// One point-of-sale ticket, rebuilt from its synced lines.
class Order {
  const Order({required this.id, required this.date, required this.lines, this.ref, this.buyer});

  final int id;

  /// Instant of the ticket.
  final DateTime date;

  /// Reference printed by the till; `null` from an older server.
  final String? ref;

  /// Who bought, in the household; `null` from an older server.
  final String? buyer;

  /// In the order of the till.
  final List<PurchaseLine> lines;

  /// What the ticket cost, taxes included (returns deducted).
  double get total => lines.fold(0, (sum, line) => sum + line.totalIncl);

  /// Lines bought (returns not counted).
  int get itemCount => lines.where((line) => line.qty > 0).length;

  bool get hasReturn => lines.any((line) => line.qty < 0);
}

/// The tickets of [lines], most recent first.
List<Order> ordersOf(Iterable<PurchaseLine> lines) {
  final byOrder = <int, List<PurchaseLine>>{};
  for (final line in lines) {
    byOrder.putIfAbsent(line.orderId, () => []).add(line);
  }
  final orders = [
    for (final MapEntry(key: id, value: orderLines) in byOrder.entries)
      Order(
        id: id,
        date: orderLines.first.date,
        ref: orderLines.map((line) => line.orderRef).nonNulls.firstOrNull,
        buyer: orderLines.map((line) => line.buyer).nonNulls.firstOrNull,
        lines: orderLines..sort((a, b) => a.id.compareTo(b.id)),
      ),
  ];
  return orders..sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : b.id.compareTo(a.id);
  });
}

/// The tickets of one calendar month (device time).
class OrderMonth {
  const OrderMonth({required this.month, required this.orders});

  /// First day of the month.
  final DateTime month;
  final List<Order> orders;

  double get total => orders.fold(0, (sum, order) => sum + order.total);
}

/// [orders] (most recent first) grouped by month, most recent first.
List<OrderMonth> ordersByMonth(List<Order> orders) {
  final months = <OrderMonth>[];
  for (final order in orders) {
    final local = order.date.toLocal();
    final month = DateTime(local.year, local.month);
    if (months.isEmpty || months.last.month != month) {
      months.add(OrderMonth(month: month, orders: []));
    }
    months.last.orders.add(order);
  }
  return months;
}

/// Whether the tickets were bought by more than one person (a household).
bool severalBuyers(Iterable<Order> orders) => orders.map((order) => order.buyer).nonNulls.toSet().length > 1;

/// A product to put back on the shopping list.
class ReorderItem {
  const ReorderItem({required this.productId, required this.name, required this.uom, required this.quantity});

  final int productId;
  final String name;
  final String uom;
  final double quantity;
}

/// What to put on the list to buy [order] again: each product once, at the
/// quantity bought (net of returns, rounded to the list's steps).
List<ReorderItem> reorderItems(Order order) {
  final quantities = <int, double>{};
  final lineOf = <int, PurchaseLine>{};
  for (final line in order.lines) {
    quantities[line.productId] = (quantities[line.productId] ?? 0) + line.qty;
    lineOf.putIfAbsent(line.productId, () => line);
  }
  return [
    for (final MapEntry(key: productId, value: quantity) in quantities.entries)
      if (quantity > 0)
        ReorderItem(
          productId: productId,
          name: lineOf[productId]!.productName,
          uom: lineOf[productId]!.uom,
          quantity: suggestedQuantity(quantity, lineOf[productId]!.uom),
        ),
  ];
}
