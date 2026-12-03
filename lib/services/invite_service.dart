import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/invite.dart';
import '../models/link.dart';

/// Invites: created by a coach, accepted by a client (QR or email).
class InviteService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _invites =>
      _db.collection('invites');

  /// Saves a new invite and returns its id (the QR code shows this id).
  Future<String> create(Invite invite) async {
    final doc = await _invites.add({
      ...invite.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  /// One invite by id: what the client sees after scanning a QR code.
  Future<Invite?> get(String id) async {
    final s = await _invites.doc(id).get();
    return s.exists ? Invite.fromMap(s.id, s.data()!) : null;
  }

  /// Coach: my open invites (live).
  Stream<List<Invite>> watchOpenForCoach(String coachId) => _invites
      .where('coachId', isEqualTo: coachId)
      .where('status', isEqualTo: InviteStatus.open.name)
      .snapshots()
      .map(_toList);

  /// Client: open invites sent to my email (live).
  Stream<List<Invite>> watchOpenForEmail(String email) => _invites
      .where('email', isEqualTo: email.trim().toLowerCase())
      .where('status', isEqualTo: InviteStatus.open.name)
      .snapshots()
      .map(_toList);

  Future<void> cancel(String id) =>
      _invites.doc(id).update({'status': InviteStatus.cancelled.name});

  /// Client accepts: in ONE batch (all or nothing) we
  ///   1) create the link "{coachId}_{clientId}" copied from the invite,
  ///   2) mark the invite accepted, so it can't be used twice.
  /// The security rules check both writes together.
  Future<String> accept(Invite invite, String clientId) async {
    final linkId = Link.idFor(invite.coachId, clientId);
    final link = Link(
      id: linkId,
      inviteId: invite.id,
      coachId: invite.coachId,
      clientId: clientId,
      type: invite.type,
      status: LinkStatus.active,
      weeklyTarget: invite.weeklyTarget,
      weekStart: invite.weekStart,
    );
    final batch = _db.batch()
      ..set(_db.collection('links').doc(linkId), {
        ...link.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..update(_invites.doc(invite.id), {
        'status': InviteStatus.accepted.name,
        'acceptedBy': clientId,
      });
    await batch.commit();
    return linkId;
  }

  List<Invite> _toList(QuerySnapshot<Map<String, dynamic>> q) => [
    for (final d in q.docs) Invite.fromMap(d.id, d.data()),
  ];
}
