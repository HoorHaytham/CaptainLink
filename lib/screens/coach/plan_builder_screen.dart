import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/theme.dart';
import '../../models/exercise.dart';
import '../../models/plan.dart';
import '../../providers/plan_editor.dart';
import '../../services/plan_service.dart';
import '../../widgets/exercise_tile.dart';
import '../../widgets/number_sheet.dart';
import '../../widgets/text_prompt.dart';
import '../auth/auth_helpers.dart';
import 'library_screen.dart';

/// Plan builder for one client (SPEC §5), at /coach/clients/{linkId}/plan.
///
/// The PlanEditor (ChangeNotifier) lives only while this screen is open:
/// ChangeNotifierProvider creates it here and disposes it on the way out.
class PlanBuilderScreen extends StatelessWidget {
  const PlanBuilderScreen({super.key, required this.linkId});

  final String linkId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => PlanEditor(ctx.read<PlanService>(), linkId)..load(),
      child: const _Builder(),
    );
  }
}

class _Builder extends StatelessWidget {
  const _Builder();

  Future<void> _save(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final ed = context.read<PlanEditor>();
    try {
      await ed.save();
      if (context.mounted) showSnack(context, l10n.planSaved(ed.version));
    } catch (_) {
      if (context.mounted) showSnack(context, l10n.saveFailed);
    }
  }

  /// Opens the Library as a picker; the chosen exercise comes back as
  /// the result of push() (like a dialog returning a value).
  Future<void> _addExercise(BuildContext context) async {
    final ed = context.read<PlanEditor>();
    final picked = await Navigator.of(context, rootNavigator: true)
        .push<Exercise>(
          MaterialPageRoute(
            builder: (ctx) =>
                LibraryScreen(onPick: (e) => Navigator.pop(ctx, e)),
          ),
        );
    if (picked == null) return;
    ed.addExercise(
      PlanExercise.start(
        name: picked.name,
        exerciseId: picked.custom ? null : picked.id,
        note: picked.note.isEmpty ? null : picked.note,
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
            ed.version == 0
                ? l10n.newPlan
                : '${l10n.tabPlan} · ${l10n.planVersion(ed.version)}',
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
                padding: const EdgeInsets.only(bottom: 88), // above nav bar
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

  Future<void> _add() async {
    final ed = context.read<PlanEditor>();
    final name = await askDayName(context);
    if (name != null) ed.addDay(name);
  }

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
              onPressed: () async {
                final ed = context.read<PlanEditor>();
                final name = await askDayName(context);
                if (name != null) ed.addDay(name);
              },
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
        child: Row(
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
          ],
        ),
      ),
      footer: list.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.noExercisesInDay,
                textAlign: TextAlign.center,
                style: text.bodyLarge,
              ),
            )
          : null,
      itemCount: list.length,
      onReorderItem: ed.moveExercise,
      itemBuilder: (context, i) => _ExerciseCard(
        // ObjectKey: the card is tied to this exact exercise object, so
        // the list knows which card moved where.
        key: ObjectKey(list[i]),
        index: i,
        exercise: list[i],
        isLast: i == list.length - 1,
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
  });

  final int index;
  final PlanExercise exercise;
  final bool isLast;

  String _typeName(AppLocalizations l10n) => switch (exercise.type) {
    ExerciseType.repRange => l10n.typeRepRange,
    ExerciseType.fixedReps => l10n.typeFixedReps,
    ExerciseType.time => l10n.typeTime,
  };

  Future<void> _editTarget(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final ed = context.read<PlanEditor>();
    final e = exercise;
    switch (e.type) {
      case ExerciseType.repRange:
        final v = await showNumberSheet(
          context,
          title: l10n.reps,
          ordered: true,
          fields: [
            NumField(l10n.repFrom, e.repMin ?? 8, min: 1, max: 50),
            NumField(l10n.repTo, e.repMax ?? 12, min: 1, max: 50),
          ],
        );
        if (v != null) {
          ed.updateExercise(
            index,
            e.copyWith(repMin: v[0].toInt(), repMax: v[1].toInt()),
          );
        }
      case ExerciseType.fixedReps:
        final v = await showNumberSheet(
          context,
          title: l10n.reps,
          fields: [NumField(l10n.reps, e.reps ?? 10, min: 1, max: 100)],
        );
        if (v != null) ed.updateExercise(index, e.copyWith(reps: v[0].toInt()));
      case ExerciseType.time:
        final v = await showNumberSheet(
          context,
          title: l10n.seconds,
          fields: [
            NumField(
              l10n.seconds,
              e.seconds ?? 45,
              min: 5,
              max: 600,
              step: 5,
              unit: ' s',
            ),
          ],
        );
        if (v != null) {
          ed.updateExercise(index, e.copyWith(seconds: v[0].toInt()));
        }
    }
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

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                    child: ExerciseGif(
                      Exercise(
                        id: e.exerciseId ?? '',
                        name: e.name,
                        custom: e.exerciseId == null,
                      ),
                      animate: false,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.name,
                        maxLines: 2,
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
                _ValueBox(
                  label: l10n.sets,
                  value: '${e.sets}',
                  onTap: () => _editOne(
                    context,
                    NumField(l10n.sets, e.sets, min: 1, max: 10),
                    (v) => e.copyWith(sets: v.toInt()),
                  ),
                ),
                _ValueBox(
                  label: e.type == ExerciseType.time ? l10n.time : l10n.reps,
                  value: e.target,
                  onTap: () => _editTarget(context),
                ),
                _ValueBox(
                  label: l10n.rest,
                  value: '${e.restSec} s',
                  onTap: () => _editOne(
                    context,
                    NumField(
                      l10n.rest,
                      e.restSec,
                      max: 600,
                      step: 15,
                      unit: ' s',
                    ),
                    (v) => e.copyWith(restSec: v.toInt()),
                  ),
                ),
                _ValueBox(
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
            if (!isLast) ...[
              const SizedBox(height: 8),
              FilterChip(
                avatar: Icon(
                  e.supersetWithNext ? Icons.link : Icons.link_off,
                  size: 18,
                ),
                label: Text(l10n.supersetWithNext),
                selected: e.supersetWithNext,
                showCheckmark: false,
                onSelected: (_) => ed.toggleSuperset(index),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A big value the coach taps to change: "Sets 3", "Reps 8–12"…
class _ValueBox extends StatelessWidget {
  const _ValueBox({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    return Expanded(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: c.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(label, style: text.labelSmall?.copyWith(color: c.muted)),
                Text(value, style: text.titleLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Type (rep range / fixed / time), YouTube link and note.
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
  late ExerciseType _type = widget.e.type;
  late final _youtube = TextEditingController(text: widget.e.youtube ?? '');
  late final _note = TextEditingController(text: widget.e.note ?? '');

  @override
  void dispose() {
    _youtube.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final yt = _youtube.text.trim();
    final note = _note.text.trim();
    Navigator.pop(
      context,
      widget.e
          .withType(_type)
          .copyWith(
            youtube: () => yt.isEmpty ? null : yt,
            note: () => note.isEmpty ? null : note,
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
              Text(widget.e.name, style: text.titleLarge),
              const SizedBox(height: 16),
              SegmentedButton<ExerciseType>(
                segments: [
                  ButtonSegment(
                    value: ExerciseType.repRange,
                    label: Text(l10n.typeRepRange),
                  ),
                  ButtonSegment(
                    value: ExerciseType.fixedReps,
                    label: Text(l10n.typeFixedReps),
                  ),
                  ButtonSegment(
                    value: ExerciseType.time,
                    label: Text(l10n.typeTime),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
              const SizedBox(height: 6),
              Text(
                _type == ExerciseType.repRange
                    ? l10n.repRangeHint
                    : l10n.bestsHint,
                style: text.bodySmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _youtube,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(labelText: l10n.youtubeLink),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return null;
                  final host = Uri.tryParse(t)?.host ?? '';
                  return host.contains('youtube.com') || host == 'youtu.be'
                      ? null
                      : l10n.notYoutube;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _note,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(labelText: l10n.noteOptional),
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
