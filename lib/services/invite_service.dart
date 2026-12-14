import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/invite.dart';
import '../models/link.dart';

/// Invites: created by a coach, accepted by a client (QR or email).
class InviteService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _invites =>
      _db.collection('invites');

  /// Saves a new invite under a fresh short code and returns the code.
  ///
  /// The code is the document id. If it's already taken (very rare),
  /// `set` would overwrite someone's invite, which the rules treat as an
  /// update and refuse: then we simply try another code.
  Future<String> create(Invite invite) async {
    for (var attempt = 0; ; attempt++) {
      final code = Invite.newCode();
      try {
        await _invites.doc(code).set({
          ...invite.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        return code;
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied' || attempt == 2) rethrow;
      }
    }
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
  ///   2) mark the invite accepted, so it can't be used twice,
  ///   3) add +1 to the coach's active client counter (tier limit).
  /// The security rules check all three together and refuse the whole
  /// batch if the coach is already at their limit.
  ///
  /// Why a batch and not runTransaction: a transaction would first READ
  /// the coach's user doc to check the count, but a client may not read a
  /// coach they aren't linked to yet. The rules can read it (they run on
  /// the server), so the limit check lives there. FieldValue.increment
  /// adds 1 to whatever the value is at that moment on the server.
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
      // The package from the invite (in-gym, Pro): full at the start.
      packageTotal: invite.packageSessions,
    );
    final batch = _db.batch()
      ..set(_db.collection('links').doc(linkId), {
        ...link.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..update(_invites.doc(invite.id), {
        'status': InviteStatus.accepted.name,
        'acceptedBy': clientId,
      })
      ..update(_db.collection('users').doc(invite.coachId), {
        'activeClientCount': FieldValue.increment(1),
      });
    await batch.commit();
    return linkId;
  }

  List<Invite> _toList(QuerySnapshot<Map<String, dynamic>> q) => [
    for (final d in q.docs) Invite.fromMap(d.id, d.data()),
  ];
}
