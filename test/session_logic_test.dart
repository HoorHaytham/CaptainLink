import 'package:captain_link/models/plan.dart';
import 'package:captain_link/models/session_logic.dart';
import 'package:captain_link/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bench = PlanExercise(
    name: 'Bench',
    type: ExerciseType.repRange,
    sets: 3,
    repMin: 8,
    repMax: 12,
  );

  group('level up', () {
    test('only at the top of the rep range', () {
      expect(SessionLogic.isLevelUp(bench, 11), isFalse);
      expect(SessionLogic.isLevelUp(bench, 12), isTrue);
      expect(SessionLogic.isLevelUp(bench, 13), isTrue);
    });
    test('fixed reps and timed exercises never level up', () {
      expect(
        SessionLogic.isLevelUp(bench.withType(ExerciseType.fixedReps), 99),
        isFalse,
      );
      expect(
        SessionLogic.isLevelUp(bench.withType(ExerciseType.time), 99),
        isFalse,
      );
    });
  });

  Workout w(String id, String dayId, {bool done = true, int daysAgo = 1}) {
    final d = DateTime.now().subtract(Duration(days: daysAgo));
    return Workout(
      id: id,
      linkId: 'L',
      dayId: dayId,
      dayName: dayId,
      loggedBy: 'coach',
      date: d,
      createdAt: d,
      finishedAt: done ? d : null,
      sets: [SetLog(exercise: 'Bench', weight: 60, reps: id == 'a' ? 10 : 8)],
    );
  }

  const plan = Plan(
    version: 1,
    days: [
      PlanDay(id: 'd1', name: 'Push', order: 1),
      PlanDay(id: 'd2', name: 'Pull', order: 2),
      PlanDay(id: 'd3', name: 'Legs', order: 3),
    ],
  );

  group('suggested day', () {
    test('no history → day 1', () {
      expect(SessionLogic.suggestedDay(plan, []), plan.days[0]);
    });
    test('after Pull comes Legs, after Legs back to Push', () {
      expect(SessionLogic.suggestedDay(plan, [w('a', 'd2')]), plan.days[2]);
      expect(SessionLogic.suggestedDay(plan, [w('a', 'd3')]), plan.days[0]);
    });
    test('an unfinished workout does not move the sequence', () {
      final history = [w('b', 'd3', done: false, daysAgo: 0), w('a', 'd1')];
      expect(SessionLogic.suggestedDay(plan, history), plan.days[1]);
    });
  });

  test('last time = newest FINISHED workout with that exercise', () {
    final history = [w('b', 'd1', done: false, daysAgo: 0), w('a', 'd1')];
    expect(SessionLogic.lastTime('Bench', history).single.reps, 10);
    expect(SessionLogic.lastTime('Squat', history), isEmpty);
  });

  test('24 h edit lock: only the logger, only within 24 h', () {
    final now = DateTime.now();
    final fresh = w('a', 'd1', daysAgo: 0);
    expect(SessionLogic.canEdit(fresh, 'coach', now), isTrue);
    expect(SessionLogic.canEdit(fresh, 'client', now), isFalse);
    expect(
      SessionLogic.canEdit(w('a', 'd1', daysAgo: 2), 'coach', now),
      isFalse,
    );
  });
}
