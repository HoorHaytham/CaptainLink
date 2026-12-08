import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/redirect.dart';
import '../../app/theme.dart';
import '../../models/app_user.dart';
import '../../models/link.dart';
import '../../models/plan.dart';
import '../../models/week.dart';
import '../../models/workout.dart';
import '../../services/link_service.dart';
import '../../services/plan_service.dart';
import '../../services/user_service.dart';
import '../../services/workout_service.dart';
import '../../widgets/format.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/session_card.dart';
import '../../widgets/user_avatar.dart';
import '../auth/auth_helpers.dart';

/// One client, seen by the coach (SPEC §5 "Client page").
/// Tabs: Overview · Plan · History · Assessments · Package.
/// Opened at /coach/clients/{linkId}.
class ClientPageScreen extends StatefulWidget {
  const ClientPageScreen({super.key, required this.linkId});

  final String linkId;

  @override
  State<ClientPageScreen> createState() => _ClientPageScreenState();
}

class _ClientPageScreenState extends State<ClientPageScreen> {
  // All live streams are opened once, here, and shared with the tabs.
  late final Stream<Link?> _link;
  late final Stream<AppUser?> _client;
  late final Stream<List<Workout>> _recent; // last 7 days (week calendar)
  late final Stream<List<Workout>> _history;
  late final Stream<Plan?> _plan;

  @override
  void initState() {
    super.initState();
    final id = widget.linkId;
    // The link id is "{coachId}_{clientId}", so we know the client
    // without waiting for the link document.
    final clientId = id.substring(id.indexOf('_') + 1);
    final workouts = context.read<WorkoutService>();
    final today = DateTime.now();
    _link = context.read<LinkService>().watch(id);
    _client = context.read<UserService>().watch(clientId);
    _recent = workouts.watchSince(
      id,
      DateTime(today.year, today.month, today.day - 6),
    );
    _history = workouts.watch(id);
    _plan = context.read<PlanService>().watch(id);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Link?>(
      stream: _link,
      builder: (context, snap) {
        final link = snap.data;
        if (link == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return StreamBuilder<AppUser?>(
          stream: _client,
          builder: (context, s) => _ClientPage(
            link: link,
            client: s.data,
            recent: _recent,
            history: _history,
            plan: _plan,
          ),
        );
      },
    );
  }
}

class _ClientPage extends StatelessWidget {
  const _ClientPage({
    required this.link,
    required this.client,
    required this.recent,
    required this.history,
    required this.plan,
  });

  final Link link;
  final AppUser? client;
  final Stream<List<Workout>> recent;
  final Stream<List<Workout>> history;
  final Stream<Plan?> plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void soon(int step) => showSnack(context, l10n.comingSoon(step));

    // DefaultTabController links the TabBar (titles) with the
    // TabBarView (pages) so swiping and tapping stay in sync.
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, // SPEC §12: swipe back, no button
          titleSpacing: 20,
          title: Row(
            children: [
              UserAvatar(
                name: client?.name ?? '',
                photoUrl: client?.photoUrl,
                radius: 18,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  client?.name ?? '…',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: l10n.tabChat,
              onPressed: () => soon(9),
              icon: const Icon(Icons.chat_bubble_outline),
            ),
            IconButton(
              onPressed: () => soon(12),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l10n.tabOverview),
              Tab(text: l10n.tabPlan),
              Tab(text: l10n.tabHistory),
              Tab(text: l10n.tabAssessments),
              Tab(text: l10n.tabPackage),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OverviewTab(
              link: link,
              recent: recent,
              history: history,
              plan: plan,
            ),
            _PlanTab(plan: plan, linkId: link.id),
            _HistoryTab(history: history, linkId: link.id),
            _SoonTab(step: 12),
            _PackageTab(link: link),
          ],
        ),
      ),
    );
  }
}

const _pad = EdgeInsetsDirectional.fromSTEB(20, 20, 20, 120);

/// Next session, this week's calendar + ring, link settings.
class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.link,
    required this.recent,
    required this.history,
    required this.plan,
  });

  final Link link;
  final Stream<List<Workout>> recent;
  final Stream<List<Workout>> history;
  final Stream<Plan?> plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final now = DateTime.now();
    final days = Week.daysOf(now, link.weekStart);

    return StreamBuilder<List<Workout>>(
      stream: recent,
      builder: (context, snap) {
        // Keep only this week's FINISHED workouts (the stream covers 7
        // days). A session ticks its day when it's finished.
        final week = [
          for (final w in snap.data ?? <Workout>[])
            if (w.isFinished && !w.date.isBefore(days.first)) w,
        ];
        return ListView(
          padding: _pad,
          children: [
            // Start / resume / watch a session. In-gym: the coach runs
            // sessions. Remote: the client logs, the coach can watch.
            SessionCard(
              linkId: link.id,
              history: history,
              plan: plan,
              base: '$coachHome/${link.id}/session',
              canStart: link.isActive && link.type == LinkType.inGym,
            ),
            if (link.type == LinkType.inGym)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.event),
                  title: Text(
                    link.nextSessionAt == null
                        ? l10n.noSessionSet
                        : sessionTime(context, link.nextSessionAt!),
                  ),
                  subtitle: Text(linkTypeName(l10n, link.type)),
                ),
              ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(l10n.thisWeek, style: text.titleMedium),
                        ),
                        ProgressRing(
                          done: week.length,
                          target: link.weeklyTarget,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Week calendar: a day ticks when a workout was logged
                    // on it (the coach never ticks by hand, SPEC §5).
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final d in days)
                          _DayDot(
                            label: weekdayName(context, d.weekday, short: true),
                            done: week.any((w) => Week.sameDay(w.date, d)),
                            today: Week.sameDay(d, now),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: Text(l10n.weeklyTarget),
                    trailing: Text(
                      '${link.weeklyTarget}',
                      style: text.titleMedium,
                    ),
                  ),
                  ListTile(
                    title: Text(l10n.weekStartsOn),
                    trailing: Text(
                      weekdayName(context, link.weekStart),
                      style: text.titleMedium,
                    ),
                  ),
                  ListTile(
                    title: Text(l10n.clientType),
                    trailing: Text(
                      linkTypeName(l10n, link.type),
                      style: text.titleMedium?.copyWith(color: c.muted),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.label, required this.done, required this.today});

  final String label;
  final bool done;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? c.progress : null,
            border: Border.all(
              color: today ? Theme.of(context).colorScheme.primary : c.border,
              width: today ? 2 : 1,
            ),
          ),
          child: done ? Icon(Icons.check, size: 18, color: c.onProgress) : null,
        ),
      ],
    );
  }
}

/// Read-only view of the plan. The plan BUILDER comes in step 6.
class _PlanTab extends StatelessWidget {
  const _PlanTab({required this.plan, required this.linkId});

  final Stream<Plan?> plan;
  final String linkId;

  String _describe(PlanExercise e) {
    final base = switch (e.type) {
      ExerciseType.repRange => '${e.sets} × ${e.repMin}–${e.repMax}',
      ExerciseType.fixedReps => '${e.sets} × ${e.reps}',
      ExerciseType.time => '${e.sets} × ${e.seconds} s',
    };
    return e.weight == null
        ? base
        : '$base · ${e.weight!.toStringAsFixed(0)} kg';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return StreamBuilder<Plan?>(
      stream: plan,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final plan = snap.data;
        final open = FilledButton.icon(
          onPressed: () => context.go('$coachHome/$linkId/plan'),
          icon: Icon(plan == null ? Icons.add : Icons.edit_outlined),
          label: Text(plan == null ? l10n.buildPlan : l10n.editPlan),
        );
        if (plan == null) {
          return ListView(
            padding: _pad,
            children: [
              _Message(l10n.noPlanYet),
              const SizedBox(height: 16),
              open,
            ],
          );
        }
        return ListView(
          padding: _pad,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.planVersion(plan.version),
                    style: text.labelLarge,
                  ),
                ),
                open,
              ],
            ),
            const SizedBox(height: 8),
            for (final day in plan.days)
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          8,
                          16,
                          4,
                        ),
                        child: Text(
                          '${day.order}. ${day.name}',
                          style: text.titleLarge,
                        ),
                      ),
                      for (final e in day.exercises)
                        ListTile(
                          dense: true,
                          title: Text(e.name),
                          trailing: Text(_describe(e)),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Past sessions, newest first.
class _HistoryTab extends StatelessWidget {
  const _HistoryTab({required this.history, required this.linkId});

  final Stream<List<Workout>> history;
  final String linkId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<List<Workout>>(
      stream: history,
      builder: (context, snap) {
        final list = snap.data;
        if (list == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (list.isEmpty) return _Message(l10n.noWorkoutsYet);
        return ListView(
          padding: _pad,
          children: [
            for (final w in list)
              Card(
                child: ListTile(
                  // Opens the session: view, or edit within 24 h.
                  onTap: () => context.go('$coachHome/$linkId/session/${w.id}'),
                  title: Text(w.dayName),
                  subtitle: Text(
                    '${shortDate(context, w.date)} · ${l10n.setsCount(w.sets.length)}',
                  ),
                  trailing: !w.isFinished
                      ? Chip(label: Text(l10n.inProgress))
                      : w.edited
                      ? Chip(label: Text(l10n.edited))
                      : null,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PackageTab extends StatelessWidget {
  const _PackageTab({required this.link});

  final Link link;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (link.type == LinkType.remote) return _Message(l10n.packageRemoteNote);
    final total = link.packageTotal;
    final left = link.packageLeft;
    return ListView(
      padding: _pad,
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.confirmation_number_outlined),
            title: Text(
              total == null || left == null
                  ? l10n.noPackageYet
                  : l10n.packageLeft(left, total),
            ),
            subtitle: Text(l10n.comingSoon(12)),
          ),
        ),
      ],
    );
  }
}

class _SoonTab extends StatelessWidget {
  const _SoonTab({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) =>
      _Message(AppLocalizations.of(context).comingSoon(step));
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ),
  );
}
