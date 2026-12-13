import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/plan.dart';

/// plans/{linkId}: one plan per link, written only by the coach.
class PlanService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  DocumentReference<Map<String, dynamic>> _doc(String linkId) =>
      _db.collection('plans').doc(linkId);

  /// Live plan, or null if the coach hasn't made one yet.
  Stream<Plan?> watch(String linkId) =>
      _doc(linkId)
          .snapshots()
          .map((s) => s.exists ? Plan.fromMap(s.data()!) : null);

  /// Saves the days and bumps the version number.
  /// A transaction reads the current version and writes version + 1 as
  /// one step, so two quick saves can't both end up with the same number.
  /// Returns the new version number.
  ///
  /// [weeklyTarget]: sessions per week follow the number of days
  /// (decided Dec 13), written in the same transaction as the plan.
  Future<int> save(String linkId, List<PlanDay> days, {int? weeklyTarget}) {
    return _db.runTransaction((tx) async {
      final snap = await tx.get(_doc(linkId));
      final current = (snap.data()?['version'] as num?)?.toInt() ?? 0;
      tx.set(_doc(linkId), {
        ...Plan(version: current + 1, days: days).toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (weeklyTarget != null) {
        tx.update(_db.collection('links').doc(linkId), {
          'weeklyTarget': weeklyTarget,
        });
      }
      return current + 1;
    });
  }
}
