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

  test('a day says its year only when it is not this year', () {
    final now = DateTime(2026, 12, 2);
    expect(dayLabel(DateTime(2026, 11, 2), now: now), '2 nov.');
    expect(dayLabel(DateTime(2024, 11, 2), now: now), '2 nov. 2024');
  });

  test('the server-only errors have their own message', () {
    expect(errorMessage('NOT_A_MEMBER'), contains('coopérateurs'));
    expect(errorMessage('SERVICE_UNAVAILABLE'), contains('mise à jour'));
  });

  test('an unknown error shows its code', () {
    expect(errorMessage('SOMETHING_NEW'), contains('SOMETHING_NEW'));
  });
}
