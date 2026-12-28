import 'package:coop_assistant/domain/shifts/member_shifts.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/shifts/shifts_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// "Mes créneaux": the next shift, the status and the points. Read only.
class ShiftsView extends StatelessWidget {
  const ShiftsView({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ShiftsCubit, ShiftsState>(
    builder: (context, state) {
      final cubit = context.read<ShiftsCubit>();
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
              if (state.shifts case final shifts?)
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: cubit.refresh,
                    child: _Shifts(shifts: shifts, now: cubit.now()),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _Shifts extends StatelessWidget {
  const _Shifts({required this.shifts, required this.now});

  final MemberShifts shifts;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final upcoming = shifts.upcoming(now);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _NextShiftCard(shift: upcoming.firstOrNull, now: now),
        if (shifts.status case final status?) _StatusTile(status: status, until: shifts.statusUntil),
        if (shifts.teamPoints case final points?)
          ListTile(
            leading: const Icon(Icons.groups_outlined),
            title: const Text('Compteur de votre équipe'),
            subtitle: Text(points < 0 ? 'Négatif : vous avez des services à rattraper' : '0 quand vous êtes à jour'),
            trailing: _Points(points),
          ),
        ListTile(
          leading: const Icon(Icons.savings_outlined),
          title: Text(shifts.teamPoints == null ? "Compteur de l'équipe volante" : "Services d'avance"),
          subtitle: shifts.teamPoints == null ? null : const Text('Points gagnés en plus de vos services habituels'),
          trailing: _Points(shifts.advancePoints),
        ),
        if (upcoming.length > 1) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Text('Ensuite', style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final shift in upcoming.skip(1))
            ListTile(
              leading: const Icon(Icons.event_outlined),
              title: Text(shiftDayLabel(shift.start)),
              subtitle: Text(
                [
                  shiftHoursLabel(shift.start, shift.end),
                  shift.name,
                  if (shift.exchangePending) 'échange demandé',
                ].join(' · '),
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: Text(
            [
              if (shifts.updatedAt case final updatedAt?)
                'Données du ${dateTimeLabel(updatedAt)} : un changement plus récent n’apparaît pas encore.',
              'Les échanges et les annulations se font sur le site de la coopérative.',
            ].join('\n'),
            style: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _NextShiftCard extends StatelessWidget {
  const _NextShiftCard({required this.shift, required this.now});

  final Shift? shift;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimaryContainer;
    final body = theme.textTheme.bodyLarge!.copyWith(color: ink);
    final shift = this.shift;
    return Card.filled(
      margin: const EdgeInsets.all(12),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Prochain service', style: theme.textTheme.labelMedium!.copyWith(color: ink)),
            const SizedBox(height: 4),
            if (shift == null)
              Text('Aucun service prévu.', style: body)
            else ...[
              Text(
                shiftDayLabel(shift.start),
                style: theme.textTheme.headlineSmall!.copyWith(color: ink, fontWeight: FontWeight.w700),
              ),
              Text(
                '${shiftHoursLabel(shift.start, shift.end)} · ${daysUntilLabel(daysUntil(shift.start, now))}',
                style: body,
              ),
              Text(shift.name, style: theme.textTheme.bodySmall!.copyWith(color: ink)),
              if (shift.exchangePending) ...[
                const SizedBox(height: 8),
                Text(
                  'Échange demandé : votre présence reste attendue tant que personne n’a repris ce service.',
                  style: theme.textTheme.bodyMedium!.copyWith(color: ink),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({required this.status, required this.until});

  final ShiftStatus status;
  final DateTime? until;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (status) {
      ShiftStatus.upToDate => (Icons.check_circle_outline, scheme.primary),
      ShiftStatus.noShiftDue => (Icons.info_outline, scheme.onSurfaceVariant),
      _ => (Icons.warning_amber, scheme.error),
    };
    final detail = shiftStatusDetail(status, until);
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(shiftStatusLabel(status)),
      subtitle: detail == null ? null : Text(detail),
    );
  }
}

class _Points extends StatelessWidget {
  const _Points(this.points);

  final double points;

  @override
  Widget build(BuildContext context) => Text(pointsLabel(points), style: Theme.of(context).textTheme.titleLarge);
}
