import 'package:coop_assistant/data/repositories/shopping_list_repository.dart';
import 'package:coop_assistant/domain/model/purchase_line.dart';
import 'package:coop_assistant/domain/orders/orders.dart';
import 'package:coop_assistant/domain/shopping/shopping_list.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/common/product_image.dart';
import 'package:coop_assistant/presentation/orders/orders_cubit.dart';
import 'package:coop_assistant/presentation/shopping/add_to_list.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One past ticket: what was bought, and a way to buy it all again.
class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<OrderCubit, OrderState>(
    builder: (context, state) {
      final order = state.order;
      return Scaffold(
        appBar: AppBar(title: Text(order == null ? 'Commande' : 'Commande du ${dayLabel(order.date.toLocal())}')),
        body: switch ((state.loaded, order)) {
          (false, _) => const SizedBox.shrink(),
          (true, null) => const Center(child: Text("Cette commande n'est plus disponible.")),
          (true, final Order order) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                children: [
                  _Header(order),
                  const Divider(height: 1),
                  for (final line in order.lines)
                    _LineTile(line, hasImage: state.productsWithImage.contains(line.productId)),
                ],
              ),
            ),
          ),
        },
      );
    },
  );
}

class _Header extends StatelessWidget {
  const _Header(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(orderDateTimeLabel(order.date), style: text.titleMedium),
          if (order.ref case final ref?) Text(ref),
          if (order.buyer case final buyer?) Text('Acheté par $buyer'),
          const SizedBox(height: 8),
          Text('${articleCountLabel(order.itemCount)} · ${priceLabel(order.total)}', style: text.titleLarge),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () => _addAll(context),
            icon: const Icon(Icons.playlist_add),
            label: const Text('Tout ajouter à ma liste'),
          ),
        ],
      ),
    );
  }

  Future<void> _addAll(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final shoppingList = context.read<ShoppingListRepository>();
    final items = reorderItems(order);
    for (final item in items) {
      await shoppingList.addProduct(productId: item.productId, label: item.name, quantity: item.quantity);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            items.length == 1 ? '1 produit ajouté à la liste' : '${items.length} produits ajoutés à la liste',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile(this.line, {required this.hasImage});

  final PurchaseLine line;
  final bool hasImage;

  @override
  Widget build(BuildContext context) {
    final returned = line.qty < 0;
    final unitPrice = line.qty == 0 ? null : line.totalIncl / line.qty;
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: ProductImage(productId: line.productId, hasImage: hasImage, size: 40),
      title: Text(line.productName),
      subtitle: Text(
        [
          if (returned) 'Retour',
          quantityLabel(line.qty.abs(), line.uom),
          if (unitPrice != null) 'à ${unitPriceLabel(unitPrice, line.uom)}',
        ].join(' '),
      ),
      onTap: () => context.push('/products/${line.productId}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(priceLabel(line.totalIncl)),
          if (returned)
            const SizedBox(width: 48)
          else
            IconButton(
              tooltip: 'Ajouter ${line.productName} à la liste',
              icon: const Icon(Icons.playlist_add),
              onPressed: () => addProductToShoppingList(
                context,
                productId: line.productId,
                name: line.productName,
                uom: line.uom,
                quantity: suggestedQuantity(line.qty, line.uom),
              ),
            ),
        ],
      ),
    );
  }
}
