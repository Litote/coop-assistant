import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/shopping/shopping_list.dart';

/// What a kilogram or a litre of a product costs.
typedef ReferencePrice = ({double price, String unit});

/// The price per litre, else per kilogram, of a [product] sold by the piece;
/// `null` when its size is unknown or when its price already is per measure.
/// The litre comes first: what has both is a liquid or an ice cream.
ReferencePrice? referencePrice(Product product) {
  if (!isPieceUnit(product.uom)) {
    return null;
  }
  return switch ((product.volume, product.weight)) {
    (final volume?, _) when volume > 0 => (price: product.priceIncl / volume, unit: 'L'),
    (_, final weight?) when weight > 0 => (price: product.priceIncl / weight, unit: 'kg'),
    _ => null,
  };
}
