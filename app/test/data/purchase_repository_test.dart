import 'package:coop_assistant/data/local/app_database.dart';
import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/data/repositories/purchase_repository.dart';
import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements CoopApi {}

const _session = Session(
  server: CoopServer(name: 'Coop', baseUrl: 'https://coop.example', apiBase: '/coop_app/v1', features: []),
  token: 'tok',
);

/// Takes out of today's schema what versions 6 and 7 added.
const _withoutLabels = [
  'ALTER TABLE purchase_lines DROP COLUMN labels',
  'ALTER TABLE products DROP COLUMN labels',
  'ALTER TABLE products DROP COLUMN weight',
  'ALTER TABLE products DROP COLUMN volume',
  'ALTER TABLE products DROP COLUMN created',
  'ALTER TABLE products DROP COLUMN last_sale',
  'ALTER TABLE products DROP COLUMN stock',
  'ALTER TABLE products DROP COLUMN stale',
];

PurchaseLine _line(int id, {double qty = 1}) => PurchaseLine(
  id: id,
  orderId: 1,
  date: DateTime.utc(2026, 11, 1, 18),
  productId: 5,
  productName: 'Coffee',
  barcode: '376',
  uom: 'Units',
  qty: qty,
  totalIncl: 4.5 * qty,
  orderRef: 'Order 00001',
  buyer: 'Alice',
  labels: const {ProductLabel.local},
);

void main() {
  late AppDatabase db;
  late _MockApi api;
  late PurchaseRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    api = _MockApi();
    repository = PurchaseRepository(db, api);
  });

  tearDown(() => db.close());

  void answer(String? cursor, PurchasePage page) =>
      when(() => api.purchases(_session, cursor: cursor)).thenAnswer((_) async => page);

  test('sync follows the pages and stores every line', () async {
    answer(null, PurchasePage(lines: [_line(1), _line(2)], nextCursor: 'c1', hasMore: true));
    answer('c1', PurchasePage(lines: [_line(3)], nextCursor: 'c2', hasMore: false));

    await repository.sync(_session);

    final lines = await repository.watchLines().first;
    expect(lines.map((line) => line.id), [1, 2, 3]);
    final stored = lines.first;
    expect(
      (stored.productName, stored.barcode, stored.uom, stored.qty, stored.totalIncl),
      ('Coffee', '376', 'Units', 1, 4.5),
    );
    expect((stored.orderRef, stored.buyer), ('Order 00001', 'Alice'));
    expect(stored.labels, {ProductLabel.local});
    expect(stored.date.isAtSameMomentAs(DateTime.utc(2026, 11, 1, 18)), isTrue);
  });

  test('the next sync resumes from the stored cursor and upserts served-again lines', () async {
    answer(null, PurchasePage(lines: [_line(1)], nextCursor: 'c1', hasMore: false));
    await repository.sync(_session);
    answer('c1', PurchasePage(lines: [_line(1, qty: 2), _line(2)], nextCursor: 'c2', hasMore: false));

    await repository.sync(_session);

    final lines = await repository.watchLines().first;
    expect({for (final line in lines) line.id: line.qty}, {1: 2.0, 2: 1.0});
    verifyNever(() => api.purchases(_session, cursor: 'c2'));
  });

  test('a sync interrupted between two pages resumes after the last stored page', () async {
    answer(null, PurchasePage(lines: [_line(1)], nextCursor: 'c1', hasMore: true));
    when(() => api.purchases(_session, cursor: 'c1')).thenThrow(const CoopApiException(CoopApiException.network));

    await expectLater(repository.sync(_session), throwsA(isA<CoopApiException>()));
    answer('c1', PurchasePage(lines: [_line(2)], nextCursor: 'c2', hasMore: false));
    await repository.sync(_session);

    expect((await repository.watchLines().first).map((line) => line.id), [1, 2]);
    verify(() => api.purchases(_session)).called(1);
  });

  test('an empty answer keeps the cursor', () async {
    answer(null, PurchasePage(lines: [_line(1)], nextCursor: 'c1', hasMore: false));
    await repository.sync(_session);
    answer('c1', const PurchasePage(lines: [], nextCursor: 'c1', hasMore: false));

    await repository.sync(_session);
    await repository.sync(_session);

    verify(() => api.purchases(_session, cursor: 'c1')).called(2);
  });

  test('hidden products are remembered', () async {
    await repository.hideProduct(5);
    await repository.hideProduct(5);
    expect(await repository.watchHiddenProductIds().first, {5});

    await repository.showProduct(5);
    expect(await repository.watchHiddenProductIds().first, isEmpty);
  });

  test('clear drops lines, cursor and hidden products', () async {
    answer(null, PurchasePage(lines: [_line(1)], nextCursor: 'c1', hasMore: false));
    await repository.sync(_session);
    await repository.hideProduct(5);

    await repository.clear();

    expect(await repository.watchLines().first, isEmpty);
    expect(await repository.watchHiddenProductIds().first, isEmpty);
    await repository.sync(_session);
    verify(() => api.purchases(_session)).called(2);
  });

  test('upgrading from version 3 adds the ticket fields and fetches the history again', () async {
    // Version 3's schema: today's, without what version 4 added.
    final current = AppDatabase(NativeDatabase.memory());
    final tables = await current
        .customSelect("SELECT sql FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'")
        .map((row) => row.read<String>('sql'))
        .get();
    await current.close();
    final upgraded = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          tables.forEach(raw.execute);
          _withoutLabels.forEach(raw.execute);
          raw
            ..execute('ALTER TABLE purchase_lines DROP COLUMN order_ref')
            ..execute('ALTER TABLE purchase_lines DROP COLUMN buyer')
            ..execute('ALTER TABLE purchase_lines DROP COLUMN category')
            ..execute(
              'INSERT INTO purchase_lines (id, order_id, date, product_id, product_name, uom, qty, total_incl) '
              "VALUES (1, 1, 1790000000, 5, 'Coffee', 'Units', 1, 4.5)",
            )
            ..execute("INSERT INTO sync_cursors (feed, cursor) VALUES ('purchases', 'old'), ('products', 'p1')")
            ..userVersion = 3;
        },
      ),
    );
    addTearDown(upgraded.close);

    final line = (await PurchaseRepository(upgraded, api).watchLines().first).single;
    expect((line.productName, line.orderRef, line.buyer), ('Coffee', null, null));
    final cursors = await upgraded.select(upgraded.syncCursors).get();
    expect(cursors, isEmpty, reason: 'both feeds are fetched again from the start');
  });

  test('upgrading from version 4 adds the category and fetches the history again', () async {
    final current = AppDatabase(NativeDatabase.memory());
    final tables = await current
        .customSelect("SELECT sql FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'")
        .map((row) => row.read<String>('sql'))
        .get();
    await current.close();
    final upgraded = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          tables.forEach(raw.execute);
          _withoutLabels.forEach(raw.execute);
          raw
            ..execute('ALTER TABLE purchase_lines DROP COLUMN category')
            ..execute(
              'INSERT INTO purchase_lines (id, order_id, date, product_id, product_name, uom, qty, total_incl, buyer) '
              "VALUES (1, 1, 1790000000, 5, 'Coffee', 'Units', 1, 4.5, 'Alice')",
            )
            ..execute("INSERT INTO sync_cursors (feed, cursor) VALUES ('purchases', 'old'), ('products', 'p1')")
            ..userVersion = 4;
        },
      ),
    );
    addTearDown(upgraded.close);

    final line = (await PurchaseRepository(upgraded, api).watchLines().first).single;
    expect((line.buyer, line.category), ('Alice', null));
    final cursors = await upgraded.select(upgraded.syncCursors).get();
    expect(cursors, isEmpty, reason: 'both feeds are fetched again from the start');
  });
}
