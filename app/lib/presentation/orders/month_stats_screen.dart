import 'dart:math' as math;

import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/presentation/common/label_badges.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/common/product_image.dart';
import 'package:coop_assistant/presentation/orders/month_stats_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A month of spending: how much, how it compares, and where it went, by
/// category or by product. Restricted to one category, the same for that
/// category alone: its part of the month and its products.
class MonthStatsScreen extends StatelessWidget {
  const MonthStatsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<MonthStatsCubit, MonthStatsState>(
    builder: (context, state) => Scaffold(
      appBar: AppBar(title: Text(state.category ?? 'Statistiques')),
      body: _body(context, state),
    ),
  );

  Widget _body(BuildContext context, MonthStatsState state) {
    if (!state.loaded) {
      return const SizedBox.shrink();
    }
    final stats = state.stats;
    final inCategory = state.category != null;
    final shares = !inCategory && state.breakdown == StatsBreakdown.categories ? stats.byCategory : stats.byProduct;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _MonthPicker(state),
            MonthSummaryCard(stats, shareOfMonth: state.shareOfMonth),
            if (state.totals.length > 1) _MonthlyBars(state),
            if (state.category case final category?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: FilledButton.tonalIcon(
                  onPressed: () => context.push('/categories/${Uri.encodeComponent(category)}/products'),
                  icon: const Icon(Icons.list_alt),
                  label: const Text('Tous les produits achetés'),
                ),
              ),
            if (stats.orderCount == 0)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  inCategory ? 'Aucun achat dans cette catégorie ce mois-ci.' : 'Aucune visite ce mois-ci.',
                  textAlign: TextAlign.center,
                ),
              )
            else ...[
              if (state.hasLabels) ..._labelShares(context, stats),
              _breakdownHeader(context, state),
              for (final share in shares) _shareTile(context, state, share),
            ],
          ],
        ),
      ),
    );
  }

  /// The part of the month's spending that went to each label.
  List<Widget> _labelShares(BuildContext context, MonthStats stats) {
    final theme = Theme.of(context);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text('Bio et local', style: theme.textTheme.titleMedium),
      ),
      for (final label in ProductLabel.values)
        _ShareTile(
          SpendingShare(label: labelName(label), amount: stats.byLabel[label] ?? 0, share: stats.labelShare(label)),
          icon: labelIcon(label),
        ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          "D'après les labels actuels des produits. Un produit bio et local compte dans les deux.",
          style: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
    ];
  }

  Widget _breakdownHeader(BuildContext context, MonthStatsState state) {
    if (state.category != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text('Produits', style: Theme.of(context).textTheme.titleMedium),
      );
    }
    final cubit = context.read<MonthStatsCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: SegmentedButton<StatsBreakdown>(
        segments: const [
          ButtonSegment(
            value: StatsBreakdown.categories,
            icon: Icon(Icons.category_outlined),
            label: Text('Catégories'),
          ),
          ButtonSegment(
            value: StatsBreakdown.products,
            icon: Icon(Icons.shopping_basket_outlined),
            label: Text('Produits'),
          ),
        ],
        selected: {state.breakdown},
        onSelectionChanged: (selection) => cubit.showBreakdown(selection.single),
      ),
    );
  }

  Widget _shareTile(BuildContext context, MonthStatsState state, SpendingShare share) => _ShareTile(
    share,
    hasImage: share.productId != null && state.productsWithImage.contains(share.productId),
    onTap: switch (share.productId) {
      final productId? => () => context.push('/products/$productId'),
      null => () => context.push('/stats/${monthKey(state.month)}/categories/${Uri.encodeComponent(share.label)}'),
    },
  );
}

class _MonthPicker extends StatelessWidget {
  const _MonthPicker(this.state);

  final MonthStatsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MonthStatsCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Mois précédent',
            onPressed: state.hasPrevious ? cubit.previousMonth : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              monthLabel(state.month),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: 'Mois suivant',
            onPressed: state.hasNext ? cubit.nextMonth : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

/// A month at a glance: what was spent, against the month before and the same
/// month a year before, in how many tickets. [onTap] makes the card a link.
class MonthSummaryCard extends StatelessWidget {
  const MonthSummaryCard(
    this.stats, {
    this.title = 'Dépensé',
    this.margin = const EdgeInsets.fromLTRB(16, 8, 16, 0),
    this.shareOfMonth,
    this.rank,
    this.onTap,
    super.key,
  });

  /// The household's place among all households that month, when known.
  final MonthRank? rank;

  final MonthStats stats;

  /// For a category: its part of the month, shown instead of the average basket.
  final double? shareOfMonth;
  final String title;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onCard = scheme.onPrimaryContainer;
    final DateTime(:year, month: monthOfYear) = stats.month;
    final changes = [
      if (stats.change case final change?)
        _ChangeLine(change, text: changeLabel(change, DateTime(year, monthOfYear - 1))),
      if (stats.yearChange case final change?)
        _ChangeLine(change, text: yearChangeLabel(change, DateTime(year - 1, monthOfYear))),
    ];
    return Card.filled(
      margin: margin,
      color: scheme.primaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: theme.textTheme.labelLarge!.copyWith(color: onCard)),
                  ),
                  if (onTap != null) Icon(Icons.insights, size: 20, color: onCard),
                ],
              ),
              Text(
                priceLabel(stats.total),
                style: theme.textTheme.displaySmall!.copyWith(color: onCard, fontWeight: FontWeight.w700),
              ),
              if (changes.isNotEmpty) ...[
                const SizedBox(height: 4),
                // Side by side, or one under the other when the card is narrow.
                Wrap(spacing: 16, runSpacing: 4, children: changes),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _Figure(label: 'Visites', value: '${stats.orderCount}'),
                  ),
                  Expanded(
                    child: _Figure(label: 'Articles', value: '${stats.itemCount}'),
                  ),
                  Expanded(
                    child: switch (shareOfMonth) {
                      final share? => _Figure(label: 'Part du mois', value: percentLabel(share)),
                      null => _Figure(label: 'Panier moyen', value: priceLabel(stats.averageBasket)),
                    },
                  ),
                ],
              ),
              if (rank case final rank?) ...[
                const SizedBox(height: 14),
                _RankLine(icon: Icons.euro, text: amountRankLabel(rankPercentile(rank.amountRank, rank.households))),
                const SizedBox(height: 4),
                _RankLine(
                  icon: Icons.storefront_outlined,
                  text: ordersRankLabel(rankPercentile(rank.ordersRank, rank.households)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// How the month's spending moved from another month, in the card's ink.
class _ChangeLine extends StatelessWidget {
  const _ChangeLine(this.change, {required this.text});

  final double change;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(change >= 0 ? Icons.trending_up : Icons.trending_down, size: 18, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text, style: theme.textTheme.bodyMedium!.copyWith(color: color)),
        ),
      ],
    );
  }
}

/// One line of the household's ranking, in the card's ink.
class _RankLine extends StatelessWidget {
  const _RankLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: theme.textTheme.bodySmall!.copyWith(color: color)),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall!.copyWith(color: color)),
        Text(
          value,
          style: theme.textTheme.titleLarge!.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Twelve months around the one shown, one bar each; a bar opens its month.
class _MonthlyBars extends StatefulWidget {
  const _MonthlyBars(this.state);

  final MonthStatsState state;

  @override
  State<_MonthlyBars> createState() => _MonthlyBarsState();
}

class _MonthlyBarsState extends State<_MonthlyBars> {
  static const _barCount = 12;

  /// The first month of the window, once placed.
  DateTime? _firstMonth;

  /// The index of the window's first month in [totals]: it stays put while the
  /// shown month is inside it (tapping a bar moves nothing), and slides just
  /// enough to bring the shown month back in. It always stays full.
  int _first(List<({DateTime month, double total})> totals, int shown) {
    final placed = _firstMonth == null ? -1 : totals.indexWhere((month) => month.month == _firstMonth);
    final first = barWindowStart(
      placed: placed < 0 ? null : placed,
      shown: shown,
      length: totals.length,
      size: _barCount,
    );
    if (totals.isNotEmpty) {
      _firstMonth = totals[first].month;
    }
    return first;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Twelve months, at first ending at the one shown.
    final totals = state.totals;
    final shown = math.max(0, totals.indexWhere((month) => month.month == state.month));
    final first = _first(totals, shown);
    final months = totals.sublist(first, math.min(totals.length, first + _barCount));
    final highest = months.map((month) => month.total).fold<double>(0, math.max);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: SizedBox(
        height: 132,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final month in months)
              Expanded(
                child: Tooltip(
                  message: '${monthLabel(month.month)} : ${priceLabel(month.total)}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => context.read<MonthStatsCubit>().showMonth(month.month),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: highest == 0 ? 0 : math.max(month.total / highest, 0.02),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: month.month == state.month ? scheme.primary : scheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            monthInitialLabel(month.month),
                            style: theme.textTheme.labelSmall!.copyWith(
                              color: month.month == state.month ? scheme.primary : scheme.onSurfaceVariant,
                              fontWeight: month.month == state.month ? FontWeight.w700 : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A category, a product or a label: what was spent on it, and its part of the month.
class _ShareTile extends StatelessWidget {
  const _ShareTile(this.share, {this.hasImage = false, this.icon, this.onTap});

  final SpendingShare share;
  final bool hasImage;

  /// Shown first, for a label.
  final IconData? icon;

  /// Opens the product, or the category.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final productId = share.productId;
    final muted = theme.textTheme.bodySmall!.copyWith(color: scheme.onSurfaceVariant);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (productId != null) ...[
              ProductImage(productId: productId, hasImage: hasImage, size: 40),
              const SizedBox(width: 12),
            ],
            if (icon != null) ...[Icon(icon, color: scheme.primary), const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(share.label, style: theme.textTheme.bodyLarge)),
                      const SizedBox(width: 8),
                      Text(
                        priceLabel(share.amount),
                        style: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: share.share,
                            minHeight: 8,
                            backgroundColor: scheme.surfaceContainerHighest,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 44,
                        child: Text(percentLabel(share.share), style: muted, textAlign: TextAlign.end),
                      ),
                    ],
                  ),
                  if (share.quantity case final quantity? when share.uom != null) ...[
                    const SizedBox(height: 2),
                    Text(quantityLabel(quantity, share.uom!), style: muted),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
