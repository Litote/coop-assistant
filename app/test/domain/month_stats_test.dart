import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/domain/orders/orders.dart';
import 'package:flutter_test/flutter_test.dart';

PurchaseLine _line(
  int id,
  int orderId,
  DateTime date, {
  required int productId,
  required String name,
  required double qty,
  required double total,
  String uom = 'Units',
  String? category,
  Set<ProductLabel>? labels,
}) => PurchaseLine(
  id: id,
  orderId: orderId,
  date: date,
  productId: productId,
  productName: name,
  uom: uom,
  qty: qty,
  totalIncl: total,
  category: category,
  labels: labels,
);

void main() {
  final november = DateTime(2026, 11);
  final orders = ordersOf([
    // Two November tickets, one with a return.
    _line(1, 10, DateTime(2026, 11, 24, 17), productId: 5, name: 'Café', qty: 2, total: 10),
    _line(2, 10, DateTime(2026, 11, 24, 17), productId: 7, name: 'Carottes', qty: 1.5, total: 3, uom: 'kg'),
    _line(3, 11, DateTime(2026, 11, 3, 10), productId: 5, name: 'Café', qty: 1, total: 5),
    _line(4, 11, DateTime(2026, 11, 3, 10), productId: 9, name: 'Ancien produit', qty: 1, total: 2),
    _line(5, 11, DateTime(2026, 11, 3, 10), productId: 7, name: 'Carottes', qty: -0.5, total: -1, uom: 'kg'),
    // October, then nothing in September, then August.
    _line(6, 12, DateTime(2026, 10, 12, 9), productId: 5, name: 'Café', qty: 3, total: 15),
    _line(7, 13, DateTime(2026, 8, 12, 9), productId: 5, name: 'Café', qty: 1, total: 4),
  ]);
  const categories = {5: 'Épicerie', 7: 'Fruits et légumes'};

  group('monthStats', () {
    test('sums the month up and compares it with the month before', () {
      final stats = monthStats(orders, november, categories);

      expect(stats.total, 19);
      expect(stats.orderCount, 2);
      expect(stats.itemCount, 4, reason: 'two lines on each ticket, the return aside');
      expect(stats.averageBasket, 9.5);
      expect(stats.previousTotal, 15);
      expect(stats.change, closeTo(19 / 15 - 1, 1e-9));
    });

    test('compares with the same month a year before, when something was bought then', () {
      final withLastYear = [
        ...orders,
        ...ordersOf([_line(8, 14, DateTime(2025, 11, 5, 9), productId: 5, name: 'Café', qty: 5, total: 25)]),
      ];
      final stats = monthStats(withLastYear, november, categories);
      expect(stats.lastYearTotal, 25);
      expect(stats.yearChange, closeTo(19 / 25 - 1, 1e-9));
      expect(stats.previousTotal, 15, reason: 'the month before is still compared');

      expect(monthStats(orders, november, categories).lastYearTotal, isNull);
      expect(monthStats(orders, november, categories).yearChange, isNull);
    });

    test('splits the spending by category, unknown products under "Autres", ties by name', () {
      final stats = monthStats(orders, november, categories);

      expect(stats.byCategory.map((share) => (share.label, share.amount)), [
        ('Épicerie', 15),
        (otherCategory, 2),
        ('Fruits et légumes', 2),
      ]);
      expect(stats.byCategory.first.share, closeTo(15 / 19, 1e-9));
    });

    test('splits the spending by product, quantities net of returns', () {
      final stats = monthStats(orders, november, categories);

      expect(stats.byProduct.map((share) => (share.productId, share.amount, share.quantity)), [
        (5, 15, 3),
        (9, 2, 1),
        (7, 2, 1),
      ]);
    });

    test('a month without tickets, or without a month before', () {
      expect(monthStats(orders, DateTime(2026, 9), categories).total, 0);
      expect(monthStats(orders, DateTime(2026, 10), categories).previousTotal, isNull);
      expect(monthStats(orders, DateTime(2026, 10), categories).change, isNull);
    });
  });

  group('labels', () {
    const organic = ProductLabel.organic;
    const local = ProductLabel.local;

    test('the part of the spending of each, returns deducted, a product counting in both', () {
      final labelled = ordersOf([
        _line(1, 1, november, productId: 5, name: 'Café', qty: 1, total: 5, labels: const {organic}),
        _line(2, 1, november, productId: 7, name: 'Carottes', qty: 1, total: 4, labels: const {organic, local}),
        _line(3, 1, november, productId: 7, name: 'Carottes', qty: -1, total: -1, labels: const {organic, local}),
        _line(4, 1, november, productId: 9, name: 'Savon', qty: 1, total: 2, labels: const {}),
      ]);
      final stats = monthStats(labelled, november, const {});
      expect(stats.byLabel, {organic: 8.0, local: 3.0});
      expect(stats.labelShare(organic), closeTo(0.8, 1e-9));
      expect(stats.labelShare(local), closeTo(0.3, 1e-9));
    });

    test("the catalogue's labels come first, being the current ones, then the line's, else none", () {
      const catalogue = {
        5: {local},
        7: <ProductLabel>{},
      };
      final labelledSince = _line(1, 1, november, productId: 5, name: 'Café', qty: 1, total: 5, labels: const {});
      final unlabelledSince = _line(2, 1, november, productId: 7, name: 'Thé', qty: 1, total: 5, labels: const {local});
      final withdrawn = _line(3, 1, november, productId: 9, name: 'Ancien', qty: 1, total: 5, labels: const {organic});
      final unknown = _line(4, 1, november, productId: 9, name: 'Ancien', qty: 1, total: 5);
      expect(labelsOfLine(labelledSince, catalogue), {local});
      expect(labelsOfLine(unlabelledSince, catalogue), isEmpty);
      expect(labelsOfLine(withdrawn, catalogue), {organic});
      expect(labelsOfLine(unknown, catalogue), isEmpty);
    });

    test('nothing spent: no share', () {
      expect(monthStats(const [], november, const {}).labelShare(organic), 0);
    });
  });

  group('categories', () {
    test("a line's own category comes first, then the catalogue's, then Autres", () {
      final served = _line(1, 1, november, productId: 5, name: 'Café', qty: 1, total: 5, category: 'Boissons');
      final known = _line(2, 1, november, productId: 5, name: 'Café', qty: 1, total: 5);
      final unknown = _line(3, 1, november, productId: 9, name: 'Ancien', qty: 1, total: 5);
      expect(categoryOfLine(served, categories), 'Boissons');
      expect(categoryOfLine(known, categories), 'Épicerie');
      expect(categoryOfLine(unknown, categories), otherCategory);
    });

    test('one category: its lines only, and only the tickets that have some', () {
      final vegetables = ordersInCategory(orders, 'Fruits et légumes', categories);
      expect(vegetables.map((order) => order.id), [10, 11]);
      expect(vegetables.expand((order) => order.lines).map((line) => line.productId).toSet(), {7});

      final stats = monthStats(vegetables, november, categories);
      expect(stats.total, 2, reason: '3 € of carrots, 1 € returned');
      expect(stats.orderCount, 2);
      expect(stats.byProduct.single.productId, 7);
      expect(monthStats(ordersInCategory(orders, 'Épicerie', categories), november, categories).previousTotal, 15);
    });
  });

  test('productPurchases sums each product over every ticket, the most spent first', () {
    final products = productPurchases(orders);
    expect(products.map((product) => (product.productId, product.amount, product.quantity, product.ticketCount)), [
      (5, 34.0, 7.0, 4),
      (9, 2.0, 1.0, 1),
      (7, 2.0, 1.0, 1),
    ]);
    expect(products.first.lastPurchase, DateTime(2026, 11, 24, 17));
  });

  test('the bars stay put while the month shown is among them', () {
    // 24 months, opened on the latest: the last twelve.
    expect(barWindowStart(placed: null, shown: 23, length: 24, size: 12), 12);
    // Tapping a bar inside the window moves nothing.
    expect(barWindowStart(placed: 12, shown: 14, length: 24, size: 12), 12);
    // Going back past it slides just one month.
    expect(barWindowStart(placed: 12, shown: 11, length: 24, size: 12), 11);
    // Forward past it too.
    expect(barWindowStart(placed: 0, shown: 12, length: 24, size: 12), 1);
    // Near the oldest month it stays full.
    expect(barWindowStart(placed: null, shown: 3, length: 24, size: 12), 0);
    expect(barWindowStart(placed: null, shown: 3, length: 5, size: 12), 0);
  });

  test('a rank reads as a share of households, from whichever end is nearer', () {
    expect(rankPercentile(1, 200), (true, 1));
    expect(rankPercentile(30, 200), (true, 15));
    expect(rankPercentile(100, 200), (true, 50));
    expect(rankPercentile(101, 200), (false, 50));
    expect(rankPercentile(200, 200), (false, 1));
  });

  test('monthlyTotals fills the months without tickets, oldest first', () {
    expect(monthlyTotals(orders), [
      (month: DateTime(2026, 8), total: 4.0),
      (month: DateTime(2026, 9), total: 0.0),
      (month: DateTime(2026, 10), total: 15.0),
      (month: november, total: 19.0),
    ]);
    expect(monthlyTotals(const []), isEmpty);
  });
}
