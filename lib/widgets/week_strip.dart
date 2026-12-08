import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/week.dart';
import '../models/workout.dart';
import 'format.dart';

/// The 7 days of this week; a day ticks when a FINISHED workout is on it
/// (SPEC §5: ticks automatically, the coach never ticks by hand).
/// Used on the coach's client page and on the client's home, so both
/// calendars always agree.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.days, required this.workouts});

  final List<DateTime> days; // Week.daysOf(now, weekStart)
  final List<Workout> workouts;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final d in days)
          _DayDot(
            label: weekdayName(context, d.weekday, short: true),
            done: workouts.any((w) => w.isFinished && Week.sameDay(w.date, d)),
            today: Week.sameDay(d, now),
          ),
      ],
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
