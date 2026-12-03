import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/orders/orders.dart';
import 'package:flutter_test/flutter_test.dart';

PurchaseLine _line(
  int id,
  int orderId,
  DateTime date, {
  int productId = 1,
  String name = 'Café',
  String uom = 'Units',
  double qty = 1,
  double total = 4.9,
  String? ref,
  String? buyer,
}) => PurchaseLine(
  id: id,
  orderId: orderId,
  date: date,
  productId: productId,
  productName: name,
  uom: uom,
  qty: qty,
  totalIncl: total,
  orderRef: ref,
  buyer: buyer,
);

void main() {
  final november = DateTime(2026, 11, 24, 17, 30);
  final october = DateTime(2026, 10, 3, 10);

  group('ordersOf', () {
    test('groups the lines of each ticket, most recent ticket first', () {
      final orders = ordersOf([
        _line(3, 20, october, ref: 'Order 2', buyer: 'Arthur'),
        _line(2, 10, november, productId: 2, name: 'Lait', total: 2.5, ref: 'Order 1', buyer: 'Alice'),
        _line(1, 10, november, ref: 'Order 1', buyer: 'Alice'),
      ]);
      expect(orders.map((order) => order.id), [10, 20]);
      final latest = orders.first;
      expect(latest.lines.map((line) => line.id), [1, 2], reason: 'lines in the order of the till');
      expect((latest.ref, latest.buyer, latest.date), ('Order 1', 'Alice', november));
      expect(latest.total, closeTo(7.4, 1e-9));
      expect(latest.itemCount, 2);
      expect(latest.hasReturn, isFalse);
    });

    test('a return is deducted and not counted as an article', () {
      final order = ordersOf([_line(1, 1, november, total: 4.9), _line(2, 1, november, qty: -1, total: -4.9)]).single;
      expect(order.total, 0);
      expect(order.itemCount, 1);
      expect(order.hasReturn, isTrue);
    });

    test('works without the fields older servers do not send', () {
      final order = ordersOf([_line(1, 1, november)]).single;
      expect((order.ref, order.buyer), (null, null));
    });

    test('tickets of the same instant are ordered by id', () {
      expect(ordersOf([_line(1, 1, november), _line(2, 2, november)]).map((order) => order.id), [2, 1]);
    });
  });

  test('ordersByMonth groups by calendar month, with the month total', () {
    final orders = ordersOf([
      _line(1, 1, november),
      _line(2, 2, DateTime(2026, 11, 2, 9)),
      _line(3, 3, october, total: 10),
    ]);
    final months = ordersByMonth(orders);
    expect(months.map((month) => month.month), [DateTime(2026, 11), DateTime(2026, 10)]);
    expect(months.first.orders.map((order) => order.id), [1, 2]);
    expect(months.first.total, closeTo(9.8, 1e-9));
    expect(months.last.total, 10);
  });

  test('severalBuyers tells a household apart from one member', () {
    expect(
      severalBuyers(ordersOf([_line(1, 1, november, buyer: 'Alice'), _line(2, 2, october, buyer: 'Alice')])),
      isFalse,
    );
    expect(
      severalBuyers(ordersOf([_line(1, 1, november, buyer: 'Alice'), _line(2, 2, october, buyer: 'Arthur')])),
      isTrue,
    );
    expect(severalBuyers(ordersOf([_line(1, 1, november), _line(2, 2, october)])), isFalse);
  });

  test('reorderItems lists each product once, net of returns, at the list steps', () {
    final order = ordersOf([
      _line(1, 1, november, qty: 2),
      _line(2, 1, november, productId: 2, name: 'Carottes', uom: 'kg', qty: 0.746),
      _line(3, 1, november, productId: 3, name: 'Savon', qty: 1),
      _line(4, 1, november, productId: 3, name: 'Savon', qty: -1),
      _line(5, 1, november, qty: 1),
    ]).single;
    final items = reorderItems(order);
    expect(items.map((item) => (item.productId, item.name, item.uom, item.quantity)), [
      (1, 'Café', 'Units', 3.0),
      (2, 'Carottes', 'kg', 0.7),
    ]);
  });
}
