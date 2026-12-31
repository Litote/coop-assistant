import 'package:coop_assistant/data/local/app_database.dart';
import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/data/repositories/product_repository.dart';
import 'package:coop_assistant/data/repositories/purchase_repository.dart';
import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements CoopApi {}

const _session = Session(
  server: CoopServer(name: 'Coop', baseUrl: 'https://coop.example', apiBase: '/coop_app/v1', features: []),
  token: 'tok',
);

Product _product(int id, String name, {double price = 4.5}) => Product(
  id: id,
  name: name,
  barcode: '376$id',
  category: 'Épicerie',
  uom: 'Units',
  priceIncl: price,
  hasImage: id == 2,
);

void main() {
  late AppDatabase db;
  late _MockApi api;
  late ProductRepository repository;
  var now = DateTime(2026, 11, 1, 9);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    api = _MockApi();
    now = DateTime(2026, 11, 1, 9);
    repository = ProductRepository(db, api, now: () => now);
  });

  tearDown(() => db.close());

  void answer(
    String? cursor, {
    List<Product> products = const [],
    List<int> removed = const [],
    String? next,
    bool more = false,
  }) => when(
    () => api.products(_session, cursor: cursor),
  ).thenAnswer((_) async => ProductPage(products: products, removedIds: removed, nextCursor: next, hasMore: more));

  Future<List<(DateTime, double)>> prices(int productId) async => [
    for (final price in await repository.watchCataloguePrices(productId).first) (price.recordedAt, price.price),
  ];

  test('sync follows the pages and lists the catalogue by name', () async {
    answer(null, products: [_product(1, 'pâtes'), _product(2, 'Café')], next: 'c1', more: true);
    answer('c1', products: [_product(3, 'Œufs')], next: 'c2');

    await repository.sync(_session);

    final products = await repository.watchProducts().first;
    expect(products.map((product) => product.name), ['Café', 'pâtes', 'Œufs']);
    expect(products.map((product) => product.hasImage), [true, false, false]);
    final coffee = products.first;
    expect(
      (coffee.id, coffee.barcode, coffee.category, coffee.uom, coffee.priceIncl),
      (2, '3762', 'Épicerie', 'Units', 4.5),
    );
  });

  test('the next sync resumes from the cursor, updates and removes products', () async {
    answer(null, products: [_product(1, 'Café'), _product(2, 'Pâtes')], next: 'c1');
    await repository.sync(_session);
    answer('c1', products: [_product(1, 'Café moulu')], removed: [2, 99], next: 'c2');

    await repository.sync(_session);

    expect((await repository.watchProducts().first).map((product) => product.name), ['Café moulu']);
    expect((await repository.watchProduct(1).first)?.name, 'Café moulu');
    expect(await repository.watchProduct(2).first, isNull);
  });

  test('syncs asked for together are one, and a failure does not prevent the next', () async {
    answer(null, products: [_product(1, 'Café')], next: 'c1');
    answer('c1', next: 'c1');

    await Future.wait([repository.sync(_session), repository.sync(_session)]);
    verify(() => api.products(_session, cursor: null)).called(1);
    verifyNever(() => api.products(_session, cursor: 'c1'));

    when(() => api.products(_session, cursor: 'c1')).thenThrow(const CoopApiException(CoopApiException.network));
    await expectLater(repository.sync(_session), throwsA(isA<CoopApiException>()));
    answer('c1', products: [_product(2, 'Pâtes')], next: 'c2');
    await repository.sync(_session);
    expect(await repository.watchProducts().first, hasLength(2));
  });

  test('a price point is recorded on first sight and on each price change only', () async {
    answer(null, products: [_product(1, 'Café')], next: 'c1');
    await repository.sync(_session);

    now = DateTime(2026, 11, 8, 9);
    answer('c1', products: [_product(1, 'Café renommé')], next: 'c2');
    await repository.sync(_session);

    now = DateTime(2026, 11, 15, 9);
    answer('c2', products: [_product(1, 'Café renommé', price: 4.9)], next: 'c3');
    await repository.sync(_session);

    expect(await prices(1), [(DateTime(2026, 11, 1, 9), 4.5), (DateTime(2026, 11, 15, 9), 4.9)]);
  });

  test('labels, weight, volume, last sale and stock are kept', () async {
    final milk = Product(
      id: 1,
      name: 'Lait',
      category: 'Frais',
      uom: 'Units',
      priceIncl: 1.25,
      labels: const {ProductLabel.organic, ProductLabel.local},
      weight: 1.03,
      volume: 1,
      created: DateTime(2024, 2, 28),
      lastSale: DateTime(2026, 11, 28),
      stock: 12.5,
    );
    answer(null, products: [milk, _product(2, 'Café')], next: 'c1');
    await repository.sync(_session);

    final [coffee, stored] = await repository.watchProducts().first;
    expect(stored.labels, milk.labels);
    expect((stored.weight, stored.volume), (1.03, 1.0));
    expect(coffee.labels, isEmpty);
    expect((coffee.weight, coffee.volume), (null, null));
    expect((stored.created, coffee.created), (DateTime(2024, 2, 28), null));
    expect((stored.lastSale, stored.stock), (DateTime(2026, 11, 28), 12.5));
    expect((coffee.lastSale, coffee.stock), (null, null));
  });

  test('a sync from scratch drops the products it no longer lists', () async {
    answer(null, products: [_product(1, 'Café'), _product(2, 'Pâtes')], next: 'c1');
    await repository.sync(_session);
    await db.delete(db.syncCursors).go();
    answer(null, products: [_product(1, 'Café')], next: 'c2', more: true);
    answer('c2', products: [_product(3, 'Thé')], next: 'c3');

    await repository.sync(_session);

    expect((await repository.watchProducts().first).map((product) => product.id), [1, 3]);
  });

  test('a sync from scratch that was interrupted still drops them once resumed', () async {
    answer(null, products: [_product(1, 'Café'), _product(2, 'Pâtes')], next: 'c1');
    await repository.sync(_session);
    await db.delete(db.syncCursors).go();
    answer(null, products: [_product(1, 'Café')], next: 'c2', more: true);
    when(() => api.products(_session, cursor: 'c2')).thenThrow(const CoopApiException(CoopApiException.network));
    await expectLater(repository.sync(_session), throwsA(isA<CoopApiException>()));
    expect((await repository.watchProducts().first).map((product) => product.id), [1, 2]);

    answer('c2', products: [_product(3, 'Thé')], next: 'c3');
    await repository.sync(_session);

    expect((await repository.watchProducts().first).map((product) => product.id), [1, 3]);
  });

  test('clear drops the catalogue and its cursor, not the purchases cursor', () async {
    answer(null, products: [_product(1, 'Café')], next: 'c1');
    await repository.sync(_session);
    when(
      () => api.purchases(_session),
    ).thenAnswer((_) async => const PurchasePage(lines: [], nextCursor: 'p1', hasMore: false));
    when(
      () => api.purchases(_session, cursor: 'p1'),
    ).thenAnswer((_) async => const PurchasePage(lines: [], nextCursor: 'p1', hasMore: false));
    final purchases = PurchaseRepository(db, api);
    await purchases.sync(_session);

    await repository.clear();

    expect(await repository.watchProducts().first, isEmpty);
    expect(await prices(1), isEmpty);
    await repository.sync(_session);
    verify(() => api.products(_session)).called(2);
    await purchases.sync(_session);
    verify(() => api.purchases(_session, cursor: 'p1')).called(1);
  });

  test('a database created by the first version is upgraded in place', () async {
    final file = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute('CREATE TABLE sync_cursors (feed TEXT NOT NULL PRIMARY KEY, cursor TEXT NOT NULL)')
        ..execute(
          'CREATE TABLE purchase_lines (id INTEGER NOT NULL PRIMARY KEY, order_id INTEGER NOT NULL, '
          'date INTEGER NOT NULL, product_id INTEGER NOT NULL, product_name TEXT NOT NULL, barcode TEXT, '
          'uom TEXT NOT NULL, qty REAL NOT NULL, total_incl REAL NOT NULL)',
        )
        ..execute("INSERT INTO sync_cursors VALUES ('purchases', 'p1')")
        ..execute('PRAGMA user_version = 1'),
    );
    final upgraded = AppDatabase(file);
    addTearDown(upgraded.close);
    final upgradedRepository = ProductRepository(upgraded, api);
    answer(null, products: [_product(1, 'Café')], next: 'c1');

    await upgradedRepository.sync(_session);

    expect(await upgradedRepository.watchProducts().first, hasLength(1));
    // Version 4 fetches the purchases again (they gained fields): only the catalogue's cursor is left.
    expect((await upgraded.select(upgraded.syncCursors).get()).map((row) => row.feed), ['products']);
  });

  test('version 6 keeps the catalogue and fetches both feeds again for the labels', () async {
    final file = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute('CREATE TABLE sync_cursors (feed TEXT NOT NULL PRIMARY KEY, cursor TEXT NOT NULL)')
        ..execute(
          'CREATE TABLE purchase_lines (id INTEGER NOT NULL PRIMARY KEY, order_id INTEGER NOT NULL, '
          'date INTEGER NOT NULL, product_id INTEGER NOT NULL, product_name TEXT NOT NULL, barcode TEXT, '
          'uom TEXT NOT NULL, qty REAL NOT NULL, total_incl REAL NOT NULL, order_ref TEXT, buyer TEXT, category TEXT)',
        )
        ..execute(
          'CREATE TABLE products (id INTEGER NOT NULL PRIMARY KEY, name TEXT NOT NULL, barcode TEXT, '
          'category TEXT NOT NULL, uom TEXT NOT NULL, price_incl REAL NOT NULL, has_image INTEGER NOT NULL DEFAULT 0)',
        )
        ..execute("INSERT INTO products VALUES (1, 'Café', NULL, 'Épicerie', 'Units', 4.5, 0)")
        ..execute("INSERT INTO purchase_lines VALUES (1, 1, 0, 1, 'Café', NULL, 'Units', 1, 4.5, NULL, NULL, NULL)")
        ..execute("INSERT INTO sync_cursors VALUES ('purchases', 'p1'), ('products', 'c1')")
        ..execute('PRAGMA user_version = 5'),
    );
    final upgraded = AppDatabase(file);
    addTearDown(upgraded.close);

    final product = (await ProductRepository(upgraded, api).watchProducts().first).single;
    expect((product.name, product.weight), ('Café', null));
    expect(product.labels, isEmpty);
    expect((await PurchaseRepository(upgraded, api).watchLines().first).single.labels, isNull);
    expect(await upgraded.select(upgraded.syncCursors).get(), isEmpty);
  });

  test('version 7 keeps the catalogue and fetches it again for the last sale and the stock', () async {
    final file = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute('CREATE TABLE sync_cursors (feed TEXT NOT NULL PRIMARY KEY, cursor TEXT NOT NULL)')
        ..execute(
          'CREATE TABLE products (id INTEGER NOT NULL PRIMARY KEY, name TEXT NOT NULL, barcode TEXT, '
          'category TEXT NOT NULL, uom TEXT NOT NULL, price_incl REAL NOT NULL, has_image INTEGER NOT NULL DEFAULT 0, '
          "labels TEXT NOT NULL DEFAULT '', weight REAL, volume REAL, stale INTEGER NOT NULL DEFAULT 0)",
        )
        ..execute(
          "INSERT INTO products (id, name, category, uom, price_incl) VALUES (1, 'Café', 'Épicerie', 'Units', 4.5)",
        )
        ..execute("INSERT INTO sync_cursors VALUES ('purchases', 'p1'), ('products', 'c1')")
        ..execute('PRAGMA user_version = 6'),
    );
    final upgraded = AppDatabase(file);
    addTearDown(upgraded.close);

    final product = (await ProductRepository(upgraded, api).watchProducts().first).single;
    expect((product.name, product.lastSale, product.stock), ('Café', null, null));
    expect((await upgraded.select(upgraded.syncCursors).get()).map((row) => row.feed), ['purchases']);
  });
}
