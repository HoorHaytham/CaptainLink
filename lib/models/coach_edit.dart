/// The coach's own touch on one exercise (decided Dec 13): a photo
/// and/or default steps. Saved in library/{coachId}/edits/{exerciseId},
/// for library AND custom exercises (same id as the exercise). The
/// library itself never changes; plans copy these when the exercise is
/// added, because clients can't read the coach's library.
class CoachEdit {
  const CoachEdit({required this.exerciseId, this.photoUrl, this.steps});

  final String exerciseId;
  final String? photoUrl;
  final String? steps; // one step per line, any language

  bool get isEmpty =>
      photoUrl == null && (steps == null || steps!.trim().isEmpty);

  factory CoachEdit.fromMap(String id, Map<String, dynamic> m) => CoachEdit(
    exerciseId: id,
    photoUrl: m['photoUrl'] as String?,
    steps: m['steps'] as String?,
  );

  Map<String, dynamic> toMap() => {'photoUrl': photoUrl, 'steps': steps};
}
