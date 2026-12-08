import 'package:captain_link/models/progress.dart';
import 'package:captain_link/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

Workout w(DateTime date, List<SetLog> sets, {bool done = true}) => Workout(
  id: '${date.millisecondsSinceEpoch}',
  linkId: 'L',
  dayId: 'd',
  dayName: 'Day',
  loggedBy: 'c',
  date: date,
  finishedAt: done ? date : null,
  sets: sets,
);

SetLog bench(double kg, int reps, {bool up = false}) =>
    SetLog(exercise: 'Bench', weight: kg, reps: reps, levelUp: up);

void main() {
  final d1 = DateTime(2026, 12, 1), d2 = DateTime(2026, 12, 3);

  test(
    'best: heavier wins, same weight → more reps; open workouts ignored',
    () {
      final ws = [
        w(d1, [bench(40, 12), bench(42.5, 8)]),
        w(d2, [bench(42.5, 10)]),
        w(DateTime(2026, 12, 4), [bench(100, 1)], done: false),
      ];
      final b = Progress.bests(ws)['Bench']!;
      expect(b.weight, 42.5);
      expect(b.reps, 10);
    },
  );

  test('timed exercises: longest time is the best', () {
    final ws = [
      w(d1, [const SetLog(exercise: 'Plank', seconds: 45)]),
      w(d2, [const SetLog(exercise: 'Plank', seconds: 60)]),
    ];
    expect(Progress.bests(ws)['Plank']!.seconds, 60);
  });

  test('trend = best set per workout, oldest first', () {
    final ws = [
      w(d2, [bench(45, 8)]),
      w(d1, [bench(40, 12), bench(42.5, 8)]),
    ];
    expect(Progress.trend('Bench', ws).map((p) => p.value), [42.5, 45]);
  });

  test('level ups: newest first, one per exercise per workout', () {
    final ws = [
      w(d1, [bench(40, 12, up: true), bench(40, 12, up: true)]),
      w(d2, [bench(42.5, 12, up: true)]),
    ];
    final ups = Progress.levelUps(ws);
    expect(ups.length, 2);
    expect(ups.first.set.weight, 42.5);
  });

  group('week streak (target 2, weeks start Saturday)', () {
    final now = DateTime(2026, 12, 8); // Tuesday; week began Sat Dec 5
    int streak(List<DateTime> days) => Progress.weekStreak(
      [
        for (final d in days) w(d, [bench(40, 10)]),
      ],
      target: 2,
      weekStart: DateTime.saturday,
      now: now,
    );

    test('two full past weeks, current week not done yet → 2', () {
      expect(
        streak([
          DateTime(2026, 11, 22), DateTime(2026, 11, 24), // week of Nov 21
          DateTime(2026, 11, 29), DateTime(2026, 12, 1), // week of Nov 28
          DateTime(2026, 12, 6), // this week: 1 of 2 so far
        ]),
        2,
      );
    });
    test('current week reached the target → it counts too', () {
      expect(
        streak([
          DateTime(2026, 11, 29),
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 6),
          DateTime(2026, 12, 7),
        ]),
        2,
      );
    });
    test('a missed week breaks it', () {
      expect(streak([DateTime(2026, 11, 22), DateTime(2026, 11, 24)]), 0);
    });
  });
}
