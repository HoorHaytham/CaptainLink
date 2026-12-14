import 'package:cloud_firestore/cloud_firestore.dart';

import 'exercise.dart';
import 'text_case.dart';

/// How an exercise is measured (SPEC §5):
/// - repRange: e.g. 8–12 reps. Only these can "level up".
/// - fixedReps: e.g. exactly 10 reps. Tracks personal bests.
/// - time: e.g. 45 seconds (plank). Tracks personal bests.
enum ExerciseType { repRange, fixedReps, time }

/// The coach's plan for one link. Document id = the link id.
/// [version] goes up on every save; changes apply from the next session.
class Plan {
  const Plan({required this.version, required this.days, this.updatedAt});

  final int version; // kept for the rules and history; not shown any more
  final List<PlanDay> days;
  final DateTime? updatedAt; // "Updated today" on the plan tab

  factory Plan.fromMap(Map<String, dynamic> m) => Plan(
    version: (m['version'] as num? ?? 0).toInt(),
    updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
    days: [
      for (final d in (m['days'] as List? ?? const []))
        PlanDay.fromMap(Map<String, dynamic>.from(d as Map)),
    ]..sort((a, b) => a.order.compareTo(b.order)),
  );

  Map<String, dynamic> toMap() => {
    'version': version,
    'days': [for (final d in days) d.toMap()],
  };
}

/// One training day, named freely by the coach ("Push", "صدر وتراي").
class PlanDay {
  const PlanDay({
    required this.id,
    required this.name,
    required this.order,
    this.exercises = const [],
    this.warmup = const [],
    this.cooldown = const [],
  });

  final String id;
  final String name;
  final int order; // shown as Day 1, Day 2 …
  final List<PlanExercise> exercises;

  /// Rehearsal #15: dynamic stretches before the workout and static
  /// ones after it. Same PlanExercise shape (timed, 1 set), so the
  /// builder's editors and "How to do it" work on them too. They are
  /// not logged as sets: the workout is the part that counts.
  final List<PlanExercise> warmup;
  final List<PlanExercise> cooldown;

  factory PlanDay.fromMap(Map<String, dynamic> m) => PlanDay(
    id: m['id'] as String,
    name: titleCase(m['name'] as String? ?? ''),
    order: (m['order'] as num? ?? 0).toInt(),
    exercises: exercisesFrom(m['exercises']),
    warmup: exercisesFrom(m['warmup']),
    cooldown: exercisesFrom(m['cooldown']),
  );

  PlanDay copyWith({
    String? name,
    int? order,
    List<PlanExercise>? exercises,
    List<PlanExercise>? warmup,
    List<PlanExercise>? cooldown,
  }) => PlanDay(
    id: id,
    name: name ?? this.name,
    order: order ?? this.order,
    exercises: exercises ?? this.exercises,
    warmup: warmup ?? this.warmup,
    cooldown: cooldown ?? this.cooldown,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'order': order,
    'exercises': [for (final e in exercises) e.toMap()],
    if (warmup.isNotEmpty) 'warmup': [for (final e in warmup) e.toMap()],
    if (cooldown.isNotEmpty) 'cooldown': [for (final e in cooldown) e.toMap()],
  };
}

/// A list of exercises from Firestore (a missing field = empty list).
List<PlanExercise> exercisesFrom(Object? v) => [
  for (final e in (v as List? ?? const []))
    PlanExercise.fromMap(Map<String, dynamic>.from(e as Map)),
];

class PlanExercise {
  const PlanExercise({
    required this.name,
    required this.type,
    required this.sets,
    this.exerciseId,
    this.repMin,
    this.repMax,
    this.reps,
    this.seconds,
    this.weight,
    this.restSec = 90,
    this.supersetWithNext = false,
    this.videoUrl,
    this.photoUrl,
    this.youtube,
    this.note,
    this.steps,
    this.showSteps = true,
  });

  final String? exerciseId; // from the library; null = custom exercise
  final String name;
  final ExerciseType type;
  final int sets;
  final int? repMin; // repRange
  final int? repMax; // repRange
  final int? reps; // fixedReps
  final int? seconds; // time
  final double? weight; // optional target weight (kg)
  final int restSec;
  final bool supersetWithNext;
  final String? videoUrl;
  final String? photoUrl; // the coach's own photo, copied from the library
  final String? youtube;
  final String? note;

  /// "How to do it" (rehearsal #34): the coach's own steps for THIS
  /// client's plan, one per line, in any language. null = use the
  /// library's (English) steps. The library itself never changes.
  final String? steps;

  /// The coach's switch: show "How to do it" to the client or not.
  final bool showSteps;

  /// Something worth opening the details sheet for, even without a
  /// library entry: steps, a photo, a description or a video.
  bool get hasExtras =>
      coachSteps.isNotEmpty ||
      photoUrl != null ||
      (note ?? '').isNotEmpty ||
      youtube != null ||
      videoUrl != null;

  /// The coach's steps as a list (empty lines dropped).
  List<String> get coachSteps => [
    for (final l in (steps ?? '').split('\n'))
      if (l.trim().isNotEmpty) l.trim(),
  ];

  factory PlanExercise.fromMap(Map<String, dynamic> m) => PlanExercise(
    exerciseId: m['exerciseId'] as String?,
    name: titleCase(m['name'] as String),
    type: ExerciseType.values.byName(m['type'] as String),
    sets: (m['sets'] as num).toInt(),
    repMin: (m['repMin'] as num?)?.toInt(),
    repMax: (m['repMax'] as num?)?.toInt(),
    reps: (m['reps'] as num?)?.toInt(),
    seconds: (m['seconds'] as num?)?.toInt(),
    weight: (m['weight'] as num?)?.toDouble(),
    restSec: (m['restSec'] as num? ?? 90).toInt(),
    supersetWithNext: m['supersetWithNext'] as bool? ?? false,
    videoUrl: m['videoUrl'] as String?,
    photoUrl: m['photoUrl'] as String?,
    youtube: m['youtube'] as String?,
    note: m['note'] as String?,
    steps: m['steps'] as String?,
    showSteps: m['showSteps'] as bool? ?? true,
  );

  /// A stretch for a warm-up or cool-down: 30 s, one round, no rest.
  factory PlanExercise.stretch({
    required String name,
    String? exerciseId,
    String? note,
    String? photoUrl,
    String? steps,
    String? youtube,
    String? videoUrl,
  }) => PlanExercise(
    exerciseId: exerciseId,
    photoUrl: photoUrl,
    steps: steps,
    youtube: youtube,
    videoUrl: videoUrl,
    name: name,
    type: ExerciseType.time,
    sets: 1,
    seconds: 30,
    restSec: 0,
    note: note,
  );

  /// A new exercise from the library, with the usual defaults
  /// (3 × 8–12, 90 s rest). The coach changes them in the builder.
  factory PlanExercise.start({
    required String name,
    String? exerciseId,
    String? note,
    String? photoUrl,
    String? steps,
    String? youtube,
    String? videoUrl,
  }) => PlanExercise(
    exerciseId: exerciseId,
    photoUrl: photoUrl,
    steps: steps,
    youtube: youtube,
    videoUrl: videoUrl,
    name: name,
    type: ExerciseType.repRange,
    sets: 3,
    repMin: 8,
    repMax: 12,
    note: note,
  );

  /// Copy with some values changed. Fields that may be cleared (weight,
  /// links, note) take a function, so `weight: () => null` means "remove
  /// the weight", while leaving it out means "keep it".
  PlanExercise copyWith({
    ExerciseType? type,
    int? sets,
    int? repMin,
    int? repMax,
    int? reps,
    int? seconds,
    double? Function()? weight,
    int? restSec,
    bool? supersetWithNext,
    String? Function()? youtube,
    String? Function()? note,
    String? Function()? steps,
    bool? showSteps,
  }) => PlanExercise(
    exerciseId: exerciseId,
    name: name,
    type: type ?? this.type,
    sets: sets ?? this.sets,
    repMin: repMin ?? this.repMin,
    repMax: repMax ?? this.repMax,
    reps: reps ?? this.reps,
    seconds: seconds ?? this.seconds,
    weight: weight != null ? weight() : this.weight,
    restSec: restSec ?? this.restSec,
    supersetWithNext: supersetWithNext ?? this.supersetWithNext,
    videoUrl: videoUrl,
    photoUrl: photoUrl,
    youtube: youtube != null ? youtube() : this.youtube,
    note: note != null ? note() : this.note,
    steps: steps != null ? steps() : this.steps,
    showSteps: showSteps ?? this.showSteps,
  );

  /// As a library exercise, to show its picture and details. Plans keep
  /// only the id, name and the coach's photo; the rest is fetched.
  Exercise get asExercise => Exercise(
    id: exerciseId ?? '',
    name: name,
    custom: exerciseId == null,
    photoUrl: photoUrl,
    note: note ?? '',
    youtube: youtube,
    videoUrl: videoUrl,
  );

  /// Switch the type and fill in a sensible target for it, so a timed
  /// exercise never ends up with "null seconds".
  PlanExercise withType(ExerciseType t) => switch (t) {
    ExerciseType.repRange => copyWith(
      type: t,
      repMin: repMin ?? 8,
      repMax: repMax ?? 12,
    ),
    ExerciseType.fixedReps => copyWith(type: t, reps: reps ?? repMax ?? 10),
    ExerciseType.time => copyWith(type: t, seconds: seconds ?? 45),
  };

  /// "8–12", "10" or "45 s": the target shown on cards.
  String get target => switch (type) {
    ExerciseType.repRange => '${repMin ?? 8}–${repMax ?? 12}',
    ExerciseType.fixedReps => '${reps ?? 10}',
    ExerciseType.time => '${seconds ?? 45} s',
  };

  /// Only non-null values are saved, to keep documents small.
  Map<String, dynamic> toMap() => {
    'exerciseId': ?exerciseId,
    'name': name,
    'type': type.name,
    'sets': sets,
    // Only the target of the chosen type is saved (a timed exercise
    // keeps no leftover rep numbers from before the coach switched).
    if (type == ExerciseType.repRange) ...{
      'repMin': ?repMin,
      'repMax': ?repMax,
    },
    if (type == ExerciseType.fixedReps) 'reps': ?reps,
    if (type == ExerciseType.time) 'seconds': ?seconds,
    'weight': ?weight,
    'restSec': restSec,
    'supersetWithNext': supersetWithNext,
    'videoUrl': ?videoUrl,
    'photoUrl': ?photoUrl,
    'youtube': ?youtube,
    'note': ?note,
    'steps': ?steps,
    if (!showSteps) 'showSteps': false, // true is the default: not saved
  };
}
