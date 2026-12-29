import 'dart:io';

import 'package:coop_assistant/data/auth/session_store.dart';
import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/domain/cooperatives/known_cooperatives.dart';
import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/server/server_screen.dart';
import 'package:coop_assistant/presentation/session/session_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements CoopApi {}

const _chaudron = 'https://assistant.lechaudroncoop.fr';
const _notListed = "Ma coopérative n'est pas dans la liste";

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

  test('the known cooperatives have a normalized address and an existing logo', () {
    for (final cooperative in knownCooperatives) {
      expect(normalizeServerAddress(cooperative.address), cooperative.address);
      if (cooperative.logo case final logo?) {
        expect(File(logo).existsSync(), isTrue, reason: logo);
      }
    }
  });

  group('the screen', () {
    late _MockApi api;
    late InMemorySessionStore store;

    setUp(() {
      api = _MockApi();
      store = InMemorySessionStore();
    });

    Future<void> pumpScreen(
      WidgetTester tester, {
      String suggestedAddress = '',
      List<KnownCooperative> cooperatives = knownCooperatives,
    }) async {
      final session = SessionCubit(
        api: api,
        store: store,
        clearLocalData: () async {},
        clearServerData: () async {},
        deviceName: 'test',
      );
      addTearDown(session.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: session,
          child: MaterialApp(
            home: ServerScreen(cooperatives: cooperatives, suggestedAddress: suggestedAddress),
          ),
        ),
      );
    }

    testWidgets('chooses a listed cooperative without typing its address', (tester) async {
      when(() => api.discover(any())).thenAnswer(
        (_) async =>
            const CoopServer(name: 'Le Chaudron Coop', baseUrl: _chaudron, apiBase: '/coop_app/v1', features: []),
      );
      await pumpScreen(tester);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(Image), findsOneWidget);

      await tester.tap(find.text('Le Chaudron Coop'));
      await tester.pump();

      verify(() => api.discover(_chaudron)).called(1);
      expect(store.server?.baseUrl, _chaudron);
    });

    testWidgets('explains a failure and lets the member try again', (tester) async {
      when(() => api.discover(any())).thenThrow(const CoopApiException(CoopApiException.network));
      await pumpScreen(tester);

      for (var attempt = 0; attempt < 2; attempt++) {
        await tester.tap(find.text('Le Chaudron Coop'));
        await tester.pump();
        expect(find.text(errorMessage(CoopApiException.network)), findsOneWidget);
      }
      verify(() => api.discover(_chaudron)).called(2);
    });

    testWidgets('takes the address of a cooperative that is not listed', (tester) async {
      when(() => api.discover(any())).thenThrow(const CoopApiException(CoopApiException.notACoopServer));
      await pumpScreen(tester);
      await tester.tap(find.text(_notListed));
      await tester.pump();

      await tester.tap(find.text('Continuer'));
      await tester.pump();
      expect(find.text("Saisissez l'adresse du site de votre coopérative."), findsOneWidget);
      verifyNever(() => api.discover(any()));

      await tester.enterText(find.byType(TextField), 'coop.example');
      await tester.tap(find.text('Continuer'));
      await tester.pump();
      verify(() => api.discover('coop.example')).called(1);
      expect(find.text(errorMessage(CoopApiException.notACoopServer)), findsOneWidget);
    });

    testWidgets('shows a suggested address only when it is not listed', (tester) async {
      await pumpScreen(tester, suggestedAddress: '$_chaudron/');
      expect(find.byType(TextField), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpScreen(tester, suggestedAddress: 'https://coop.example');
      expect(find.widgetWithText(TextField, 'https://coop.example'), findsOneWidget);
    });

    testWidgets('a cooperative without logo gets a neutral icon', (tester) async {
      await pumpScreen(
        tester,
        cooperatives: const [KnownCooperative(name: 'Sans Logo', address: 'https://coop.example')],
      );
      expect(find.byIcon(Icons.storefront_outlined), findsOneWidget);
    });

    testWidgets('without any known cooperative, asks for the address', (tester) async {
      await pumpScreen(tester, cooperatives: const []);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(_notListed), findsNothing);
    });
  });
}
