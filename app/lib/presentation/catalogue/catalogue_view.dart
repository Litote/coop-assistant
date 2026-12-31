import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/prices/reference_price.dart';
import 'package:coop_assistant/domain/shopping/shopping_list.dart';
import 'package:coop_assistant/presentation/catalogue/catalogue_cubit.dart';
import 'package:coop_assistant/presentation/common/label_badges.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/common/product_image.dart';
import 'package:coop_assistant/presentation/common/stock_text.dart';
import 'package:coop_assistant/presentation/shopping/add_to_list.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The shop's catalogue, searchable offline.
class CatalogueView extends StatelessWidget {
  const CatalogueView({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<CatalogueCubit, CatalogueState>(
    builder: (context, state) {
      final cubit = context.read<CatalogueCubit>();
      final products = state.visibleProducts;
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              if (state.busy) const LinearProgressIndicator(),
              if (state.errorCode case final code?)
                MaterialBanner(
                  content: Text(errorMessage(code)),
                  actions: [TextButton(onPressed: cubit.refresh, child: const Text('Réessayer'))],
                ),
              _searchBar(state, cubit),
              if (state.category != null || state.availableLabels.isNotEmpty || state.hasLastSales)
                _filters(context, state, cubit),
              Expanded(
                child: products.isEmpty
                    ? _empty(state)
                    : RefreshIndicator(
                        onRefresh: cubit.refresh,
                        child: ListView.builder(
                          itemCount: products.length,
                          itemBuilder: (context, index) => _productTile(context, products[index]),
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _searchBar(CatalogueState state, CatalogueCubit cubit) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: cubit.search,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'Rechercher un produit',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        if (state.categories.length > 1)
          PopupMenuButton<String?>(
            tooltip: 'Filtrer par catégorie',
            icon: Icon(state.category == null ? Icons.filter_list : Icons.filter_list_alt),
            onSelected: cubit.selectCategory,
            itemBuilder: (context) => [
              const PopupMenuItem(child: Text('Toutes les catégories')),
              for (final category in state.categories)
                CheckedPopupMenuItem(value: category, checked: category == state.category, child: Text(category)),
            ],
          ),
      ],
    ),
  );

  Future<void> _pickUnsoldSince(BuildContext context, CatalogueState state, CatalogueCubit cubit) async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      helpText: 'Produits pas vendus depuis le',
      initialDate: state.unsoldSince ?? DateTime(now.year, now.month - 3, now.day),
      firstDate: DateTime(now.year - 10),
      lastDate: now,
    );
    if (day != null && !cubit.isClosed) {
      cubit.showUnsoldSince(day);
    }
  }

  Widget _filters(BuildContext context, CatalogueState state, CatalogueCubit cubit) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        children: [
          for (final label in state.availableLabels)
            FilterChip(
              avatar: Icon(labelIcon(label)),
              label: Text(labelName(label)),
              selected: state.labels.contains(label),
              onSelected: (_) => cubit.toggleLabel(label),
            ),
          if (state.hasLastSales)
            InputChip(
              avatar: const Icon(Icons.event_busy),
              label: Text(switch (state.unsoldSince) {
                final day? => 'Pas vendus depuis le ${fullDayLabel(day)}',
                null => 'Pas vendus depuis…',
              }),
              selected: state.unsoldSince != null,
              showCheckmark: false,
              onPressed: () => _pickUnsoldSince(context, state, cubit),
              onDeleted: state.unsoldSince == null ? null : () => cubit.showUnsoldSince(null),
            ),
          if (state.category case final category?)
            InputChip(label: Text(category), onDeleted: () => cubit.selectCategory(null)),
        ],
      ),
    ),
  );

  Widget _productDetails(Product product) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text([product.category, ?_referencePrice(product)].join(' · ')),
      if (product.lastSale != null || product.stock != null)
        Wrap(
          children: [
            if (product.lastSale case final day?)
              Text('Dernière vente : ${dayLabel(day)}${product.stock == null ? '' : ' · '}'),
            if (product.stock case final stock?) StockText(stock, uom: product.uom),
          ],
        ),
      if (product.labels.isNotEmpty) ...[const SizedBox(height: 4), LabelBadges(product.labels)],
    ],
  );

  String? _referencePrice(Product product) => switch (referencePrice(product)) {
    final reference? => referencePriceLabel(reference),
    null => null,
  };

  Widget _productTile(BuildContext context, Product product) => ListTile(
    leading: ProductImage(productId: product.id, hasImage: product.hasImage, size: 48),
    title: Text(product.name),
    subtitle: _productDetails(product),
    contentPadding: const EdgeInsets.only(left: 16, right: 4),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(unitPriceLabel(product.priceIncl, product.uom), style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          tooltip: 'Ajouter ${product.name} à la liste',
          icon: const Icon(Icons.playlist_add),
          onPressed: () => addProductToShoppingList(
            context,
            productId: product.id,
            name: product.name,
            uom: product.uom,
            quantity: quantityStep(product.uom) == 1 ? 1 : 0.5,
          ),
        ),
      ],
    ),
    onTap: () => context.push('/products/${product.id}'),
  );

  Widget _empty(CatalogueState state) {
    if (state.products.isNotEmpty) {
      return const Center(child: Text('Aucun produit ne correspond à votre recherche.'));
    }
    return state.busy
        ? const SizedBox.shrink()
        : const Center(child: Text("Le catalogue n'a pas encore pu être chargé."));
  }
}
