import 'dart:async';

import 'package:coop_assistant/data/repositories/product_repository.dart';
import 'package:coop_assistant/data/repositories/purchase_repository.dart';
import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/domain/orders/orders.dart';
import 'package:coop_assistant/domain/orders/year_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AboutState {
  const AboutState({
    required this.now,
    this.orders = const [],
    this.categoryOf = const {},
    this.yearRank,
    this.loaded = false,
  });

  final DateTime now;
  final List<Order> orders;
  final Map<int, String> categoryOf;

  /// Where the household stood over the last twelve months, when the server ranks.
  final PeriodRank? yearRank;
  final bool loaded;

  YearProfile get profile => yearProfile(orders, categoryOf, now: now);

  AboutState copyWith({List<Order>? orders, Map<int, String>? categoryOf, PeriodRank? yearRank, bool? loaded}) =>
      AboutState(
        now: now,
        orders: orders ?? this.orders,
        categoryOf: categoryOf ?? this.categoryOf,
        yearRank: yearRank ?? this.yearRank,
        loaded: loaded ?? this.loaded,
      );
}

/// The member's household over the last twelve months: from the cached
/// purchase history, and its rank from the server (best effort).
class AboutCubit extends Cubit<AboutState> {
  AboutCubit({
    required PurchaseRepository purchases,
    required ProductRepository products,
    Future<Ranking?> Function()? loadRanking,
    DateTime Function() now = DateTime.now,
  }) : super(AboutState(now: now())) {
    _subscriptions = [
      purchases.watchLines().listen((lines) {
        if (!isClosed) {
          emit(state.copyWith(orders: ordersOf(lines), loaded: true));
        }
      }),
      products.watchProducts().listen((catalogue) {
        if (!isClosed) {
          emit(state.copyWith(categoryOf: {for (final product in catalogue) product.id: product.category}));
        }
      }),
    ];
    if (loadRanking != null) {
      unawaited(_rank(loadRanking));
    }
  }

  late final List<StreamSubscription<Object?>> _subscriptions;

  Future<void> _rank(Future<Ranking?> Function() load) async {
    try {
      final rank = (await load())?.lastYear;
      if (rank != null && !isClosed) {
        emit(state.copyWith(yearRank: rank));
      }
    } on Exception {
      // Shown without the rank.
    }
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
