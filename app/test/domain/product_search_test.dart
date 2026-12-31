import 'package:coop_assistant/domain/catalogue/product_search.dart';
import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:flutter_test/flutter_test.dart';

Product _product(int id, String name, {String category = 'Épicerie', String? barcode}) =>
    Product(id: id, name: name, category: category, uom: 'Units', priceIncl: 1, barcode: barcode);

final _products = [
  _product(1, 'Café moulu 250g', barcode: '3760000000017'),
  _product(2, 'Pâtes complètes 500g'),
  _product(3, 'Œufs x6', category: 'Frais'),
  _product(4, 'Café en grains 1kg'),
];

List<int> _ids(List<Product> products) => [for (final product in products) product.id];

void main() {
  test('an empty query lists everything', () {
    expect(_ids(searchProducts(_products)), [1, 2, 3, 4]);
    expect(_ids(searchProducts(_products, query: '   ')), [1, 2, 3, 4]);
  });

  test('case and accents are ignored', () {
    expect(_ids(searchProducts(_products, query: 'cafe')), [1, 4]);
    expect(_ids(searchProducts(_products, query: 'PATES')), [2]);
    expect(_ids(searchProducts(_products, query: 'oeufs')), [3]);
  });

  test('every word must match, in any order', () {
    expect(_ids(searchProducts(_products, query: 'grains café')), [4]);
    expect(searchProducts(_products, query: 'café thé'), isEmpty);
  });

  test('a full barcode finds its product', () {
    expect(_ids(searchProducts(_products, query: '3760000000017')), [1]);
    expect(searchProducts(_products, query: '376000'), isEmpty);
  });

  test('labels narrow the search: a product must have them all', () {
    Product labelled(int id, Set<ProductLabel> labels) =>
        Product(id: id, name: 'Produit $id', category: 'Frais', uom: 'Units', priceIncl: 1, labels: labels);
    final products = [
      labelled(1, const {}),
      labelled(2, const {ProductLabel.organic}),
      labelled(3, const {ProductLabel.organic, ProductLabel.local}),
    ];
    expect(_ids(searchProducts(products, labels: {ProductLabel.organic})), [2, 3]);
    expect(_ids(searchProducts(products, labels: {ProductLabel.organic, ProductLabel.local})), [3]);
  });

  test('unsold since a day: created before it, and last sold before it or never', () {
    Product sold(int id, DateTime? lastSale, {DateTime? created}) => Product(
      id: id,
      name: 'Produit $id',
      category: 'Frais',
      uom: 'Units',
      priceIncl: 1,
      created: created,
      lastSale: lastSale,
    );
    final products = [
      sold(1, DateTime(2026, 8, 31)),
      sold(2, DateTime(2026, 9)),
      sold(3, DateTime(2026, 11, 28)),
      sold(4, null),
      sold(5, null, created: DateTime(2026, 8, 31)),
      sold(6, null, created: DateTime(2026, 9)),
    ];
    expect(_ids(searchProducts(products, unsoldSince: DateTime(2026, 9))), [1, 4, 5]);
    expect(_ids(searchProducts(products)), [1, 2, 3, 4, 5, 6]);
  });

  test('the category narrows the search', () {
    expect(_ids(searchProducts(_products, category: 'Frais')), [3]);
    expect(searchProducts(_products, query: 'café', category: 'Frais'), isEmpty);
  });
}
