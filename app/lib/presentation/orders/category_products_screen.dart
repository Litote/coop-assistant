import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/common/product_image.dart';
import 'package:coop_assistant/presentation/orders/month_stats_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every product the member bought in one category over the whole history
/// (five years), the most spent on first.
class CategoryProductsScreen extends StatelessWidget {
  const CategoryProductsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<MonthStatsCubit, MonthStatsState>(
    builder: (context, state) {
      final products = state.allProducts;
      final theme = Theme.of(context);
      final total = products.fold<double>(0, (sum, product) => sum + product.amount);
      return Scaffold(
        appBar: AppBar(title: Text(state.category ?? 'Produits')),
        body: !state.loaded
            ? const SizedBox.shrink()
            : products.isEmpty
            ? const Center(child: Text('Aucun produit acheté dans cette catégorie.'))
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${productsBoughtLabel(products.length)} en 5 ans',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              '${priceLabel(total)} au total',
                              style: theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      for (final product in products)
                        _ProductTile(product, hasImage: state.productsWithImage.contains(product.productId)),
                    ],
                  ),
                ),
              ),
      );
    },
  );
}

class _ProductTile extends StatelessWidget {
  const _ProductTile(this.product, {required this.hasImage});

  final ProductPurchases product;
  final bool hasImage;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: ProductImage(productId: product.productId, hasImage: hasImage, size: 40),
    title: Text(product.name),
    subtitle: Text(
      '${purchaseCountLabel(product.ticketCount)} · ${quantityLabel(product.quantity, product.uom)} au total\n'
      'Dernier achat le ${fullDayLabel(product.lastPurchase.toLocal())}',
    ),
    isThreeLine: true,
    trailing: Text(
      priceLabel(product.amount),
      style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
    ),
    onTap: () => context.push('/products/${product.productId}'),
  );
}
