import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/redirect.dart';
import '../../app/theme.dart';
import '../../models/link.dart';
import '../../models/plan.dart';
import '../../models/workout.dart';
import '../../services/plan_service.dart';
import '../../services/workout_service.dart';
import '../../widgets/client_links.dart';
import '../../widgets/exercise_details_sheet.dart';
import '../../widgets/exercise_tile.dart';
import '../../widgets/format.dart';
import '../../widgets/states.dart';
import '../../widgets/stretch_list.dart';

/// Client "Plan" tab (SPEC §3–4):
/// - remote client → the full plan, read-only (rules allow read only);
/// - in-gym client → NO plan (rules block it); instead a note and every
///   session done with the coach, so the tab is still useful.
class ClientPlanScreen extends StatelessWidget {
  const ClientPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: ClientLinks(
          builder: (context, links) {
            if (links == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (links.isEmpty) {
              return SafeArea(
                child: EmptyState(
                  icon: Icons.qr_code_scanner,
                  message: l10n.noCoachYet,
                ),
              );
            }
            final link = links.first; // main (active) coach
            return link.clientSeesPlan
                ? _RemotePlan(key: ValueKey(link.id), link: link)
                : _InGymSessions(key: ValueKey(link.id), link: link);
          },
        ),
      ),
    );
  }
}

/// Remote: day tabs (like the coach's builder, without editing).
class _RemotePlan extends StatefulWidget {
  const _RemotePlan({super.key, required this.link});

  final Link link;

  @override
  State<_RemotePlan> createState() => _RemotePlanState();
}

class _RemotePlanState extends State<_RemotePlan> {
  late final Stream<Plan?> _plan = context.read<PlanService>().watch(
    widget.link.id,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return StreamBuilder<Plan?>(
      stream: _plan,
      builder: (context, snap) {
        final state = snapshotState(snap);
        if (state != null) return state;
        final days = snap.data?.days ?? const <PlanDay>[];
        if (days.isEmpty) {
          return EmptyState(
            icon: Icons.event_note_outlined,
            message: l10n.noPlanYet,
          );
        }
        // DefaultTabController = the TabBar and TabBarView share the
        // selected index without us keeping it in a State (L3 tabs).
        return DefaultTabController(
          length: days.length,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 8),
                child: Text(l10n.yourPlan, style: text.headlineMedium),
              ),
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  for (final d in days)
                    Tab(
                      text: d.name.isEmpty
                          ? l10n.dayNumber(d.order + 1)
                          : d.name,
                    ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [for (final d in days) _DayList(day: d)],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DayList extends StatelessWidget {
  const _DayList({required this.day});

  final PlanDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = Theme.of(context).extension<AppColors>()!;
    final ex = day.exercises;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      // Warm-up first, then the exercises, then the cool-down (#15).
      itemCount: ex.length + 2,
      itemBuilder: (context, i) {
        if (i == 0) {
          return StretchList(warmup: true, items: day.warmup, forClient: true);
        }
        if (i == ex.length + 1) {
          return StretchList(
            warmup: false,
            items: day.cooldown,
            forClient: true,
          );
        }
        final e = ex[i - 1];
        final id = e.exerciseId;
        final exercise = e.asExercise;
        final details = [
          setsTimesTarget(context, e),
          if (e.weight != null) kgText(context, e.weight!),
          '${l10n.rest} ${e.restSec} ${unitText(context, 's')}',
        ].join(' · ');
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            // Tap = big GIF + steps (same sheet as the library).
            onTap: id == null && !e.hasExtras
                ? null
                : () => showExerciseDetails(
                    context,
                    exercise,
                    plan: e,
                    forClient: true,
                  ),
            child: Row(
              children: [
                SizedBox(
                  width: 84,
                  height: 84,
                  child: ExerciseGif(exercise, animate: false),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          style: Theme.of(context).textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(details, style: TextStyle(color: c.muted)),
                        if (e.supersetWithNext)
                          Text(
                            '⇣ ${l10n.superset}',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        if ((e.note ?? '').isNotEmpty)
                          Text(
                            e.note!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// In-gym: every session I did with my coach, newest first.
class _InGymSessions extends StatefulWidget {
  const _InGymSessions({super.key, required this.link});

  final Link link;

  @override
  State<_InGymSessions> createState() => _InGymSessionsState();
}

class _InGymSessionsState extends State<_InGymSessions> {
  late final Stream<List<Workout>> _history = context
      .read<WorkoutService>()
      .watch(widget.link.id, limit: 60);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return StreamBuilder<List<Workout>>(
      stream: _history,
      builder: (context, snap) {
        final done = (snap.data ?? const <Workout>[])
            .where((w) => w.isFinished)
            .toList();
        return ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 120),
          children: [
            Text(l10n.yourPlan, style: text.headlineMedium),
            const SizedBox(height: 8),
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(l10n.inGymPlanNote),
              ),
            ),
            if (snapshotState(snap) case final state?)
              state
            else if (done.isEmpty)
              EmptyState(
                icon: Icons.fitness_center,
                message: l10n.noSessionsYet,
              ),
            for (final w in done)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  onTap: () => context.go(
                    '$clientHome/session/${widget.link.id}/${w.id}',
                  ),
                  title: Text(
                    w.dayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${shortDate(context, w.date)} · ${l10n.setsCount(w.sets.length)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(
                    w.sets.any((s) => s.levelUp)
                        ? Icons.arrow_upward
                        : Icons.chevron_right,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
