import 'package:cloud_firestore/cloud_firestore.dart';

import 'text_case.dart';

/// One logged session: links/{linkId}/workouts/{id}.
/// While the session runs, sets are added one by one and the other side
/// watches them appear live (step 7). [finishedAt] is set on "Finish".
class Workout {
  const Workout({
    required this.id,
    required this.linkId,
    required this.dayId,
    required this.dayName,
    required this.loggedBy,
    required this.date,
    this.sets = const [],
    this.notes = '',
    this.edited = false,
    this.createdAt,
    this.finishedAt,
  });

  final String id;
  final String linkId;
  final String dayId;
  final String dayName;
  final String loggedBy; // uid of whoever logged it; only they may edit
  final DateTime date;
  final List<SetLog> sets;
  final String notes;
  final bool edited; // shown as "Edited" (SPEC §4)
  final DateTime? createdAt;
  final DateTime? finishedAt;

  bool get isFinished => finishedAt != null;

  factory Workout.fromMap(String id, String linkId, Map<String, dynamic> m) =>
      Workout(
        id: id,
        linkId: linkId,
        dayId: m['dayId'] as String? ?? '',
        dayName: titleCase(m['dayName'] as String? ?? ''),
        loggedBy: m['loggedBy'] as String,
        date: (m['date'] as Timestamp).toDate(),
        sets: [
          for (final s in (m['sets'] as List? ?? const []))
            SetLog.fromMap(Map<String, dynamic>.from(s as Map)),
        ],
        notes: m['notes'] as String? ?? '',
        edited: m['edited'] as bool? ?? false,
        createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
        finishedAt: (m['finishedAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
    'dayId': dayId,
    'dayName': dayName,
    'loggedBy': loggedBy,
    'date': Timestamp.fromDate(date),
    'sets': [for (final s in sets) s.toMap()],
    'notes': notes,
    'edited': edited,
    if (finishedAt != null) 'finishedAt': Timestamp.fromDate(finishedAt!),
  };
}

/// One done set of one exercise.
class SetLog {
  const SetLog({
    required this.exercise,
    this.weight,
    this.reps,
    this.seconds,
    this.levelUp = false,
  });

  final String exercise;
  final double? weight;
  final int? reps;
  final int? seconds; // timed exercises
  final bool levelUp; // reached the top of the rep range (SPEC §5)

  factory SetLog.fromMap(Map<String, dynamic> m) => SetLog(
    exercise: titleCase(m['exercise'] as String),
    weight: (m['weight'] as num?)?.toDouble(),
    reps: (m['reps'] as num?)?.toInt(),
    seconds: (m['seconds'] as num?)?.toInt(),
    levelUp: m['levelUp'] as bool? ?? false,
  );

  Map<String, dynamic> toMap() => {
    'exercise': exercise,
    'weight': ?weight,
    'reps': ?reps,
    'seconds': ?seconds,
    'levelUp': levelUp,
  };
}
