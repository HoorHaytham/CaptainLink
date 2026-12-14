import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/theme.dart';
import '../../models/link.dart';
import '../../models/plan.dart';
import '../../models/session_logic.dart';
import '../../models/workout.dart';
import '../../providers/rest_timer.dart';
import '../../providers/session_provider.dart';
import '../../services/link_service.dart';
import '../../services/plan_service.dart';
import '../../services/workout_service.dart';
import '../../widgets/adaptive_shell.dart';
import '../../widgets/format.dart';
import '../../widgets/num_cell.dart';
import '../../widgets/number_sheet.dart';
import '../auth/auth_helpers.dart';
import '../../widgets/stretch_list.dart';

/// One workout, live (SPEC §5 "Coached session", §6 step 4).
///
/// The SAME screen for both phones:
/// - the person who logged it (coach in-gym, or a remote client) gets
///   the table Set | Last time | kg | Reps | ✓ and the rest timer;
/// - the other side watches the sets appear one by one.
///
/// StreamProvider (L6) puts the live workout document into the tree:
/// every widget below reads it with `context.watch<Workout?>()` and
/// redraws when Firestore sends a new version.
class SessionScreen extends StatefulWidget {
  const SessionScreen({
    super.key,
    required this.linkId,
    required this.workoutId,
  });

  final String linkId;
  final String workoutId;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  // Made once: a new stream on every build would restart the listener.
  late final Stream<Workout?> _workout = context
      .read<WorkoutService>()
      .watchOne(widget.linkId, widget.workoutId);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        StreamProvider<Workout?>.value(
          value: _workout,
          initialData: null,
          // e.g. the link was paused and rules now say no: show nothing
          // instead of a red screen.
          catchError: (_, _) => null,
        ),
        // Lives only while this screen is open; disposed on the way out.
        ChangeNotifierProvider(create: (_) => RestTimer()),
      ],
      child: _Session(linkId: widget.linkId),
    );
  }
}

class _Session extends StatefulWidget {
  const _Session({required this.linkId});

  final String linkId;

  @override
  State<_Session> createState() => _SessionState();
}

class _SessionState extends State<_Session> {
  final _notes = TextEditingController();
  bool _notesLoaded = false;

  // Loaded ONCE when the screen opens, not live: plan changes apply from
  // the next session (SPEC §5), so the table can't shift mid-workout.
  Plan? _plan;
  Link? _link;
  List<Workout> _history = const [];
  bool _extrasLoaded = false;

  /// Values typed for rows not ticked yet, key "exercise#setIndex".
  final _draft = <String, (double?, int?)>{};
  bool _editing = false; // editing a FINISHED workout (within 24 h)

  // For the watcher's live view (rehearsal #21).
  Workout? _current; // the workout as last built
  RestTimer? _timer;
  DateTime? _sharedRestEnd; // the rest end the other phone already has
  int _seenSets = -1; // watcher: sets seen so far (-1 = first build)

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer ??= context.read<RestTimer>()..addListener(_onTimer);
  }

  @override
  void dispose() {
    _timer?.removeListener(_onTimer);
    _notes.dispose();
    super.dispose();
  }

  /// +15 s / Skip / rest over: share the new end time. The timer notifies
  /// every second, so only write when the END changed.
  void _onTimer() {
    final w = _current;
    final end = _timer?.endsAt;
    if (w == null || w.isFinished || !_isMine(w)) return;
    if (end == _sharedRestEnd) return;
    _sharedRestEnd = end;
    context.read<WorkoutService>().setRestUntil(w, end).catchError((_) {});
  }

  bool _isMine(Workout w) =>
      w.loggedBy == context.read<SessionProvider>().user?.uid;

  /// The live summary for the other phone, from what this phone shows.
  LiveInfo? _live(Workout w, List<SetLog> sets) {
    final day = _plan?.days.where((d) => d.id == w.dayId).firstOrNull;
    if (day == null || w.isFinished) return null;
    final last = {
      for (final e in day.exercises)
        e.name: SessionLogic.lastTime(e.name, _history, skipId: w.id),
    };
    _sharedRestEnd = _timer?.endsAt;
    return SessionLogic.liveInfo(
      day,
      sets,
      (e, i) =>
          _draft['${e.name}#$i'] ??
          SessionLogic.startValues(e, last[e.name] ?? const [], i),
      restUntil: _sharedRestEnd,
    );
  }

  /// Values typed in rows not ticked yet (they carry down, #31).
  void _setDrafts(Workout w, Map<String, (double?, int?)> values) {
    setState(() => _draft.addAll(values));
    // The watcher's "Up next" shows these numbers too.
    if (!w.isFinished) _write(w, w.sets);
  }

  /// Only the logger needs the plan, the link and the history. An in-gym
  /// client is not allowed to read the plan (rules), so errors = null.
  Future<void> _loadExtras() async {
    _extrasLoaded = true;
    Future<T?> safe<T>(Future<T> f) async {
      try {
        return await f;
      } catch (_) {
        return null;
      }
    }

    final plan = await safe(
      context.read<PlanService>().watch(widget.linkId).first,
    );
    if (!mounted) return;
    final link = await safe(
      context.read<LinkService>().watch(widget.linkId).first,
    );
    if (!mounted) return;
    final history = await safe(
      context.read<WorkoutService>().watch(widget.linkId).first,
    );
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _link = link;
      _history = history ?? const [];
    });
  }

  // ---------- writing ----------

  Future<void> _write(Workout w, List<SetLog> sets) async {
    final l10n = AppLocalizations.of(context);
    try {
      // Not awaited by the UI: Firestore shows the change at once from
      // its local cache (works without signal) and syncs in the
      // background. The await only catches a "no" from the rules.
      await context.read<WorkoutService>().saveSets(
        w,
        sets,
        edited: w.isFinished,
        live: _live(w, sets),
      );
    } catch (_) {
      if (mounted) showSnack(context, l10n.saveFailed);
    }
  }

  void _tick(Workout w, PlanExercise e, int setIndex, double? kg, int? value) {
    final isTime = e.type == ExerciseType.time;
    final set = SetLog(
      exercise: e.name,
      weight: kg == null || kg == 0 ? null : kg,
      reps: isTime ? null : value,
      seconds: isTime ? value : null,
      levelUp: SessionLogic.isLevelUp(e, isTime ? null : value),
    );
    _draft.remove('${e.name}#$setIndex');
    // Rest first, so the same write shares its end time.
    // In a superset you go straight to the next exercise: rest after it.
    if (!w.isFinished && !e.supersetWithNext) {
      context.read<RestTimer>().start(e.restSec);
    }
    _write(w, [...w.sets, set]);
  }

  /// Undo = remove the LAST logged set of this exercise.
  void _untick(Workout w, String exercise) {
    final i = w.sets.lastIndexWhere((s) => s.exercise == exercise);
    if (i == -1) return;
    _write(w, [...w.sets]..removeAt(i));
    context.read<RestTimer>().skip();
  }

  /// Fix the values of an already logged set (nth set of [e]).
  void _replace(Workout w, PlanExercise e, int n, double? kg, int? value) {
    var seen = -1;
    final sets = [
      for (final s in w.sets)
        if (s.exercise == e.name && ++seen == n)
          SetLog(
            exercise: s.exercise,
            weight: kg == null || kg == 0 ? null : kg,
            reps: e.type == ExerciseType.time ? null : value,
            seconds: e.type == ExerciseType.time ? value : null,
            levelUp: SessionLogic.isLevelUp(
              e,
              e.type == ExerciseType.time ? null : value,
            ),
          )
        else
          s,
    ];
    _write(w, sets);
  }

  Future<void> _finish(Workout w) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.finishTitle),
        content: Text(l10n.finishBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.finishSession),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<RestTimer>().skip();
    final link = _link;
    final service = context.read<WorkoutService>();
    final router = GoRouter.of(context);
    // The coach leaves at once; the write syncs even without signal.
    final inGymLeft = link?.type == LinkType.inGym ? link?.packageLeft : null;
    service
        .finish(w, notes: _notes.text.trim(), packageLeft: inGymLeft)
        .catchError((Object _) {});
    // A clear "done" moment before leaving (rehearsal: without it the
    // coach thought Finish did nothing and pressed Start again).
    await showDialog<void>(
      context: context,
      builder: (ctx) => _FinishedDialog(
        workout: w,
        packageLeft: inGymLeft == null ? null : inGymLeft - 1,
        packageTotal: link?.packageTotal,
      ),
    );
    if (router.canPop()) router.pop();
  }

  // ---------- reading ----------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final w = context.watch<Workout?>();
    final me = context.watch<SessionProvider>().user?.uid;
    if (w == null || me == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final mine = w.loggedBy == me;
    _current = w;
    // The history is also needed to compare a past session with the one
    // before it (#24), for both sides.
    if ((mine || w.isFinished) && !_extrasLoaded) _loadExtras();
    if (!mine) _celebrate(w);
    if (!_notesLoaded) {
      _notes.text = w.notes;
      _notesLoaded = true;
    }

    final canEdit = SessionLogic.canEdit(w, me, DateTime.now());
    // Logging now: my open workout, or my finished one in Edit mode.
    final logging = mine && (!w.isFinished || (_editing && canEdit));
    final day = _plan?.days.where((d) => d.id == w.dayId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // swipe back (SPEC §12)
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(w.dayName),
            Text(
              shortDate(context, w.date),
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        actions: [
          if (!w.isFinished)
            _SessionClock(start: w.date)
          else if (w.edited)
            Chip(label: Text(l10n.edited)),
          if (w.isFinished && mine)
            canEdit
                ? IconButton(
                    tooltip: l10n.edit,
                    isSelected: _editing,
                    onPressed: () => setState(() => _editing = !_editing),
                    icon: const Icon(Icons.edit_outlined),
                    selectedIcon: const Icon(Icons.edit),
                  )
                : Tooltip(
                    message: l10n.locked,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.lock_outline),
                    ),
                  ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 220),
            children: [
              if (logging && w.isFinished) _Banner(l10n.editingFinished),
              if (logging && day != null) ...[
                if (!w.isFinished) _UpNext(day: day, workout: w),
                if (!w.isFinished)
                  StretchList(
                    warmup: true,
                    items: day.warmup,
                    forClient: me != _link?.coachId,
                  ),
                for (final e in day.exercises)
                  _ExerciseLog(
                    key: ValueKey(e.name),
                    exercise: e,
                    workout: w,
                    last: SessionLogic.lastTime(e.name, _history, skipId: w.id),
                    draft: _draft,
                    onDrafts: (values) => _setDrafts(w, values),
                    onTick: (i, kg, v) => _tick(w, e, i, kg, v),
                    onUntick: () => _untick(w, e.name),
                    onReplace: (n, kg, v) => _replace(w, e, n, kg, v),
                  ),
                if (!w.isFinished)
                  StretchList(
                    warmup: false,
                    items: day.cooldown,
                    forClient: me != _link?.coachId,
                  ),
              ] else if (logging && !_extrasLoaded)
                const Center(child: CircularProgressIndicator())
              else
                ..._watchView(context, w),
              const SizedBox(height: 8),
              if (logging && !w.isFinished) ...[
                TextField(
                  controller: _notes,
                  minLines: 2,
                  maxLines: 5,
                  decoration: InputDecoration(labelText: l10n.notes),
                ),
                const SizedBox(height: 16),
                // An empty session can't be finished (it would tick the
                // week and use a package session for nothing).
                FilledButton.icon(
                  onPressed: w.sets.isEmpty ? null : () => _finish(w),
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(l10n.finishSession),
                ),
                if (w.sets.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l10n.logASetFirst,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ] else if (w.notes.isNotEmpty && !w.isFinished)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.notes),
                    title: Text(w.notes),
                  ),
                ),
            ],
          ),
          PositionedDirectional(
            start: 16,
            end: 16,
            bottom: AdaptiveShell.barSpace(context) + 22, // above the bar
            child: const _RestBar(),
          ),
        ],
      ),
    );
  }

  /// Watcher: when a new set arrives with a level up, make it a moment
  /// (a short buzz and a banner), not just a small chip.
  void _celebrate(Workout w) {
    final before = _seenSets;
    _seenSets = w.sets.length;
    if (before < 0 || w.sets.length <= before) return; // first load / undo
    final s = w.sets.last;
    if (!s.levelUp) return;
    final l10n = AppLocalizations.of(context);
    final what = setText(context, weight: s.weight, reps: s.reps);
    HapticFeedback.mediumImpact();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
            content: Row(
              children: [
                const Icon(Icons.arrow_upward, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.levelUpMoment('${s.exercise} $what')),
                ),
              ],
            ),
          ),
        );
    });
  }

  /// Read-only: the live panel (progress, rest, up next), then the logged
  /// sets grouped by exercise. Needs no plan, so it works for an in-gym
  /// client too: the logger's phone writes the live part (LiveInfo).
  List<Widget> _watchView(BuildContext context, Workout w) {
    final l10n = AppLocalizations.of(context);
    if (w.isFinished) {
      return [_PastSession(workout: w, history: _history)];
    }
    final live = w.live;
    final names = <String>[];
    for (final s in w.sets) {
      if (!names.contains(s.exercise)) names.add(s.exercise);
    }
    return [
      if (live != null) _LivePanel(live: live, done: w.sets.length),
      if (w.sets.isEmpty)
        _Banner(l10n.noSetsYet)
      else
        for (final name in names)
          _ExerciseWatch(name: name, sets: SessionLogic.setsOf(w, name)),
    ];
  }
}

/// The watcher's view of the session right now: "5 of 12 sets done",
/// the shared rest countdown, and what comes next with which numbers.
class _LivePanel extends StatelessWidget {
  const _LivePanel({required this.live, required this.done});

  final LiveInfo live;
  final int done;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final total = live.totalSets;
    final next = live.nextExercise;
    final numbers = setText(
      context,
      weight: live.nextKg,
      reps: live.nextIsTime ? null : live.nextValue,
      seconds: live.nextIsTime ? live.nextValue : null,
    );
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (total > 0) ...[
              Text(
                l10n.setsProgress(done > total ? total : done, total),
                style: text.labelLarge,
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (done / total).clamp(0.0, 1.0),
                  minHeight: 8,
                  color: c.progress,
                  backgroundColor: c.border,
                ),
              ),
            ],
            if (live.restUntil != null) _RestCountdown(until: live.restUntil!),
            if (next != null) ...[
              const SizedBox(height: 16),
              Text(
                l10n.upNextTitle,
                style: text.labelMedium?.copyWith(color: c.muted),
              ),
              Text(
                next,
                style: text.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                [
                  l10n.setXofY(live.nextSet ?? 1, live.nextOf ?? 1),
                  if (numbers.isNotEmpty) numbers,
                ].join(' · '),
                style: text.bodyLarge,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Counts down to the rest end the logger shared. Each phone ticks on its
/// own: no write per second. Hides itself at 0.
class _RestCountdown extends StatefulWidget {
  const _RestCountdown({required this.until});

  final DateTime until;

  @override
  State<_RestCountdown> createState() => _RestCountdownState();
}

class _RestCountdownState extends State<_RestCountdown> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.until.difference(DateTime.now()).inSeconds;
    if (left <= 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final mmss = '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, color: scheme.onInverseSurface),
          const SizedBox(width: 10),
          Text(
            '${l10n.restingNow} $mmss',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: scheme.onInverseSurface),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// A finished session (rehearsal #24): a header with the numbers that
/// matter, then one compact row per exercise with its best set and how it
/// compares with last time, then the note.
class _PastSession extends StatelessWidget {
  const _PastSession({required this.workout, required this.history});

  final Workout workout;
  final List<Workout> history; // empty until loaded: no comparisons yet

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final w = workout;
    final minutes = w.finishedAt?.difference(w.date).inMinutes;
    final levelUps = w.sets.where((s) => s.levelUp).length;
    final names = <String>[];
    for (final s in w.sets) {
      if (!names.contains(s.exercise)) names.add(s.exercise);
    }

    Widget stat(String label, String value) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: text.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(label, style: text.labelSmall?.copyWith(color: c.muted)),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: const EdgeInsets.only(top: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    stat(
                      l10n.statDuration,
                      minutes == null ? '—' : l10n.minutesCount(minutes),
                    ),
                    stat(l10n.statSets, '${w.sets.length}'),
                    stat(
                      l10n.statVolume,
                      kgText(context, SessionLogic.volume(w.sets).round()),
                    ),
                  ],
                ),
                if (levelUps > 0) ...[
                  const SizedBox(height: 12),
                  _LevelUpChip(label: l10n.levelUpCount(levelUps)),
                ],
              ],
            ),
          ),
        ),
        if (w.notes.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(top: 12),
            child: ListTile(
              leading: const Icon(Icons.sticky_note_2_outlined),
              title: Text(
                l10n.coachNote,
                style: text.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(w.notes, style: text.bodyLarge),
            ),
          ),
        Card(
          margin: const EdgeInsets.only(top: 12),
          child: Column(
            children: [
              for (final (i, name) in names.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _exerciseRow(context, name),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _exerciseRow(BuildContext context, String name) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final sets = SessionLogic.setsOf(workout, name);
    final best = SessionLogic.bestSet(sets)!;
    final before = SessionLogic.lastTime(
      name,
      history,
      skipId: workout.id,
      before: workout.date,
    );
    final diff = SessionLogic.change(sets, before);
    String signed(num n) => n > 0 ? '+${formatNum(n)}' : formatNum(n);
    // Better = green you can read: lime text on white is too pale.
    final good = Theme.of(context).brightness == Brightness.dark
        ? c.progress
        : const Color(0xFF557A12);

    // Weight change wins; same weight → compare reps (or seconds).
    final (String label, Color? color) = switch (diff) {
      null when history.isEmpty => ('', null),
      null => (l10n.firstTime, c.muted),
      (final kg, _) when kg != 0 => (
        l10n.vsLastKg(ltr(signed(kg))),
        kg > 0 ? good : Theme.of(context).colorScheme.error,
      ),
      (_, final n) when n != 0 => (
        l10n.vsLastReps(ltr(signed(n))),
        n > 0 ? good : Theme.of(context).colorScheme.error,
      ),
      _ => (l10n.vsLastSame, c.muted),
    };

    // "45 kg × 10"; without weight just "10 reps" ("× 10" alone is odd).
    final bestText = best.weight == null && best.seconds == null
        ? '${best.reps ?? 0} ${l10n.colReps}'
        : setText(
            context,
            weight: best.weight,
            reps: best.reps,
            seconds: best.seconds,
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${l10n.setsCount(sets.length)} · '
                  '${l10n.bestSetLabel(bestText)}',
                  style: text.bodyMedium,
                ),
              ],
            ),
          ),
          if (sets.any((s) => s.levelUp))
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Icon(Icons.arrow_upward, size: 18, color: good),
            ),
          if (label.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Text(
                label,
                textAlign: TextAlign.end,
                style: text.labelMedium?.copyWith(color: color),
              ),
            ),
        ],
      ),
    );
  }
}

/// Shown once after Finish: what was done, then the screen closes.
class _FinishedDialog extends StatelessWidget {
  const _FinishedDialog({
    required this.workout,
    this.packageLeft,
    this.packageTotal,
  });

  final Workout workout;
  final int? packageLeft;
  final int? packageTotal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final w = workout;
    final minutes = DateTime.now().difference(w.date).inMinutes;
    final levelUps = w.sets.where((s) => s.levelUp).length;
    return AlertDialog(
      icon: CircleAvatar(
        radius: 28,
        backgroundColor: c.progress,
        child: Icon(Icons.check, size: 32, color: c.onProgress),
      ),
      title: Text(
        l10n.sessionDoneTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            w.dayName,
            style: text.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            [
              l10n.setsCount(w.sets.length),
              l10n.minutesCount(minutes < 1 ? 1 : minutes),
              if (levelUps > 0) l10n.levelUpCount(levelUps),
            ].join(' · '),
            textAlign: TextAlign.center,
          ),
          if (packageLeft != null && packageTotal != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.packageLeft(packageLeft!, packageTotal!),
              style: text.bodyMedium?.copyWith(color: c.muted),
            ),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}

/// "Up next: Bench Press · set 2", or "All sets done".
class _UpNext extends StatelessWidget {
  const _UpNext({required this.day, required this.workout});

  final PlanDay day;
  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String text = l10n.allSetsDone;
    for (final e in day.exercises) {
      final done = SessionLogic.setsOf(workout, e.name).length;
      if (done < e.sets) {
        text = l10n.upNext(e.name, done + 1);
        break;
      }
    }
    return _Banner(text, icon: Icons.play_arrow_rounded);
  }
}

/// One exercise as a table: Set (with last time under it) | kg | Reps | ✓.
/// Values are edited right in the row (NumCell). Rows are ticked in
/// order; only the last tick can be undone.
class _ExerciseLog extends StatelessWidget {
  const _ExerciseLog({
    super.key,
    required this.exercise,
    required this.workout,
    required this.last,
    required this.draft,
    required this.onDrafts,
    required this.onTick,
    required this.onUntick,
    required this.onReplace,
  });

  final PlanExercise exercise;
  final Workout workout;
  final List<SetLog> last;
  final Map<String, (double?, int?)> draft;
  final void Function(Map<String, (double?, int?)> values) onDrafts;
  final void Function(int setIndex, double? kg, int? value) onTick;
  final VoidCallback onUntick;
  final void Function(int n, double? kg, int? value) onReplace;

  bool get _isTime => exercise.type == ExerciseType.time;

  String _key(int i) => '${exercise.name}#$i';

  /// What row [i] shows: the logged set, else what was typed, else the
  /// starting values (last time / plan, see SessionLogic.startValues).
  (double?, int?) _values(int i, List<SetLog> logged) {
    if (i < logged.length) {
      final s = logged[i];
      return (s.weight, _isTime ? s.seconds : s.reps);
    }
    return draft[_key(i)] ?? SessionLogic.startValues(exercise, last, i);
  }

  /// Change one field of row [i]. It carries down to the later rows that
  /// aren't done yet (rehearsal #31): change set 1 to 45 kg and sets 2
  /// and 3 follow. The other field of each row stays as it was.
  void _change(
    int i,
    List<SetLog> logged,
    int rows, {
    double? kg,
    int? value,
    required bool isKg,
  }) {
    (double?, int?) apply((double?, int?) v) =>
        isKg ? (kg, v.$2) : (v.$1, value);

    if (i < logged.length) {
      final v = apply(_values(i, logged));
      onReplace(i, v.$1, v.$2);
    }
    onDrafts({
      for (var j = i; j < rows; j++)
        if (j >= logged.length) _key(j): apply(_values(j, logged)),
    });
  }

  String _fmt(BuildContext context, SetLog s) {
    final v = _isTime
        ? '${s.seconds ?? 0} ${unitText(context, 's')}'
        : '${s.reps ?? 0}';
    return s.weight == null ? v : '${formatNum(s.weight!)}×$v';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final logged = SessionLogic.setsOf(workout, exercise.name);
    final rows = logged.length > exercise.sets ? logged.length : exercise.sets;
    final heavier = last.any((s) => s.levelUp);
    final label = text.labelSmall?.copyWith(color: c.muted);

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              exercise.name,
              style: text.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              [
                setsTimesTarget(context, exercise),
                if (exercise.supersetWithNext) l10n.superset,
              ].join(' · '),
              style: text.bodySmall?.copyWith(color: c.muted),
            ),
            if (heavier)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _LevelUpChip(label: l10n.goHeavier),
              ),
            const SizedBox(height: 10),
            // Column titles, once per table.
            Row(
              children: [
                SizedBox(width: 76, child: Text(l10n.colSet, style: label)),
                Expanded(
                  child: Text(
                    l10n.colKg,
                    textAlign: TextAlign.center,
                    style: label,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _isTime ? '${l10n.colTime} (s)' : l10n.colReps,
                    textAlign: TextAlign.center,
                    style: label,
                  ),
                ),
                const SizedBox(width: 52),
              ],
            ),
            for (var i = 0; i < rows; i++)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _row(context, i, logged, rows),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, int i, List<SetLog> logged, int rows) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final done = i < logged.length;
    final active = i == logged.length;
    final prev = i < last.length ? last[i] : null;
    final values = _values(i, logged);

    return Row(
      children: [
        // "1" with "New" or "Last: 40×10" under it (rehearsal #23).
        SizedBox(
          width: 76,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${i + 1}',
                style: text.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                prev == null
                    ? l10n.newSet
                    : l10n.lastShort(_fmt(context, prev)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelSmall?.copyWith(color: c.muted),
              ),
            ],
          ),
        ),
        Expanded(
          child: NumCell(
            value: values.$1,
            step: 2.5,
            decimal: true,
            max: 500,
            highlight: active,
            onChanged: (v) =>
                _change(i, logged, rows, kg: v?.toDouble(), isKg: true),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: NumCell(
            value: values.$2,
            step: _isTime ? 5 : 1,
            max: _isTime ? 600 : 100,
            emptyText: '0',
            highlight: active,
            onChanged: (v) =>
                _change(i, logged, rows, value: v?.toInt(), isKg: false),
          ),
        ),
        SizedBox(
          width: 52,
          child: done
              ? IconButton.filled(
                  // Only the last tick is tappable, so earlier ones are
                  // "disabled", which Material greys out. Same lime for
                  // both: every done set looks done.
                  style: IconButton.styleFrom(
                    backgroundColor: c.progress,
                    foregroundColor: c.onProgress,
                    disabledBackgroundColor: c.progress,
                    disabledForegroundColor: c.onProgress,
                  ),
                  // Only the last done row can be undone.
                  onPressed: i == logged.length - 1 ? onUntick : null,
                  icon: Icon(
                    logged[i].levelUp ? Icons.arrow_upward : Icons.check,
                  ),
                )
              : IconButton.outlined(
                  onPressed: active
                      ? () => onTick(i, values.$1, values.$2)
                      : null,
                  icon: const Icon(Icons.check),
                ),
        ),
      ],
    );
  }
}

/// Watching: one exercise's logged sets. New rows slide in.
class _ExerciseWatch extends StatelessWidget {
  const _ExerciseWatch({required this.name, required this.sets});

  final String name;
  final List<SetLog> sets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: text.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            for (final (i, s) in sets.indexed)
              _RiseIn(
                key: ValueKey('$name#$i'),
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 56,
                        child: Text('${l10n.colSet} ${i + 1}'),
                      ),
                      Text(
                        setText(
                          context,
                          weight: s.weight,
                          reps: s.reps,
                          seconds: s.seconds,
                        ),
                        style: text.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      if (s.levelUp) _LevelUpChip(label: l10n.levelUp),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fades + slides a child up once, when it first appears (a new set
/// arriving live). The key makes Flutter treat each set as its own
/// widget, so old rows don't animate again.
class _RiseIn extends StatelessWidget {
  const _RiseIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 400),
    curve: Curves.easeOutCubic,
    builder: (_, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
    ),
    child: child,
  );
}

class _LevelUpChip extends StatelessWidget {
  const _LevelUpChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.progress,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_upward, size: 14, color: c.onProgress),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: c.onProgress),
          ),
        ],
      ),
    );
  }
}

/// Session clock (rehearsal #20): a pulsing red dot and the time since
/// the session started, "● 23:41". Says the session is live AND how long
/// it has run, where "LIVE" only said the first.
class _SessionClock extends StatefulWidget {
  const _SessionClock({required this.start});

  final DateTime start;

  @override
  State<_SessionClock> createState() => _SessionClockState();
}

class _SessionClockState extends State<_SessionClock>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.error;
    final d = DateTime.now().difference(widget.start);
    final secs = d.isNegative ? 0 : d.inSeconds;
    String two(int n) => n.toString().padLeft(2, '0');
    final clock = secs >= 3600
        ? '${secs ~/ 3600}:${two(secs % 3600 ~/ 60)}:${two(secs % 60)}'
        : '${two(secs ~/ 60)}:${two(secs % 60)}';
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Row(
        children: [
          FadeTransition(
            opacity: Tween(begin: 0.3, end: 1.0).animate(_pulse),
            child: Icon(Icons.circle, size: 12, color: red),
          ),
          const SizedBox(width: 6),
          Text(
            clock,
            // Same-width digits, so the clock doesn't wobble each second.
            style: TextStyle(
              color: red,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rest countdown, shown only while it runs.
class _RestBar extends StatelessWidget {
  const _RestBar();

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<RestTimer>();
    if (!timer.running) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final s = timer.secondsLeft;
    final mmss = '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
    final onBar = Theme.of(context).colorScheme.onInverseSurface;
    return Material(
      color: Theme.of(context).colorScheme.inverseSurface,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
        child: Row(
          children: [
            Icon(
              Icons.timer_outlined,
              color: Theme.of(context).colorScheme.onInverseSurface,
            ),
            const SizedBox(width: 10),
            Text(
              '${l10n.restLabel} $mmss',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onInverseSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            // Light text on the dark bar (berry would be unreadable).
            TextButton(
              style: TextButton.styleFrom(foregroundColor: onBar),
              onPressed: () => timer.addSeconds(15),
              child: Text(l10n.plus15),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: onBar),
              onPressed: timer.skip,
              child: Text(l10n.skip),
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.text, {this.icon = Icons.info_outline});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 12),
    child: ListTile(leading: Icon(icon), title: Text(text)),
  );
}
