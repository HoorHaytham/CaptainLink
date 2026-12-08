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
  }) {
    for (final w in history) {
      if (!w.isFinished || w.id == skipId) continue;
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
}
