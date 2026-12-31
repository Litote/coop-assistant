import 'dart:async';

import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/data/repositories/product_repository.dart';
import 'package:coop_assistant/data/repositories/purchase_repository.dart';
import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/prices/price_history.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductState {
  const ProductState({
    this.product,
    this.purchases = const [],
    this.history = const [],
    this.loaded = false,
    this.searching = false,
    this.errorCode,
  });

  /// The catalogue entry; `null` for a product bought in the past that is no
  /// longer (or not yet) in the cached catalogue.
  final Product? product;

  /// The member's own purchases of the product.
  final List<PurchaseLine> purchases;
  final List<PriceChange> history;
  final bool loaded;

  /// Whether the catalogue is being fetched, to look for a product the cache does not have.
  final bool searching;

  /// Why the catalogue could not be fetched, if it failed.
  final String? errorCode;

  PurchaseLine? get _latestPurchase =>
      purchases.isEmpty ? null : purchases.reduce((a, b) => b.date.isAfter(a.date) ? b : a);

  String? get name => product?.name ?? _latestPurchase?.productName;

  String get uom => product?.uom ?? _latestPurchase?.uom ?? '';

  /// What the member bought each month, oldest first.
  List<MonthlyQuantity> get quantitiesByMonth => monthlyQuantities(purchases);

  /// Day of the last time the member bought the product (returns aside).
  DateTime? get lastPurchase {
    final bought = purchases.where((line) => line.qty > 0).map((line) => line.date);
    return bought.isEmpty ? null : bought.reduce((a, b) => b.isAfter(a) ? b : a);
  }
}

/// One product: its catalogue entry and its price over time, from the cache. The
/// catalogue is fetched when the product is not there: a link may open on a
/// device that has never seen it.
class ProductCubit extends Cubit<ProductState> {
  ProductCubit({
    required int productId,
    required Session session,
    required ProductRepository products,
    required PurchaseRepository purchases,
    required Future<void> Function() onUnauthorized,
  }) : _productId = productId,
       _session = session,
       _products = products,
       _onUnauthorized = onUnauthorized,
       super(const ProductState()) {
    _subscriptions = [
      products.watchProduct(productId).listen((product) {
        final first = !_productLoaded;
        _product = product;
        _productLoaded = true;
        if (first && product == null) {
          unawaited(search());
        } else {
          _publish();
        }
      }),
      purchases.watchLinesOfProduct(productId).listen((lines) {
        _lines = lines;
        _publish();
      }),
      products.watchCataloguePrices(productId).listen((prices) {
        _prices = prices;
        _publish();
      }),
    ];
  }

  final int _productId;
  final Session _session;
  final ProductRepository _products;
  final Future<void> Function() _onUnauthorized;
  late final List<StreamSubscription<Object?>> _subscriptions;
  Product? _product;
  var _productLoaded = false;
  List<PurchaseLine>? _lines;
  List<CataloguePrice>? _prices;
  var _searching = false;
  String? _errorCode;

  /// Fetches the catalogue, to find the product in it.
  Future<void> search() async {
    _searching = true;
    _errorCode = null;
    _publish();
    try {
      await _products.sync(_session);
      // Without waiting for the subscription: the product must not look missing meanwhile.
      _product = await _products.watchProduct(_productId).first;
    } on CoopApiException catch (e) {
      if (e.code == CoopApiException.unauthorized) {
        await _onUnauthorized();
        return;
      }
      _errorCode = e.code;
    }
    _searching = false;
    _publish();
  }

  void _publish() {
    final lines = _lines;
    final prices = _prices;
    if (isClosed || !_productLoaded || lines == null || prices == null) {
      return;
    }
    emit(
      ProductState(
        product: _product,
        purchases: lines,
        history: priceHistory(purchases: lines, cataloguePrices: prices),
        loaded: true,
        searching: _searching,
        errorCode: _errorCode,
      ),
    );
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
