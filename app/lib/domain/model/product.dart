import 'package:coop_assistant/domain/model/product_label.dart';

/// Where what has no known category goes, such as a product no longer in the catalogue.
const otherCategory = 'Autres';

/// A product of the cooperative's shop catalogue.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.uom,
    required this.priceIncl,
    this.barcode,
    this.hasImage = false,
    this.labels = const {},
    this.weight,
    this.volume,
    this.created,
    this.lastSale,
    this.stock,
  });

  final int id;
  final String name;
  final String? barcode;
  final String category;

  /// Unit of measure label ("Units", "kg"…).
  final String uom;

  /// Current public price of one unit, taxes included.
  final double priceIncl;

  /// Whether the cooperative published a picture of the product.
  final bool hasImage;

  /// Empty from an older server.
  final Set<ProductLabel> labels;

  /// Of one unit, in kilograms; `null` when unknown.
  final double? weight;

  /// Of one unit, in litres; `null` when unknown.
  final double? volume;

  /// Day it was created in Odoo; `null` from an older server.
  final DateTime? created;

  /// Day the shop last sold it, to anyone; `null` when it never did or from an older server.
  final DateTime? lastSale;

  /// Quantity on hand, as Odoo counts it: it may be negative. `null` when unknown.
  final double? stock;
}

/// A catalogue price observed by this device during a sync.
class CataloguePrice {
  const CataloguePrice({required this.recordedAt, required this.price});

  final DateTime recordedAt;
  final double price;
}
