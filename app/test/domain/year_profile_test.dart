import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/orders/orders.dart';
import 'package:coop_assistant/domain/orders/year_profile.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;

/// One ticket of one line, at [date] (device time).
List<PurchaseLine> _ticket(int orderId, DateTime date, double total, {String category = 'Épicerie'}) => [
  PurchaseLine(
    id: ++_id,
    orderId: orderId,
    date: date.toUtc(),
    productId: orderId,
    productName: 'Produit $orderId',
    uom: 'Units',
    qty: 1,
    totalIncl: total,
    category: category,
  ),
];

void main() {
  final now = DateTime(2026, 12, 2, 12);
  // Saturdays and a Tuesday in the last twelve months.
  final saturdayMorning = DateTime(2026, 11, 28, 10);
  final saturdayEvening = DateTime(2026, 11, 28, 19);
  final tuesdayNoon = DateTime(2026, 11, 24, 12, 30);
  final orders = ordersOf([
    ..._ticket(1, saturdayMorning, 40, category: 'Fruits et légumes'),
    ..._ticket(2, saturdayMorning.subtract(const Duration(days: 7)), 30),
    ..._ticket(3, saturdayMorning.subtract(const Duration(days: 14)), 20, category: 'Crèmerie'),
    ..._ticket(4, saturdayEvening, 5, category: 'Boissons'),
    ..._ticket(5, tuesdayNoon, 10, category: 'Hygiène'),
    ..._ticket(6, tuesdayNoon.subtract(const Duration(days: 7)), 10, category: 'Hygiène'),
    // The twelve months before.
    ..._ticket(7, DateTime(2025, 6, 1, 10), 60),
    ..._ticket(8, DateTime(2025, 3, 1, 10), 20),
    // Too old to count.
    ..._ticket(9, DateTime(2024, 6, 1, 10), 500),
  ]);

  test('the last twelve months against the twelve before', () {
    final profile = yearProfile(orders, const {}, now: now);
    expect(profile.total, 115);
    expect(profile.visits, 6);
    expect((profile.previousTotal, profile.previousVisits), (80, 2));
    expect(profile.totalChange, closeTo(115 / 80 - 1, 1e-9));
    expect(profile.visitsChange, 2);
  });

  test('the three categories most spent on', () {
    final profile = yearProfile(orders, const {}, now: now);
    expect(profile.topCategories.map((c) => (c.label, c.amount)), [
      ('Fruits et légumes', 40.0),
      ('Épicerie', 30.0),
      ('Crèmerie', 20.0),
    ]);
    expect(profile.topCategories.first.share, closeTo(40 / 115, 1e-9));
  });

  test('the three weekday and part-of-day pairs with the most visits', () {
    final profile = yearProfile(orders, const {}, now: now);
    expect(profile.topSlots.map((s) => (s.weekday, s.slot, s.visits)), [
      (DateTime.saturday, DaySlot.morning, 3),
      (DateTime.tuesday, DaySlot.noon, 2),
      (DateTime.saturday, DaySlot.evening, 1),
    ]);
  });

  test('without a previous year there is no change', () {
    final profile = yearProfile(ordersOf(_ticket(1, saturdayMorning, 10)), const {}, now: now);
    expect((profile.totalChange, profile.visitsChange), (null, null));
  });

  test('parts of the day', () {
    expect(DaySlot.of(DateTime(2026, 1, 1, 11, 59)), DaySlot.morning);
    expect(DaySlot.of(DateTime(2026, 1, 1, 12)), DaySlot.noon);
    expect(DaySlot.of(DateTime(2026, 1, 1, 14)), DaySlot.afternoon);
    expect(DaySlot.of(DateTime(2026, 1, 1, 18)), DaySlot.evening);
  });
}
