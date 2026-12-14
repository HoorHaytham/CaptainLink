import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/theme.dart';
import '../../models/exercise.dart';
import '../../models/plan.dart';
import '../../models/saved_workout.dart';
import '../../providers/plan_editor.dart';
import '../../providers/session_provider.dart';
import '../../services/saved_workout_service.dart';
import '../../widgets/format.dart';
import '../../widgets/number_sheet.dart';
import '../../widgets/text_prompt.dart';
import '../../widgets/value_box.dart';
import '../auth/auth_helpers.dart';
import 'library_screen.dart';
import 'plan_builder_screen.dart';

/// Opens the Library as a picker; the chosen exercise comes back as the
/// result of push() (like a dialog returning a value).
Future<Exercise?> pickFromLibrary(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<Exercise>(
      MaterialPageRoute(
        builder: (ctx) => LibraryScreen(onPick: (e) => Navigator.pop(ctx, e)),
      ),
    );

/// The coach's saved items of one kind, live.
Stream<List<SavedWorkout>> _saved(BuildContext context, WorkoutKind kind) {
  final uid = context.read<SessionProvider>().user!.uid;
  return context
      .read<SavedWorkoutService>()
      .watch(uid)
      .map(
        (all) => [
          for (final w in all)
            if (w.kind == kind) w,
        ],
      );
}

/// Asks for a name, then saves [w] (a day or a stretch set) to the
/// coach's library (#18). The plan itself doesn't change.
Future<void> saveToMyWorkouts(BuildContext context, SavedWorkout w) async {
  final l10n = AppLocalizations.of(context);
  final uid = context.read<SessionProvider>().user!.uid;
  final service = context.read<SavedWorkoutService>();
  // Already saved, unchanged? Say where it is instead of a duplicate.
  final all = await _saved(
    context,
    w.kind,
  ).first.catchError((Object _) => <SavedWorkout>[]);
  final same = all.where(w.sameContentAs).firstOrNull;
  if (!context.mounted) return;
  if (same != null) {
    showSnack(context, l10n.alreadySaved(same.name));
    return;
  }
  final name = await showTextPrompt(
    context,
    title: l10n.saveToWorkouts,
    label: l10n.name,
    initial: w.name,
    maxLength: 60,
  );
  if (name == null || !context.mounted) return;
  try {
    await service.add(
      uid,
      SavedWorkout(
        name: name,
        kind: w.kind,
        exercises: w.exercises,
        warmup: w.warmup,
        cooldown: w.cooldown,
      ),
    );
    if (context.mounted) showSnack(context, l10n.savedToWorkouts);
  } catch (_) {
    if (context.mounted) showSnack(context, l10n.saveFailed);
  }
}

/// "Add day": blank (asks for a name) or a copy of a saved day (#18).
/// With nothing saved yet it goes straight to the name, as before.
Future<void> addNewDay(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final ed = context.read<PlanEditor>();
  final days = await _saved(
    context,
    WorkoutKind.day,
  ).first.catchError((Object _) => <SavedWorkout>[]);
  if (!context.mounted) return;
  if (days.isEmpty) {
    final name = await askDayName(context);
    if (name != null) ed.addDay(name);
    return;
  }
  final picked = await showModalBottomSheet<Object>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
            child: Text(
              l10n.newDayTitle,
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(l10n.blankDay),
            onTap: () => Navigator.pop(ctx, 'blank'),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 4),
            child: Text(
              l10n.fromMyWorkouts,
              style: Theme.of(ctx).textTheme.titleSmall,
            ),
          ),
          for (final w in days)
            ListTile(
              leading: const Icon(Icons.bookmark_outline),
              title: Text(w.name),
              subtitle: Text(l10n.exercisesCount(w.exercises.length)),
              onTap: () => Navigator.pop(ctx, w),
            ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  if (picked is SavedWorkout) {
    ed.addDayFrom(picked);
  } else if (picked == 'blank') {
    final name = await askDayName(context);
    if (name != null) ed.addDay(name);
  }
}

/// Warm-up (top of the day) or cool-down (bottom), rehearsal #15.
/// Stretches are timed exercises: tap the time to change it.
class StretchSection extends StatelessWidget {
  const StretchSection({super.key, required this.kind});

  final WorkoutKind kind; // warmup or cooldown

  Future<void> _add(BuildContext context) async {
    final ed = context.read<PlanEditor>();
    final picked = await pickFromLibrary(context);
    if (picked == null) return;
    ed.setSection(kind, [
      ...ed.section(kind),
      PlanExercise.stretch(
        name: picked.name,
        exerciseId: picked.custom ? null : picked.id,
        note: picked.note.isEmpty ? null : picked.note,
        // The coach's own photo + steps travel with it (a copy).
        photoUrl: picked.photoUrl,
        steps: picked.coachSteps,
        youtube: picked.youtube,
        videoUrl: picked.videoUrl,
      ),
    ]);
  }

  /// A saved set is ADDED to what's there (a copy, like days).
  Future<void> _useSaved(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final ed = context.read<PlanEditor>();
    final sets = await _saved(
      context,
      kind,
    ).first.catchError((Object _) => <SavedWorkout>[]);
    if (!context.mounted) return;
    final picked = await showModalBottomSheet<SavedWorkout>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: sets.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.noSavedYet, textAlign: TextAlign.center),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final w in sets)
                    ListTile(
                      leading: const Icon(Icons.bookmark_outline),
                      title: Text(w.name),
                      subtitle: Text(l10n.exercisesCount(w.exercises.length)),
                      onTap: () => Navigator.pop(ctx, w),
                    ),
                ],
              ),
      ),
    );
    if (picked != null) {
      ed.setSection(kind, [...ed.section(kind), ...picked.exercises]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final ed = context.watch<PlanEditor>();
    final list = ed.section(kind);
    final warm = kind == WorkoutKind.warmup;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  warm
                      ? Icons.local_fire_department_outlined
                      : Icons.spa_outlined,
                  color: c.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    warm ? l10n.warmupTitle : l10n.cooldownTitle,
                    style: text.titleMedium,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) => v == 'use'
                      ? _useSaved(context)
                      : saveToMyWorkouts(
                          context,
                          SavedWorkout(
                            name: warm ? l10n.warmupShort : l10n.cooldownShort,
                            kind: kind,
                            exercises: list,
                          ),
                        ),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'use', child: Text(l10n.useSavedSet)),
                    if (list.isNotEmpty)
                      PopupMenuItem(value: 'save', child: Text(l10n.saveSet)),
                  ],
                ),
              ],
            ),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 32, bottom: 4),
                child: Text(
                  l10n.noStretchesYet,
                  style: text.bodySmall?.copyWith(color: c.muted),
                ),
              ),
            for (final (i, e) in list.indexed)
              _StretchRow(
                e: e,
                onChanged: (u) => ed.setSection(kind, [...list]..[i] = u),
                onRemove: () => ed.setSection(kind, [...list]..removeAt(i)),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => _add(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.addStretch),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One stretch: its name, then the same big tappable values as an
/// exercise card: how many rounds, and how many reps or seconds.
class _StretchRow extends StatelessWidget {
  const _StretchRow({
    required this.e,
    required this.onChanged,
    required this.onRemove,
  });

  final PlanExercise e;
  final ValueChanged<PlanExercise> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 32, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(e.name, style: text.bodyLarge)),
              IconButton(
                tooltip: l10n.remove,
                icon: const Icon(Icons.close, size: 20),
                onPressed: onRemove,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: Row(
              children: [
                ValueBox(
                  label: l10n.sets,
                  value: '${e.sets}',
                  onTap: () async {
                    final v = await showNumberSheet(
                      context,
                      title: l10n.sets,
                      fields: [NumField(l10n.sets, e.sets, min: 1, max: 10)],
                    );
                    if (v != null) onChanged(e.copyWith(sets: v[0].toInt()));
                  },
                ),
                ValueBox(
                  label: e.type == ExerciseType.time ? l10n.time : l10n.reps,
                  value: targetText(context, e),
                  onTap: () async {
                    final u = await showTargetSheet(context, e, stretch: true);
                    if (u != null) onChanged(u);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The bookmark on a plan day: outlined = not saved yet (tap to save),
/// filled = this exact day is already in My workouts (tap says where).
class SaveDayButton extends StatefulWidget {
  const SaveDayButton({super.key, required this.day});

  final PlanDay day;

  @override
  State<SaveDayButton> createState() => _SaveDayButtonState();
}

class _SaveDayButtonState extends State<SaveDayButton> {
  late final Stream<List<SavedWorkout>> _days = _saved(
    context,
    WorkoutKind.day,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final w = SavedWorkout.fromDay(widget.day);
    return StreamBuilder<List<SavedWorkout>>(
      stream: _days,
      builder: (context, snap) {
        final same = (snap.data ?? const []).where(w.sameContentAs).firstOrNull;
        return IconButton(
          tooltip: same == null
              ? l10n.saveToWorkouts
              : l10n.alreadySaved(same.name),
          icon: Icon(
            same == null ? Icons.bookmark_add_outlined : Icons.bookmark,
            color: same == null ? null : Theme.of(context).colorScheme.primary,
          ),
          onPressed: () => same == null
              ? saveToMyWorkouts(context, w)
              : showSnack(context, l10n.alreadySaved(same.name)),
        );
      },
    );
  }
}
