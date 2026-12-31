import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:coop_assistant/domain/shifts/member_shifts.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  test('a piece unit is never written out, even untranslated or without its accent', () {
    expect(quantityLabel(2, 'Unite'), '2');
    expect(unitPriceLabel(4.9, 'Unite'), isNot(contains('Unite')));
    expect(quantityLabel(0.75, 'kg'), '0,75 kg');
  });

  test('a stock that rounds to zero is zero, not a negative one', () {
    for (final stock in [-0.004, -1e-12, -0.0, 0.0, 0.004]) {
      expect(isNegativeStock(stock), isFalse, reason: '$stock');
      expect(stockLabel(stock, 'kg'), 'Stock estimé : 0 kg', reason: '$stock');
    }
    expect(stockLabel(-0.006, 'kg'), 'Stock estimé : indisponible');
    expect(negativeStockLabel(-0.006, 'kg'), 'Stock actuellement estimé à -0,01 kg');
    expect(stockLabel(0.49, 'kg'), 'Stock estimé : 0,49 kg');
  });

  test('the description copied leaves out what is unknown', () {
    final milk = Product(
      id: 1,
      name: 'Pack de lait',
      category: 'Frais',
      uom: 'Units',
      priceIncl: 10.78,
      barcode: '376',
      labels: const {ProductLabel.organic},
      volume: 6,
      lastSale: DateTime(2026, 11, 27),
      stock: 6,
    );
    expect(productDescription(milk).split('\n'), [
      'Pack de lait',
      '${unitPriceLabel(10.78, 'Units')} · ${referencePriceLabel((price: 10.78 / 6, unit: 'L'))}',
      'Bio',
      'Frais',
      'Code-barres 376',
      'Dernière vente en magasin le 27 nov. 2026',
      'Stock estimé : 6',
    ]);
    const soap = Product(id: 2, name: 'Savon', category: 'Entretien', uom: 'Units', priceIncl: 2.7);
    expect(productDescription(soap).split('\n'), ['Savon', unitPriceLabel(2.7, 'Units'), 'Entretien']);
  });

  test('a day says its year only when it is not this year', () {
    final now = DateTime(2026, 12, 2);
    expect(dayLabel(DateTime(2026, 11, 2), now: now), '2 nov.');
    expect(dayLabel(DateTime(2024, 11, 2), now: now), '2 nov. 2024');
  });

  test('a change says its sign and its month, with the year when it is another one', () {
    expect(changeLabel(0.12, DateTime(2026, 10)), matches(r'^\+12\s% par rapport à octobre$'));
    expect(yearChangeLabel(-0.05, DateTime(2025, 11)), matches(r'^−5\s% par rapport à novembre 2025$'));
  });

  test('the server-only errors have their own message', () {
    expect(errorMessage('NOT_A_MEMBER'), contains('coopérateurs'));
    expect(errorMessage('SERVICE_UNAVAILABLE'), contains('mise à jour'));
  });

  test('points always say their sign', () {
    expect([pointsLabel(2), pointsLabel(0), pointsLabel(-1)], ['+2', '0', '−1']);
    expect([countLabel(2), countLabel(0.5)], ['2', '0,5']);
  });

  test('every shift status has its own words, and the deadline when there is one', () {
    expect({for (final status in ShiftStatus.values) shiftStatusLabel(status)}, hasLength(ShiftStatus.values.length));
    expect(shiftStatusDetail(ShiftStatus.upToDate, null), isNull);
    expect(shiftStatusDetail(ShiftStatus.alert, DateTime(2027, 1, 12)), 'À rattraper avant le 12 janvier 2027.');
    expect(shiftStatusDetail(ShiftStatus.delay, null), contains('Rattrapez'));
    expect(shiftStatusDetail(ShiftStatus.suspended, null), contains('bureau des membres'));
  });

  test('an unknown error shows its code', () {
    expect(errorMessage('SOMETHING_NEW'), contains('SOMETHING_NEW'));
  });

  test('a shift is named after its week and its kind', () {
    expect(shiftNameLabel('CSam-07h00 LIVR'), 'Semaine C · Livraison');
    expect(shiftNameLabel('BMer-10h00 FROM'), 'Semaine B · Fromage');
    expect(shiftNameLabel('BMer-10h00 VRAC'), 'Semaine B · Vrac');
    expect(shiftNameLabel('DJeu-10h00 NOEL'), 'Semaine D · Noël');
    expect(shiftNameLabel('DDim-10h00 INVE'), 'Semaine D · Inventaire');
    expect(shiftNameLabel('DDim-10h00 AUTRE'), 'Semaine D · AUTRE');
    expect(shiftNameLabel('CLun-14h15'), 'Semaine C');
    expect(shiftNameLabel('AMar-9h30 Caisse'), 'Semaine A · Caisse');
  });

  test('a shift named in another form keeps its name', () {
    for (final name in ['Inventaire', 'BSam-extra', 'Sam-07h00', '']) {
      expect(shiftNameLabel(name), name);
    }
  });
}
