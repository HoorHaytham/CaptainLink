import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/coach_edit.dart';
import 'storage_service.dart';

/// library/{coachId}/edits/{exerciseId}: the coach's own photo and steps
/// for an exercise (decided Dec 13). Only that coach reads or writes them.
class CoachEditService {
  CoachEditService(this._storage);

  final StorageService _storage;

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> _col(String coachId) =>
      _db.collection('library').doc(coachId).collection('edits');

  /// All my edits as a map by exercise id: the library grid looks each
  /// tile up in it (one listener for the whole library).
  Stream<Map<String, CoachEdit>> watch(String coachId) => _col(coachId)
      .snapshots()
      .map(
        (q) => {
          for (final d in q.docs) d.id: CoachEdit.fromMap(d.id, d.data()),
        },
      );

  /// Saves the edit. [photo] / [video] = new files to upload first
  /// (their links go in the edit); [removePhoto] / [removeVideo] clear
  /// them. Empty text counts as "not set". An edit with nothing left is
  /// deleted, so the exercise looks like the plain library one again.
  Future<void> save(
    String coachId,
    CoachEdit edit, {
    Uint8List? photo,
    bool removePhoto = false,
    Uint8List? video,
    String videoType = 'video/mp4',
    bool removeVideo = false,
  }) async {
    final id = edit.exerciseId;
    var photoUrl = removePhoto ? null : edit.photoUrl;
    if (photo != null) {
      photoUrl = await _storage.uploadExercisePhoto(coachId, id, photo);
    }
    var videoUrl = removeVideo ? null : edit.videoUrl;
    if (video != null) {
      videoUrl = await _storage.uploadExerciseVideo(
        coachId,
        id,
        video,
        contentType: videoType,
      );
    }
    String? clean(String? v) => v == null || v.trim().isEmpty ? null : v.trim();
    final next = CoachEdit(
      exerciseId: id,
      name: clean(edit.name),
      photoUrl: photoUrl,
      steps: clean(edit.steps),
      note: clean(edit.note),
      youtube: clean(edit.youtube),
      videoUrl: videoUrl,
    );
    final doc = _col(coachId).doc(edit.exerciseId);
    await (next.isEmpty ? doc.delete() : doc.set(next.toMap()));
  }
}
