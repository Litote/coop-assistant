import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/domain/orders/orders.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/orders/month_stats_screen.dart';
import 'package:coop_assistant/presentation/orders/orders_cubit.dart';
import 'package:coop_assistant/presentation/rebuy/consent_prompt.dart';
import 'package:coop_assistant/presentation/rebuy/rebuy_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The member's past tickets, by month. The consent, the sync and its errors
/// are the purchase history's, shared with the "buy again" tab.
class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<RebuyCubit, RebuyState>(
    builder: (context, history) => Column(
      children: [
        if (history.busy) const LinearProgressIndicator(),
        if (history.errorCode case final code?)
          MaterialBanner(
            content: Text(errorMessage(code)),
            actions: [
              TextButton(onPressed: () => context.read<RebuyCubit>().refresh(), child: const Text('Réessayer')),
            ],
          ),
        Expanded(
          child: history.consent == false
              ? const PurchaseHistoryConsentPrompt()
              : BlocBuilder<OrdersCubit, OrdersState>(builder: (context, state) => _orders(context, state, history)),
        ),
      ],
    ),
  );

  Widget _orders(BuildContext context, OrdersState state, RebuyState history) {
    if (state.orders.isEmpty) {
      if (!state.loaded || history.busy || history.consent == null) {
        return const SizedBox.shrink();
      }
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Aucune commande pour l\'instant.', textAlign: TextAlign.center),
        ),
      );
    }
    final showBuyer = severalBuyers(state.orders);
    final rows = <Widget>[
      for (final month in ordersByMonth(state.orders)) ...[
        // Each month opens on its figures; the card leads to its statistics.
        MonthSummaryCard(
          monthStats(state.orders, month.month, const {}),
          title: monthLabel(month.month),
          margin: const EdgeInsets.fromLTRB(12, 16, 12, 8),
          rank: state.ranks[month.month],
          onTap: () => context.push('/stats/${monthKey(month.month)}'),
        ),
        _MonthCard(month, showBuyer: showBuyer),
      ],
      const SizedBox(height: 16),
    ];
    return RefreshIndicator(
      onRefresh: () => context.read<RebuyCubit>().refresh(),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(children: rows),
        ),
      ),
    );
  }
}

/// The tickets of one month, together on a card.
class _MonthCard extends StatelessWidget {
  const _MonthCard(this.month, {required this.showBuyer});

  final OrderMonth month;
  final bool showBuyer;

  @override
  Widget build(BuildContext context) => Card.filled(
    margin: const EdgeInsets.symmetric(horizontal: 12),
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (index, order) in month.orders.indexed) ...[
          if (index > 0) const Divider(height: 1, indent: 80),
          _OrderTile(order, showBuyer: showBuyer),
        ],
      ],
    ),
  );
}

class _OrderTile extends StatelessWidget {
  const _OrderTile(this.order, {required this.showBuyer});

  final Order order;

  /// The household's tickets are mixed: say whose each one is.
  final bool showBuyer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return InkWell(
      onTap: () => context.push('/orders/${order.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
        child: Row(
          children: [
            _DateBadge(order.date),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(articleCountLabel(order.itemCount), style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 14, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          [timeLabel(order.date), if (showBuyer && order.buyer != null) order.buyer!].join(' · '),
                          style: muted,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (order.hasReturn) ...[const SizedBox(height: 6), _ReturnTag()],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(priceLabel(order.total), style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w600)),
            Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// The day of the ticket, like a calendar leaf: "VEN." over "27".
class _DateBadge extends StatelessWidget {
  const _DateBadge(this.date);

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      width: 52,
      height: 56,
      decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(14)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            weekdayShortLabel(date),
            style: text.labelSmall!.copyWith(color: scheme.onPrimaryContainer, letterSpacing: 0.8),
          ),
          Text(
            dayOfMonthLabel(date),
            style: text.titleLarge!.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReturnTag extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(8)),
      child: Text(
        'avec retour',
        style: Theme.of(context).textTheme.labelSmall!.copyWith(color: scheme.onTertiaryContainer),
      ),
    );
  }
}
