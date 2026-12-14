import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/workout.dart';
import 'push_service.dart';

/// links/{linkId}/workouts/{id}: the logged sessions of one link.
class WorkoutService {
  WorkoutService(this._push);

  final PushService _push;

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

  /// One workout, live. Both sides of a session listen to this: every
  /// ticked set is one update, so the other phone redraws per set.
  Stream<Workout?> watchOne(String linkId, String id) => _col(linkId)
      .doc(id)
      .snapshots()
      .map((s) => s.exists ? Workout.fromMap(s.id, linkId, s.data()!) : null);

  /// "Start session": an empty workout the other side can already watch.
  /// The id is made on the phone (doc()), so we know it at once. If the
  /// gym has no signal, Firestore keeps the write in its offline cache
  /// and sends it later; we only wait 3 s for a quick "no" from the rules.
  Future<String> start({
    required String linkId,
    required String dayId,
    required String dayName,
    required String uid,
  }) async {
    final ref = _col(linkId).doc();
    final w = Workout(
      id: ref.id,
      linkId: linkId,
      dayId: dayId,
      dayName: dayName,
      loggedBy: uid,
      date: DateTime.now(),
    );
    await ref
        .set({...w.toMap(), 'createdAt': FieldValue.serverTimestamp()})
        .timeout(const Duration(seconds: 3), onTimeout: () {});
    return ref.id;
  }

  /// Writes the whole sets list. Only the logger writes, so there is no
  /// race between two phones. After Finish, [edited] must be true
  /// (the rules check it) so the change shows as "Edited".
  /// [live] (open sessions only) goes in the same update, so the
  /// watcher's "Up next" never lags behind the sets.
  Future<void> saveSets(
    Workout w,
    List<SetLog> sets, {
    bool edited = false,
    LiveInfo? live,
  }) => _col(w.linkId).doc(w.id).update({
    'sets': [for (final s in sets) s.toMap()],
    if (edited) 'edited': true,
    if (live != null) 'live': live.toMap(),
  });

  /// Only the rest end time changed (+15 s, Skip): a one-field update.
  Future<void> setRestUntil(Workout w, DateTime? until) => _col(w.linkId)
      .doc(w.id)
      .update({
        'live.restUntil': until == null ? null : Timestamp.fromDate(until),
      });

  /// Finish: stamps finishedAt (the day now ticks) and, for an in-gym
  /// package, uses one session. A batch = both writes or neither.
  /// Then the other person gets a push (SPEC §6 step 5).
  Future<void> finish(
    Workout w, {
    required String notes,
    int? packageLeft,
  }) async {
    final batch = FirebaseFirestore.instance.batch();
    batch.update(_col(w.linkId).doc(w.id), {
      'notes': notes,
      'finishedAt': FieldValue.serverTimestamp(),
    });
    if (packageLeft != null && packageLeft > 0) {
      batch.update(
        FirebaseFirestore.instance.collection('links').doc(w.linkId),
        {'package.left': packageLeft - 1},
      );
    }
    await batch.commit();
    _push.notify(w.linkId, PushKind.finished, id: w.id);
  }

  /// Discard an open session: it is deleted, so the day does not tick and
  /// nothing shows in history. The rules allow it only for the logger and
  /// only before Finish.
  Future<void> discard(Workout w) => _col(w.linkId).doc(w.id).delete();

  /// Saves a workout and returns its id. `createdAt` comes from the
  /// server clock, so nobody can fake it to dodge the 24 h edit limit.
  Future<String> create(Workout w) async {
    final doc = await _col(w.linkId)
        .add({...w.toMap(), 'createdAt': FieldValue.serverTimestamp()});
    return doc.id;
  }
}
