import 'dart:async';

import 'package:coop_assistant/data/auth/session_store.dart';
import 'package:coop_assistant/data/local/app_database.dart';
import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/data/repositories/product_repository.dart';
import 'package:coop_assistant/data/repositories/purchase_repository.dart';
import 'package:coop_assistant/data/repositories/shopping_list_repository.dart';
import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/domain/orders/year_profile.dart';
import 'package:coop_assistant/domain/prices/price_history.dart';
import 'package:coop_assistant/domain/shifts/member_shifts.dart';
import 'package:coop_assistant/domain/shopping/shopping_list.dart';
import 'package:coop_assistant/presentation/app.dart';
import 'package:coop_assistant/presentation/common/label_badges.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/product/price_chart.dart';
import 'package:coop_assistant/presentation/session/session_cubit.dart';
import 'package:coop_assistant/presentation/shifts/shift_scene.dart';
import 'package:coop_assistant/presentation/shifts/shifts_view.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements CoopApi {}

const _server = CoopServer(
  name: 'Ma Coop',
  baseUrl: 'https://coop.example',
  apiBase: '/coop_app/v1',
  features: ['purchases'],
);
const _session = Session(server: _server, token: 'tok');

Member _member({required bool consent}) => Member(name: 'Alice', purchaseHistoryConsent: consent);

/// Coffee bought weekly, last time eight days ago: due today.
List<PurchaseLine> _weeklyCoffee() {
  final today = DateTime.now();
  return [
    for (final (index, daysAgo) in [29, 22, 15, 8].indexed)
      PurchaseLine(
        id: index + 1,
        orderId: index + 1,
        date: DateTime(today.year, today.month, today.day - daysAgo, 12),
        productId: 5,
        productName: 'Café moulu 250g',
        uom: 'Units',
        qty: 1,
        totalIncl: 4.9,
      ),
  ];
}

void main() {
  late _MockApi api;
  late AppDatabase db;
  late InMemorySessionStore store;
  late PurchaseRepository purchases;
  late ProductRepository products;
  late ShoppingListRepository shoppingList;

  setUpAll(() async {
    registerFallbackValue(_session);
    registerFallbackValue(_server);
    await initializeDateFormatting('fr');
  });

  setUp(() {
    api = _MockApi();
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    store = InMemorySessionStore();
    purchases = PurchaseRepository(db, api);
    products = ProductRepository(db, api);
    shoppingList = ShoppingListRepository(db);
    serveCatalogue(api, const []);
    // Read again at start-up: unreachable unless a test says otherwise.
    when(() => api.discover(any())).thenThrow(const CoopApiException(CoopApiException.network));
  });

  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester, {String? homeAddress, Uri? webAddress}) async {
    final session = SessionCubit(
      api: api,
      store: store,
      clearLocalData: () async {
        await purchases.clear();
        await products.clear();
        await shoppingList.clear();
      },
      clearServerData: () async {
        await purchases.clear();
        await products.clear();
      },
      deviceName: 'test',
      homeAddress: homeAddress,
    );
    await tester.pumpWidget(
      CoopAssistantApp(
        session: session,
        api: api,
        purchases: purchases,
        products: products,
        shoppingList: shoppingList,
        webAddress: webAddress,
      ),
    );
    await tester.runAsync(session.restore);
    await settle(tester);
  }

  /// Without the shifts, the app opens on "Visites"; the suggestions are one tab away.
  Future<void> openRebuyTab(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.replay));
    await settle(tester);
  }

  void servePurchases(List<PurchaseLine> lines) => when(
    () => api.purchases(any(), cursor: any(named: 'cursor')),
  ).thenAnswer((_) async => PurchasePage(lines: lines, nextCursor: 'c1', hasMore: false));

  testWidgets('from choosing the cooperative to hiding a suggestion and logging out', (tester) async {
    when(() => api.discover(any())).thenAnswer((_) async => _server);
    when(
      () => api.login(
        any(),
        login: any(named: 'login'),
        password: 'wrong',
        deviceName: any(named: 'deviceName'),
      ),
    ).thenThrow(const CoopApiException('INVALID_CREDENTIALS'));
    when(
      () => api.login(any(), login: 'alice', password: 'secret', deviceName: 'test'),
    ).thenAnswer((_) async => const LoginToken('tok'));
    when(() => api.me(any())).thenAnswer((_) async => _member(consent: false));
    when(() => api.setPurchaseHistoryConsent(any(), enabled: true)).thenAnswer((_) async => _member(consent: true));
    when(() => api.logout(any())).thenAnswer((_) async {});
    servePurchases(_weeklyCoffee());

    await pumpApp(tester);

    // The cooperative.
    expect(find.text('Votre coopérative'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'coop.example');
    await tap(tester, 'Continuer');
    verify(() => api.discover('coop.example')).called(1);
    expect(find.text('Ma Coop'), findsOneWidget);

    // Login: a refusal is explained, then the right password goes through.
    await tester.enterText(find.widgetWithText(TextField, 'Identifiant'), 'alice');
    await tester.enterText(find.widgetWithText(TextField, 'Mot de passe'), 'wrong');
    await tap(tester, 'Se connecter');
    expect(find.text('Identifiant ou mot de passe incorrect.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Mot de passe'), 'secret');
    await tap(tester, 'Se connecter');
    expect(store.token, 'tok');
    await openRebuyTab(tester);

    // Nothing is read before the member agrees.
    expect(find.text("Utiliser votre historique d'achats ?"), findsOneWidget);
    verifyNever(() => api.purchases(any(), cursor: any(named: 'cursor')));
    await tap(tester, "Activer l'historique d'achats");

    expect(find.text('Café moulu 250g'), findsOneWidget);
    expect(find.text('À racheter'), findsNWidgets(3), reason: 'screen title, tab and status chip');
    expect(find.textContaining('Habituellement 1 tous les 7 jours'), findsOneWidget);
    expect(find.text('Acheté 4 fois en 5 ans (4 au total)'), findsOneWidget);
    expect(find.textContaining('4,90'), findsOneWidget);

    // Hide it by mistake, take it back, then hide it for good.
    await tester.tap(find.byTooltip('Ne plus proposer Café moulu 250g'));
    await settle(tester);
    expect(find.text("Rien à racheter pour l'instant."), findsOneWidget);
    await tap(tester, 'Annuler');
    expect(find.text('Café moulu 250g'), findsOneWidget);
    await tester.tap(find.byTooltip('Ne plus proposer Café moulu 250g'));
    await settle(tester);
    expect(find.text("Rien à racheter pour l'instant."), findsOneWidget);

    // Log out: token revoked, cache dropped, back to the login of the same cooperative.
    await tester.tap(find.byKey(const ValueKey('account-menu')));
    await settle(tester);
    await tap(tester, 'Se déconnecter');
    verify(() => api.logout(any())).called(1);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Ma Coop'), findsOneWidget);
    expect(store.token, isNull);
    expect(await tester.runAsync(() => purchases.watchLines().first), isEmpty);
  });

  testWidgets('the web app opens on the login of the cooperative that serves it', (tester) async {
    when(() => api.discover('https://coop.example')).thenAnswer((_) async => _server);

    await pumpApp(tester, homeAddress: 'https://coop.example');

    expect(find.text('Votre coopérative'), findsNothing);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Ma Coop'), findsOneWidget);
    expect(find.text('Changer de coopérative'), findsNothing);
    expect(store.server, _server);
  });

  testWidgets('the web app asks for the address when its own server does not answer', (tester) async {
    await pumpApp(tester, homeAddress: 'https://coop.example');

    expect(find.text('Votre coopérative'), findsOneWidget);
    expect(store.server, isNull);
  });

  testWidgets('a code sent by email completes the login', (tester) async {
    store.server = _server;
    var codesSent = 0;
    when(() => api.login(any(), login: 'alice', password: 'secret', deviceName: 'test')).thenAnswer((_) async {
      codesSent++;
      return LoginCodeSent(challenge: 'ch$codesSent', email: 'a•••@example.org');
    });
    when(
      () => api.verifyLoginCode(any(), challenge: 'ch1', code: '111111'),
    ).thenThrow(const CoopApiException('INVALID_CODE'));
    when(() => api.verifyLoginCode(any(), challenge: 'ch2', code: '123456')).thenAnswer((_) async => 'tok');
    when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
    servePurchases(_weeklyCoffee());

    await pumpApp(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Identifiant'), 'alice');
    await tester.enterText(find.widgetWithText(TextField, 'Mot de passe'), 'secret');
    await tap(tester, 'Se connecter');

    expect(find.text('Un code de connexion vous a été envoyé à a•••@example.org.'), findsOneWidget);
    expect(store.token, isNull);

    await tester.enterText(find.byType(TextField), '111111');
    await tap(tester, 'Valider');
    expect(find.text('Code incorrect.'), findsOneWidget);

    // A new code: the password is not asked again.
    await tap(tester, 'Renvoyer un code');
    expect(codesSent, 2);
    expect(find.text('Un nouveau code a été envoyé.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tap(tester, 'Valider');
    expect(store.token, 'tok');
  });

  testWidgets('leaving the code screen goes back to the login form', (tester) async {
    store.server = _server;
    when(
      () => api.login(any(), login: 'alice', password: 'secret', deviceName: 'test'),
    ).thenAnswer((_) async => const LoginCodeSent(challenge: 'ch1', email: 'a•••@example.org'));

    await pumpApp(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Identifiant'), 'alice');
    await tester.enterText(find.widgetWithText(TextField, 'Mot de passe'), 'secret');
    await tap(tester, 'Se connecter');
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('a returning member with consent sees their suggestions directly', (tester) async {
    store
      ..server = _server
      ..token = 'tok';
    when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
    servePurchases(_weeklyCoffee());

    await pumpApp(tester);
    await openRebuyTab(tester);

    expect(find.text('Café moulu 250g'), findsOneWidget);
  });

  testWidgets('a refused token sends the member back to the login screen', (tester) async {
    store
      ..server = _server
      ..token = 'tok';
    when(() => api.me(any())).thenThrow(const CoopApiException(CoopApiException.unauthorized));

    await pumpApp(tester);

    expect(find.text('Se connecter'), findsOneWidget);
    expect(store.token, isNull);
  });

  testWidgets('offline, the cached suggestions stay visible with a retry banner', (tester) async {
    store
      ..server = _server
      ..token = 'tok';
    when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
    servePurchases(_weeklyCoffee());
    await tester.runAsync(() => purchases.sync(_session));
    when(() => api.me(any())).thenThrow(const CoopApiException(CoopApiException.network));

    await pumpApp(tester);
    await openRebuyTab(tester);

    expect(find.text('Café moulu 250g'), findsOneWidget);
    expect(find.textContaining('Connexion impossible'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  group('an address that stopped answering', () {
    void returningMember({required Duration failingFor, required int failures}) {
      store
        ..server = _server
        ..token = 'tok'
        ..unreachable = ServerUnreachable(since: DateTime.now().subtract(failingFor), failures: failures);
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
      servePurchases(_weeklyCoffee());
    }

    const banner = 'Changer d\'adresse';

    testWidgets('after failing for days, offers to change it, keeping the shopping list', (tester) async {
      returningMember(failingFor: const Duration(days: 2), failures: 2);
      await tester.runAsync(() => shoppingList.addFreeLine('Pain'));

      await pumpApp(tester);

      expect(find.textContaining('Ma Coop ne répond plus'), findsOneWidget);
      expect(store.unreachable!.failures, 3);
      await tap(tester, banner);
      await tap(tester, 'Changer');

      expect(find.text('Votre coopérative'), findsOneWidget);
      expect(store.server, isNull);
      expect(store.token, isNull);
      expect(store.unreachable, isNull);
      final items = await tester.runAsync(() => shoppingList.watchItems().first);
      expect(items!.map((item) => item.label), ['Pain']);
    });

    testWidgets('cancelling keeps the member signed in', (tester) async {
      returningMember(failingFor: const Duration(days: 2), failures: 5);

      await pumpApp(tester);
      await tap(tester, banner);
      await tap(tester, 'Annuler');

      expect(find.textContaining('Ma Coop ne répond plus'), findsOneWidget);
      expect(store.token, 'tok');
    });

    testWidgets('an afternoon offline is not enough', (tester) async {
      returningMember(failingFor: const Duration(hours: 4), failures: 5);

      await pumpApp(tester);

      expect(find.textContaining('ne répond plus'), findsNothing);
      expect(store.unreachable!.failures, 6);
    });

    testWidgets('the banner goes away once the address answers again', (tester) async {
      returningMember(failingFor: const Duration(days: 3), failures: 4);
      when(() => api.discover(any())).thenAnswer((_) async => _server);

      await pumpApp(tester);

      expect(find.textContaining('ne répond plus'), findsNothing);
      expect(store.unreachable, isNull);
      expect(store.token, 'tok');
    });
  });

  group('past orders', () {
    final now = DateTime.now();
    final lastWeek = DateTime(now.year, now.month, now.day - 7, 17, 30);
    final earlier = DateTime(now.year, now.month, now.day - 10, 10);
    PurchaseLine line(
      int id,
      int orderId,
      DateTime date,
      int productId,
      String name,
      String uom,
      double qty,
      double total,
    ) => PurchaseLine(
      id: id,
      orderId: orderId,
      date: date,
      productId: productId,
      productName: name,
      uom: uom,
      qty: qty,
      totalIncl: total,
      orderRef: 'Commande 000$orderId',
      buyer: orderId == 10 ? 'Alice' : 'Arthur',
    );

    setUp(() {
      store
        ..server = _server
        ..token = 'tok';
      servePurchases([
        line(1, 10, lastWeek, 5, 'Café moulu 250g', 'Units', 2, 9.8),
        line(2, 10, lastWeek, 7, 'Carottes', 'kg', 0.75, 1.8),
        line(3, 11, earlier, 6, 'Pâtes complètes 500g', 'Units', 1, 1.85),
      ]);
    });

    Future<void> openTab(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.receipt_long_outlined));
      await settle(tester);
    }

    testWidgets('lists the household tickets and buys one again', (tester) async {
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
      await pumpApp(tester);
      await openTab(tester);

      expect(find.text('Visites'), findsWidgets);
      // Each month opens on its figures.
      expect(find.text('Panier moyen'), findsNWidgets(lastWeek.month == earlier.month ? 1 : 2));
      expect(find.text('Articles'), findsNWidgets(lastWeek.month == earlier.month ? 1 : 2));
      expect(find.text(monthLabel(DateTime(lastWeek.year, lastWeek.month))), findsOneWidget);
      expect(find.text(priceLabel(11.6)), findsOneWidget);
      expect(
        find.text('${timeLabel(lastWeek)} · Alice'),
        findsOneWidget,
        reason: 'a household: each ticket says whose it is',
      );
      expect(find.text('${timeLabel(earlier)} · Arthur'), findsOneWidget);

      await tap(tester, '2 articles');
      expect(find.text('Commande 00010'), findsOneWidget);
      expect(find.text('Acheté par Alice'), findsOneWidget);
      expect(find.text('Carottes'), findsOneWidget);
      expect(find.textContaining('0,75 kg'), findsOneWidget);

      await tap(tester, 'Tout ajouter à ma liste');
      expect(find.text('2 produits ajoutés à la liste'), findsOneWidget);
      final items = await tester.runAsync(() => shoppingList.watchItems().first);
      expect(items!.map((item) => (item.label, item.quantity)), [
        ('Café moulu 250g', 2.0),
        ('Carottes', suggestedQuantity(0.75, 'kg')),
      ]);
    });

    testWidgets("a month's statistics, by category and by product", (tester) async {
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
      serveCatalogue(api, const [
        Product(id: 5, name: 'Café moulu 250g', category: 'Épicerie', uom: 'Units', priceIncl: 5.3),
        Product(id: 7, name: 'Carottes', category: 'Fruits et légumes', uom: 'kg', priceIncl: 2.4),
      ]);
      await pumpApp(tester);
      await openTab(tester);

      await tap(tester, monthLabel(DateTime(lastWeek.year, lastWeek.month)));
      expect(find.text('Statistiques'), findsOneWidget);
      expect(find.text('Bio et local'), findsNothing, reason: 'this server serves no label');
      expect(find.text('Dépensé'), findsOneWidget);
      expect(find.text('Épicerie'), findsOneWidget);
      expect(find.text('Fruits et légumes'), findsOneWidget);
      expect(find.text(percentLabel(1.8 / (lastWeek.month == earlier.month ? 13.45 : 11.6))), findsOneWidget);

      await tap(tester, 'Produits');
      expect(find.text('Carottes'), findsOneWidget);
      expect(find.text('0,75 kg'), findsOneWidget);

      // A category opens its own page: its part of the month and its products.
      await tap(tester, 'Catégories');
      await tap(tester, 'Fruits et légumes');
      expect(find.text('Fruits et légumes'), findsOneWidget, reason: 'the title');
      expect(find.text('Part du mois'), findsOneWidget);
      expect(find.text('Carottes'), findsOneWidget);
      expect(find.text('Café moulu 250g'), findsNothing);

      // Every product ever bought in it.
      await tap(tester, 'Tous les produits achetés');
      expect(find.text('1 produit acheté en 5 ans'), findsOneWidget);
      expect(find.text('Carottes'), findsOneWidget);
      expect(find.textContaining('1 achat · 0,75 kg au total'), findsOneWidget);
    });

    testWidgets('a month is compared with the month before and the same month last year', (tester) async {
      final month = DateTime(lastWeek.year, lastWeek.month);
      final monthBefore = DateTime(month.year, month.month - 1);
      final lastYear = DateTime(month.year - 1, month.month);
      servePurchases([
        line(1, 10, DateTime(month.year, month.month, 1, 12), 5, 'Café moulu 250g', 'Units', 2, 12),
        line(2, 11, DateTime(monthBefore.year, monthBefore.month, 15, 12), 5, 'Café moulu 250g', 'Units', 2, 10),
        line(3, 12, DateTime(lastYear.year, lastYear.month, 15, 12), 5, 'Café moulu 250g', 'Units', 4, 16),
      ]);
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
      await pumpApp(tester);
      await openTab(tester);

      await tap(tester, monthLabel(month));
      expect(find.text(changeLabel(0.2, monthBefore)), findsOneWidget);
      expect(find.text(yearChangeLabel(-0.25, lastYear)), findsOneWidget);
    });

    testWidgets("a month's statistics say how much was organic and local", (tester) async {
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
      servePurchases([
        PurchaseLine(
          id: 1,
          orderId: 10,
          date: lastWeek,
          productId: 5,
          productName: 'Café moulu 250g',
          uom: 'Units',
          qty: 1,
          totalIncl: 6,
          labels: const {ProductLabel.organic},
        ),
        PurchaseLine(
          id: 2,
          orderId: 10,
          date: lastWeek,
          productId: 7,
          productName: 'Savon',
          uom: 'Units',
          qty: 1,
          totalIncl: 2,
          labels: const {},
        ),
      ]);
      await pumpApp(tester);
      await openTab(tester);
      await tap(tester, monthLabel(DateTime(lastWeek.year, lastWeek.month)));

      expect(find.text('Bio et local'), findsOneWidget);
      expect(find.text('Bio'), findsOneWidget);
      expect(find.text(percentLabel(0.75)), findsOneWidget);
      expect(find.text('Local'), findsOneWidget);
      expect(find.text(percentLabel(0)), findsOneWidget);
    });

    testWidgets('À propos sums up the last twelve months', (tester) async {
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
      await pumpApp(tester);
      await openTab(tester);

      await tester.tap(find.byKey(const ValueKey('account-menu')));
      await tester.pumpAndSettle();
      await tap(tester, 'À propos');

      expect(find.text('Dépensé'), findsOneWidget);
      expect(find.text('Visites'), findsOneWidget);
      expect(find.text('Vos catégories préférées'), findsOneWidget);
      expect(find.text('Vos moments préférés pour faire vos courses'), findsOneWidget);
      final lastWeekSlot = shoppingSlotLabel(lastWeek.weekday, DaySlot.of(lastWeek).label);
      expect(find.text(lastWeekSlot), findsOneWidget);
    });

    testWidgets('with a server that ranks, each month says where the household stands', (tester) async {
      // The server learnt to rank since the cooperative was chosen.
      when(() => api.discover('https://coop.example')).thenAnswer(
        (_) async => const CoopServer(
          name: 'Ma Coop',
          baseUrl: 'https://coop.example',
          apiBase: '/coop_app/v1',
          features: ['purchases', 'ranking'],
        ),
      );
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
      when(() => api.ranking(any())).thenAnswer(
        (_) async => Ranking(
          months: [
            MonthRank(month: DateTime(lastWeek.year, lastWeek.month), households: 200, amountRank: 30, ordersRank: 150),
          ],
        ),
      );
      await pumpApp(tester);
      await openTab(tester);

      expect(find.text('Parmi les 15 % qui dépensent le plus'), findsOneWidget);
      expect(find.text('Parmi les 26 % qui viennent le moins souvent'), findsOneWidget);
      expect((await tester.runAsync(store.readServer))!.features, contains('ranking'), reason: 'remembered');
    });

    testWidgets('without the purchase history, the tab asks for it', (tester) async {
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: false));
      await pumpApp(tester);
      await openTab(tester);

      expect(find.text("Activer l'historique d'achats"), findsWidgets);
      verifyNever(() => api.purchases(any(), cursor: any(named: 'cursor')));
    });
  });

  group('shifts', () {
    const withShifts = CoopServer(
      name: 'Ma Coop',
      baseUrl: 'https://coop.example',
      apiBase: '/coop_app/v1',
      features: ['purchases', 'shifts'],
    );
    final today = DateTime.now();
    Shift shift(int id, int inDays, {bool exchangePending = false}) {
      final start = DateTime(today.year, today.month, today.day + inDays, 14, 15);
      return Shift(
        id: id,
        name: 'CLun-14h15 n°$id',
        start: start,
        end: start.add(const Duration(hours: 3)),
        exchangePending: exchangePending,
      );
    }

    setUp(() {
      store
        ..server = withShifts
        ..token = 'tok';
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: false));
    });

    Future<void> openShiftsTab(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.event_available_outlined));
      await settle(tester);
    }

    testWidgets('the tab gives the next shift, the status, the points and the age of the data', (tester) async {
      when(() => api.shifts(any())).thenAnswer(
        (_) async => MemberShifts(
          // The first ended since the server answered.
          shifts: [shift(1, -1), shift(2, 1, exchangePending: true), shift(3, 29)],
          teamPoints: -1,
          advancePoints: 2,
          status: ShiftStatus.alert,
          statusUntil: DateTime(2027, 1, 12),
          updatedAt: DateTime(2026, 12, 1, 21, 54),
        ),
      );
      await pumpApp(tester);
      await openShiftsTab(tester);

      expect(find.text('Mes créneaux'), findsOneWidget);
      expect(find.text(shiftDayLabel(shift(2, 1).start)), findsOneWidget);
      expect(find.text('de 14:15 à 17:15 · demain'), findsOneWidget);
      expect(find.textContaining('votre présence reste attendue'), findsOneWidget);
      expect(find.text('À rattraper avant le 12 janvier 2027.'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Services à rattraper'), findsOneWidget);
      expect(
        find.descendant(of: find.widgetWithText(ListTile, 'Services à rattraper'), matching: find.text('1')),
        findsOneWidget,
      );
      expect(find.text('+2'), findsOneWidget);
      expect(find.textContaining('n°1'), findsNothing);
      await tester.drag(find.byType(ShiftsView), const Offset(0, -600));
      await settle(tester);
      expect(find.text('de 14:15 à 17:15 · Semaine C · n°3'), findsOneWidget);
      expect(find.textContaining('Données du 1 décembre 2026 à 21:54'), findsOneWidget);
      expect(find.textContaining('sur le site de la coopérative'), findsOneWidget);
    });

    testWidgets('the app opens on the shifts, the first tab, with the day on the calendar', (tester) async {
      final next = shift(1, 3);
      when(() => api.shifts(any())).thenAnswer((_) async => MemberShifts(shifts: [next]));
      await pumpApp(tester);

      expect(find.widgetWithText(AppBar, 'Mes créneaux'), findsOneWidget);
      expect(find.widgetWithText(CalendarLeaf, '${next.start.day}'), findsOneWidget);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 0);
      expect((bar.destinations.first as NavigationDestination).label, 'Créneaux');

      await tester.tap(find.text('Visites'));
      await settle(tester);
      expect(find.widgetWithText(AppBar, 'Visites'), findsOneWidget);
    });

    testWidgets('shifts that come after the start-up leave the member on the tab they picked', (tester) async {
      store.server = _server;
      final discovered = Completer<CoopServer>();
      when(() => api.discover(any())).thenAnswer((_) => discovered.future);
      when(() => api.shifts(any())).thenAnswer((_) async => const MemberShifts(shifts: []));
      await pumpApp(tester);
      expect(find.widgetWithText(AppBar, 'Visites'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.storefront_outlined));
      await settle(tester);

      discovered.complete(withShifts);
      await settle(tester);

      expect(find.text('Créneaux'), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Catalogue'), findsOneWidget);
    });

    testWidgets('a member of the flying team without a shift', (tester) async {
      when(
        () => api.shifts(any()),
      ).thenAnswer((_) async => const MemberShifts(shifts: [], advancePoints: 3, status: ShiftStatus.upToDate));
      await pumpApp(tester);
      await openShiftsTab(tester);

      expect(find.text('Aucun service prévu.'), findsOneWidget);
      expect(find.text('Vous êtes à jour'), findsOneWidget);
      expect(find.text("Compteur de l'équipe volante"), findsOneWidget);
      expect(find.text('Services à rattraper'), findsNothing);
    });

    testWidgets('a member who is up to date sees no shift to catch up', (tester) async {
      when(() => api.shifts(any())).thenAnswer(
        (_) async => const MemberShifts(shifts: [], teamPoints: 0, advancePoints: 1, status: ShiftStatus.upToDate),
      );
      await pumpApp(tester);
      await openShiftsTab(tester);

      expect(find.text('Vous êtes à jour'), findsOneWidget);
      expect(find.text('Services à rattraper'), findsNothing);
      expect(find.widgetWithText(ListTile, "Services d'avance"), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
    });

    testWidgets('a failure is explained, then retried', (tester) async {
      when(() => api.shifts(any())).thenThrow(const CoopApiException(CoopApiException.network));
      await pumpApp(tester);
      await openShiftsTab(tester);
      expect(find.textContaining('Connexion impossible'), findsWidgets);

      when(() => api.shifts(any())).thenAnswer((_) async => const MemberShifts(shifts: [], advancePoints: 0));
      await tap(tester, 'Réessayer');

      expect(find.text('Aucun service prévu.'), findsOneWidget);
    });

    testWidgets('an answer that cannot be read is explained too', (tester) async {
      when(() => api.shifts(any())).thenThrow(TypeError());
      await pumpApp(tester);
      await openShiftsTab(tester);

      expect(find.textContaining('INVALID_RESPONSE'), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('who has no team sees no counter', (tester) async {
      when(
        () => api.shifts(any()),
      ).thenAnswer((_) async => const MemberShifts(shifts: [], status: ShiftStatus.upToDate));
      await pumpApp(tester);
      await openShiftsTab(tester);

      expect(find.text('Vous êtes à jour'), findsOneWidget);
      expect(find.textContaining('Compteur'), findsNothing);
      expect(find.text("Services d'avance"), findsNothing);
    });

    testWidgets('the shifts are read again when the tab opens and when the app comes back', (tester) async {
      var next = shift(1, 1);
      when(() => api.shifts(any())).thenAnswer((_) async => MemberShifts(shifts: [next]));
      await pumpApp(tester);
      next = shift(2, 2);
      await openShiftsTab(tester);
      expect(find.text('Semaine C · n°2'), findsOneWidget);

      next = Shift(id: 3, name: 'DLun-14h15 LIVR', start: today, end: today.add(const Duration(hours: 3)));
      [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await settle(tester);

      expect(find.text('Semaine D · Livraison'), findsOneWidget);
      expect(find.textContaining("aujourd'hui"), findsOneWidget);
    });

    testWidgets('a refused token sends back to the login', (tester) async {
      when(() => api.shifts(any())).thenThrow(const CoopApiException(CoopApiException.unauthorized));
      await pumpApp(tester);

      expect(find.text('Se connecter'), findsOneWidget);
    });

    testWidgets('a server without the feature has no such tab', (tester) async {
      store.server = _server;
      await pumpApp(tester);

      expect(find.text('Créneaux'), findsNothing);
      verifyNever(() => api.shifts(any()));
    });
  });

  group('catalogue', () {
    const catalogue = [
      Product(id: 5, name: 'Café moulu 250g', category: 'Épicerie', uom: 'Units', priceIncl: 5.3, barcode: '376'),
      Product(id: 6, name: 'Pâtes complètes 500g', category: 'Épicerie', uom: 'Units', priceIncl: 1.85),
      Product(id: 7, name: 'Carottes', category: 'Fruits et légumes', uom: 'kg', priceIncl: 2.4),
    ];

    setUp(() {
      store
        ..server = _server
        ..token = 'tok';
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
      servePurchases(_weeklyCoffee());
      serveCatalogue(api, catalogue);
    });

    testWidgets('lists the products, searches without accents and filters by category', (tester) async {
      await pumpApp(tester);
      await tap(tester, 'Catalogue');

      expect(find.text('Pâtes complètes 500g'), findsOneWidget);
      expect(find.text('Carottes'), findsOneWidget);
      expect(find.textContaining('/ kg'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'pates');
      await settle(tester);
      expect(find.text('Pâtes complètes 500g'), findsOneWidget);
      expect(find.text('Carottes'), findsNothing);

      await tester.enterText(find.byType(TextField), 'introuvable');
      await settle(tester);
      expect(find.text('Aucun produit ne correspond à votre recherche.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '');
      await tester.tap(find.byTooltip('Filtrer par catégorie'));
      await settle(tester);
      await tap(tester, 'Fruits et légumes');
      expect(find.text('Carottes'), findsOneWidget);
      expect(find.text('Pâtes complètes 500g'), findsNothing);
    });

    testWidgets('shows the last sale and the stock, when the server gives them', (tester) async {
      final sold = DateTime(2025, 4, 30);
      serveCatalogue(api, [
        Product(
          id: 5,
          name: 'Pack de lait',
          category: 'Frais',
          uom: 'Units',
          priceIncl: 10.93,
          lastSale: sold,
          stock: 5,
        ),
        const Product(id: 7, name: 'Carottes', category: 'Légumes', uom: 'kg', priceIncl: 2.4, stock: 3.5),
        const Product(id: 9, name: 'Savon', category: 'Entretien', uom: 'Units', priceIncl: 2.7),
        const Product(id: 10, name: 'Thé', category: 'Boissons', uom: 'Units', priceIncl: 3, stock: -4),
      ]);
      await pumpApp(tester);
      await tap(tester, 'Catalogue');

      expect(find.text('Dernière vente : ${dayLabel(sold)} · '), findsOneWidget);
      expect(find.text('Stock estimé : 5'), findsOneWidget);
      expect(find.text('Stock estimé : 3,5 kg'), findsOneWidget);
      expect(find.text('Stock estimé : indisponible'), findsOneWidget);
      expect(find.byTooltip('Stock actuellement estimé à -4'), findsOneWidget);
      expect(find.textContaining('Stock'), findsNWidgets(3), reason: 'the soap has no stock');

      await tap(tester, 'Pack de lait');
      expect(find.text('Dernière vente en magasin le ${fullDayLabel(sold)}'), findsOneWidget);
      expect(find.text('Stock estimé : 5').hitTestable(), findsOneWidget);
    });

    testWidgets('lists what has not been sold since a day', (tester) async {
      serveCatalogue(api, [
        Product(id: 5, name: 'Lait vendu', category: 'Frais', uom: 'Units', priceIncl: 1.8, lastSale: DateTime.now()),
        Product(
          id: 6,
          name: 'Pack oublié',
          category: 'Frais',
          uom: 'Units',
          priceIncl: 10.93,
          lastSale: DateTime(2025, 4, 30),
        ),
        const Product(id: 9, name: 'Jamais vendu', category: 'Frais', uom: 'Units', priceIncl: 2.7),
      ]);
      await pumpApp(tester);
      await tap(tester, 'Catalogue');

      await tap(tester, 'Pas vendus depuis…');
      expect(find.text('Produits pas vendus depuis le'), findsOneWidget);
      await tap(tester, 'OK');
      final now = DateTime.now();
      final chip = 'Pas vendus depuis le ${fullDayLabel(DateTime(now.year, now.month - 3, now.day))}';
      expect(find.text(chip), findsOneWidget);
      expect(find.text('Lait vendu'), findsNothing);
      expect(find.text('Pack oublié'), findsOneWidget);
      expect(find.text('Jamais vendu'), findsOneWidget);

      await tester.tap(find.descendant(of: find.widgetWithText(InputChip, chip), matching: find.byIcon(Icons.clear)));
      await settle(tester);
      expect(find.text('Lait vendu'), findsOneWidget);
      expect(find.text('Pas vendus depuis…'), findsOneWidget);
    });

    testWidgets('shows labels and prices per kilogram, and filters by label', (tester) async {
      serveCatalogue(api, const [
        Product(
          id: 5,
          name: 'Café moulu 250g',
          category: 'Épicerie',
          uom: 'Units',
          priceIncl: 4.9,
          labels: {ProductLabel.organic},
          weight: 0.25,
        ),
        Product(
          id: 8,
          name: 'Lait 1L',
          category: 'Frais',
          uom: 'Units',
          priceIncl: 1.25,
          labels: {ProductLabel.organic, ProductLabel.local},
          volume: 1,
        ),
        Product(id: 9, name: 'Savon', category: 'Entretien', uom: 'Units', priceIncl: 2.7),
      ]);
      await pumpApp(tester);
      await tap(tester, 'Catalogue');

      expect(find.text('Épicerie · ${referencePriceLabel((price: 19.6, unit: 'kg'))}'), findsOneWidget);
      expect(find.text('Frais · ${referencePriceLabel((price: 1.25, unit: 'L'))}'), findsOneWidget);
      expect(find.text('Entretien'), findsOneWidget);
      expect(find.widgetWithText(LabelBadges, 'Bio'), findsNWidgets(2));
      expect(find.widgetWithText(LabelBadges, 'Local'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'Bio'));
      await settle(tester);
      expect(find.text('Savon'), findsNothing);
      expect(find.text('Café moulu 250g'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilterChip, 'Local'));
      await settle(tester);
      expect(find.text('Café moulu 250g'), findsNothing);
      expect(find.text('Lait 1L'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilterChip, 'Bio'));
      await tester.tap(find.widgetWithText(FilterChip, 'Local'));
      await settle(tester);
      expect(find.text('Savon'), findsOneWidget);

      await tap(tester, 'Café moulu 250g');
      expect(find.text(referencePriceLabel((price: 19.6, unit: 'kg'))), findsOneWidget);
      expect(find.widgetWithText(LabelBadges, 'Bio'), findsOneWidget);
    });

    testWidgets('without labels in the catalogue, there is no label filter', (tester) async {
      await pumpApp(tester);
      await tap(tester, 'Catalogue');
      expect(find.byType(FilterChip), findsNothing);
      expect(find.text('Pas vendus depuis…'), findsNothing, reason: 'this server gives no last sale');
    });

    testWidgets('a product shows its current price and how it moved', (tester) async {
      await pumpApp(tester);
      await tap(tester, 'Catalogue');
      await tap(tester, 'Café moulu 250g');

      expect(find.text('Évolution du prix et des achats'), findsOneWidget);
      expect(find.text('Code-barres 376'), findsOneWidget);
      expect(find.byType(PriceChart), findsOneWidget);
      expect(find.textContaining('Dernier achat le'), findsOneWidget);
      // Paid 4,90 € at the till, then seen at 5,30 € in the catalogue: the
      // list of changes sits under the chart.
      await tester.scrollUntilVisible(find.textContaining('prix payé'), 100);
      expect(find.textContaining('prix payé'), findsOneWidget);
      expect(find.textContaining('· prix du catalogue'), findsOneWidget);
      expect(find.textContaining('+0,40'), findsOneWidget);
    });

    testWidgets('copies the description of a product, or says it could not', (tester) async {
      String? copied;
      var refused = false;
      void handle(Future<Object?>? Function(MethodCall call)? handler) =>
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, handler);
      handle((call) async {
        if (call.method == 'Clipboard.setData') {
          if (refused) {
            throw PlatformException(code: 'copy_fail');
          }
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      });
      addTearDown(() => handle(null));
      await pumpApp(tester);
      await tap(tester, 'Catalogue');
      await tap(tester, 'Café moulu 250g');

      expect(find.byTooltip('Copier le lien'), findsNothing, reason: 'outside the web, there is no page to link to');
      await tester.tap(find.byTooltip('Copier la description'));
      await settle(tester);
      expect(copied, productDescription(catalogue.first));
      expect(find.text('Description copiée.'), findsOneWidget);

      refused = true;
      await tester.tap(find.byTooltip('Copier la description'));
      await settle(tester);
      expect(find.text("La description n'a pas pu être copiée."), findsOneWidget);
    });

    group('from a link', () {
      void openLink(WidgetTester tester, String location) {
        tester.platformDispatcher.defaultRouteNameTestValue = location;
        addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
      }

      testWidgets('a product opens on a device that never saw the catalogue, over the home', (tester) async {
        openLink(tester, '/products/6');
        await pumpApp(tester);

        expect(find.text('Évolution du prix et des achats'), findsOneWidget);
        expect(find.text('Pâtes complètes 500g'), findsWidgets);

        await tester.tap(find.byType(BackButton));
        await settle(tester);
        expect(find.byType(NavigationBar), findsOneWidget);
      });

      testWidgets('a product opens once the member has signed in', (tester) async {
        store.token = null;
        when(
          () => api.login(any(), login: 'alice', password: 'secret', deviceName: 'test'),
        ).thenAnswer((_) async => const LoginToken('tok'));
        openLink(tester, '/products/6');
        await pumpApp(tester);
        expect(find.text('Pâtes complètes 500g'), findsNothing);

        await tester.enterText(find.widgetWithText(TextField, 'Identifiant'), 'alice');
        await tester.enterText(find.widgetWithText(TextField, 'Mot de passe'), 'secret');
        await tap(tester, 'Se connecter');

        expect(find.text('Pâtes complètes 500g'), findsWidgets);
        expect(find.byType(BackButton), findsOneWidget);
      });

      testWidgets('an unknown product is said to be out of the catalogue', (tester) async {
        openLink(tester, '/products/99');
        await pumpApp(tester);

        expect(find.text("Ce produit n'est plus au catalogue."), findsOneWidget);
      });

      testWidgets('offline, the failure is explained, then retried', (tester) async {
        when(
          () => api.products(any(), cursor: any(named: 'cursor')),
        ).thenThrow(const CoopApiException(CoopApiException.network));
        openLink(tester, '/products/6');
        await pumpApp(tester);
        expect(find.textContaining('Connexion impossible'), findsOneWidget);

        serveCatalogue(api, catalogue);
        await tap(tester, 'Réessayer');
        expect(find.text('Pâtes complètes 500g'), findsWidgets);
      });

      testWidgets('a refused token sends to the login', (tester) async {
        when(
          () => api.products(any(), cursor: any(named: 'cursor')),
        ).thenThrow(const CoopApiException(CoopApiException.unauthorized));
        openLink(tester, '/products/6');
        await pumpApp(tester);

        expect(find.text('Se connecter'), findsOneWidget);
      });
    });

    testWidgets('on the web, copies the link to a product', (tester) async {
      String? copied;
      final messenger = tester.binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        });
      addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await pumpApp(tester, webAddress: Uri.parse('https://coop.example/'));
      await tap(tester, 'Catalogue');
      await tap(tester, 'Café moulu 250g');

      await tester.tap(find.byTooltip('Copier le lien'));
      await settle(tester);
      expect(copied, 'https://coop.example/#/products/5');
      expect(find.text('Lien copié.'), findsOneWidget);
    });

    testWidgets('a suggestion opens its product, even once it left the catalogue', (tester) async {
      serveCatalogue(api, const []);
      await pumpApp(tester);
      await openRebuyTab(tester);
      await tap(tester, 'Café moulu 250g');

      expect(find.text("Ce produit n'est plus au catalogue."), findsOneWidget);
      expect(find.byType(PriceChart), findsOneWidget);
      // The list of changes sits under the chart.
      await tester.scrollUntilVisible(find.textContaining('prix payé'), 100);
      expect(find.textContaining('prix payé'), findsOneWidget);
    });

    testWidgets('an unavailable catalogue is explained with a retry', (tester) async {
      when(
        () => api.products(any(), cursor: any(named: 'cursor')),
      ).thenThrow(const CoopApiException(CoopApiException.network));
      await pumpApp(tester);
      await tap(tester, 'Catalogue');

      expect(find.text("Le catalogue n'a pas encore pu être chargé."), findsOneWidget);
      expect(find.textContaining('Connexion impossible'), findsOneWidget);
    });
  });

  group('shopping list', () {
    const catalogue = [
      Product(id: 5, name: 'Café moulu 250g', category: 'Épicerie', uom: 'Units', priceIncl: 4.9),
      Product(id: 7, name: 'Carottes', category: 'Fruits et légumes', uom: 'kg', priceIncl: 2.4),
    ];

    setUp(() {
      store
        ..server = _server
        ..token = 'tok';
      when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
      when(() => api.logout(any())).thenAnswer((_) async {});
      servePurchases(_weeklyCoffee());
      serveCatalogue(api, catalogue);
    });

    Future<List<(String, double, bool)>> stored(WidgetTester tester) async => [
      for (final item in (await tester.runAsync(() => shoppingList.watchItems().first))!)
        (item.label, item.quantity, item.checked),
    ];

    testWidgets('starts empty and explains how to fill it', (tester) async {
      await pumpApp(tester);
      await tap(tester, 'Liste');

      expect(find.text('Ma liste'), findsOneWidget);
      expect(find.textContaining('Votre liste de produits à acheter est vide.'), findsOneWidget);
      expect(find.text('Total estimé'), findsNothing);
    });

    testWidgets('gathers suggestions, catalogue products and free lines, with an estimated total', (tester) async {
      await pumpApp(tester);
      await openRebuyTab(tester);

      // From a suggestion, with the usual quantity.
      await tester.tap(find.byTooltip('Ajouter Café moulu 250g à la liste'));
      await settle(tester);
      expect(find.textContaining('ajouté à la liste'), findsOneWidget);

      // From the catalogue: half a kilogram of a product sold by weight.
      await tap(tester, 'Catalogue');
      await tester.tap(find.byTooltip('Ajouter Carottes à la liste'));
      await settle(tester);

      await tap(tester, 'Liste');
      await tester.enterText(find.byType(TextField).hitTestable(), 'Pain');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);

      expect(await stored(tester), [('Café moulu 250g', 1.0, false), ('Carottes', 0.5, false), ('Pain', 1.0, false)]);
      expect(find.text('0,5 kg'), findsOneWidget);
      // 4,90 + 0,5 × 2,40
      expect(find.text('Total estimé'), findsOneWidget);
      expect(find.textContaining('6,10'), findsOneWidget);
      expect(find.text('hors 1 article sans prix'), findsOneWidget);
      // The tab shows how many lines are left to buy.
      expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('3')), findsOneWidget);
    });

    testWidgets('groups what is to buy by category, unless none is known', (tester) async {
      await tester.runAsync(() => shoppingList.addFreeLine('Pain'));
      await pumpApp(tester);
      await tap(tester, 'Liste');
      expect(find.text('Pain'), findsOneWidget);
      expect(find.text('Autres'), findsNothing);

      // One write at a time: the running app must read the first before the next.
      await tester.runAsync(() => shoppingList.addProduct(productId: 7, label: 'Carottes', quantity: 1));
      await settle(tester);
      await tester.runAsync(() => shoppingList.addProduct(productId: 5, label: 'Café moulu 250g', quantity: 1));
      await settle(tester);

      final tops = [
        for (final text in ['Épicerie', 'Café moulu 250g', 'Fruits et légumes', 'Carottes', 'Autres', 'Pain'])
          tester.getTopLeft(find.text(text).hitTestable()).dy,
      ];
      expect(tops, [...tops]..sort());
    });

    testWidgets('adds everything due at once, without duplicates and with an undo', (tester) async {
      await pumpApp(tester);
      await openRebuyTab(tester);

      // Pressing twice adds nothing more and keeps the way back.
      await tap(tester, 'Ajouter le produit à racheter');
      await tap(tester, 'Ajouter le produit à racheter');
      expect(await stored(tester), [('Café moulu 250g', 1.0, false)]);
      expect(find.text('1 produit ajouté à la liste'), findsOneWidget);
      await tap(tester, 'Annuler');
      expect(await stored(tester), isEmpty);

      // The way back does not stay for ever.
      await tap(tester, 'Ajouter le produit à racheter');
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      expect(find.text('Annuler'), findsNothing);

      await tap(tester, 'Ajouter le produit à racheter');
      expect(await stored(tester), [('Café moulu 250g', 1.0, false)]);
      expect(find.text('Ce produit est déjà dans votre liste'), findsOneWidget);
    });

    testWidgets('does not offer to add everything due when it is no longer sold', (tester) async {
      serveCatalogue(api, [catalogue.last]);
      await pumpApp(tester);
      await openRebuyTab(tester);

      expect(find.text('Café moulu 250g'), findsOneWidget);
      expect(find.text('Ajouter le produit à racheter'), findsNothing);
    });

    testWidgets('quantities change by steps; the bin removes the line at once, with an undo', (tester) async {
      await tester.runAsync(() => shoppingList.addProduct(productId: 5, label: 'Café moulu 250g', quantity: 1));
      await pumpApp(tester);
      await tap(tester, 'Liste');

      await tester.tap(find.byTooltip('Augmenter la quantité'));
      await settle(tester);
      expect(await stored(tester), [('Café moulu 250g', 2.0, false)]);
      expect(find.textContaining('9,80'), findsNWidgets(2), reason: 'line total and list total');

      await tester.tap(find.byTooltip('Diminuer la quantité'));
      await settle(tester);
      expect(await stored(tester), [('Café moulu 250g', 1.0, false)]);
      await tester.tap(find.byTooltip('Diminuer la quantité'));
      await settle(tester);
      expect(await stored(tester), [('Café moulu 250g', 1.0, false)], reason: 'never below the smallest quantity');

      // Removed whatever its quantity, then put back as it was.
      await tester.tap(find.byTooltip('Augmenter la quantité'));
      await settle(tester);
      await tester.tap(find.byTooltip('Retirer Café moulu 250g de la liste'));
      await settle(tester);
      expect(await stored(tester), isEmpty);
      expect(find.textContaining('Votre liste de produits à acheter est vide.'), findsOneWidget);
      await tap(tester, 'Annuler');
      expect(await stored(tester), [('Café moulu 250g', 2.0, false)]);

      await tester.tap(find.byTooltip('Retirer Café moulu 250g de la liste'));
      await settle(tester);
      expect(await stored(tester), isEmpty);
    });

    testWidgets('checked lines move to the basket, which can be emptied', (tester) async {
      await tester.runAsync(() async {
        await shoppingList.addProduct(productId: 5, label: 'Café moulu 250g', quantity: 1);
        await shoppingList.addFreeLine('Pain');
      });
      await pumpApp(tester);
      await tap(tester, 'Liste');
      expect(find.textContaining('Dans le panier'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Mettre Pain dans le panier'));
      await settle(tester);
      expect(find.text('Dans le panier (1)'), findsOneWidget);
      expect(await stored(tester), [('Café moulu 250g', 1.0, false), ('Pain', 1.0, true)]);

      await tester.tap(find.bySemanticsLabel('Remettre Pain à acheter'));
      await settle(tester);
      expect(find.textContaining('Dans le panier'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Mettre Pain dans le panier'));
      await settle(tester);
      await tap(tester, 'Vider le panier');
      expect(await stored(tester), [('Café moulu 250g', 1.0, false)]);
    });

    testWidgets('a product page adds to the list too', (tester) async {
      await pumpApp(tester);
      await tap(tester, 'Catalogue');
      await tap(tester, 'Café moulu 250g');
      await tap(tester, 'Ajouter à la liste');
      await tap(tester, 'Ajouter à la liste');

      expect(await stored(tester), [('Café moulu 250g', 2.0, false)]);
    });

    testWidgets('logging out drops the list with the rest of the local data', (tester) async {
      await tester.runAsync(() => shoppingList.addFreeLine('Pain'));
      await pumpApp(tester);
      await tester.tap(find.byKey(const ValueKey('account-menu')));
      await settle(tester);
      await tap(tester, 'Se déconnecter');

      expect(await stored(tester), isEmpty);
    });
  });

  testWidgets('pointing at the price chart reads the price in force at that date', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PriceChart(
            changes: [
              PriceChange(since: DateTime(2026, 9, 1), price: 4.5, source: PriceSource.paid),
              PriceChange(since: DateTime(2026, 10, 1), price: 4.9, source: PriceSource.catalogue),
            ],
            until: DateTime(2026, 10, 31),
            uom: 'Units',
          ),
        ),
      ),
    );
    expect(find.text('Touchez la courbe pour lire un prix'), findsOneWidget);
    final chart = tester.getRect(find.byType(PriceChart));

    await tester.tapAt(Offset(chart.left + chart.width * 0.25, chart.center.dy));
    await tester.pump();
    expect(find.textContaining('4,50'), findsOneWidget);
    expect(find.textContaining('depuis le 1 sept.'), findsOneWidget);

    await tester.tapAt(Offset(chart.left + chart.width * 0.75, chart.center.dy));
    await tester.pump();
    expect(find.textContaining('4,90'), findsOneWidget);
    expect(find.textContaining('depuis le 1 oct.'), findsOneWidget);
  });

  testWidgets('the chart may start before the first price known', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PriceChart(
            changes: [PriceChange(since: DateTime(2025, 9, 1), price: 4.5, source: PriceSource.paid)],
            since: DateTime(2021, 12, 2),
            until: DateTime(2026, 12, 2),
            uom: 'Units',
          ),
        ),
      ),
    );
    final chart = tester.getRect(find.byType(PriceChart));

    await tester.tapAt(Offset(chart.left + chart.width * 0.25, chart.center.dy));
    await tester.pump();
    expect(find.text('Pas de prix connu'), findsOneWidget);

    await tester.tapAt(Offset(chart.left + chart.width * 0.95, chart.center.dy));
    await tester.pump();
    expect(find.textContaining('depuis le 1 sept. 2025'), findsOneWidget);
  });

  testWidgets('pointing at the chart also reads what was bought that month', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PriceChart(
            changes: [PriceChange(since: DateTime(2026, 9, 1), price: 4.5, source: PriceSource.paid)],
            quantities: [(month: DateTime(2026, 9), quantity: 3)],
            until: DateTime(2026, 10, 31),
            uom: 'Units',
          ),
        ),
      ),
    );
    final chart = tester.getRect(find.byType(PriceChart));

    await tester.tapAt(Offset(chart.left + chart.width * 0.25, chart.center.dy));
    await tester.pump();
    expect(find.textContaining('3 achetés en septembre 2026'), findsOneWidget);

    await tester.tapAt(Offset(chart.left + chart.width * 0.75, chart.center.dy));
    await tester.pump();
    expect(find.textContaining('rien acheté en octobre 2026'), findsOneWidget);
  });

  testWidgets('a member without purchases is told why the list is empty', (tester) async {
    store
      ..server = _server
      ..token = 'tok';
    when(() => api.me(any())).thenAnswer((_) async => _member(consent: true));
    servePurchases(const []);

    await pumpApp(tester);
    await openRebuyTab(tester);

    expect(find.textContaining('Aucun achat trouvé'), findsOneWidget);
  });
}

void serveCatalogue(CoopApi api, List<Product> products) {
  when(() => api.productImageUrl(any(), any())).thenReturn('https://coop.example/image');
  when(() => api.authHeaders(any())).thenReturn(const {});
  when(
    () => api.products(any(), cursor: any(named: 'cursor')),
  ).thenAnswer((_) async => ProductPage(products: products, removedIds: const [], nextCursor: 'p1', hasMore: false));
}

Future<void> tap(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await settle(tester);
}

/// Lets the real database work and the interface catch up.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 400));
  }
}
