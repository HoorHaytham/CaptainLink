import 'week.dart';
import 'workout.dart';

/// One point on an exercise's trend line: that workout's best set.
class TrendPoint {
  const TrendPoint(this.date, this.value);
  final DateTime date;
  final double value; // kg, or reps (no weight), or seconds (timed)
}

/// A level up from a past workout: "Bench Press 40 kg × 12, Dec 5".
class LevelUpEvent {
  const LevelUpEvent(this.date, this.set);
  final DateTime date;
  final SetLog set;
}

/// Progress maths for the client's Progress tab and home (SPEC §5).
/// Plain functions over FINISHED workouts, so they are easy to test.
/// [workouts] can be in any order.
class Progress {
  const Progress._();

  static List<Workout> _done(List<Workout> ws) =>
      ws.where((w) => w.isFinished).toList()
        ..sort((a, b) => a.date.compareTo(b.date)); // oldest first

  /// Is set [a] better than set [b]? Heavier wins; same weight → more
  /// reps; timed → longer.
  static bool better(SetLog a, SetLog b) {
    if (a.seconds != null || b.seconds != null) {
      return (a.seconds ?? 0) > (b.seconds ?? 0);
    }
    final wa = a.weight ?? 0, wb = b.weight ?? 0;
    if (wa != wb) return wa > wb;
    return (a.reps ?? 0) > (b.reps ?? 0);
  }

  /// Personal best per exercise (best set ever), by exercise name.
  static Map<String, SetLog> bests(List<Workout> workouts) {
    final out = <String, SetLog>{};
    for (final w in _done(workouts)) {
      for (final s in w.sets) {
        final cur = out[s.exercise];
        if (cur == null || better(s, cur)) out[s.exercise] = s;
      }
    }
    return out;
  }

  /// The number we chart for a set: weight if there is one, else reps,
  /// or seconds for a timed exercise.
  static double valueOf(SetLog s) =>
      (s.seconds ?? s.weight ?? s.reps ?? 0).toDouble();

  /// Trend of one exercise: its best set in each workout, oldest first.
  static List<TrendPoint> trend(String exercise, List<Workout> workouts) => [
    for (final w in _done(workouts))
      if (w.sets.any((s) => s.exercise == exercise))
        TrendPoint(
          w.date,
          valueOf(
            w.sets
                .where((s) => s.exercise == exercise)
                .reduce((a, b) => better(b, a) ? b : a),
          ),
        ),
  ];

  /// Every level up, newest first, at most one per exercise per workout.
  static List<LevelUpEvent> levelUps(List<Workout> workouts) {
    final out = <LevelUpEvent>[];
    for (final w in _done(workouts).reversed) {
      final seen = <String>{};
      for (final s in w.sets) {
        if (s.levelUp && seen.add(s.exercise)) out.add(LevelUpEvent(w.date, s));
      }
    }
    return out;
  }

  /// Streak = weeks in a row the weekly target was met.
  /// The current week counts once the target is reached; until then it
  /// doesn't break the streak either (the week isn't over yet).
  static int weekStreak(
    List<Workout> workouts, {
    required int target,
    required int weekStart,
    required DateTime now,
  }) {
    final done = _done(workouts);
    int countIn(DateTime start) {
      final end = start.add(const Duration(days: 7));
      return done
          .where((w) => !w.date.isBefore(start) && w.date.isBefore(end))
          .length;
    }

    var start = Week.startOf(now, weekStart);
    var streak = countIn(start) >= target ? 1 : 0;
    while (true) {
      start = start.subtract(const Duration(days: 7));
      if (countIn(start) < target) return streak;
      streak++;
    }
  }
}
