import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/saved_workout.dart';

/// library/{coachId}/workouts: the coach's reusable workout days and
/// stretch sets. Private to that coach (firestore.rules), like their
/// custom exercises: a plan gets a COPY, so clients never read this.
class SavedWorkoutService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> _col(String coachId) =>
      _db.collection('library').doc(coachId).collection('workouts');

  Stream<List<SavedWorkout>> watch(String coachId) => _col(coachId)
      .orderBy('name')
      .snapshots()
      .map(
        (q) => [for (final d in q.docs) SavedWorkout.fromMap(d.id, d.data())],
      );

  Future<void> add(String coachId, SavedWorkout w) =>
      _col(coachId)
          .add({...w.toMap(), 'createdAt': FieldValue.serverTimestamp()});

  Future<void> rename(String coachId, String id, String name) =>
      _col(coachId).doc(id).update({'name': name});

  Future<void> delete(String coachId, String id) =>
      _col(coachId).doc(id).delete();
}
