import 'package:flutter/material.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';
import '../models/exercise.dart';
import '../models/plan.dart';
import 'exercise_details_sheet.dart';
import 'format.dart';

/// A day's warm-up or cool-down, read-only (rehearsal #15): on the
/// client's plan and at the top/bottom of a session. Stretches are
/// done, not logged, so this is a simple list. Tap one for its GIF and
/// "How to do it".
class StretchList extends StatelessWidget {
  const StretchList({
    super.key,
    required this.warmup,
    required this.items,
    this.forClient = false,
  });

  final bool warmup; // false = cool-down
  final List<PlanExercise> items;
  final bool forClient;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              dense: true,
              leading: Icon(
                warmup
                    ? Icons.local_fire_department_outlined
                    : Icons.spa_outlined,
                color: c.muted,
              ),
              title: Text(
                warmup ? l10n.warmupTitle : l10n.cooldownTitle,
                style: text.titleSmall,
              ),
            ),
            for (final e in items)
              ListTile(
                dense: true,
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 72,
                  end: 16,
                ),
                title: Text(e.name),
                trailing: Text(
                  setsTimesTarget(context, e),
                  style: text.bodyMedium?.copyWith(color: c.muted),
                ),
                onTap: e.exerciseId == null && e.coachSteps.isEmpty
                    ? null
                    : () => showExerciseDetails(
                        context,
                        Exercise(
                          id: e.exerciseId ?? '',
                          name: e.name,
                          custom: e.exerciseId == null,
                        ),
                        plan: e,
                        forClient: forClient,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
