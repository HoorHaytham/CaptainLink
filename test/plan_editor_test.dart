import 'package:captain_link/models/plan.dart';
import 'package:captain_link/providers/plan_editor.dart';
import 'package:captain_link/services/plan_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// A PlanService that keeps the plan in memory instead of Firestore.
class _FakePlans extends PlanService {
  Plan? stored;

  @override
  Stream<Plan?> watch(String linkId) => Stream.value(stored);

  @override
  Future<int> save(String linkId, List<PlanDay> days) async {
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
}
