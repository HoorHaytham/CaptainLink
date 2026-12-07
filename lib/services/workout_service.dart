import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/workout.dart';

/// links/{linkId}/workouts/{id}: the logged sessions of one link.
class WorkoutService {
  CollectionReference<Map<String, dynamic>> _col(String linkId) =>
      FirebaseFirestore.instance
          .collection('links')
          .doc(linkId)
          .collection('workouts');

  /// Newest first, live.
  Stream<List<Workout>> watch(String linkId, {int limit = 30}) => _col(linkId)
      .orderBy('date', descending: true)
      .limit(limit)
      .snapshots()
      .map(
        (q) => [
          for (final d in q.docs) Workout.fromMap(d.id, linkId, d.data()),
        ],
      );

  /// Workouts from [from] onwards (e.g. this week), live. Used for the
  /// weekly progress ring and the week calendar.
  Stream<List<Workout>> watchSince(String linkId, DateTime from) => _col(linkId)
      .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
      .orderBy('date')
      .snapshots()
      .map(
        (q) => [
          for (final d in q.docs) Workout.fromMap(d.id, linkId, d.data()),
        ],
      );

  /// Saves a workout and returns its id. `createdAt` comes from the
  /// server clock, so nobody can fake it to dodge the 24 h edit limit.
  Future<String> create(Workout w) async {
    final doc = await _col(w.linkId)
        .add({...w.toMap(), 'createdAt': FieldValue.serverTimestamp()});
    return doc.id;
  }
}
