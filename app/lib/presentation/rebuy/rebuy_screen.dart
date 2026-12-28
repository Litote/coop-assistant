import 'package:coop_assistant/data/repositories/shopping_list_repository.dart';
import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/orders/orders.dart';
import 'package:coop_assistant/domain/shopping/shopping_list.dart';
import 'package:coop_assistant/domain/suggestions/rebuy_suggestions.dart';
import 'package:coop_assistant/presentation/catalogue/catalogue_cubit.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/rebuy/consent_prompt.dart';
import 'package:coop_assistant/presentation/rebuy/rebuy_cubit.dart';
import 'package:coop_assistant/presentation/shopping/add_to_list.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Products the member is about to run out of.
class RebuyView extends StatelessWidget {
  const RebuyView({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<RebuyCubit, RebuyState>(
    builder: (context, state) => Column(
      children: [
        if (state.busy) const LinearProgressIndicator(),
        if (state.errorCode case final code?)
          MaterialBanner(
            content: Text(errorMessage(code)),
            actions: [
              TextButton(onPressed: () => context.read<RebuyCubit>().refresh(), child: const Text('Réessayer')),
            ],
          ),
        Expanded(child: _body(context, state)),
      ],
    ),
  );

  Widget _body(BuildContext context, RebuyState state) {
    if (state.consent == false) {
      return const PurchaseHistoryConsentPrompt();
    }
    if (state.suggestions.isEmpty) {
      if (state.busy || (state.consent == null && !state.hasHistory)) {
        return const SizedBox.shrink();
      }
      return _Message(
        state.hasHistory
            ? "Rien à racheter pour l'instant."
            : "Aucun achat trouvé pour l'instant. Les suggestions apparaîtront après quelques passages en caisse.",
      );
    }
    final catalogue = context.select<CatalogueCubit, List<Product>>((cubit) => cubit.state.products);
    final due = dueItems(state.suggestions, catalogueIds: {for (final product in catalogue) product.id});
    final headerCount = due.isEmpty ? 0 : 1;
    return RefreshIndicator(
      onRefresh: () => context.read<RebuyCubit>().refresh(),
      child: Align(
        alignment: Alignment.topCenter,
        // Keeps the list readable on a wide (web, tablet) window.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.separated(
            itemCount: state.suggestions.length + headerCount,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) =>
                index < headerCount ? _AddDueButton(due) : _SuggestionTile(state.suggestions[index - headerCount]),
          ),
        ),
      ),
    );
  }
}

/// Puts every product due on the list at once, with a way back.
class _AddDueButton extends StatefulWidget {
  const _AddDueButton(this.items);

  final List<ReorderItem> items;

  @override
  State<_AddDueButton> createState() => _AddDueButtonState();
}

class _AddDueButtonState extends State<_AddDueButton> {
  var _adding = false;

  /// The message offering to undo the last addition, while it is shown.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _undo;

  @override
  Widget build(BuildContext context) {
    final count = widget.items.length;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: FilledButton.tonalIcon(
        onPressed: _adding ? null : _addAll,
        icon: const Icon(Icons.playlist_add),
        label: Text(count == 1 ? 'Ajouter le produit à racheter' : 'Ajouter les $count produits à racheter'),
      ),
    );
  }

  Future<void> _addAll() async {
    final messenger = ScaffoldMessenger.of(context);
    final shoppingList = context.read<ShoppingListRepository>();
    final items = widget.items;
    setState(() => _adding = true);
    try {
      final added = await shoppingList.addMissingProducts(items);
      if (added.isNotEmpty) {
        _showUndo(messenger, shoppingList, added);
      } else if (_undo == null) {
        // Otherwise the way back stays on screen: pressing twice must not lose it.
        _showAlreadyListed(messenger, items.length);
      }
    } finally {
      if (mounted) {
        setState(() => _adding = false);
      }
    }
  }

  void _showUndo(ScaffoldMessengerState messenger, ShoppingListRepository shoppingList, List<ShoppingItem> added) {
    messenger.hideCurrentSnackBar();
    final undo = messenger.showSnackBar(
      SnackBar(
        content: Text(
          added.length == 1 ? '1 produit ajouté à la liste' : '${added.length} produits ajoutés à la liste',
        ),
        duration: const Duration(seconds: 6),
        // With an action, it would otherwise stay until dismissed.
        persist: false,
        action: SnackBarAction(label: 'Annuler', onPressed: () => shoppingList.removeUntouched(added)),
      ),
    );
    _undo = undo;
    undo.closed.whenComplete(() {
      if (_undo == undo) {
        _undo = null;
      }
    });
  }

  void _showAlreadyListed(ScaffoldMessengerState messenger, int count) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(count == 1 ? 'Ce produit est déjà dans votre liste' : 'Ces produits sont déjà dans votre liste'),
        duration: const Duration(seconds: 2),
      ),
    );
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile(this.suggestion);

  final RebuySuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final due = suggestion.status == RebuyStatus.due;
    final price = suggestion.lastUnitPrice;
    final habit =
        'Habituellement ${quantityLabel(suggestion.usualQuantity, suggestion.uom)} '
        'tous les ${suggestion.usualIntervalDays} jours';
    final total =
        'Acheté ${suggestion.purchaseCount} fois en 5 ans '
        '(${quantityLabel(suggestion.totalQuantity, suggestion.uom)} au total)';
    final lastPurchase =
        'Dernier achat le ${dayLabel(suggestion.lastPurchase)}'
        '${price == null ? '' : ' à ${unitPriceLabel(price, suggestion.uom)}'}';
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      title: Text(suggestion.productName),
      onTap: () => context.push('/products/${suggestion.productId}'),
      // The status sits under the name: beside it, it squeezed the text on a phone.
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: due ? colors.errorContainer : colors.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Text(
                  due ? 'À racheter' : 'Bientôt',
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium!.copyWith(color: due ? colors.onErrorContainer : colors.onSecondaryContainer),
                ),
              ),
            ),
          ),
          Text(habit),
          Text(total),
          Text(lastPurchase),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Ajouter ${suggestion.productName} à la liste',
            icon: const Icon(Icons.playlist_add),
            onPressed: () => addProductToShoppingList(
              context,
              productId: suggestion.productId,
              name: suggestion.productName,
              uom: suggestion.uom,
              quantity: suggestedQuantity(suggestion.usualQuantity, suggestion.uom),
            ),
          ),
          IconButton(
            tooltip: 'Ne plus proposer ${suggestion.productName}',
            icon: const Icon(Icons.visibility_off_outlined),
            onPressed: () => _hide(context),
          ),
        ],
      ),
    );
  }

  /// Hides at once, with a way back: the button sits next to "add".
  Future<void> _hide(BuildContext context) async {
    final cubit = context.read<RebuyCubit>();
    final messenger = ScaffoldMessenger.of(context);
    await cubit.hide(suggestion.productId);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${suggestion.productName} ne sera plus proposé'),
          action: SnackBarAction(label: 'Annuler', onPressed: () => cubit.unhide(suggestion.productId)),
        ),
      );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}
