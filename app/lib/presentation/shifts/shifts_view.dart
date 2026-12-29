import 'package:coop_assistant/domain/shifts/member_shifts.dart';
import 'package:coop_assistant/presentation/common/messages.dart';
import 'package:coop_assistant/presentation/shifts/shift_scene.dart';
import 'package:coop_assistant/presentation/shifts/shifts_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// "Mes créneaux": the next shift, the status and the points. Read only.
class ShiftsView extends StatefulWidget {
  const ShiftsView({super.key});

  @override
  State<ShiftsView> createState() => _ShiftsViewState();
}

class _ShiftsViewState extends State<ShiftsView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The app may come back days later: "demain" would be wrong, and the data old.
    _lifecycle = AppLifecycleListener(onResume: () => context.read<ShiftsCubit>().refresh());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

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
        _Counters(team: shifts.teamPoints, advance: shifts.advancePoints),
        if (upcoming.length > 1) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Text('Ensuite', style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final shift in upcoming.skip(1))
            ListTile(
              leading: CalendarLeaf(day: shift.start, size: 44),
              title: Text(shiftDayLabel(shift.start)),
              subtitle: Text(
                [
                  shiftHoursLabel(shift.start, shift.end),
                  shiftNameLabel(shift.name),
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
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.primaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShiftScene(day: shift?.start),
          Padding(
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
                  Text(shiftNameLabel(shift.name), style: theme.textTheme.bodySmall!.copyWith(color: ink)),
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
        ],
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

/// The points: nothing for who has no team. The regular team's counter is the
/// member's own debt: shown only when there are shifts to catch up, as the
/// status already tells who is up to date.
class _Counters extends StatelessWidget {
  const _Counters({required this.team, required this.advance});

  final double? team;
  final double? advance;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (team case final points? when points < 0)
        ListTile(
          leading: const Icon(Icons.event_busy_outlined),
          title: const Text('Services à rattraper'),
          trailing: _Points(countLabel(-points)),
        ),
      if (advance case final points?)
        ListTile(
          leading: const Icon(Icons.savings_outlined),
          title: Text(team == null ? "Compteur de l'équipe volante" : "Services d'avance"),
          subtitle: team == null ? null : const Text('Points gagnés en plus de vos services habituels'),
          trailing: _Points(pointsLabel(points)),
        ),
    ],
  );
}

class _Points extends StatelessWidget {
  const _Points(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(label, style: Theme.of(context).textTheme.titleLarge);
}
