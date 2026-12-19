import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/domain/orders/orders.dart';

/// A part of the day, in the device's time.
enum DaySlot {
  morning('matin'),
  noon('midi'),
  afternoon('après-midi'),
  evening('soir');

  const DaySlot(this.label);

  final String label;

  /// Before noon, noon to 2 pm, 2 pm to 6 pm, from 6 pm.
  static DaySlot of(DateTime local) => switch (local.hour) {
    < 12 => morning,
    < 14 => noon,
    < 18 => afternoon,
    _ => evening,
  };
}

/// When the household usually shops: a weekday (1 = Monday) and a part of the day.
typedef ShoppingSlot = ({int weekday, DaySlot slot, int visits});

/// The household's last twelve months, rolling, against the twelve before.
class YearProfile {
  const YearProfile({
    required this.total,
    required this.visits,
    required this.previousTotal,
    required this.previousVisits,
    required this.topCategories,
    required this.topSlots,
  });

  final double total;

  /// Tickets.
  final int visits;
  final double previousTotal;
  final int previousVisits;

  /// The three categories most spent on, the most first.
  final List<SpendingShare> topCategories;

  /// The three weekday and part-of-day pairs with the most visits.
  final List<ShoppingSlot> topSlots;

  bool get isEmpty => visits == 0;

  /// Relative change of the amount spent; `null` without a previous year.
  double? get totalChange => previousTotal > 0 ? total / previousTotal - 1 : null;

  /// Relative change of the number of visits; `null` without a previous year.
  double? get visitsChange => previousVisits > 0 ? visits / previousVisits - 1 : null;
}

/// The profile of [orders] as of [now]: the last twelve months are those since
/// the same day a year before.
YearProfile yearProfile(List<Order> orders, Map<int, String> categoryOf, {required DateTime now}) {
  final yearAgo = DateTime(now.year - 1, now.month, now.day);
  final twoYearsAgo = DateTime(now.year - 2, now.month, now.day);
  final year = [
    for (final order in orders)
      if (!order.date.toLocal().isBefore(yearAgo)) order,
  ];
  final previous = [
    for (final order in orders)
      if (!order.date.toLocal().isBefore(twoYearsAgo) && order.date.toLocal().isBefore(yearAgo)) order,
  ];
  final total = year.fold<double>(0, (sum, order) => sum + order.total);
  final categories = _spendingByCategory(year, categoryOf);
  final slots = _visitsBySlot(year);

  return YearProfile(
    total: total,
    visits: year.length,
    previousTotal: previous.fold<double>(0, (sum, order) => sum + order.total),
    previousVisits: previous.length,
    topCategories: [
      for (final entry in categories.take(3))
        SpendingShare(label: entry.key, amount: entry.value, share: total > 0 ? entry.value / total : 0),
    ],
    topSlots: [
      for (final MapEntry(key: (weekday, slot), value: visits) in slots.take(3))
        (weekday: weekday, slot: slot, visits: visits),
    ],
  );
}

/// What [orders] spent in each category, the largest first (then by name).
List<MapEntry<String, double>> _spendingByCategory(List<Order> orders, Map<int, String> categoryOf) {
  final byCategory = <String, double>{};
  for (final order in orders) {
    for (final line in order.lines) {
      final category = categoryOfLine(line, categoryOf);
      byCategory[category] = (byCategory[category] ?? 0) + line.totalIncl;
    }
  }
  return byCategory.entries.where((entry) => entry.value > 0).toList()
    ..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key));
}

/// The number of [orders] in each (weekday, slot), the most frequent first (then in week order).
List<MapEntry<(int, DaySlot), int>> _visitsBySlot(List<Order> orders) {
  final bySlot = <(int, DaySlot), int>{};
  for (final order in orders) {
    final local = order.date.toLocal();
    final key = (local.weekday, DaySlot.of(local));
    bySlot[key] = (bySlot[key] ?? 0) + 1;
  }
  return bySlot.entries.toList()..sort(_byVisitsThenWeekOrder);
}

int _byVisitsThenWeekOrder(MapEntry<(int, DaySlot), int> a, MapEntry<(int, DaySlot), int> b) {
  if (a.value != b.value) {
    return b.value.compareTo(a.value);
  }
  final (aDay, aSlot) = a.key;
  final (bDay, bSlot) = b.key;
  return aDay != bDay ? aDay.compareTo(bDay) : aSlot.index.compareTo(bSlot.index);
}
