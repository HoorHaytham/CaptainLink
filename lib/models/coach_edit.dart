/// The coach's own touch on one exercise (decided Dec 13, more fields
/// Dec 14): photo, description, steps and a video (a link and/or an
/// uploaded file). Saved in library/{coachId}/edits/{exerciseId}, for
/// library AND custom exercises (same id as the exercise). The library
/// itself never changes; plans copy these when the exercise is added,
/// because clients can't read the coach's library.
class CoachEdit {
  const CoachEdit({
    required this.exerciseId,
    this.name,
    this.photoUrl,
    this.steps,
    this.note,
    this.youtube,
    this.videoUrl,
  });

  final String exerciseId;
  final String? name; // the coach's own name for a library exercise
  final String? photoUrl;
  final String? steps; // a step per line, any language
  final String? note; // description (library exercises; custom keep theirs)
  final String? youtube; // a video link: YouTube or any https link
  final String? videoUrl; // a video the coach uploaded

  bool get isEmpty => [
    name,
    photoUrl,
    steps,
    note,
    youtube,
    videoUrl,
  ].every((v) => v == null || v.trim().isEmpty);

  factory CoachEdit.fromMap(String id, Map<String, dynamic> m) => CoachEdit(
    exerciseId: id,
    name: m['name'] as String?,
    photoUrl: m['photoUrl'] as String?,
    steps: m['steps'] as String?,
    note: m['note'] as String?,
    youtube: m['youtube'] as String?,
    videoUrl: m['videoUrl'] as String?,
  );

  /// Only filled values are saved (the rules allow exactly these keys).
  Map<String, dynamic> toMap() => {
    'name': ?name,
    'photoUrl': ?photoUrl,
    'steps': ?steps,
    'note': ?note,
    'youtube': ?youtube,
    'videoUrl': ?videoUrl,
  };
}
