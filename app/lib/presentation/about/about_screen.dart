import 'package:coop_assistant/domain/orders/month_stats.dart';
import 'package:coop_assistant/domain/orders/year_profile.dart';
import 'package:coop_assistant/presentation/about/about_cubit.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "À propos": the household's last twelve months at a glance.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('À propos')),
    body: BlocBuilder<AboutCubit, AboutState>(
      builder: (context, state) {
        if (!state.loaded) {
          return const Center(child: CircularProgressIndicator());
        }
        final profile = state.profile;
        if (profile.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text('Aucun achat sur les 12 derniers mois.', textAlign: TextAlign.center),
            ),
          );
        }
        final yearAgo = DateTime(state.now.year - 1, state.now.month, state.now.day);
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                'Vos 12 derniers mois, depuis le ${longDayLabel(yearAgo)}',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
            _YearCard(profile: profile, rank: state.yearRank),
            if (profile.topCategories.isNotEmpty) ...[
              const _SectionTitle('Vos catégories préférées'),
              for (final (index, category) in profile.topCategories.indexed)
                ListTile(
                  leading: _Podium(index + 1),
                  title: Text(category.label),
                  subtitle: Text('${percentLabel(category.share)} de vos dépenses'),
                  trailing: Text(priceLabel(category.amount)),
                  onTap: () =>
                      context.push('/stats/${monthKey(state.now)}/categories/${Uri.encodeComponent(category.label)}'),
                ),
            ],
            if (profile.topSlots.isNotEmpty) ...[
              const _SectionTitle('Vos moments préférés pour faire vos courses'),
              for (final (index, slot) in profile.topSlots.indexed)
                ListTile(
                  leading: _Podium(index + 1),
                  title: Text(shoppingSlotLabel(slot.weekday, slot.slot.label)),
                  trailing: Text(visitCountLabel(slot.visits)),
                ),
            ],
          ],
        );
      },
    ),
  );
}

/// What was spent and how often, against the twelve months before, and the rank.
class _YearCard extends StatelessWidget {
  const _YearCard({required this.profile, required this.rank});

  final YearProfile profile;
  final PeriodRank? rank;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimaryContainer;
    final rank = this.rank;
    return Card.filled(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Figure(
                    label: 'Dépensé',
                    value: priceLabel(profile.total),
                    change: switch (profile.totalChange) {
                      final change? =>
                        '${signedPercentLabel(change)} (${priceDeltaLabel(profile.total - profile.previousTotal)})',
                      null => null,
                    },
                  ),
                ),
                Expanded(
                  child: _Figure(
                    label: 'Visites',
                    value: '${profile.visits}',
                    change: switch (profile.visitsChange) {
                      final change? =>
                        '${signedPercentLabel(change)} (${signedCountLabel(profile.visits - profile.previousVisits)})',
                      null => null,
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              profile.previousVisits > 0
                  ? 'Par rapport aux 12 mois précédents'
                  : 'Pas d’achat sur les 12 mois précédents pour comparer',
              style: theme.textTheme.bodySmall!.copyWith(color: ink),
            ),
            if (rank != null) ...[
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
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.change});

  final String label;
  final String value;
  final String? change;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimaryContainer;
    final change = this.change;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium!.copyWith(color: ink)),
        Text(
          value,
          style: theme.textTheme.headlineSmall!.copyWith(color: ink, fontWeight: FontWeight.w700),
        ),
        if (change != null)
          Row(
            children: [
              Icon(change.startsWith('−') ? Icons.trending_down : Icons.trending_up, size: 16, color: ink),
              const SizedBox(width: 4),
              Flexible(
                child: Text(change, style: theme.textTheme.bodySmall!.copyWith(color: ink)),
              ),
            ],
          ),
      ],
    );
  }
}

class _RankLine extends StatelessWidget {
  const _RankLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimaryContainer;
    return Row(
      children: [
        Icon(icon, size: 16, color: ink),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: theme.textTheme.bodySmall!.copyWith(color: ink)),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// "1", "2", "3" in a disc.
class _Podium extends StatelessWidget {
  const _Podium(this.place);

  final int place;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 16,
      backgroundColor: place == 1 ? scheme.primary : scheme.secondaryContainer,
      foregroundColor: place == 1 ? scheme.onPrimary : scheme.onSecondaryContainer,
      child: Text('$place', style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}
