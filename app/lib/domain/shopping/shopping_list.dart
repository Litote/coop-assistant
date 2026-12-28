import 'package:coop_assistant/domain/catalogue/product_search.dart';
import 'package:coop_assistant/domain/model/product.dart';

/// One line of the member's shopping list.
class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.label,
    required this.quantity,
    required this.checked,
    this.productId,
  });

  final int id;

  /// Catalogue product the line is about; `null` for a free-text line.
  final int? productId;

  /// Product name when the line was added, or the text the member typed.
  final String label;
  final double quantity;

  /// Already in the basket.
  final bool checked;
}

/// A shopping list line with what the catalogue currently says about it.
class ShoppingEntry {
  const ShoppingEntry({
    required this.item,
    required this.label,
    required this.uom,
    this.category = otherCategory,
    this.unitPrice,
  });

  final ShoppingItem item;

  /// Current catalogue name, else the name kept on the line.
  final String label;

  /// Unit of measure label; empty for a free-text line.
  final String uom;

  /// Current catalogue category; [otherCategory] for a free-text line or a
  /// product no longer in the catalogue.
  final String category;

  /// Current catalogue price of one unit; `null` when unknown (free-text
  /// line, product no longer in the catalogue).
  final double? unitPrice;

  double? get total => unitPrice == null ? null : unitPrice! * item.quantity;

  /// How much one tap on "more" or "less" changes the quantity.
  double get step => quantityStep(uom);
}

/// The lines to buy of one category.
class ShoppingGroup {
  const ShoppingGroup({required this.category, required this.entries});

  final String category;

  /// In the order they were added.
  final List<ShoppingEntry> entries;
}

class ShoppingListView {
  const ShoppingListView({required this.toBuy, required this.inBasket});

  static const empty = ShoppingListView(toBuy: [], inBasket: []);

  /// Lines still to pick, in the order they were added.
  final List<ShoppingEntry> toBuy;

  /// Lines already checked.
  final List<ShoppingEntry> inBasket;

  /// [toBuy] by category, in alphabetical order whatever the case and accents,
  /// [otherCategory] last.
  List<ShoppingGroup> get toBuyByCategory {
    final byCategory = <String, List<ShoppingEntry>>{};
    for (final entry in toBuy) {
      byCategory.putIfAbsent(entry.category, () => []).add(entry);
    }
    return [
      for (final MapEntry(key: category, value: entries) in byCategory.entries)
        ShoppingGroup(category: category, entries: entries),
    ]..sort((a, b) {
      if (a.category == otherCategory || b.category == otherCategory) {
        return (a.category == otherCategory ? 1 : 0) - (b.category == otherCategory ? 1 : 0);
      }
      return foldForSearch(a.category).compareTo(foldForSearch(b.category));
    });
  }

  Iterable<ShoppingEntry> get _all => toBuy.followedBy(inBasket);

  bool get isEmpty => toBuy.isEmpty && inBasket.isEmpty;

  /// Sum of the lines whose price is known, at today's catalogue prices.
  double get estimatedTotal => _all.fold(0, (sum, entry) => sum + (entry.total ?? 0));

  /// Lines left out of [estimatedTotal].
  int get unpricedCount => _all.where((entry) => entry.unitPrice == null).length;
}

/// Whether [uom] is Odoo's default unit, counted in whole pieces, however a
/// cooperative named or translated it: "Units", "Unit(s)", "Unité",
/// "unité", "Unite" (without its accent), "unité2" (a duplicate)…
bool isPieceUnit(String uom) {
  final plain = uom.toLowerCase().replaceAll('é', 'e').replaceAll('(s)', '').replaceAll(RegExp(r'[\s\d]+$'), '').trim();
  return const {'', 'unit', 'units', 'unite', 'unites'}.contains(plain);
}

/// Pieces go one by one; anything measured (kg, L…) by tenths.
double quantityStep(String uom) => isPieceUnit(uom) ? 1 : 0.1;

/// A server that knows no category for a product leaves it blank.
String _categoryOf(Product? product) => switch (product?.category.trim()) {
  null || '' => otherCategory,
  final category => category,
};

/// The list as shown: lines to buy first, each with the catalogue's current
/// name and price.
ShoppingListView shoppingListView(Iterable<ShoppingItem> items, Iterable<Product> catalogue) {
  final products = {for (final product in catalogue) product.id: product};
  final entries = [
    for (final item in items)
      ShoppingEntry(
        item: item,
        label: products[item.productId]?.name ?? item.label,
        uom: products[item.productId]?.uom ?? '',
        category: _categoryOf(products[item.productId]),
        unitPrice: products[item.productId]?.priceIncl,
      ),
  ];
  return ShoppingListView(
    toBuy: [
      for (final entry in entries)
        if (!entry.item.checked) entry,
    ],
    inBasket: [
      for (final entry in entries)
        if (entry.item.checked) entry,
    ],
  );
}

/// Quantity to put on the list for a product usually bought by [usual]:
/// whole pieces, or the measured quantity to the nearest step.
double suggestedQuantity(double usual, String uom) {
  final step = quantityStep(uom);
  final rounded = step == 1 ? usual.ceilToDouble() : (usual / step).round() * step;
  return rounded < step ? step : double.parse(rounded.toStringAsFixed(2));
}

/// [quantity] moved by one step up or down, never below one step.
double steppedQuantity(double quantity, String uom, {required bool up}) {
  final step = quantityStep(uom);
  final next = quantity + (up ? step : -step);
  return next < step ? step : double.parse(next.toStringAsFixed(2));
}
