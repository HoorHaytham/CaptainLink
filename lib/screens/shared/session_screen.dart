import 'package:flutter/material.dart';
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
import '../../widgets/number_sheet.dart';
import '../../widgets/value_box.dart';
import '../auth/auth_helpers.dart';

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

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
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
    _write(w, [...w.sets, set]);
    // In a superset you go straight to the next exercise: rest after it.
    if (!w.isFinished && !e.supersetWithNext) {
      context.read<RestTimer>().start(e.restSec);
    }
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
    if (mine && !_extrasLoaded) _loadExtras();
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
            const _LiveBadge()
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
                for (final e in day.exercises)
                  _ExerciseLog(
                    key: ValueKey(e.name),
                    exercise: e,
                    workout: w,
                    last: SessionLogic.lastTime(e.name, _history, skipId: w.id),
                    draft: _draft,
                    onDraft: (k, v) => setState(() => _draft[k] = v),
                    onTick: (i, kg, v) => _tick(w, e, i, kg, v),
                    onUntick: () => _untick(w, e.name),
                    onReplace: (n, kg, v) => _replace(w, e, n, kg, v),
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
              ] else if (w.notes.isNotEmpty)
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

  /// Read-only: logged sets grouped by exercise, in the order they came.
  /// Needs no plan, so it works for an in-gym client too.
  List<Widget> _watchView(BuildContext context, Workout w) {
    final l10n = AppLocalizations.of(context);
    if (w.sets.isEmpty) return [_Banner(l10n.noSetsYet)];
    final names = <String>[];
    for (final s in w.sets) {
      if (!names.contains(s.exercise)) names.add(s.exercise);
    }
    return [
      for (final name in names)
        _ExerciseWatch(name: name, sets: SessionLogic.setsOf(w, name)),
    ];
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
      title: Text(l10n.sessionDoneTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(w.dayName, style: text.titleMedium),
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

/// One exercise as a table: Set | Last time | kg | Reps | ✓.
/// Rows are ticked in order; only the last tick can be undone.
class _ExerciseLog extends StatelessWidget {
  const _ExerciseLog({
    super.key,
    required this.exercise,
    required this.workout,
    required this.last,
    required this.draft,
    required this.onDraft,
    required this.onTick,
    required this.onUntick,
    required this.onReplace,
  });

  final PlanExercise exercise;
  final Workout workout;
  final List<SetLog> last;
  final Map<String, (double?, int?)> draft;
  final void Function(String key, (double?, int?) value) onDraft;
  final void Function(int setIndex, double? kg, int? value) onTick;
  final VoidCallback onUntick;
  final void Function(int n, double? kg, int? value) onReplace;

  bool get _isTime => exercise.type == ExerciseType.time;

  /// Starting values for a row: what was typed, else last time's set,
  /// else the plan's target.
  (double?, int?) _start(int i) {
    final typed = draft['${exercise.name}#$i'];
    if (typed != null) return typed;
    final prev = i < last.length ? last[i] : last.lastOrNull;
    // Level up (SPEC §5): if ANY set hit the top of the range last time,
    // suggest the next plate up (+2.5 kg) for every set. The coach can
    // still change it.
    final kg = prev?.weight == null
        ? exercise.weight
        : prev!.weight! + (last.any((s) => s.levelUp) ? 2.5 : 0);
    final value = _isTime
        ? (prev?.seconds ?? exercise.seconds)
        : (prev?.reps ??
              (exercise.type == ExerciseType.repRange
                  ? exercise.repMin
                  : exercise.reps));
    return (kg, value);
  }

  Future<void> _ask(
    BuildContext context,
    (double?, int?) current,
    void Function(double?, int?) done,
  ) async {
    final l10n = AppLocalizations.of(context);
    final res = await showNumberSheet(
      context,
      title: exercise.name,
      fields: [
        NumField(
          l10n.colKg,
          current.$1 ?? 0,
          max: 500,
          step: 2.5,
          unit: ' kg',
          zeroText: l10n.noWeight,
        ),
        NumField(
          _isTime ? l10n.colTime : l10n.colReps,
          current.$2 ?? 0,
          max: _isTime ? 600 : 100,
          step: _isTime ? 5 : 1,
          unit: _isTime ? ' s' : '',
        ),
      ],
    );
    if (res != null) done(res[0].toDouble(), res[1].toInt());
  }

  String _fmt(double? kg, int? v) {
    final value = _isTime ? '${v ?? 0} s' : '${v ?? 0}';
    return kg == null ? value : '${formatNum(kg)}×$value';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final logged = SessionLogic.setsOf(workout, exercise.name);
    final rows = logged.length > exercise.sets ? logged.length : exercise.sets;
    final heavier = last.any((s) => s.levelUp);

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(exercise.name, style: text.titleMedium),
            Text(
              '${exercise.sets} × ${exercise.target}'
              '${exercise.supersetWithNext ? ' · ${l10n.superset}' : ''}',
              style: text.bodySmall?.copyWith(color: c.muted),
            ),
            if (heavier)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _LevelUpChip(label: l10n.goHeavier),
              ),
            const SizedBox(height: 8),
            for (var i = 0; i < rows; i++)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _row(context, i, logged),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, int i, List<SetLog> logged) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final done = i < logged.length;
    final active = i == logged.length;
    final prev = i < last.length ? last[i] : null;

    final (double?, int?) values = done
        ? (logged[i].weight, _isTime ? logged[i].seconds : logged[i].reps)
        : _start(i);

    void edit() => _ask(context, values, (kg, v) {
      if (done) {
        onReplace(i, kg, v);
      } else {
        onDraft('${exercise.name}#$i', (kg, v));
      }
    });

    return Row(
      children: [
        SizedBox(width: 28, child: Text('${i + 1}', style: text.titleMedium)),
        SizedBox(
          width: 72,
          child: Text(
            prev == null
                ? '—'
                : _fmt(prev.weight, _isTime ? prev.seconds : prev.reps),
            style: text.bodySmall?.copyWith(color: c.muted),
          ),
        ),
        ValueBox(
          label: l10n.colKg,
          value: values.$1 == null ? '—' : formatNum(values.$1!),
          highlight: active,
          onTap: edit,
        ),
        ValueBox(
          label: _isTime ? l10n.colTime : l10n.colReps,
          value: '${values.$2 ?? 0}${_isTime ? ' s' : ''}',
          highlight: active,
          onTap: edit,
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
            Text(name, style: text.titleMedium),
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
                        [
                          if (s.weight != null) '${formatNum(s.weight!)} kg',
                          if (s.reps != null) '× ${s.reps}',
                          if (s.seconds != null) '${s.seconds} s',
                        ].join(' '),
                        style: text.titleMedium,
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

/// Pulsing "LIVE" while the session is open.
class _LiveBadge extends StatefulWidget {
  const _LiveBadge();

  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.error;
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
            AppLocalizations.of(context).liveNow,
            style: TextStyle(color: red, fontWeight: FontWeight.w700),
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
