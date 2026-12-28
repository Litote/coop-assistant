import 'dart:async';

import 'package:coop_assistant/data/repositories/product_repository.dart';
import 'package:coop_assistant/data/repositories/purchase_repository.dart';
import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/domain/orders/orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Whether the statistics list the categories or the products.
enum StatsBreakdown { categories, products }

class MonthStatsState {
  const MonthStatsState({
    required this.month,
    this.category,
    this.orders = const [],
    this.categoryOf = const {},
    this.labelsOf = const {},
    this.productsWithImage = const {},
    this.breakdown = StatsBreakdown.categories,
    this.loaded = false,
  });

  /// First day of the month shown.
  final DateTime month;

  /// The category the statistics are restricted to; `null` for all purchases.
  final String? category;

  /// Most recent first.
  final List<Order> orders;
  final Map<int, String> categoryOf;
  final Map<int, Set<ProductLabel>> labelsOf;
  final Set<int> productsWithImage;
  final StatsBreakdown breakdown;
  final bool loaded;

  /// The tickets counted: all of them, or their lines of [category].
  List<Order> get _scoped => switch (category) {
    final category? => ordersInCategory(orders, category, categoryOf),
    null => orders,
  };

  MonthStats get stats => monthStats(_scoped, month, categoryOf, labelsOf: labelsOf);

  /// Whether the cooperative labels its products (an older server says nothing of it).
  bool get hasLabels =>
      labelsOf.values.any((labels) => labels.isNotEmpty) ||
      orders.any((order) => order.lines.any((line) => line.labels?.isNotEmpty ?? false));

  /// For a category: its part of everything spent in the month.
  double? get shareOfMonth {
    if (category == null) {
      return null;
    }
    final all = monthStats(orders, month, categoryOf).total;
    return all > 0 ? stats.total / all : 0;
  }

  /// Every product bought, over the whole history: of [category] when set.
  List<ProductPurchases> get allProducts => productPurchases(_scoped);

  /// Each month from the first ticket to the last, oldest first.
  List<({DateTime month, double total})> get totals => monthlyTotals(_scoped);

  bool get hasPrevious => totals.isNotEmpty && month.isAfter(totals.first.month);
  bool get hasNext => totals.isNotEmpty && month.isBefore(totals.last.month);

  MonthStatsState copyWith({
    DateTime? month,
    List<Order>? orders,
    Map<int, String>? categoryOf,
    Map<int, Set<ProductLabel>>? labelsOf,
    Set<int>? productsWithImage,
    StatsBreakdown? breakdown,
    bool? loaded,
  }) => MonthStatsState(
    month: month ?? this.month,
    category: category,
    orders: orders ?? this.orders,
    categoryOf: categoryOf ?? this.categoryOf,
    labelsOf: labelsOf ?? this.labelsOf,
    productsWithImage: productsWithImage ?? this.productsWithImage,
    breakdown: breakdown ?? this.breakdown,
    loaded: loaded ?? this.loaded,
  );
}

/// A month of the member's spending, from the cached purchase history and the
/// catalogue's categories.
class MonthStatsCubit extends Cubit<MonthStatsState> {
  MonthStatsCubit({
    required DateTime month,
    required PurchaseRepository purchases,
    required ProductRepository products,
    String? category,
  }) : super(MonthStatsState(month: DateTime(month.year, month.month), category: category)) {
    _subscriptions = [purchases.watchLines().listen(_showPurchases), products.watchProducts().listen(_showCatalogue)];
  }

  late final List<StreamSubscription<Object?>> _subscriptions;

  void _showPurchases(List<PurchaseLine> lines) {
    if (!isClosed) {
      emit(state.copyWith(orders: ordersOf(lines), loaded: true));
    }
  }

  void _showCatalogue(List<Product> catalogue) {
    if (!isClosed) {
      emit(
        state.copyWith(
          categoryOf: {for (final product in catalogue) product.id: product.category},
          labelsOf: {for (final product in catalogue) product.id: product.labels},
          productsWithImage: {
            for (final product in catalogue)
              if (product.hasImage) product.id,
          },
        ),
      );
    }
  }

  void showMonth(DateTime month) => emit(state.copyWith(month: DateTime(month.year, month.month)));

  void previousMonth() => showMonth(DateTime(state.month.year, state.month.month - 1));

  void nextMonth() => showMonth(DateTime(state.month.year, state.month.month + 1));

  void showBreakdown(StatsBreakdown breakdown) => emit(state.copyWith(breakdown: breakdown));

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
