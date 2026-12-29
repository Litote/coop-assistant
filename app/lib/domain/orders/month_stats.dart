import 'dart:math' as math;

import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/orders/orders.dart';

/// What one product, or one category, weighed in a month's spending.
class SpendingShare {
  const SpendingShare({
    required this.label,
    required this.amount,
    required this.share,
    this.productId,
    this.uom,
    this.quantity,
  });

  final String label;

  /// Spent, taxes included, returns deducted.
  final double amount;

  /// Part of the month's spending, between 0 and 1.
  final double share;

  /// For a product only.
  final int? productId;
  final String? uom;

  /// Net quantity bought, for a product only.
  final double? quantity;
}

/// One month of tickets, summed up.
class MonthStats {
  const MonthStats({
    required this.month,
    required this.total,
    required this.orderCount,
    required this.itemCount,
    required this.byCategory,
    required this.byProduct,
    this.byLabel = const {},
    this.previousTotal,
    this.lastYearTotal,
  });

  /// First day of the month.
  final DateTime month;
  final double total;
  final int orderCount;

  /// Lines bought over the month's tickets (returns not counted), as each
  /// ticket's "articles".
  final int itemCount;

  /// The month before's total; `null` when nothing was bought then.
  final double? previousTotal;

  /// The same month's total a year before; `null` when nothing was bought then.
  final double? lastYearTotal;

  /// Most spent first.
  final List<SpendingShare> byCategory;

  /// Most spent first.
  final List<SpendingShare> byProduct;

  /// Spent on the products of each label; one with several counts in each.
  final Map<ProductLabel, double> byLabel;

  /// Part of the month's spending that went to [label], between 0 and 1.
  double labelShare(ProductLabel label) => total > 0 ? ((byLabel[label] ?? 0) / total).clamp(0, 1).toDouble() : 0;

  double get averageBasket => orderCount == 0 ? 0 : total / orderCount;

  /// Change from the month before (0.12 for +12 %); `null` without a month before.
  double? get change => _changeFrom(previousTotal);

  /// Change from the same month a year before; `null` without purchases then.
  double? get yearChange => _changeFrom(lastYearTotal);

  double? _changeFrom(double? reference) => switch (reference) {
    final reference? when reference > 0 => total / reference - 1,
    _ => null,
  };
}

/// The category of [line]: the one the server sent with it, else the
/// catalogue's ([categoryOf]), else [otherCategory].
String categoryOfLine(PurchaseLine line, Map<int, String> categoryOf) =>
    line.category ?? categoryOf[line.productId] ?? otherCategory;

/// The labels of [line]: the catalogue's ([labelsOf]), else those the server sent
/// with it. The latter date from the line's last sync, which a product labelled
/// since does not renew; they serve for products no longer in the catalogue.
Set<ProductLabel> labelsOfLine(PurchaseLine line, Map<int, Set<ProductLabel>> labelsOf) =>
    labelsOf[line.productId] ?? line.labels ?? const {};

/// [orders] reduced to their lines of [category]; tickets without any are left out.
List<Order> ordersInCategory(List<Order> orders, String category, Map<int, String> categoryOf) => [
  for (final order in orders)
    if (order.lines.where((line) => categoryOfLine(line, categoryOf) == category).toList() case final lines
        when lines.isNotEmpty)
      Order(id: order.id, date: order.date, ref: order.ref, buyer: order.buyer, lines: lines),
];

/// The statistics of [month] among [orders]; [categoryOf] gives each catalogue
/// product's category (see [categoryOfLine]), [labelsOf] its labels (see [labelsOfLine]).
MonthStats monthStats(
  List<Order> orders,
  DateTime month,
  Map<int, String> categoryOf, {
  Map<int, Set<ProductLabel>> labelsOf = const {},
}) {
  final months = {for (final group in ordersByMonth(orders)) group.month: group};
  final current = months[month]?.orders ?? const <Order>[];
  final previous = months[DateTime(month.year, month.month - 1)];
  final lastYear = months[DateTime(month.year - 1, month.month)];

  final total = current.fold<double>(0, (sum, order) => sum + order.total);
  final byCategory = <String, double>{};
  final byLabel = <ProductLabel, double>{};
  final byProduct = <int, ({String name, String uom, double amount, double quantity})>{};
  for (final line in current.expand((order) => order.lines)) {
    final category = categoryOfLine(line, categoryOf);
    byCategory[category] = (byCategory[category] ?? 0) + line.totalIncl;
    for (final label in labelsOfLine(line, labelsOf)) {
      byLabel[label] = (byLabel[label] ?? 0) + line.totalIncl;
    }
    final product = byProduct[line.productId];
    byProduct[line.productId] = (
      name: product?.name ?? line.productName,
      uom: product?.uom ?? line.uom,
      amount: (product?.amount ?? 0) + line.totalIncl,
      quantity: (product?.quantity ?? 0) + line.qty,
    );
  }

  double share(double amount) => total > 0 ? amount / total : 0;
  int bySpending(SpendingShare a, SpendingShare b) {
    final byAmount = b.amount.compareTo(a.amount);
    return byAmount != 0 ? byAmount : a.label.compareTo(b.label);
  }

  return MonthStats(
    month: month,
    total: total,
    orderCount: current.length,
    itemCount: current.fold(0, (sum, order) => sum + order.itemCount),
    previousTotal: previous?.total,
    lastYearTotal: lastYear?.total,
    byLabel: byLabel,
    byCategory: [
      for (final MapEntry(key: label, value: amount) in byCategory.entries)
        if (amount > 0) SpendingShare(label: label, amount: amount, share: share(amount)),
    ]..sort(bySpending),
    byProduct: [
      for (final MapEntry(key: productId, value: product) in byProduct.entries)
        if (product.amount > 0)
          SpendingShare(
            label: product.name,
            amount: product.amount,
            share: share(product.amount),
            productId: productId,
            uom: product.uom,
            quantity: product.quantity,
          ),
    ]..sort(bySpending),
  );
}

/// What was spent each month from the oldest ticket to the latest, months
/// without a ticket included at 0. Oldest first.
List<({DateTime month, double total})> monthlyTotals(List<Order> orders) {
  final months = ordersByMonth(orders);
  if (months.isEmpty) {
    return const [];
  }
  final totals = {for (final group in months) group.month: group.total};
  final first = months.last.month;
  final last = months.first.month;
  return [
    for (var month = first; !month.isAfter(last); month = DateTime(month.year, month.month + 1))
      (month: month, total: totals[month] ?? 0),
  ];
}

/// Everything bought of one product over [productPurchases]' tickets.
class ProductPurchases {
  const ProductPurchases({
    required this.productId,
    required this.name,
    required this.uom,
    required this.amount,
    required this.quantity,
    required this.ticketCount,
    required this.lastPurchase,
  });

  final int productId;

  /// As on the latest ticket.
  final String name;
  final String uom;

  /// Spent, taxes included, returns deducted.
  final double amount;

  /// Bought, returns deducted.
  final double quantity;

  /// Tickets it was bought on (returns aside).
  final int ticketCount;

  /// Instant of the latest ticket it was bought on.
  final DateTime lastPurchase;
}

/// Each product bought on [orders], the most spent on first; products
/// returned as much as bought are left out.
List<ProductPurchases> productPurchases(List<Order> orders) {
  final byProduct = <int, List<(Order, PurchaseLine)>>{};
  for (final order in orders) {
    for (final line in order.lines) {
      byProduct.putIfAbsent(line.productId, () => []).add((order, line));
    }
  }
  final products = <ProductPurchases>[];
  for (final MapEntry(key: productId, value: bought) in byProduct.entries) {
    final purchases = bought.where((entry) => entry.$2.qty > 0).toList();
    final amount = bought.fold<double>(0, (sum, entry) => sum + entry.$2.totalIncl);
    if (purchases.isEmpty || amount <= 0) {
      continue;
    }
    final latest = purchases.reduce((a, b) => b.$1.date.isAfter(a.$1.date) ? b : a);
    products.add(
      ProductPurchases(
        productId: productId,
        name: latest.$2.productName,
        uom: latest.$2.uom,
        amount: amount,
        quantity: bought.fold(0, (sum, entry) => sum + entry.$2.qty),
        ticketCount: purchases.map((entry) => entry.$1.id).toSet().length,
        lastPurchase: latest.$1.date,
      ),
    );
  }
  return products..sort((a, b) {
    final byAmount = b.amount.compareTo(a.amount);
    return byAmount != 0 ? byAmount : a.name.compareTo(b.name);
  });
}

/// Where the member's household stood in one month among the [households]
/// that shopped then (1 = the most), as the server computed it.
class MonthRank {
  const MonthRank({required this.month, required this.households, required this.amountRank, required this.ordersRank});

  /// First day of the month.
  final DateTime month;
  final int households;
  final int amountRank;
  final int ordersRank;
}

/// Where the household stood over a period among the [households] that shopped then.
class PeriodRank {
  const PeriodRank({required this.households, required this.amountRank, required this.ordersRank});

  final int households;
  final int amountRank;
  final int ordersRank;
}

/// The household's ranks: month by month, and over the last twelve months.
class Ranking {
  const Ranking({this.months = const [], this.lastYear});

  final List<MonthRank> months;

  /// `null` when the server did not rank the year (too few households, or an
  /// older server).
  final PeriodRank? lastYear;
}

/// A rank as a share of the households: `(true, 15)` for "among the 15 % who
/// … the most", `(false, 30)` for "among the 30 % who … the least", whichever
/// half the household is in.
(bool most, int percent) rankPercentile(int rank, int households) {
  final top = (100 * rank / households).ceil();
  return top <= 50 ? (true, top) : (false, (100 * (households - rank + 1) / households).ceil());
}

/// The first index of a window of [size] bars over [length] months showing
/// month [shown]: the [placed] window while [shown] is inside it, else slid
/// just enough to bring it in (at first, ending at [shown]); always full.
int barWindowStart({required int? placed, required int shown, required int length, required int size}) {
  var first = placed ?? shown - size + 1;
  if (shown < first) {
    first = shown;
  } else if (shown >= first + size) {
    first = shown - size + 1;
  }
  return first.clamp(0, math.max(0, length - size)).toInt();
}
