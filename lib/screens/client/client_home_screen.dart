import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../widgets/first_run.dart';

import '../../widgets/tour.dart';
import '../../app/l10n/gen/app_localizations.dart';
import '../../app/redirect.dart';
import '../../app/theme.dart';
import '../../models/app_user.dart';
import '../../models/invite.dart';
import '../../models/link.dart';
import '../../models/plan.dart';
import '../../models/progress.dart';
import '../../models/session_logic.dart';
import '../../models/week.dart';
import '../../models/workout.dart';
import '../../providers/session_provider.dart';
import '../../services/invite_service.dart';
import '../../services/plan_service.dart';
import '../../services/share_latest.dart';
import '../../services/user_service.dart';
import '../../services/workout_service.dart';
import '../../widgets/client_links.dart';
import '../../widgets/exercise_tile.dart';
import '../../widgets/format.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/session_card.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/week_strip.dart';
import 'join_coach.dart';

/// Client home (SPEC §5): today's workout, session time, weekly goal
/// ring + calendar, streak, stats, recent sessions. Plus invites waiting
/// for me and "Scan your coach's QR" while I have no coach yet.
/// Tapping the avatar opens the Profile tab.
class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  Stream<List<Invite>>? _invites;
  String? _uid;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final me = context.watch<SessionProvider>().user;
    if (me == null) return const SizedBox.shrink();
    if (_uid != me.uid) {
      _uid = me.uid;
      showIntroOnce(context, uid: me.uid, name: me.name, coach: false);
      _invites = context.read<InviteService>().watchOpenForEmail(me.email);
    }

    return Scaffold(
      body: SafeArea(
        child: ClientLinks(
          builder: (context, links) => ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 120),
            children: [
              // Greeting: my photo on the start side (tap = Profile tab),
              // then a name that feels personal. The line under it
              // depends on the day; it comes from the first link below.
              Row(
                key: TourKeys.homeGreeting,
                children: [
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => context.go('/client/profile'),
                    child: UserAvatar(
                      name: me.name,
                      photoUrl: me.photoUrl,
                      radius: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.letsGo(me.name.split(' ').first),
                      style: text.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              for (final (i, l) in (links ?? const <Link>[]).indexed)
                _LinkDashboard(key: ValueKey(l.id), link: l, first: i == 0),
              if (links == null || links.isEmpty) const SizedBox(height: 12),
              _Invites(invites: _invites),
              if (links != null && links.isEmpty)
                _JoinCard(key: TourKeys.homeJoin, email: me.email),
            ],
          ),
        ),
      ),
    );
  }
}

/// Everything about one coach link. Its streams are opened once here.
class _LinkDashboard extends StatefulWidget {
  const _LinkDashboard({super.key, required this.link, required this.first});

  final Link link;
  final bool first; // only the first coach gets the line under the greeting

  @override
  State<_LinkDashboard> createState() => _LinkDashboardState();
}

class _LinkDashboardState extends State<_LinkDashboard> {
  // Two widgets read the coach (card + "preparing your plan"):
  // shareLatest replays the name to the one that listens second.
  late final Stream<AppUser?> _coach = shareLatest(
    context.read<UserService>().watch(widget.link.coachId),
  );
  // Enough history for the streak, stats and recent list.
  // Several widgets below listen; shareLatest = one Firestore listener.
  late final Stream<List<Workout>> _history = shareLatest(
    context.read<WorkoutService>().watch(widget.link.id, limit: 60),
  );
  // In-gym clients may not read the plan (rules): don't even ask.
  late final Stream<Plan?> _plan = widget.link.clientSeesPlan
      ? shareLatest(context.read<PlanService>().watch(widget.link.id))
      : Stream.value(null);

  @override
  Widget build(BuildContext context) {
    final link = widget.link;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.first)
          StreamBuilder<Plan?>(
            stream: _plan,
            builder: (context, ps) => StreamBuilder<List<Workout>>(
              stream: _history,
              builder: (context, hs) => _DayLine(
                link: link,
                history: hs.data ?? const <Workout>[],
                // Remote and loaded, but no plan saved yet.
                noPlan:
                    link.clientSeesPlan &&
                    ps.connectionState != ConnectionState.waiting &&
                    ps.data == null,
              ),
            ),
          ),
        const SizedBox(height: 16),
        _CoachCard(link: link, coach: _coach),
        const SizedBox(height: 12),
        // In-gym: "LIVE now" while the coach logs my session.
        // Remote: I start my own workout (SPEC §6 remote variant).
        SessionCard(
          linkId: link.id,
          history: _history,
          plan: _plan,
          base: '$clientHome/session/${link.id}',
          canStart: link.isActive && link.clientSeesPlan,
        ),
        StreamBuilder<List<Workout>>(
          stream: _history,
          builder: (context, hs) {
            final history = hs.data ?? const <Workout>[];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!link.isActive) const _PausedBanner(),
                if (link.clientSeesPlan)
                  _TodayTiles(plan: _plan, history: history, coach: _coach)
                else
                  _NextSessionCard(link: link),
                if (!link.clientSeesPlan && link.packageTotal != null)
                  _PackageCard(link: link),
                _WeekCard(link: link, history: history),
                _Stats(link: link, history: history),
                _Recent(link: link, history: history),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// The line under "Let's go, Sara!": what today means for me.
class _DayLine extends StatelessWidget {
  const _DayLine({
    required this.link,
    required this.history,
    required this.noPlan,
  });

  final Link link;
  final List<Workout> history;
  final bool noPlan;

  String _line(AppLocalizations l10n, BuildContext context) {
    final now = DateTime.now();
    final weekStart = Week.startOf(now, link.weekStart);
    final done = history.where((w) => w.isFinished);
    final thisWeek = done.where((w) => !w.date.isBefore(weekStart)).length;
    final trainedToday = done.any((w) => Week.sameDay(w.date, now));
    // The order matters: the most useful news first.
    if (noPlan) return l10n.dayPlanComing;
    if (thisWeek >= link.weeklyTarget) return l10n.dayWeekDone;
    if (trainedToday) return l10n.dayDoneToday;
    final at = link.upcomingSession(now);
    if (!link.clientSeesPlan && at != null && Week.sameDay(at, now)) {
      return l10n.dayTrainToday(TimeOfDay.fromDateTime(at).format(context));
    }
    // A remote client can train any day; in-gym = no session today.
    return link.clientSeesPlan ? l10n.dayWorkoutReady : l10n.dayRest;
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 60, top: 2),
      child: Text(
        _line(AppLocalizations.of(context), context),
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: c.muted),
      ),
    );
  }
}

/// "Your coach: Name · In-gym". Reads the coach's user doc, which the
/// rules allow only because we're linked.
class _CoachCard extends StatelessWidget {
  const _CoachCard({required this.link, required this.coach});

  final Link link;
  final Stream<AppUser?> coach;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<AppUser?>(
      stream: coach,
      builder: (context, s) => Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: UserAvatar(
            name: s.data?.name ?? '',
            photoUrl: s.data?.photoUrl,
            radius: 22,
          ),
          title: Text(
            s.data?.name ?? '…',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${l10n.myCoach} · ${linkTypeName(l10n, link.type)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

/// In-gym: when is my next session? (The coach sets it; chat in step 9.)
class _NextSessionCard extends StatelessWidget {
  const _NextSessionCard({required this.link});

  final Link link;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final at = link.upcomingSession();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.event),
        title: Text(
          at == null
              ? l10n.noSessionSet
              : l10n.nextSession(sessionTime(context, at)),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// SPEC §7: a paused link stays visible but read-only.
class _PausedBanner extends StatelessWidget {
  const _PausedBanner();

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return Card(
      color: c.soft,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(Icons.pause_circle_outline, color: c.onSoft),
        title: Text(
          AppLocalizations.of(context).pausedBanner,
          style: TextStyle(color: c.onSoft),
        ),
      ),
    );
  }
}

/// In-gym package: "8 of 12 sessions left" and, for a new one, Confirm
/// The client only sees it; no confirm step (decided Dec 13).
class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.link});

  final Link link;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = link.packageTotal!;
    final left = link.packageLeft ?? total;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ProgressRing(done: left, target: total, size: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.packageTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(l10n.packageLeft(left, total)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Remote: today's (suggested) workout as GIF tiles. Still pictures; the
/// GIF only moves when an exercise is opened (decided in step 5).
class _TodayTiles extends StatelessWidget {
  const _TodayTiles({
    required this.plan,
    required this.history,
    required this.coach,
  });

  final Stream<Plan?> plan;
  final List<Workout> history;
  final Stream<AppUser?> coach;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return StreamBuilder<Plan?>(
      stream: plan,
      builder: (context, ps) {
        final p = ps.data;
        // Loaded and still no plan: the coach hasn't saved one yet.
        if (p == null && ps.connectionState != ConnectionState.waiting) {
          return _PlanComing(coach: coach);
        }
        final day = p == null ? null : SessionLogic.suggestedDay(p, history);
        if (day == null || day.exercises.isEmpty) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l10n.todayWorkout} · ${day.name}',
                style: text.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 150,
                // Horizontal list (L3): tiles scroll sideways.
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: day.exercises.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) =>
                      _ExerciseChipTile(exercise: day.exercises[i]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ExerciseChipTile extends StatelessWidget {
  const _ExerciseChipTile({required this.exercise});

  final PlanExercise exercise;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return SizedBox(
      width: 130,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ExerciseGif(exercise.asExercise, animate: false)),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Text(
                    setsTimesTarget(context, exercise),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Remote client, linked, but the coach hasn't saved a plan yet.
class _PlanComing extends StatelessWidget {
  const _PlanComing({required this.coach});

  final Stream<AppUser?> coach;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = Theme.of(context).extension<AppColors>()!;
    return StreamBuilder<AppUser?>(
      stream: coach,
      builder: (context, s) => Card(
        color: c.soft,
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: Icon(Icons.hourglass_top, color: c.onSoft),
          title: Text(
            l10n.planComing(s.data?.name.split(' ').first ?? '…'),
            style: TextStyle(color: c.onSoft, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            l10n.planComingBody,
            style: TextStyle(color: c.onSoft),
          ),
        ),
      ),
    );
  }
}

/// No coach yet: the three ways in. Waiting comes first because it
/// needs nothing from the client: an email invite appears above this
/// card by itself (a live query on my email).
class _JoinCard extends StatelessWidget {
  const _JoinCard({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.joinTitle,
              style: text.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.mail_outline, color: c.muted),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.joinWait(email))),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.joinOr, style: text.bodySmall?.copyWith(color: c.muted)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.go('/client/home/scan'),
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(l10n.scanCoachQr),
            ),
            TextButton.icon(
              onPressed: () => joinWithCode(context),
              icon: const Icon(Icons.keyboard_outlined),
              label: Text(l10n.haveCode),
            ),
          ],
        ),
      ),
    );
  }
}

/// This week: goal ring + the same calendar the coach sees.
class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.link, required this.history});

  final Link link;
  final List<Workout> history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = Week.daysOf(DateTime.now(), link.weekStart);
    final week = [
      for (final w in history)
        if (w.isFinished && !w.date.isBefore(days.first)) w,
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.thisWeek,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ProgressRing(
                  done: week.length,
                  target: link.weeklyTarget,
                  size: 56,
                ),
              ],
            ),
            const SizedBox(height: 16),
            WeekStrip(days: days, workouts: week),
          ],
        ),
      ),
    );
  }
}

/// Three numbers: sessions, level ups, week streak.
class _Stats extends StatelessWidget {
  const _Stats({required this.link, required this.history});

  final Link link;
  final List<Workout> history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final streak = Progress.weekStreak(
      history,
      target: link.weeklyTarget,
      weekStart: link.weekStart,
      now: DateTime.now(),
    );
    final sessions = history.where((w) => w.isFinished).length;
    final items = [
      (Icons.check_circle_outline, '$sessions', l10n.statSessions),
      (
        Icons.arrow_upward,
        '${Progress.levelUps(history).length}',
        l10n.levelUps,
      ),
      (Icons.local_fire_department_outlined, '$streak', l10n.statStreak),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          for (final (i, (icon, value, label)) in items.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    children: [
                      Icon(icon, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 4),
                      Text(value, style: text.headlineSmall),
                      Text(label, style: text.labelMedium),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The last 3 finished sessions; tap to see the sets.
class _Recent extends StatelessWidget {
  const _Recent({required this.link, required this.history});

  final Link link;
  final List<Workout> history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recent = history.where((w) => w.isFinished).take(3).toList();
    if (recent.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(
            l10n.recentSessions,
            style: Theme.of(context).textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        for (final w in recent)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              onTap: () => context.go('$clientHome/session/${link.id}/${w.id}'),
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
  }
}

/// Invites sent to my email.
class _Invites extends StatelessWidget {
  const _Invites({required this.invites});

  final Stream<List<Invite>>? invites;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<List<Invite>>(
      stream: invites,
      builder: (context, snap) {
        final list = snap.data ?? [];
        if (list.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.invitesForYou,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              for (final inv in list)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.mail_outline),
                    title: Text(
                      l10n.inviteFrom(inv.coachName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      linkTypeName(l10n, inv.type),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: FilledButton(
                      onPressed: () => confirmAndJoin(context, inv),
                      child: Text(l10n.accept),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
