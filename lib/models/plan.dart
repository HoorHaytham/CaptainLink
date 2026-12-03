/// How an exercise is measured (SPEC §5):
/// - repRange: e.g. 8–12 reps. Only these can "level up".
/// - fixedReps: e.g. exactly 10 reps. Tracks personal bests.
/// - time: e.g. 45 seconds (plank). Tracks personal bests.
enum ExerciseType { repRange, fixedReps, time }

/// The coach's plan for one link. Document id = the link id.
/// [version] goes up on every save; changes apply from the next session.
class Plan {
  const Plan({required this.version, required this.days});

  final int version;
  final List<PlanDay> days;

  factory Plan.fromMap(Map<String, dynamic> m) => Plan(
    version: (m['version'] as num? ?? 0).toInt(),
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
  });

  final String id;
  final String name;
  final int order; // shown as Day 1, Day 2 …
  final List<PlanExercise> exercises;

  factory PlanDay.fromMap(Map<String, dynamic> m) => PlanDay(
    id: m['id'] as String,
    name: m['name'] as String? ?? '',
    order: (m['order'] as num? ?? 0).toInt(),
    exercises: [
      for (final e in (m['exercises'] as List? ?? const []))
        PlanExercise.fromMap(Map<String, dynamic>.from(e as Map)),
    ],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'order': order,
    'exercises': [for (final e in exercises) e.toMap()],
  };
}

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
    this.youtube,
    this.note,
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
  final String? youtube;
  final String? note;

  factory PlanExercise.fromMap(Map<String, dynamic> m) => PlanExercise(
    exerciseId: m['exerciseId'] as String?,
    name: m['name'] as String,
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
    youtube: m['youtube'] as String?,
    note: m['note'] as String?,
  );

  /// Only non-null values are saved, to keep documents small.
  Map<String, dynamic> toMap() => {
    'exerciseId': ?exerciseId,
    'name': name,
    'type': type.name,
    'sets': sets,
    'repMin': ?repMin,
    'repMax': ?repMax,
    'reps': ?reps,
    'seconds': ?seconds,
    'weight': ?weight,
    'restSec': restSec,
    'supersetWithNext': supersetWithNext,
    'videoUrl': ?videoUrl,
    'youtube': ?youtube,
    'note': ?note,
  };
}
