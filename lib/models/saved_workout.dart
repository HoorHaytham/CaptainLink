import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'plan.dart';
import 'text_case.dart';

/// What a saved item is (rehearsal #15 + #18):
/// - day: a whole workout day ("Push"), with its warm-up and cool-down,
/// - warmup / cooldown: a stretch set ("My hip warm-up").
enum WorkoutKind { day, warmup, cooldown }

/// library/{coachId}/workouts/{id}: the coach's reusable workouts.
/// Using one COPIES it into a client's plan, so editing that client's
/// day never changes the saved one or anyone else's plan.
class SavedWorkout {
  const SavedWorkout({
    this.id = '',
    required this.name,
    required this.kind,
    this.exercises = const [],
    this.warmup = const [],
    this.cooldown = const [],
    this.createdAt,
  });

  final String id;
  final String name;
  final WorkoutKind kind;
  final List<PlanExercise> exercises; // the stretches, for a stretch set
  final List<PlanExercise> warmup; // day only
  final List<PlanExercise> cooldown; // day only
  final DateTime? createdAt;

  /// A plan day saved as a workout.
  factory SavedWorkout.fromDay(PlanDay d) => SavedWorkout(
    name: d.name,
    kind: WorkoutKind.day,
    exercises: d.exercises,
    warmup: d.warmup,
    cooldown: d.cooldown,
  );

  factory SavedWorkout.fromMap(String id, Map<String, dynamic> m) =>
      SavedWorkout(
        id: id,
        name: titleCase(m['name'] as String? ?? ''),
        kind: WorkoutKind.values.asNameMap()[m['kind']] ?? WorkoutKind.day,
        exercises: exercisesFrom(m['exercises']),
        warmup: exercisesFrom(m['warmup']),
        cooldown: exercisesFrom(m['cooldown']),
        createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
    'name': name,
    'kind': kind.name,
    'exercises': [for (final e in exercises) e.toMap()],
    if (warmup.isNotEmpty) 'warmup': [for (final e in warmup) e.toMap()],
    if (cooldown.isNotEmpty) 'cooldown': [for (final e in cooldown) e.toMap()],
  };

  /// Same kind and same exercises, warm-up and cool-down (any name):
  /// saving it again would only make a duplicate.
  bool sameContentAs(SavedWorkout o) {
    String body(SavedWorkout w) => jsonEncode({...w.toMap()}..remove('name'));
    return kind == o.kind && body(this) == body(o);
  }

  SavedWorkout copyWith({String? name}) => SavedWorkout(
    id: id,
    name: name ?? this.name,
    kind: kind,
    exercises: exercises,
    warmup: warmup,
    cooldown: cooldown,
    createdAt: createdAt,
  );
}
