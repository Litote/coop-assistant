import 'package:coop_assistant/presentation/server/server_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String suggest({String configured = '', bool debug = false, bool web = false}) =>
      suggestedServerAddress(configured: configured, debug: debug, web: web, origin: 'https://served.example');

  test('the address the build was configured with comes first', () {
    for (final debug in [true, false]) {
      for (final web in [true, false]) {
        expect(suggest(configured: 'https://coop.example', debug: debug, web: web), 'https://coop.example');
      }
    }
  });

  test('without a configured address, a release build suggests its origin on the web only', () {
    expect(suggest(web: true), 'https://served.example');
    expect(suggest(), isEmpty);
  });

  test('without a configured address, a debug build suggests the local Odoo', () {
    expect(suggest(debug: true), 'http://localhost:8069');
  });
}
