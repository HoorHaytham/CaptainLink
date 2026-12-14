import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/theme.dart';
import '../../models/plan.dart';
import '../../providers/plan_editor.dart';
import '../../services/plan_service.dart';
import '../../widgets/adaptive_shell.dart';
import '../../widgets/exercise_tile.dart';
import '../../widgets/num_cell.dart';
import '../../widgets/number_sheet.dart';
import '../../widgets/format.dart';
import '../../widgets/text_prompt.dart';
import '../../widgets/value_box.dart';
import '../auth/auth_helpers.dart';
import '../../models/saved_workout.dart';
import 'plan_extras.dart';

/// Plan builder for one client (SPEC §5), at /coach/clients/{linkId}/plan.
///
/// The PlanEditor (ChangeNotifier) lives only while this screen is open:
/// ChangeNotifierProvider creates it here and disposes it on the way out.
class PlanBuilderScreen extends StatelessWidget {
  const PlanBuilderScreen({
    super.key,
    required this.linkId,
    this.dayId,
    this.addDay = false,
  });

  final String linkId;
  final String? dayId; // ✏ on a day card: open on that day
  final bool addDay; // "Add day" on the plan tab: ask for a name first

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) =>
          PlanEditor(ctx.read<PlanService>(), linkId, startDayId: dayId)
            ..load(),
      child: _Builder(addDay: addDay),
    );
  }
}

class _Builder extends StatefulWidget {
  const _Builder({required this.addDay});

  final bool addDay;

  @override
  State<_Builder> createState() => _BuilderState();
}

class _BuilderState extends State<_Builder> {
  bool _askedForDay = false;

  /// Save, then go back to the plan tab, which highlights the saved day
  /// (rehearsal #11). The day id is the result of this page.
  Future<void> _save(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final ed = context.read<PlanEditor>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      await ed.save();
      messenger.showSnackBar(SnackBar(content: Text(l10n.planSavedShort)));
      if (nav.canPop()) nav.pop(ed.day?.id);
    } catch (_) {
      if (context.mounted) showSnack(context, l10n.saveFailed);
    }
  }

  /// "Add day" from the plan tab: once the plan is loaded, ask for the
  /// new day's name straight away.
  void _maybeAskForDay(PlanEditor ed) {
    if (!widget.addDay || _askedForDay || ed.loading) return;
    _askedForDay = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) addNewDay(context);
    });
  }

  /// Opens the Library as a picker; the chosen exercise comes back as
  /// the result of push() (like a dialog returning a value).
  Future<void> _addExercise(BuildContext context) async {
    final ed = context.read<PlanEditor>();
    final picked = await pickFromLibrary(context);
    if (picked == null) return;
    ed.addExercise(
      PlanExercise.start(
        name: picked.name,
        exerciseId: picked.custom ? null : picked.id,
        note: picked.note.isEmpty ? null : picked.note,
        // The coach's own photo + steps travel with it (a copy).
        photoUrl: picked.photoUrl,
        steps: picked.coachSteps,
        youtube: picked.youtube,
        videoUrl: picked.videoUrl,
      ),
    );
  }

  /// Swiping back with unsaved changes asks first (SPEC: no back
  /// buttons, so the swipe is the only way out).
  Future<void> _confirmLeave(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.unsavedTitle),
        content: Text(l10n.unsavedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.leave),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.keepEditing),
          ),
        ],
      ),
    );
    // Navigator.pop skips PopScope's check, so this really leaves.
    if (leave == true && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ed = context.watch<PlanEditor>();
    _maybeAskForDay(ed);

    // PopScope: canPop false = a back swipe is caught and we decide.
    return PopScope(
      canPop: !ed.dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave(context);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, // swipe back (SPEC §12)
          title: Text(
            ed.version == 0 ? l10n.newPlan : l10n.tabPlan,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: FilledButton(
                onPressed: ed.dirty && !ed.saving ? () => _save(context) : null,
                child: ed.saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.save),
              ),
            ),
          ],
        ),
        floatingActionButton: ed.day == null
            ? null
            : Padding(
                padding: EdgeInsets.only(
                  bottom: AdaptiveShell.barSpace(context),
                ),
                child: FloatingActionButton.extended(
                  onPressed: () => _addExercise(context),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addExercise),
                ),
              ),
        body: ed.loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  const _DayTabs(),
                  Expanded(
                    child: ed.day == null ? const _NoDays() : const _DayView(),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Asks for a day name (add or rename). Free text: "Push", "صدر وتراي".
Future<String?> askDayName(BuildContext context, {String initial = ''}) {
  final l10n = AppLocalizations.of(context);
  return showTextPrompt(
    context,
    title: initial.isEmpty ? l10n.addDay : l10n.renameDay,
    label: l10n.dayName,
    initial: initial,
    maxLength: 40,
  );
}

/// Day chips. Long-press any chip → edit mode: ✕ on each day and a +
/// chip (SPEC §5). Tap "Done" (or a day) to leave edit mode.
class _DayTabs extends StatefulWidget {
  const _DayTabs();

  @override
  State<_DayTabs> createState() => _DayTabsState();
}

class _DayTabsState extends State<_DayTabs> {
  bool _editing = false;

  Future<void> _add() => addNewDay(context);

  Future<void> _delete(int i) async {
    final l10n = AppLocalizations.of(context);
    final ed = context.read<PlanEditor>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteDayTitle(ed.days[i].name)),
        content: Text(l10n.deleteDayBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (yes == true) ed.deleteDay(i);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = Theme.of(context).extension<AppColors>()!;
    final ed = context.watch<PlanEditor>();
    if (ed.days.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            children: [
              for (final (i, d) in ed.days.indexed)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: GestureDetector(
                    onLongPress: () => setState(() => _editing = true),
                    child: InputChip(
                      label: Text('${d.order} · ${d.name}'),
                      selected: i == ed.selected,
                      showCheckmark: false,
                      onSelected: (_) {
                        setState(() => _editing = false);
                        ed.select(i);
                      },
                      // onDeleted shows the ✕ (only in edit mode).
                      onDeleted: _editing ? () => _delete(i) : null,
                    ),
                  ),
                ),
              if (_editing) ...[
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ActionChip(
                    avatar: const Icon(Icons.add),
                    label: Text(l10n.addDay),
                    onPressed: _add,
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.check),
                  label: Text(l10n.ok),
                  onPressed: () => setState(() => _editing = false),
                ),
              ],
            ],
          ),
        ),
        if (!_editing)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 20, bottom: 4),
            child: Text(
              l10n.longPressDaysHint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: c.muted),
            ),
          ),
      ],
    );
  }
}

class _NoDays extends StatelessWidget {
  const _NoDays();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.noDaysYet,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => addNewDay(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.addDay),
            ),
          ],
        ),
      ),
    );
  }
}

/// The selected day: big name with an edit button, then its exercises.
/// ReorderableListView = a list whose items can be dragged to a new place.
class _DayView extends StatelessWidget {
  const _DayView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final ed = context.watch<PlanEditor>();
    final day = ed.day!;
    final list = day.exercises;

    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 200),
      // We give each card its own drag handle; the default (long-press
      // anywhere) would fight with taps on the value boxes.
      buildDefaultDragHandles: false,
      header: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.dayNumber(day.order)} · '
                        '${l10n.exercisesCount(list.length)}',
                        style: text.labelLarge?.copyWith(color: c.muted),
                      ),
                      Text(day.name, style: text.headlineMedium),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.renameDay,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    final name = await askDayName(context, initial: day.name);
                    if (name != null) ed.renameDay(ed.selected, name);
                  },
                ),
                // Save this day for other clients (#18): a copy goes to
                // the coach's library.
                IconButton(
                  tooltip: l10n.saveToWorkouts,
                  icon: const Icon(Icons.bookmark_add_outlined),
                  onPressed: () =>
                      saveToMyWorkouts(context, SavedWorkout.fromDay(day)),
                ),
              ],
            ),
            const StretchSection(kind: WorkoutKind.warmup),
          ],
        ),
      ),
      footer: Column(
        children: [
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.noExercisesInDay,
                textAlign: TextAlign.center,
                style: text.bodyLarge,
              ),
            ),
          const StretchSection(kind: WorkoutKind.cooldown),
        ],
      ),
      itemCount: list.length,
      onReorderItem: ed.moveExercise,
      // While dragging, the card is drawn again in the Navigator's overlay,
      // which sits ABOVE this page's ChangeNotifierProvider. Without this
      // the floating copy can't find the PlanEditor and shows an error.
      proxyDecorator: (child, index, animation) =>
          ChangeNotifierProvider<PlanEditor>.value(
            value: ed,
            child: Material(
              color: Colors.transparent,
              elevation: 6,
              borderRadius: BorderRadius.circular(20),
              child: child,
            ),
          ),
      itemBuilder: (context, i) => _ExerciseCard(
        // ObjectKey: the card is tied to this exact exercise object, so
        // the list knows which card moved where.
        key: ObjectKey(list[i]),
        index: i,
        exercise: list[i],
        isLast: i == list.length - 1,
        // Superset = this card and the next share one outline (#8).
        joinedAbove: i > 0 && list[i - 1].supersetWithNext,
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    super.key,
    required this.index,
    required this.exercise,
    required this.isLast,
    required this.joinedAbove,
  });

  final int index;
  final PlanExercise exercise;
  final bool isLast;
  final bool joinedAbove; // the card above is supersetted with this one

  String _typeName(AppLocalizations l10n) => switch (exercise.type) {
    ExerciseType.repRange => l10n.typeRepRange,
    ExerciseType.fixedReps => l10n.typeFixedReps,
    ExerciseType.time => l10n.typeTime,
  };

  Future<void> _editTarget(BuildContext context) async {
    final ed = context.read<PlanEditor>();
    final updated = await showTargetSheet(context, exercise);
    if (updated != null) ed.updateExercise(index, updated);
  }

  Future<void> _editOne(
    BuildContext context,
    NumField field,
    PlanExercise Function(num) apply,
  ) async {
    final ed = context.read<PlanEditor>();
    final v = await showNumberSheet(
      context,
      title: field.label,
      fields: [field],
    );
    if (v != null) ed.updateExercise(index, apply(v[0]));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final ed = context.read<PlanEditor>();
    final e = exercise;
    final primary = Theme.of(context).colorScheme.primary;
    final joinedBelow = e.supersetWithNext && !isLast;
    final inGroup = joinedAbove || joinedBelow;
    const r = Radius.circular(20);

    // In a superset the cards touch: no gap, square corners where they
    // meet, and one berry outline around the whole group.
    return Card(
      margin: EdgeInsets.only(bottom: joinedBelow ? 0 : 12),
      shape: inGroup
          ? RoundedRectangleBorder(
              side: BorderSide(color: primary, width: 2),
              borderRadius: BorderRadius.vertical(
                top: joinedAbove ? Radius.zero : r,
                bottom: joinedBelow ? Radius.zero : r,
              ),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 56,
                    child: ExerciseGif(e.asExercise, animate: false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium,
                      ),
                      Text(
                        [
                          _typeName(l10n),
                          if (e.note != null) '📝',
                          if (e.youtube != null) '▶',
                        ].join(' · '),
                        style: text.bodySmall?.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'remove') ed.removeExercise(index);
                    if (v == 'details') {
                      final updated = await showExerciseDetailsEditor(
                        context,
                        e,
                      );
                      if (updated != null) ed.updateExercise(index, updated);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'details',
                      child: Text(l10n.exerciseDetails),
                    ),
                    PopupMenuItem(value: 'remove', child: Text(l10n.remove)),
                  ],
                ),
                // Drag here to move the card up or down.
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.drag_handle),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Big tappable values (SPEC §5).
            Row(
              children: [
                ValueBox(
                  label: l10n.sets,
                  value: '${e.sets}',
                  onTap: () => _editOne(
                    context,
                    NumField(l10n.sets, e.sets, min: 1, max: 10),
                    (v) => e.copyWith(sets: v.toInt()),
                  ),
                ),
                ValueBox(
                  label: e.type == ExerciseType.time ? l10n.time : l10n.reps,
                  value: targetText(context, e),
                  onTap: () => _editTarget(context),
                ),
                ValueBox(
                  label: l10n.rest,
                  value: '${e.restSec} s',
                  onTap: () => _editOne(
                    context,
                    NumField(
                      l10n.rest,
                      e.restSec,
                      max: 600,
                      step: 15,
                      unit: ' ${unitText(context, 's')}',
                    ),
                    (v) => e.copyWith(restSec: v.toInt()),
                  ),
                ),
                ValueBox(
                  label: l10n.weightKg,
                  value: e.weight == null ? '—' : formatNum(e.weight!),
                  onTap: () => _editOne(
                    context,
                    NumField(
                      l10n.weightKg,
                      e.weight ?? 0,
                      max: 500,
                      step: 2.5,
                      zeroText: l10n.noWeight,
                    ),
                    // 0 kg = no target weight.
                    (v) =>
                        e.copyWith(weight: () => v == 0 ? null : v.toDouble()),
                  ),
                ),
              ],
            ),
            if (inGroup && !joinedAbove)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.superset,
                  style: text.labelMedium?.copyWith(color: primary),
                ),
              ),
            if (!isLast)
              Align(
                alignment: AlignmentDirectional.center,
                child: TextButton.icon(
                  onPressed: () => ed.toggleSuperset(index),
                  icon: Icon(
                    e.supersetWithNext ? Icons.link_off : Icons.link,
                    size: 18,
                  ),
                  label: Text(
                    e.supersetWithNext
                        ? l10n.unlinkSuperset
                        : l10n.linkSuperset,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The reps value of a plan exercise (rehearsal #9): pick how it's
/// measured, Range / Fixed / Time, and set the numbers in one place.
/// Returns the changed exercise, or null if dismissed.
Future<PlanExercise?> showTargetSheet(BuildContext context, PlanExercise e) {
  return showModalBottomSheet<PlanExercise>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _TargetSheet(e),
  );
}

class _TargetSheet extends StatefulWidget {
  const _TargetSheet(this.e);

  final PlanExercise e;

  @override
  State<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<_TargetSheet> {
  late PlanExercise _e = widget.e;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    Widget field(
      String label,
      num? value,
      ValueChanged<int> set, {
      num step = 1,
      num max = 100,
    }) => Expanded(
      child: Column(
        children: [
          Text(label, style: text.labelMedium),
          const SizedBox(height: 6),
          NumCell(
            value: value,
            step: step,
            max: max,
            emptyText: '0',
            onChanged: (v) => set((v ?? 0).toInt().clamp(1, max.toInt())),
          ),
        ],
      ),
    );

    final fields = switch (_e.type) {
      ExerciseType.repRange => [
        field(l10n.repFrom, _e.repMin ?? 8, (v) {
          // From can't pass To: pushing it up moves To along.
          final to = _e.repMax ?? 12;
          setState(() => _e = _e.copyWith(repMin: v, repMax: v > to ? v : to));
        }, max: 50),
        const SizedBox(width: 12),
        field(l10n.repTo, _e.repMax ?? 12, (v) {
          final from = _e.repMin ?? 8;
          setState(
            () => _e = _e.copyWith(repMax: v, repMin: v < from ? v : from),
          );
        }, max: 50),
      ],
      ExerciseType.fixedReps => [
        field(l10n.reps, _e.reps ?? 10, (v) {
          setState(() => _e = _e.copyWith(reps: v));
        }),
      ],
      ExerciseType.time => [
        field(
          l10n.seconds,
          _e.seconds ?? 45,
          (v) {
            setState(() => _e = _e.copyWith(seconds: v));
          },
          step: 5,
          max: 600,
        ),
      ],
    };

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24 + keyboard),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _e.name,
            style: text.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          SegmentedButton<ExerciseType>(
            segments: [
              ButtonSegment(
                value: ExerciseType.repRange,
                label: Text(l10n.repRangeShort),
              ),
              ButtonSegment(
                value: ExerciseType.fixedReps,
                label: Text(l10n.fixedShort),
              ),
              ButtonSegment(
                value: ExerciseType.time,
                label: Text(l10n.timeShort),
              ),
            ],
            selected: {_e.type},
            onSelectionChanged: (s) =>
                setState(() => _e = _e.withType(s.first)),
          ),
          const SizedBox(height: 6),
          Text(
            _e.type == ExerciseType.repRange
                ? l10n.repRangeHint
                : l10n.bestsHint,
            style: text.bodySmall,
          ),
          const SizedBox(height: 16),
          Row(children: fields),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.pop(context, _e),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}

/// YouTube link and note. (The type is set on the reps value, #9.)
Future<PlanExercise?> showExerciseDetailsEditor(
  BuildContext context,
  PlanExercise e,
) {
  return showModalBottomSheet<PlanExercise>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _DetailsEditor(e),
  );
}

class _DetailsEditor extends StatefulWidget {
  const _DetailsEditor(this.e);

  final PlanExercise e;

  @override
  State<_DetailsEditor> createState() => _DetailsEditorState();
}

class _DetailsEditorState extends State<_DetailsEditor> {
  final _form = GlobalKey<FormState>();
  late final _youtube = TextEditingController(text: widget.e.youtube ?? '');
  late final _note = TextEditingController(text: widget.e.note ?? '');
  late final _steps = TextEditingController(text: widget.e.steps ?? '');
  late bool _showSteps = widget.e.showSteps;

  @override
  void dispose() {
    _youtube.dispose();
    _note.dispose();
    _steps.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final yt = _youtube.text.trim();
    final note = _note.text.trim();
    final steps = _steps.text.trim();
    Navigator.pop(
      context,
      widget.e.copyWith(
        youtube: () => yt.isEmpty ? null : yt,
        note: () => note.isEmpty ? null : note,
        steps: () => steps.isEmpty ? null : steps,
        showSteps: _showSteps,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24 + keyboard),
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.e.name,
                style: text.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _youtube,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(labelText: l10n.videoLink),
                // Any video link (decided Dec 14), not only YouTube.
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return null;
                  final u = Uri.tryParse(t);
                  final ok =
                      u != null &&
                      (u.scheme == 'https' || u.scheme == 'http') &&
                      u.host.contains('.');
                  return ok ? null : l10n.notALink;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _note,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(labelText: l10n.noteOptional),
              ),
              // "How to do it" for this client (#34): the coach's own
              // steps (any language) and whether the client sees them.
              Text(
                l10n.howToDoIt,
                style: text.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.stepsShow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                value: _showSteps,
                onChanged: (v) => setState(() => _showSteps = v),
              ),
              TextFormField(
                controller: _steps,
                minLines: 3,
                maxLines: 8,
                maxLength: 1500,
                decoration: InputDecoration(
                  labelText: l10n.stepsYours,
                  helperText: l10n.stepsHint,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(onPressed: _save, child: Text(l10n.save)),
            ],
          ),
        ),
      ),
    );
  }
}
