import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/redirect.dart';
import '../../app/theme.dart';
import '../../models/app_user.dart';
import '../../models/assessment.dart';
import '../../models/link.dart';
import '../../models/plan.dart';
import '../../models/week.dart';
import '../../models/workout.dart';
import '../../providers/session_provider.dart';
import '../../services/assessment_service.dart';
import '../../services/link_service.dart';
import '../../services/plan_service.dart';
import '../../services/share_latest.dart';
import '../../services/user_service.dart';
import '../../services/workout_service.dart';
import '../../widgets/adaptive_shell.dart';
import '../../widgets/ai_summary_card.dart';
import '../../widgets/assessments_view.dart';
import '../../widgets/link_settings_sheet.dart';
import '../../widgets/number_sheet.dart';
import '../../widgets/format.dart';
import '../../widgets/progress_photos.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/session_card.dart';
import '../../widgets/states.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/week_strip.dart';
import '../auth/auth_helpers.dart';
import 'assessment_editor_screen.dart';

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
  late Stream<Link?> _link;
  late Stream<AppUser?> _client;
  late Stream<List<Workout>> _recent; // last 7 days (week calendar)
  late Stream<List<Workout>> _history;
  late Stream<Plan?> _plan;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  /// Opens every stream. Called again by Retry, since a Firestore
  /// listener is dead after an error.
  void _listen() {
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
    // Shared by Overview (session card) and the History tab, which
    // opens later: shareLatest replays the last value to it.
    _history = shareLatest(workouts.watch(id));
    _plan = shareLatest(context.read<PlanService>().watch(id));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Link?>(
      stream: _link,
      builder: (context, snap) {
        final link = snap.data;
        if (link == null) {
          // Loading, failed, or loaded but gone (no such link / no access).
          return Scaffold(
            body:
                snapshotState(snap, onRetry: () => setState(_listen)) ??
                const ErrorState(),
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
    final wide = MediaQuery.sizeOf(context).width >= AdaptiveShell.wideFrom;
    final tabBar = TabBar(
      isScrollable: !wide,
      tabAlignment: wide ? TabAlignment.fill : TabAlignment.start,
      tabs: [
        Tab(text: l10n.tabOverview),
        Tab(text: l10n.tabPlan),
        Tab(text: l10n.tabHistory),
        Tab(text: l10n.tabAssessments),
        Tab(text: l10n.tabPackage),
      ],
    );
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
              Flexible(
                child: Text(
                  client?.name ?? '…',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              // In-gym / Remote as a small pill next to the name (replaces
              // the old "Client type" row).
              _TypePill(link.type),
            ],
          ),
          actions: [
            IconButton(
              tooltip: l10n.tabChat,
              onPressed: () => context.go('$coachHome/${link.id}/chat'),
              icon: const Icon(Icons.chat_bubble_outline),
            ),
            IconButton(
              tooltip: l10n.clientSettings,
              onPressed: () => showLinkSettings(context, link),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
          // Phone: the tabs don't all fit, so the row scrolls, and the fade
          // at the end edge hints "there's more →" (← in Arabic).
          // Tablet / landscape (wide): fixed tabs share the full width.
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(kTextTabBarHeight),
            child: wide
                ? tabBar
                : ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (rect) =>
                        LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: const [
                            Colors.white,
                            Colors.white,
                            Colors.transparent,
                          ],
                          stops: const [0, 0.85, 1],
                        ).createShader(
                          rect,
                          textDirection: Directionality.of(context),
                        ),
                    child: tabBar,
                  ),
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
            _AssessmentsTab(link: link),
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
                    link.upcomingSession() == null
                        ? l10n.noSessionSet
                        : sessionTime(context, link.upcomingSession()!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            // Tap the week card to change the target or the week start
            // (they are not asked in the invite). The gear does the same.
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: link.isActive
                    ? () => showLinkSettings(context, link)
                    : null,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.thisWeek,
                                  style: text.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  l10n.weekTargetLine(
                                    link.weeklyTarget,
                                    weekdayName(context, link.weekStart),
                                  ),
                                  style: text.bodySmall?.copyWith(
                                    color: c.muted,
                                  ),
                                ),
                              ],
                            ),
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
                      WeekStrip(days: days, workouts: week),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Pro: Gemini reads the week (step 11). Free coaches see what
            // it would do (SPEC §7 upgrade hook).
            AiSummaryCard(
              linkId: link.id,
              weekStart: days.first,
              isPro:
                  context.watch<SessionProvider>().user?.tier.isPaid ?? false,
              canWrite: link.isActive,
            ),
            const SizedBox(height: 12),
            // Only photos the client chose to send (SPEC §4).
            SharedPhotosStrip(coachId: link.coachId, clientId: link.clientId),
          ],
        );
      },
    );
  }
}

class _TypePill extends StatelessWidget {
  const _TypePill(this.type);

  final LinkType type;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        linkTypeName(AppLocalizations.of(context), type),
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: c.onSoft),
      ),
    );
  }
}

/// Read-only view of the plan. The plan BUILDER comes in step 6.
class _PlanTab extends StatefulWidget {
  const _PlanTab({required this.plan, required this.linkId});

  final Stream<Plan?> plan;
  final String linkId;

  @override
  State<_PlanTab> createState() => _PlanTabState();
}

/// Compact plan overview (rehearsal #12–#14): one small card per day with
/// its own ✏, and "Add day" at the bottom. After a save the builder
/// returns the day it was on, and that card lights up for a moment.
class _PlanTabState extends State<_PlanTab> {
  String? _highlight;

  /// push (not go) so we can wait for the builder's result: the saved
  /// day's id, or null if the coach left without saving.
  Future<void> _open({String? dayId, bool add = false}) async {
    final query = dayId != null ? '?day=$dayId' : (add ? '?add=1' : '');
    final saved = await context.push<String>(
      '$coachHome/${widget.linkId}/plan$query',
    );
    if (saved == null || !mounted) return;
    setState(() => _highlight = saved);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _highlight = null);
  }

  String _describe(PlanExercise e) {
    final base = setsTimesTarget(context, e);
    return e.weight == null ? base : '$base · ${kgText(context, e.weight!)}';
  }

  String _updated(AppLocalizations l10n, DateTime? at) {
    if (at == null) return '';
    return DateUtils.isSameDay(at, DateTime.now())
        ? l10n.updatedToday
        : l10n.updatedOn(shortDate(context, at));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final primary = Theme.of(context).colorScheme.primary;
    return StreamBuilder<Plan?>(
      stream: widget.plan,
      builder: (context, snap) {
        final state = snapshotState(snap);
        if (state != null) return state;
        final plan = snap.data;
        if (plan == null || plan.days.isEmpty) {
          return ListView(
            padding: _pad,
            children: [
              EmptyState(
                icon: Icons.event_note_outlined,
                message: l10n.noPlanYet,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _open(add: true),
                icon: const Icon(Icons.add),
                label: Text(l10n.buildPlan),
              ),
            ],
          );
        }
        return ListView(
          padding: _pad,
          children: [
            Text(
              _updated(l10n, plan.updatedAt),
              style: text.labelLarge?.copyWith(color: c.muted),
            ),
            const SizedBox(height: 4),
            for (final day in plan.days)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: day.id == _highlight ? primary : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 4, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // The day number as a small badge: "1. Push"
                            // would turn into "Push .1" in Arabic.
                            CircleAvatar(
                              radius: 13,
                              backgroundColor: c.soft,
                              child: Text(
                                '${day.order}',
                                style: text.labelMedium?.copyWith(
                                  color: c.onSoft,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                day.name,
                                style: text.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.editDay,
                              onPressed: () => _open(dayId: day.id),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                          ],
                        ),
                        if (day.exercises.isEmpty)
                          Text(
                            l10n.noExercisesInDay,
                            style: text.bodySmall?.copyWith(color: c.muted),
                          ),
                        // One line per exercise: name … sets × reps.
                        for (final e in day.exercises)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: 12,
                              top: 4,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    e.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _describe(e),
                                  style: text.bodyMedium?.copyWith(
                                    color: c.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _open(add: true),
              icon: const Icon(Icons.add),
              label: Text(l10n.addDay),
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
        if (list == null) return snapshotState(snap) ?? const LoadingState();
        if (list.isEmpty) {
          return EmptyState(
            icon: Icons.fitness_center,
            message: l10n.noWorkoutsYet,
          );
        }
        return ListView(
          padding: _pad,
          children: [
            for (final w in list)
              Card(
                child: ListTile(
                  // Opens the session: view, or edit within 24 h.
                  onTap: () => context.go('$coachHome/$linkId/session/${w.id}'),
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

/// Assessments (SPEC §5, Pro): "New assessment" + the list, each
/// compared with the previous one.
class _AssessmentsTab extends StatelessWidget {
  const _AssessmentsTab({required this.link});

  final Link link;

  void _open(BuildContext context, [Assessment? old]) =>
      Navigator.of(
        context,
        rootNavigator: true, // full screen, above the floating nav bar
      ).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => AssessmentEditorScreen(linkId: link.id, old: old),
        ),
      );

  Future<void> _delete(BuildContext context, Assessment a) async {
    final l10n = AppLocalizations.of(context);
    final service = context.read<AssessmentService>();
    final yes = await confirmDialog(
      context,
      title: l10n.assessmentDeleteTitle,
      body: l10n.assessmentDeleteBody,
      action: l10n.delete,
    );
    if (yes) await service.delete(a);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPro = context.watch<SessionProvider>().user?.tier.isPaid ?? false;
    final canWrite = isPro && link.isActive;
    return ListView(
      padding: _pad,
      children: [
        if (!isPro)
          _ProNote(text: l10n.proFeature)
        else if (canWrite)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () => _open(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.assessmentNew),
            ),
          ),
        const SizedBox(height: 12),
        AssessmentsList(
          linkId: link.id,
          emptyText: l10n.assessmentNone,
          onEdit: canWrite ? (a) => _open(context, a) : null,
          onDelete: canWrite ? (a) => _delete(context, a) : null,
        ),
      ],
    );
  }
}

/// In-gym session package (SPEC §5, Pro): sessions left, the client's
/// confirmation, and "New package". Finishing a session uses one
/// (WorkoutService.finish).
class _PackageTab extends StatelessWidget {
  const _PackageTab({required this.link});

  final Link link;

  Future<void> _new(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final links = context.read<LinkService>();
    final values = await showNumberSheet(
      context,
      title: l10n.packageNew,
      fields: [
        NumField(
          l10n.packageSessions,
          link.packageTotal ?? 12,
          min: 1,
          max: 200,
        ),
      ],
    );
    if (values == null) return;
    try {
      await links.setPackage(link.id, values.first.toInt());
    } catch (_) {
      if (context.mounted) showSnack(context, l10n.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    if (link.type == LinkType.remote) {
      return EmptyState(
        icon: Icons.wifi_tethering,
        message: l10n.packageRemoteNote,
      );
    }
    final isPro = context.watch<SessionProvider>().user?.tier.isPaid ?? false;
    final total = link.packageTotal;
    final left = link.packageLeft;
    final canSell = isPro && link.isActive;
    return ListView(
      padding: _pad,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: total == null || left == null
                ? Text(
                    l10n.noPackageYet,
                    style: text.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                : Row(
                    children: [
                      ProgressRing(done: left, target: total, size: 72),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.packageLeft(left, total),
                              style: text.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (left == 0) ...[
                              const SizedBox(height: 4),
                              Text(l10n.packageUsedUp),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 16),
        if (!isPro)
          _ProNote(text: l10n.proFeature)
        else if (canSell)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () => _new(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.packageNew),
            ),
          ),
      ],
    );
  }
}

class _ProNote extends StatelessWidget {
  const _ProNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return Card(
      color: c.soft,
      child: ListTile(
        leading: Icon(Icons.workspace_premium_outlined, color: c.onSoft),
        title: Text(text, style: TextStyle(color: c.onSoft)),
      ),
    );
  }
}
