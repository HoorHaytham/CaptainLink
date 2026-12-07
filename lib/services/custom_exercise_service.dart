import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/exercise.dart';

/// library/{coachId}/exercises: the coach's own exercises, for moves the
/// public library doesn't have. Only that coach can read or change them
/// (see firestore.rules). Plans copy the name, so clients never need to
/// read this collection.
class CustomExerciseService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> _col(String coachId) =>
      _db.collection('library').doc(coachId).collection('exercises');

  Stream<List<Exercise>> watch(String coachId) => _col(coachId)
      .orderBy('name')
      .snapshots()
      .map((q) => [for (final d in q.docs) Exercise.fromMap(d.id, d.data())]);

  Future<void> add(String coachId, Exercise e) => _col(coachId).add(e.toMap());

  Future<void> delete(String coachId, String id) =>
      _col(coachId).doc(id).delete();
}
