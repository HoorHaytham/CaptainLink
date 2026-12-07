import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/link.dart';

/// Coach–client links. Each list is a live stream: when a link changes
/// on one phone, the other phone's screen updates by itself.
class LinkService {
  CollectionReference<Map<String, dynamic>> get _links =>
      FirebaseFirestore.instance.collection('links');

  Stream<List<Link>> watchForCoach(String coachId) =>
      _links.where('coachId', isEqualTo: coachId).snapshots().map(_toList);

  /// Only links the SERVER has saved. Right after Accept, Firestore shows
  /// the new link from the local cache first ("pending write"). If the
  /// coach card opened the coach's profile then, the rules would still
  /// say "not linked" and kill that listener. includeMetadataChanges
  /// gives us a second event when the write is confirmed.
  Stream<List<Link>> watchForClient(String clientId) => _links
      .where('clientId', isEqualTo: clientId)
      .snapshots(includeMetadataChanges: true)
      .map(
        (q) => [
          for (final d in q.docs)
            if (!d.metadata.hasPendingWrites) Link.fromMap(d.id, d.data()),
        ],
      );

  Stream<Link?> watch(String linkId) => _links
      .doc(linkId)
      .snapshots()
      .map((s) => s.exists ? Link.fromMap(s.id, s.data()!) : null);

  /// Coach changes the link's settings (only allowed fields, see rules).
  Future<void> update(String linkId, Map<String, dynamic> fields) =>
      _links.doc(linkId).update(fields);

  List<Link> _toList(QuerySnapshot<Map<String, dynamic>> q) => [
    for (final d in q.docs) Link.fromMap(d.id, d.data()),
  ];
}
