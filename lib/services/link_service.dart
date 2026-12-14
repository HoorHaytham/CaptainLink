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

  /// Pause / resume a client (SPEC §7 "paused, never cut off").
  /// The coach's active-client counter must move in the SAME batch:
  /// pause = −1 (frees a seat), resume = +1 (needs a free seat).
  /// `countLink` tells the rules which link this ±1 belongs to, so
  /// they can check that link really flipped (no free −1 to cheat).
  Future<void> setPaused(Link link, {required bool paused}) {
    final batch = FirebaseFirestore.instance.batch()
      ..update(_links.doc(link.id), {
        'status': (paused ? LinkStatus.paused : LinkStatus.active).name,
      })
      ..update(
        FirebaseFirestore.instance.collection('users').doc(link.coachId),
        {
          'activeClientCount': FieldValue.increment(paused ? -1 : 1),
          'countLink': link.id,
        },
      );
    return batch.commit();
  }

  /// Coach removes a client: the link becomes 'ended' (final). Their
  /// workouts, chat and assessments stay saved under the link; the client
  /// can join again later with a new invite (the rules allow replacing
  /// an ended link). An active client frees a seat (−1) in the same
  /// batch, like a pause; a paused one already did.
  Future<void> remove(Link link) {
    final db = FirebaseFirestore.instance;
    final batch = db.batch()
      ..update(_links.doc(link.id), {'status': LinkStatus.ended.name});
    if (link.status == LinkStatus.active) {
      batch.update(db.collection('users').doc(link.coachId), {
        'activeClientCount': FieldValue.increment(-1),
        'countLink': link.id,
      });
    }
    return batch.commit();
  }

  /// Coach starts a new session package (in-gym, Pro). The client must
  /// confirm it, like a receipt both sides agree on.
  Future<void> setPackage(String linkId, int sessions) =>
      _links.doc(linkId).update({
        'package': {'total': sessions, 'left': sessions, 'confirmed': false},
      });

  List<Link> _toList(QuerySnapshot<Map<String, dynamic>> q) => [
    for (final d in q.docs) Link.fromMap(d.id, d.data()),
  ];
}
