import 'package:captain_link/models/coach_edit.dart';
import 'package:captain_link/models/exercise.dart';
import 'package:captain_link/models/plan.dart';
import 'package:captain_link/models/saved_workout.dart';
import 'package:captain_link/providers/plan_editor.dart';
import 'package:captain_link/services/plan_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// A PlanService that keeps the plan in memory instead of Firestore.
class _FakePlans extends PlanService {
  Plan? stored;
  int? target; // weeklyTarget sent with the last save

  @override
  Stream<Plan?> watch(String linkId) => Stream.value(stored);

  @override
  Future<int> save(
    String linkId,
    List<PlanDay> days, {
    int? weeklyTarget,
  }) async {
    target = weeklyTarget;
    stored = Plan(version: (stored?.version ?? 0) + 1, days: days);
    return stored!.version;
  }
}

PlanExercise ex(String name) => PlanExercise.start(name: name);

void main() {
  late _FakePlans plans;
  late PlanEditor ed;

  setUp(() async {
    plans = _FakePlans();
    ed = PlanEditor(plans, 'c_k');
    await ed.load();
  });

  test('days are numbered 1, 2, 3 and renumber after a delete', () {
    ed
      ..addDay('Push')
      ..addDay('Pull')
      ..addDay('Legs')
      ..deleteDay(0);
    expect(
      [for (final d in ed.days) '${d.order} ${d.name}'],
      ['1 Pull', '2 Legs'],
    );
    expect(ed.dirty, isTrue);
  });

  test('a superset link is dropped from the last exercise', () {
    ed
      ..addDay('Push')
      ..addExercise(ex('Bench'))
      ..addExercise(ex('Fly'))
      ..toggleSuperset(0);
    expect(ed.day!.exercises.first.supersetWithNext, isTrue);

    ed.moveExercise(0, 1); // Bench to the end
    expect(ed.day!.exercises.map((e) => e.name), ['Fly', 'Bench']);
    expect(ed.day!.exercises.last.supersetWithNext, isFalse);
  });

  test('switching type keeps a valid target and saves only that one', () {
    final timed = ex('Plank').withType(ExerciseType.time);
    expect(timed.target, '45 s');
    expect(timed.toMap().containsKey('repMin'), isFalse);
    expect(timed.toMap()['seconds'], 45);
  });

  test('save bumps the version and clears "unsaved"', () async {
    ed.addDay('Push');
    await ed.save();
    expect(ed.version, 1);
    expect(ed.dirty, isFalse);
    await ed.save();
    expect(ed.version, 2);
  });

  test('sessions per week follow the number of days (max 7)', () async {
    ed.addDay('Push');
    ed.addDay('Pull');
    ed.addDay('Legs');
    await ed.save();
    expect(plans.target, 3);
    for (var i = 0; i < 6; i++) {
      ed.addDay('Extra $i');
    }
    await ed.save();
    expect(plans.target, 7);
  });

  test('opens on the day it was asked for', () async {
    ed.addDay('Push');
    ed.addDay('Pull');
    await ed.save();
    final again = PlanEditor(plans, 'c_k', startDayId: ed.days[1].id);
    await again.load();
    expect(again.day?.name, 'Pull');
  });

  test('a saved day is copied in: new id, own lists', () {
    final saved = SavedWorkout(
      id: 'w1',
      name: 'push day',
      kind: WorkoutKind.day,
      exercises: [PlanExercise.start(name: 'Bench Press')],
      warmup: [PlanExercise.stretch(name: 'Arm Circles')],
    );
    ed.addDayFrom(saved);
    ed.addDayFrom(saved);
    expect(ed.days.map((d) => d.name), ['Push Day', 'Push Day']);
    expect(ed.days[0].id, isNot(ed.days[1].id)); // two separate days
    // Editing one copy changes neither the other nor the saved workout.
    ed.select(0);
    ed.setSection(WorkoutKind.warmup, []);
    expect(ed.days[0].warmup, isEmpty);
    expect(ed.days[1].warmup.single.name, 'Arm Circles');
    expect(saved.warmup, hasLength(1));
  });

  test('warm-up and cool-down survive a save and reload', () async {
    ed.addDay('Legs');
    ed.setSection(WorkoutKind.warmup, [
      PlanExercise.stretch(name: 'Leg Swings'),
    ]);
    ed.setSection(WorkoutKind.cooldown, [
      PlanExercise.stretch(name: 'Hamstring Stretch'),
    ]);
    await ed.save();
    final again = PlanEditor(plans, 'c_k');
    await again.load();
    final day = again.days.single;
    expect(day.warmup.single.name, 'Leg Swings');
    expect(day.warmup.single.type, ExerciseType.time);
    expect(day.warmup.single.seconds, 30);
    expect(day.cooldown.single.name, 'Hamstring Stretch');
    // And through Firestore's map form (what really gets saved).
    final back = PlanDay.fromMap(day.toMap());
    expect(back.warmup.single.name, 'Leg Swings');
    expect(back.cooldown.single.seconds, 30);
    expect(
      PlanDay.fromMap(PlanDay(id: 'x', name: 'A', order: 1).toMap()).warmup,
      isEmpty,
    );
  });

  test("the coach's photo and steps are copied into the plan and saved", () {
    final picked = const Exercise(id: 'ex9', name: 'Bench Press').withEdit(
      const CoachEdit(
        exerciseId: 'ex9',
        photoUrl: 'https://p/x.jpg',
        steps: 'خطوة',
      ),
    );
    expect(picked.imageUrl, 'https://p/x.jpg'); // photo wins over the GIF
    final e = PlanExercise.start(
      name: picked.name,
      exerciseId: picked.id,
      photoUrl: picked.photoUrl,
      steps: picked.coachSteps,
    );
    final back = PlanExercise.fromMap(e.toMap());
    expect(back.photoUrl, 'https://p/x.jpg');
    expect(back.coachSteps, ['خطوة']);
    expect(back.asExercise.imageUrl, 'https://p/x.jpg');
    // A custom exercise with no photo has no picture at all.
    expect(
      const PlanExercise(
        name: 'Mine',
        type: ExerciseType.time,
        sets: 1,
      ).asExercise.imageUrl,
      isNull,
    );
  });
}
