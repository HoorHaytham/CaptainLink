import 'package:flutter/material.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../models/exercise.dart';
import 'exercise_tile.dart';

/// Bottom sheet with the big GIF, muscles, equipment and the steps.
/// [onDelete] is given only for the coach's own custom exercises.
/// [onPick] (plan builder) adds an "Add to day" button.
Future<void> showExerciseDetails(
  BuildContext context,
  Exercise e, {
  Future<void> Function()? onDelete,
  void Function(Exercise)? onPick,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true, // above the floating nav bar
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => ConstrainedBox(
      // At most 85% of the screen; the rest scrolls inside.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
      ),
      child: _Details(e, onDelete: onDelete, onPick: onPick),
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details(this.e, {this.onDelete, this.onPick});

  final Exercise e;
  final Future<void> Function()? onDelete;
  final void Function(Exercise)? onPick;

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final nav = Navigator.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteExerciseTitle(e.name)),
        content: Text(l10n.deleteExerciseBody),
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
    if (yes != true) return;
    await onDelete!();
    nav.pop(); // close the sheet
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    Widget chips(String title, List<String> values) => values.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleSmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final v in values) Chip(label: Text(v))],
                ),
              ],
            ),
          );

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(height: 260, child: ExerciseGif(e)),
        ),
        const SizedBox(height: 16),
        Text(e.name, style: text.headlineSmall),
        if (onPick != null) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context); // close the sheet first
              onPick!(e);
            },
            icon: const Icon(Icons.add),
            label: Text(l10n.addToDay),
          ),
        ],
        chips(l10n.bodyPart, e.bodyParts),
        chips(l10n.targetMuscles, e.targetMuscles),
        chips(l10n.equipment, e.equipments),
        if (e.note.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(e.note, style: text.bodyLarge),
        ],
        if (e.steps.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(l10n.howToDoIt, style: text.titleMedium),
          const SizedBox(height: 8),
          for (final (i, s) in e.steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    child: Text('${i + 1}.', style: text.titleSmall),
                  ),
                  Expanded(child: Text(s, style: text.bodyMedium)),
                ],
              ),
            ),
        ],
        if (onDelete != null) ...[
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _confirmDelete(context),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.delete),
            ),
          ),
        ],
      ],
    );
  }
}
