import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';
import '../models/plan.dart';
import '../models/session_logic.dart';
import '../models/workout.dart';
import '../providers/session_provider.dart';
import '../services/workout_service.dart';
import '../screens/auth/auth_helpers.dart';

/// The "next session" card (SPEC §5), one of three states:
///  1. I have an open workout      → Resume session
///  2. the OTHER side is logging   → LIVE now · Watch
///  3. nothing open                → Next: {suggested day} · Start / Other day
/// [base] is where this role's session route lives, e.g.
/// "/coach/clients/{linkId}/session".
class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.linkId,
    required this.history,
    required this.plan,
    required this.base,
    required this.canStart,
  });

  final String linkId;
  final Stream<List<Workout>> history; // newest first
  final Stream<Plan?> plan;
  final String base;
  final bool canStart; // coach of an in-gym link, or a remote client

  Future<void> _start(BuildContext context, PlanDay day) async {
    final l10n = AppLocalizations.of(context);
    final uid = context.read<SessionProvider>().user!.uid;
    final router = GoRouter.of(context);
    try {
      final id = await context.read<WorkoutService>().start(
        linkId: linkId,
        dayId: day.id,
        dayName: day.name,
        uid: uid,
      );
      router.go('$base/$id');
    } catch (_) {
      if (context.mounted) showSnack(context, l10n.startFailed);
    }
  }

  Future<void> _discard(BuildContext context, Workout w) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.discardTitle),
        content: Text(l10n.discardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.discardSession),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await context.read<WorkoutService>().discard(w);
    } catch (_) {
      if (context.mounted) showSnack(context, l10n.discardFailed);
    }
  }

  /// Already trained today: confirm, then let them pick ANY day (not only
  /// the suggested one). A one-day plan has nothing to pick.
  Future<void> _startAnother(BuildContext context, Plan plan) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.startAnotherTitle),
        content: Text(l10n.startAnotherBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.startSession),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    if (plan.days.length == 1) {
      await _start(context, plan.days.single);
    } else {
      await _otherDay(context, plan);
    }
  }

  Future<void> _otherDay(BuildContext context, Plan plan) async {
    final l10n = AppLocalizations.of(context);
    final day = await showModalBottomSheet<PlanDay>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                l10n.pickDay,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
            ),
            for (final d in plan.days)
              ListTile(
                leading: CircleAvatar(child: Text('${d.order}')),
                title: Text(d.name),
                subtitle: Text(
                  d.exercises.map((e) => e.name).take(3).join(' · '),
                ),
                onTap: () => Navigator.pop(ctx, d),
              ),
          ],
        ),
      ),
    );
    if (day != null && context.mounted) await _start(context, day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = context.watch<SessionProvider>().user?.uid ?? '';
    return StreamBuilder<List<Workout>>(
      stream: history,
      builder: (context, hs) {
        final list = hs.data ?? const <Workout>[];
        final mine = SessionLogic.openBy(me, list);
        final live = list
            .where((w) => !w.isFinished && w.loggedBy != me)
            .where((w) => DateTime.now().difference(w.date).inHours < 24)
            .firstOrNull;

        if (mine != null) {
          return _card(
            context,
            icon: Icons.play_circle_outline,
            title: mine.dayName,
            subtitle: l10n.setsCount(mine.sets.length),
            actions: [
              TextButton(
                onPressed: () => _discard(context, mine),
                child: Text(l10n.discardSession),
              ),
              FilledButton(
                onPressed: () => context.go('$base/${mine.id}'),
                child: Text(l10n.resumeSession),
              ),
            ],
          );
        }
        if (live != null) {
          return _card(
            context,
            icon: Icons.sensors,
            title: l10n.liveSession(live.dayName),
            subtitle: l10n.setsCount(live.sets.length),
            actions: [
              FilledButton(
                onPressed: () => context.go('$base/${live.id}'),
                child: Text(l10n.watch),
              ),
            ],
          );
        }
        if (!canStart) return const SizedBox.shrink();

        return StreamBuilder<Plan?>(
          stream: plan,
          builder: (context, ps) {
            final p = ps.data;
            final next = p == null ? null : SessionLogic.suggestedDay(p, list);
            if (p == null || next == null) return const SizedBox.shrink();
            // Already trained today: no big Start button, so a second tap
            // after Finish can't start an accidental extra session.
            final now = DateTime.now();
            final today = list
                .where((w) => w.isFinished && DateUtils.isSameDay(w.date, now))
                .firstOrNull;
            if (today != null) {
              return _card(
                context,
                icon: Icons.check_circle,
                done: true,
                title: l10n.doneToday(today.dayName),
                subtitle: l10n.setsCount(today.sets.length),
                actions: [
                  TextButton(
                    onPressed: () => _startAnother(context, p),
                    child: Text(l10n.startAnother),
                  ),
                ],
              );
            }
            return _card(
              context,
              icon: Icons.fitness_center,
              title: l10n.nextUpDay(next.name),
              subtitle: next.exercises.map((e) => e.name).take(3).join(' · '),
              actions: [
                TextButton(
                  onPressed: () => _otherDay(context, p),
                  child: Text(l10n.otherDay),
                ),
                FilledButton(
                  onPressed: () => _start(context, next),
                  child: Text(l10n.startSession),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _card(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Widget> actions,
    bool done = false,
  }) {
    final c = Theme.of(context).extension<AppColors>()!;
    final scheme = Theme.of(context).colorScheme;
    final lead = Icon(icon, color: done ? c.progress : scheme.primary);
    final head = Text(title);
    final sub = Text(subtitle);
    // One action fits on the same line: no extra button row, no empty
    // band under the text. Two actions (Other day + Start) get a row.
    if (actions.length == 1) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 6, 12, 6),
          leading: lead,
          title: head,
          subtitle: sub,
          trailing: actions.single,
        ),
      );
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 12, 12),
        child: Column(
          children: [
            ListTile(leading: lead, title: head, subtitle: sub),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (final a in actions) ...[const SizedBox(width: 8), a],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
