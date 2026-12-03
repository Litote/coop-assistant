import 'dart:async';

import 'package:coop_assistant/data/repositories/product_repository.dart';
import 'package:coop_assistant/data/repositories/purchase_repository.dart';
import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/domain/orders/orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersState {
  const OrdersState({this.orders = const [], this.ranks = const {}, this.loaded = false});

  /// Most recent first.
  final List<Order> orders;

  /// The household's rank by month (first day), when the server ranks.
  final Map<DateTime, MonthRank> ranks;
  final bool loaded;
}

/// The member's past tickets, rebuilt from the cached purchase history (synced
/// by the "buy again" screen), with the household's monthly ranks when
/// [loadRanking] is given (the server has the feature).
class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({required PurchaseRepository purchases, Future<Ranking?> Function()? loadRanking})
    : _loadRanking = loadRanking,
      super(const OrdersState()) {
    _subscription = purchases.watchLines().listen((lines) {
      if (!isClosed) {
        emit(OrdersState(orders: ordersOf(lines), ranks: state.ranks, loaded: true));
        unawaited(_rank());
      }
    });
  }

  /// Gives `null` while the server does not (or is not yet known to) rank.
  final Future<Ranking?> Function()? _loadRanking;
  late final StreamSubscription<List<PurchaseLine>> _subscription;
  bool _ranked = false;
  bool _ranking = false;

  /// Once per session, as soon as the history is there. A bonus: a failure
  /// (offline, history not enabled yet) is retried on the next sync, silently.
  Future<void> _rank() async {
    final load = _loadRanking;
    if (load == null || _ranked || _ranking || state.orders.isEmpty) {
      return;
    }
    _ranking = true;
    try {
      final ranking = await load();
      if (ranking == null) {
        return;
      }
      _ranked = true;
      if (!isClosed) {
        emit(
          OrdersState(
            orders: state.orders,
            ranks: {for (final rank in ranking.months) rank.month: rank},
            loaded: state.loaded,
          ),
        );
      }
    } on Exception {
      // Shown without ranks.
    } finally {
      _ranking = false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

class OrderState {
  const OrderState({this.order, this.productsWithImage = const {}, this.loaded = false});

  /// `null` once loaded if the ticket is not (or no longer) cached.
  final Order? order;
  final Set<int> productsWithImage;
  final bool loaded;
}

/// One past ticket, with which of its products have a picture.
class OrderCubit extends Cubit<OrderState> {
  OrderCubit({required int orderId, required PurchaseRepository purchases, required ProductRepository products})
    : super(const OrderState()) {
    _subscriptions = [
      purchases.watchLinesOfOrder(orderId).listen((lines) {
        _order = ordersOf(lines).firstOrNull;
        _linesLoaded = true;
        _publish();
      }),
      products.watchProducts().listen((catalogue) {
        _withImage = {
          for (final product in catalogue)
            if (product.hasImage) product.id,
        };
        _publish();
      }),
    ];
  }

  late final List<StreamSubscription<Object?>> _subscriptions;
  Order? _order;
  Set<int> _withImage = const {};
  bool _linesLoaded = false;

  void _publish() {
    if (!isClosed) {
      emit(OrderState(order: _order, productsWithImage: _withImage, loaded: _linesLoaded));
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
