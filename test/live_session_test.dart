import 'package:captain_link/app/theme.dart';
import 'package:captain_link/models/plan.dart';
import 'package:captain_link/models/session_logic.dart';
import 'package:captain_link/models/workout.dart';
import 'package:captain_link/widgets/num_cell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bench = PlanExercise(
    name: 'Bench',
    type: ExerciseType.repRange,
    sets: 3,
    repMin: 8,
    repMax: 12,
    weight: 40,
  );
  const plank = PlanExercise(
    name: 'Plank',
    type: ExerciseType.time,
    sets: 2,
    seconds: 45,
  );
  const day = PlanDay(
    id: 'd',
    name: 'Push',
    order: 1,
    exercises: [bench, plank],
  );
  SetLog set(String ex, {double? kg, int? reps, bool up = false}) =>
      SetLog(exercise: ex, weight: kg, reps: reps, levelUp: up);

  group('startValues', () {
    test('no history: the plan target', () {
      expect(SessionLogic.startValues(bench, const [], 0), (40.0, 8));
      expect(SessionLogic.startValues(plank, const [], 1), (null, 45));
    });
    test('last time, set by set', () {
      final last = [
        set('Bench', kg: 50, reps: 10),
        set('Bench', kg: 55, reps: 9),
      ];
      expect(SessionLogic.startValues(bench, last, 1), (55.0, 9));
      // More sets than last time: repeat the last one.
      expect(SessionLogic.startValues(bench, last, 2), (55.0, 9));
    });
    test('a level up last time suggests +2.5 kg for every set', () {
      final last = [set('Bench', kg: 50, reps: 12, up: true)];
      expect(SessionLogic.startValues(bench, last, 0), (52.5, 12));
    });
  });

  group('liveInfo (what the watcher sees)', () {
    (double?, int?) plan(PlanExercise e, int i) =>
        SessionLogic.startValues(e, const [], i);

    test('next = first exercise with sets left, in plan order', () {
      final live = SessionLogic.liveInfo(day, [
        set('Bench', kg: 40, reps: 8),
      ], plan);
      expect(live.totalSets, 5);
      expect(live.nextExercise, 'Bench');
      expect(live.nextSet, 2);
      expect(live.nextOf, 3);
      expect(live.nextKg, 40);
      expect(live.nextValue, 8);
    });
    test('moves on to a timed exercise', () {
      final sets = List.generate(3, (_) => set('Bench', reps: 8));
      final live = SessionLogic.liveInfo(day, sets, plan);
      expect(live.nextExercise, 'Plank');
      expect(live.nextIsTime, isTrue);
      expect(live.nextValue, 45);
    });
    test('all done: no next, rest end kept', () {
      final end = DateTime(2026, 12, 13, 18);
      final sets = [
        ...List.generate(3, (_) => set('Bench', reps: 8)),
        ...List.generate(2, (_) => set('Plank')),
      ];
      final live = SessionLogic.liveInfo(day, sets, plan, restUntil: end);
      expect(live.nextExercise, isNull);
      expect(live.restUntil, end);
    });
    test('survives the trip through Firestore maps', () {
      final live = SessionLogic.liveInfo(day, const [], plan);
      final back = LiveInfo.fromMap(live.toMap());
      expect(back.nextExercise, 'Bench');
      expect(back.nextKg, 40);
      expect(back.totalSets, 5);
    });
  });

  group('past session summary (#24)', () {
    final now = [
      set('Bench', kg: 40, reps: 10),
      set('Bench', kg: 42.5, reps: 8),
      set('Bench', kg: 42.5, reps: 9),
    ];
    test('volume = kg × reps over all sets', () {
      expect(SessionLogic.volume(now), 400 + 340 + 382.5);
    });
    test('best set: heaviest, then most reps', () {
      final b = SessionLogic.bestSet(now)!;
      expect((b.weight, b.reps), (42.5, 9));
    });
    test('change vs last time', () {
      final before = [set('Bench', kg: 40, reps: 10)];
      expect(SessionLogic.change(now, before), (2.5, -1));
      expect(SessionLogic.change(now, const []), isNull);
    });
  });

  group('NumCell (inline editing, #32)', () {
    Future<List<num?>> pump(
      WidgetTester t,
      num? start, {
      bool decimal = false,
    }) async {
      final got = <num?>[];
      await t.pumpWidget(
        MaterialApp(
          theme: buildTheme(Brightness.light, arabic: false),
          home: Scaffold(
            body: SizedBox(
              width: 140,
              child: _Host(start: start, decimal: decimal, got: got),
            ),
          ),
        ),
      );
      return got;
    }

    testWidgets('+ and − nudge by the step', (t) async {
      final got = await pump(t, 40, decimal: true);
      await t.tap(find.byIcon(Icons.add));
      await t.pump();
      await t.tap(find.byIcon(Icons.remove));
      await t.tap(find.byIcon(Icons.remove));
      await t.pump();
      expect(got, [42.5, 40.0, 37.5]);
      expect(find.text('37.5'), findsOneWidget);
    });

    testWidgets('typing a number and pressing done saves it', (t) async {
      final got = await pump(t, 10);
      await t.enterText(find.byType(TextField), '12');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      expect(got, [12]);
    });

    testWidgets('can not go below zero; zero means empty', (t) async {
      final got = await pump(t, 1);
      await t.tap(find.byIcon(Icons.remove));
      await t.tap(find.byIcon(Icons.remove));
      await t.pump();
      expect(got, [null]); // the second tap has nowhere to go
    });
  });
}

/// Holds the value like the session screen does, so the cell redraws.
class _Host extends StatefulWidget {
  const _Host({required this.start, required this.decimal, required this.got});
  final num? start;
  final bool decimal;
  final List<num?> got;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late num? v = widget.start;
  @override
  Widget build(BuildContext context) => NumCell(
    value: v,
    step: widget.decimal ? 2.5 : 1,
    decimal: widget.decimal,
    onChanged: (x) {
      widget.got.add(x);
      setState(() => v = x);
    },
  );
}
