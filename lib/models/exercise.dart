import 'package:cloud_firestore/cloud_firestore.dart';

import 'coach_edit.dart';
import 'text_case.dart';

/// One exercise in the library (SPEC §5: "exercises from GIF library or
/// custom"). Two sources:
/// - the open ExerciseDB REST API (has a GIF, muscles, instructions)
/// - the coach's own custom exercises in Firestore (no GIF)
///
/// Names stay in English, like the library itself (SPEC §5).
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    this.bodyParts = const [],
    this.equipments = const [],
    this.targetMuscles = const [],
    this.instructions = const [],
    this.note = '',
    this.custom = false,
    this.photoUrl,
    this.coachSteps,
  });

  final String id;
  final String name;
  final List<String> bodyParts;
  final List<String> equipments;
  final List<String> targetMuscles;
  final List<String> instructions;
  final String note; // custom exercises only
  final bool custom;

  /// The coach's own photo (decided Dec 13): wins over the GIF. Comes
  /// from library/{coachId}/edits, or from a plan that copied it.
  final String? photoUrl;

  /// The coach's own default steps, one per line (copied into plans).
  final String? coachSteps;

  /// What to show: the coach's photo, else the library GIF, else nothing
  /// (custom exercise without a photo: no image area at all).
  String? get imageUrl => photoUrl ?? gifUrl;

  /// This exercise with the coach's edit on top (photo + steps).
  Exercise withEdit(CoachEdit? edit) => edit == null
      ? this
      : Exercise(
          id: id,
          name: name,
          bodyParts: bodyParts,
          equipments: equipments,
          targetMuscles: targetMuscles,
          instructions: instructions,
          note: note,
          custom: custom,
          photoUrl: edit.photoUrl,
          coachSteps: edit.steps,
        );

  /// Every library GIF lives at the same address + its id, so plans and
  /// workouts only store the id. Custom exercises have no GIF.
  String? get gifUrl => custom ? null : gifFor(id);
  static String gifFor(String id) =>
      'https://static.exercisedb.dev/media/$id.gif';

  /// The API writes "Step:1 Lie on the bench…". We number the steps
  /// ourselves in the UI, so the prefix is removed.
  List<String> get steps => [
    for (final s in instructions)
      s.replaceFirst(RegExp(r'^Step:\s*\d+\s*'), ''),
  ];

  // ---- JSON (L6): from the REST API, and to/from the local cache ----
  // The cache uses the same keys as the API, so one pair of methods
  // reads both.

  factory Exercise.fromJson(Map<String, dynamic> j) => Exercise(
    id: j['exerciseId'] as String,
    name: titleCase(j['name'] as String? ?? ''),
    bodyParts: _strings(j['bodyParts']),
    equipments: _strings(j['equipments']),
    targetMuscles: _strings(j['targetMuscles']),
    instructions: _strings(j['instructions']),
  );

  Map<String, dynamic> toJson() => {
    'exerciseId': id,
    'name': name,
    'bodyParts': bodyParts,
    'equipments': equipments,
    'targetMuscles': targetMuscles,
    'instructions': instructions,
  };

  // ---- Firestore: library/{coachId}/exercises/{id} (custom) ----

  factory Exercise.fromMap(String id, Map<String, dynamic> m) => Exercise(
    id: id,
    name: titleCase(m['name'] as String? ?? ''),
    bodyParts: [if (m['bodyPart'] case final String bp) bp],
    note: m['note'] as String? ?? '',
    custom: true,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'bodyPart': ?bodyParts.firstOrNull,
    'note': note,
    'createdAt': FieldValue.serverTimestamp(),
  };

  /// JSON lists arrive as `List<dynamic>`; this makes them `List<String>`
  /// and treats a missing field as an empty list.
  static List<String> _strings(Object? v) =>
      v is List ? [for (final x in v) x.toString()] : const [];
}

/// The API's body parts (GET /bodyparts). They rarely change, so they
/// are listed here instead of costing a request every time.
const bodyPartNames = [
  'chest',
  'back',
  'shoulders',
  'upper arms',
  'lower arms',
  'upper legs',
  'lower legs',
  'waist',
  'cardio',
  'neck',
];
