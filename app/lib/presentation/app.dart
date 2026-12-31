import 'dart:async';

import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/data/repositories/product_repository.dart';
import 'package:coop_assistant/data/repositories/purchase_repository.dart';
import 'package:coop_assistant/data/repositories/shopping_list_repository.dart';
import 'package:coop_assistant/domain/model/coop_server.dart';
import 'package:coop_assistant/presentation/about/about_cubit.dart';
import 'package:coop_assistant/presentation/about/about_screen.dart';
import 'package:coop_assistant/presentation/auth/code_screen.dart';
import 'package:coop_assistant/presentation/auth/login_screen.dart';
import 'package:coop_assistant/presentation/catalogue/catalogue_cubit.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/home/home_screen.dart';
import 'package:coop_assistant/presentation/orders/category_products_screen.dart';
import 'package:coop_assistant/presentation/orders/month_stats_cubit.dart';
import 'package:coop_assistant/presentation/orders/month_stats_screen.dart';
import 'package:coop_assistant/presentation/orders/order_screen.dart';
import 'package:coop_assistant/presentation/orders/orders_cubit.dart';
import 'package:coop_assistant/presentation/product/product_cubit.dart';
import 'package:coop_assistant/presentation/product/product_screen.dart';
import 'package:coop_assistant/presentation/rebuy/rebuy_cubit.dart';
import 'package:coop_assistant/presentation/server/server_screen.dart';
import 'package:coop_assistant/presentation/session/session_cubit.dart';
import 'package:coop_assistant/presentation/shifts/shifts_cubit.dart';
import 'package:coop_assistant/presentation/shopping/shopping_list_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CoopAssistantApp extends StatefulWidget {
  const CoopAssistantApp({
    required this.session,
    required this.api,
    required this.purchases,
    required this.products,
    required this.shoppingList,
    this.webAddress,
    super.key,
  });

  final SessionCubit session;
  final CoopApi api;
  final PurchaseRepository purchases;
  final ProductRepository products;
  final ShoppingListRepository shoppingList;

  /// Where the app is served, to share links to its pages; `null` outside the web.
  final Uri? webAddress;

  @override
  State<CoopAssistantApp> createState() => _CoopAssistantAppState();
}

/// The screens reachable without a session.
abstract final class _Routes {
  static const loading = '/loading';
  static const server = '/server';
  static const login = '/login';
  static const loginCode = '/login/code';
}

class _CoopAssistantAppState extends State<CoopAssistantApp> {
  static const _signedOutLocations = {_Routes.loading, _Routes.server, _Routes.login, _Routes.loginCode};

  /// The page asked for before the member was signed in, opened once they are.
  String? _requested;

  late final _sessionChanges = _StreamListenable(widget.session.stream);
  late final _router = GoRouter(
    initialLocation: '/',
    refreshListenable: _sessionChanges,
    // The session alone decides which screens are reachable.
    redirect: (context, state) => _redirect(state),
    routes: [
      GoRoute(
        path: _Routes.loading,
        builder: (context, state) => const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: _Routes.server, builder: (context, state) => const ServerScreen()),
      GoRoute(
        path: _Routes.login,
        builder: (context, state) => switch (widget.session.state) {
          SessionLoggedOut(:final server) => LoginScreen(server: server),
          _ => const SizedBox.shrink(),
        },
      ),
      GoRoute(
        path: _Routes.loginCode,
        builder: (context, state) => switch (widget.session.state) {
          SessionAwaitingCode(:final server, :final email) => CodeScreen(server: server, email: email),
          _ => const SizedBox.shrink(),
        },
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => _signedIn(
          (session) => MultiBlocProvider(
            key: ValueKey(session.token),
            providers: [
              BlocProvider(
                create: (context) => RebuyCubit(
                  session: session,
                  api: widget.api,
                  purchases: widget.purchases,
                  onUnauthorized: widget.session.expire,
                )..refresh(),
              ),
              BlocProvider(
                create: (context) =>
                    CatalogueCubit(session: session, products: widget.products, onUnauthorized: widget.session.expire)
                      ..refresh(),
              ),
              // Created with its tab, only when the server has the feature.
              BlocProvider(
                create: (context) =>
                    ShiftsCubit(session: session, api: widget.api, onUnauthorized: widget.session.expire)..refresh(),
              ),
              BlocProvider(
                create: (context) => ShoppingListCubit(shoppingList: widget.shoppingList, products: widget.products),
              ),
              BlocProvider(
                create: (context) => OrdersCubit(
                  purchases: widget.purchases,
                  // The features are read again at start-up: ask the session of the moment.
                  loadRanking: () async => switch (widget.session.state) {
                    SessionLoggedIn(:final session) when session.server.features.contains('ranking') =>
                      widget.api.ranking(session),
                    _ => null,
                  },
                ),
              ),
            ],
            child: const HomeScreen(),
          ),
        ),
        // Under the home: a screen opened from its link can go back to it.
        routes: [
          GoRoute(
            path: 'products/:id',
            redirect: (context, state) => int.tryParse(state.pathParameters['id']!) == null ? '/' : null,
            builder: (context, state) {
              final productId = int.parse(state.pathParameters['id']!);
              return _signedIn(
                (session) => BlocProvider(
                  create: (context) => ProductCubit(
                    productId: productId,
                    session: session,
                    products: widget.products,
                    purchases: widget.purchases,
                    onUnauthorized: widget.session.expire,
                  ),
                  child: ProductScreen(
                    productId: productId,
                    link: widget.webAddress?.replace(fragment: '/products/$productId'),
                  ),
                ),
              );
            },
          ),
          GoRoute(
            path: 'orders/:id',
            redirect: (context, state) => int.tryParse(state.pathParameters['id']!) == null ? '/' : null,
            builder: (context, state) {
              final orderId = int.parse(state.pathParameters['id']!);
              return _signedIn(
                (session) => BlocProvider(
                  create: (context) =>
                      OrderCubit(orderId: orderId, purchases: widget.purchases, products: widget.products),
                  child: const OrderScreen(),
                ),
              );
            },
          ),
          GoRoute(
            path: 'stats/:month',
            redirect: (context, state) => parseMonthKey(state.pathParameters['month']!) == null ? '/' : null,
            builder: (context, state) {
              final month = parseMonthKey(state.pathParameters['month']!)!;
              return _signedIn(
                (session) => BlocProvider(
                  create: (context) =>
                      MonthStatsCubit(month: month, purchases: widget.purchases, products: widget.products),
                  child: const MonthStatsScreen(),
                ),
              );
            },
          ),
          GoRoute(
            path: 'about',
            builder: (context, state) => _signedIn(
              (session) => BlocProvider(
                create: (context) => AboutCubit(
                  purchases: widget.purchases,
                  products: widget.products,
                  loadRanking: session.server.features.contains('ranking') ? () => widget.api.ranking(session) : null,
                ),
                child: const AboutScreen(),
              ),
            ),
          ),
          GoRoute(
            path: 'categories/:category/products',
            builder: (context, state) => _signedIn(
              (session) => BlocProvider(
                create: (context) => MonthStatsCubit(
                  month: DateTime.now(),
                  category: state.pathParameters['category'],
                  purchases: widget.purchases,
                  products: widget.products,
                ),
                child: const CategoryProductsScreen(),
              ),
            ),
          ),
          GoRoute(
            path: 'stats/:month/categories/:category',
            redirect: (context, state) => parseMonthKey(state.pathParameters['month']!) == null ? '/' : null,
            builder: (context, state) {
              final month = parseMonthKey(state.pathParameters['month']!)!;
              final category = state.pathParameters['category']!;
              return _signedIn(
                (session) => BlocProvider(
                  create: (context) => MonthStatsCubit(
                    month: month,
                    category: category,
                    purchases: widget.purchases,
                    products: widget.products,
                  ),
                  child: const MonthStatsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    ],
  );

  String? _redirect(GoRouterState state) {
    final signedOutLocation = _signedOutLocations.contains(state.matchedLocation);
    final session = widget.session.state;
    if (session is SessionLoggedIn) {
      final requested = _requested;
      _requested = null;
      return signedOutLocation ? requested ?? '/' : null;
    }
    if (!signedOutLocation) {
      _requested = state.uri.toString();
    }
    if (session is SessionNoServer) {
      // The link was to a page of a cooperative that is no longer known.
      _requested = null;
    }
    return switch (session) {
      SessionLoading() => _Routes.loading,
      SessionNoServer() => _Routes.server,
      SessionLoggedOut() => _Routes.login,
      SessionAwaitingCode() => _Routes.loginCode,
      SessionLoggedIn() => null,
    };
  }

  /// A screen of the signed-in member, with their [Session] in scope.
  Widget _signedIn(Widget Function(Session session) builder) => switch (widget.session.state) {
    SessionLoggedIn(:final session) => RepositoryProvider.value(value: session, child: builder(session)),
    _ => const SizedBox.shrink(),
  };

  @override
  void dispose() {
    _router.dispose();
    _sessionChanges.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: widget.api),
      RepositoryProvider.value(value: widget.shoppingList),
    ],
    child: BlocProvider.value(
      value: widget.session,
      child: MaterialApp.router(
        title: 'Coop Assistant',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF2E7D32)),
        darkTheme: ThemeData(colorSchemeSeed: const Color(0xFF2E7D32), brightness: Brightness.dark),
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: _router,
      ),
    ),
  );
}

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
