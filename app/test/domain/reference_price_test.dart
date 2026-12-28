import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/prices/reference_price.dart';
import 'package:flutter_test/flutter_test.dart';

Product _product({String uom = 'Unit(s)', double price = 4.9, double? weight, double? volume}) =>
    Product(id: 1, name: 'Produit', category: 'Épicerie', uom: uom, priceIncl: price, weight: weight, volume: volume);

void main() {
  test('a piece of a known weight or volume has a price per kilogram or litre', () {
    expect(referencePrice(_product(weight: 0.25))!.unit, 'kg');
    expect(referencePrice(_product(weight: 0.25))!.price, closeTo(19.6, 1e-9));
    expect(referencePrice(_product(price: 9, volume: 0.75)), (price: 12.0, unit: 'L'));
  });

  test('the litre comes first when both are known', () {
    expect(referencePrice(_product(price: 9, weight: 0.4, volume: 0.5)), (price: 18.0, unit: 'L'));
  });

  test('none without a size, nor for what is already priced by measure', () {
    expect(referencePrice(_product()), isNull);
    expect(referencePrice(_product(weight: 0, volume: 0)), isNull);
    expect(referencePrice(_product(uom: 'kg', weight: 0.13)), isNull);
  });
}
