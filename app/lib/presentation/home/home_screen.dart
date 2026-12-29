import 'package:coop_assistant/domain/shopping/shopping_list.dart';
import 'package:coop_assistant/presentation/catalogue/catalogue_view.dart';
import 'package:coop_assistant/presentation/orders/orders_view.dart';
import 'package:coop_assistant/presentation/rebuy/rebuy_screen.dart';
import 'package:coop_assistant/presentation/session/session_cubit.dart';
import 'package:coop_assistant/presentation/shifts/shifts_cubit.dart';
import 'package:coop_assistant/presentation/shifts/shifts_view.dart';
import 'package:coop_assistant/presentation/shopping/shopping_list_cubit.dart';
import 'package:coop_assistant/presentation/shopping/shopping_list_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The tabs, in the order of the bar.
enum _HomeTab {
  shifts('Mes créneaux'),
  orders('Visites'),
  shoppingList('Ma liste'),
  rebuy('À racheter'),
  catalogue('Catalogue');

  const _HomeTab(this.title);

  final String title;
}

/// The signed-in member's home: one tab per feature. It opens on the first one,
/// the shifts when the server has them.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// `null` until the member picks one.
  _HomeTab? _picked;

  @override
  Widget build(BuildContext context) {
    // The features are read again at start-up: the shifts may come, or go, afterwards.
    final hasShifts = context.select<SessionCubit, bool>(
      (session) => switch (session.state) {
        SessionLoggedIn(:final session) => session.server.features.contains('shifts'),
        _ => false,
      },
    );
    final tabs = [
      for (final tab in _HomeTab.values)
        if (hasShifts || tab != _HomeTab.shifts) tab,
    ];
    final picked = _picked;
    final tab = tabs.contains(picked) ? picked! : tabs.first;
    return Scaffold(
      appBar: AppBar(
        title: Text(tab.title),
        actions: [
          PopupMenuButton<void>(
            key: const ValueKey('account-menu'),
            itemBuilder: (context) => [
              PopupMenuItem(onTap: () => context.push('/about'), child: const Text('À propos')),
              PopupMenuItem(onTap: () => context.read<SessionCubit>().logout(), child: const Text('Se déconnecter')),
            ],
          ),
        ],
      ),
      // The tabs stay alive: switching back keeps the search and the scroll position.
      body: Column(
        children: [
          const _ServerUnreachableBanner(),
          Expanded(
            child: IndexedStack(
              index: tab.index,
              children: [
                // Its place is kept without the feature, so that the others keep their state.
                if (hasShifts) const ShiftsView() else const SizedBox.shrink(),
                const OrdersView(),
                const ShoppingListTab(),
                const RebuyView(),
                const CatalogueView(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabs.indexOf(tab),
        onDestinationSelected: (index) {
          setState(() => _picked = tabs[index]);
          if (tabs[index] == _HomeTab.shifts) {
            // The day may have changed since the last answer.
            context.read<ShiftsCubit>().refresh();
          }
        },
        destinations: [
          if (hasShifts) const NavigationDestination(icon: Icon(Icons.event_available_outlined), label: 'Créneaux'),
          const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Visites'),
          NavigationDestination(
            // How many lines are still to buy.
            icon: BlocBuilder<ShoppingListCubit, ShoppingListView>(
              builder: (context, list) => Badge(
                isLabelVisible: list.toBuy.isNotEmpty,
                label: Text('${list.toBuy.length}'),
                child: const Icon(Icons.checklist),
              ),
            ),
            label: 'Liste',
          ),
          const NavigationDestination(icon: Icon(Icons.replay), label: 'À racheter'),
          const NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Catalogue'),
        ],
      ),
    );
  }
}

/// Shown once the cooperative's address has stopped answering for a while: it
/// may have moved, and nothing else would tell the member.
class _ServerUnreachableBanner extends StatelessWidget {
  const _ServerUnreachableBanner();

  @override
  Widget build(BuildContext context) => BlocBuilder<SessionCubit, SessionState>(
    builder: (context, state) => switch (state) {
      SessionLoggedIn(:final session, serverUnreachable: true) => MaterialBanner(
        leading: const Icon(Icons.cloud_off),
        content: Text(
          '${session.server.name} ne répond plus depuis plusieurs jours. '
          "Si votre coopérative a changé d'adresse, indiquez la nouvelle.",
        ),
        actions: [
          TextButton(onPressed: () => context.read<SessionCubit>().checkServer(), child: const Text('Réessayer')),
          TextButton(onPressed: () => _confirmChange(context), child: const Text("Changer d'adresse")),
        ],
      ),
      _ => const SizedBox.shrink(),
    },
  );

  Future<void> _confirmChange(BuildContext context) async {
    final session = context.read<SessionCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Changer d'adresse ?"),
        content: const Text(
          'Vous serez déconnecté et vos achats seront rechargés depuis la nouvelle adresse. '
          'Votre liste de courses est conservée.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Changer')),
        ],
      ),
    );
    if (confirmed ?? false) {
      await session.changeServer();
    }
  }
}
