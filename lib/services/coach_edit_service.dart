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

  /// Saves the edit. [photo] = new picture bytes to upload first;
  /// [removePhoto] clears it. An edit with nothing left is deleted.
  Future<void> save(
    String coachId,
    CoachEdit edit, {
    Uint8List? photo,
    bool removePhoto = false,
  }) async {
    var url = removePhoto ? null : edit.photoUrl;
    if (photo != null) {
      url = await _storage.uploadExercisePhoto(coachId, edit.exerciseId, photo);
    }
    final steps = edit.steps?.trim();
    final next = CoachEdit(
      exerciseId: edit.exerciseId,
      photoUrl: url,
      steps: steps == null || steps.isEmpty ? null : steps,
    );
    final doc = _col(coachId).doc(edit.exerciseId);
    await (next.isEmpty ? doc.delete() : doc.set(next.toMap()));
  }
}
