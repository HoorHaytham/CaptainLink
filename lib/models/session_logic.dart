import 'plan.dart';
import 'workout.dart';

/// The rules of a live session, as plain functions (no Flutter, no
/// Firebase), so they are easy to unit test and to explain.
class SessionLogic {
  const SessionLogic._();

  /// Level up (SPEC §5): a set reached the TOP of its rep range, so the
  /// client should try a heavier weight next time. Only rep-range
  /// exercises level up; fixed reps and timed ones track bests instead.
  static bool isLevelUp(PlanExercise e, int? reps) =>
      e.type == ExerciseType.repRange &&
      reps != null &&
      e.repMax != null &&
      reps >= e.repMax!;

  /// The suggested day = the one after the last finished workout's day,
  /// in plan order, wrapping from the last day back to Day 1.
  /// No history (or the last day was deleted from the plan) → Day 1.
  static PlanDay? suggestedDay(Plan plan, List<Workout> history) {
    if (plan.days.isEmpty) return null;
    final last = history.where((w) => w.isFinished).firstOrNull;
    final i = plan.days.indexWhere((d) => d.id == last?.dayId);
    if (i == -1) return plan.days.first;
    return plan.days[(i + 1) % plan.days.length];
  }

  /// "Last time" column: the sets of [exercise] from the newest finished
  /// workout that has it. [history] is newest first.
  static List<SetLog> lastTime(
    String exercise,
    List<Workout> history, {
    String? skipId,
    DateTime? before, // only sessions before this one (past-session view)
  }) {
    for (final w in history) {
      if (!w.isFinished || w.id == skipId) continue;
      if (before != null && !w.date.isBefore(before)) continue;
      final sets = w.sets.where((s) => s.exercise == exercise).toList();
      if (sets.isNotEmpty) return sets;
    }
    return const [];
  }

  /// The open (unfinished) workout [uid] started on this link, if any,
  /// so "Start" resumes it instead of making a second one.
  static Workout? openBy(String uid, List<Workout> history) => history
      .where((w) => !w.isFinished && w.loggedBy == uid)
      .where((w) => DateTime.now().difference(w.date).inHours < 24)
      .firstOrNull;

  /// Logged sets of one exercise, in the order they were ticked.
  static List<SetLog> setsOf(Workout w, String exercise) =>
      w.sets.where((s) => s.exercise == exercise).toList();

  /// The 24 h edit lock (SPEC §4), the same limit the rules enforce.
  static bool canEdit(Workout w, String uid, DateTime now) =>
      w.loggedBy == uid &&
      w.createdAt != null &&
      now.difference(w.createdAt!) < const Duration(hours: 24);

  /// Starting values (kg, reps-or-seconds) for set [i] of [e] that isn't
  /// logged yet: last time's set, else the plan's target. Level up
  /// (SPEC §5): if ANY set hit the top of the range last time, suggest the
  /// next plate up (+2.5 kg) for every set. The coach can still change it.
  static (double?, int?) startValues(PlanExercise e, List<SetLog> last, int i) {
    final prev = i < last.length ? last[i] : last.lastOrNull;
    final kg = prev?.weight == null
        ? e.weight
        : prev!.weight! + (last.any((s) => s.levelUp) ? 2.5 : 0);
    final value = e.type == ExerciseType.time
        ? (prev?.seconds ?? e.seconds)
        : (prev?.reps ?? (e.type == ExerciseType.repRange ? e.repMin : e.reps));
    return (kg, value);
  }

  /// The [LiveInfo] the logger writes with each tick: the first exercise
  /// (in plan order) that still has sets to do, and with which values.
  /// [values] gives what the row shows (typed draft or start values).
  static LiveInfo liveInfo(
    PlanDay day,
    List<SetLog> sets,
    (double?, int?) Function(PlanExercise e, int setIndex) values, {
    DateTime? restUntil,
  }) {
    final total = day.exercises.fold<int>(0, (n, e) => n + e.sets);
    for (final e in day.exercises) {
      final done = sets.where((s) => s.exercise == e.name).length;
      if (done < e.sets) {
        final (kg, v) = values(e, done);
        return LiveInfo(
          totalSets: total,
          nextExercise: e.name,
          nextSet: done + 1,
          nextOf: e.sets,
          nextKg: kg,
          nextValue: v,
          nextIsTime: e.type == ExerciseType.time,
          restUntil: restUntil,
        );
      }
    }
    return LiveInfo(totalSets: total, restUntil: restUntil);
  }

  /// Total kg moved: weight × reps over all sets (timed sets count 0).
  static double volume(List<SetLog> sets) =>
      sets.fold(0, (sum, s) => sum + (s.weight ?? 0) * (s.reps ?? 0));

  /// The best set: heaviest, then most reps (or longest for timed sets).
  static SetLog? bestSet(List<SetLog> sets) {
    SetLog? best;
    for (final s in sets) {
      if (best == null) {
        best = s;
        continue;
      }
      final kg = s.weight ?? 0, bestKg = best.weight ?? 0;
      final v = s.reps ?? s.seconds ?? 0;
      final bestV = best.reps ?? best.seconds ?? 0;
      if (kg > bestKg || (kg == bestKg && v > bestV)) best = s;
    }
    return best;
  }

  /// Best set now vs best set last time, as (kg change, reps-or-seconds
  /// change). Null when there is no last time to compare with.
  static (double, int)? change(List<SetLog> now, List<SetLog> before) {
    final a = bestSet(now), b = bestSet(before);
    if (a == null || b == null) return null;
    return (
      (a.weight ?? 0) - (b.weight ?? 0),
      (a.reps ?? a.seconds ?? 0) - (b.reps ?? b.seconds ?? 0),
    );
  }
}
