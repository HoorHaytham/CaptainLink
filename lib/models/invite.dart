import 'package:cloud_firestore/cloud_firestore.dart';

import 'link.dart';
import 'text_case.dart';

enum InviteStatus { open, accepted, cancelled }

/// A coach's invitation, made BEFORE the client is known.
/// Shared as a QR code (the QR holds [id]) or sent to an [email].
/// Accepting it creates the real [Link]. No phone numbers involved.
class Invite {
  const Invite({
    required this.id,
    required this.coachId,
    required this.coachName,
    required this.type,
    required this.weeklyTarget,
    required this.weekStart,
    this.email,
    this.status = InviteStatus.open,
    this.createdAt,
  });

  final String id;
  final String coachId;
  final String coachName; // shown to the client before accepting
  final LinkType type;
  final int weeklyTarget;
  final int weekStart;
  final String? email; // null = QR invite (anyone who scans it)
  final InviteStatus status;
  final DateTime? createdAt;

  // What the QR code contains. The prefix lets the scanner tell our
  // codes apart from any other QR code (a menu, a website…).
  static const _qrPrefix = 'captainlink:invite:';
  static String qrData(String inviteId) => '$_qrPrefix$inviteId';

  /// The invite id inside a scanned QR, or null if it isn't ours.
  static String? idFromQr(String? raw) {
    if (raw == null || !raw.startsWith(_qrPrefix)) return null;
    final id = raw.substring(_qrPrefix.length);
    return id.isEmpty ? null : id;
  }

  factory Invite.fromMap(String id, Map<String, dynamic> m) => Invite(
    id: id,
    coachId: m['coachId'] as String,
    coachName: titleCase(m['coachName'] as String? ?? ''),
    type: LinkType.values.byName(m['type'] as String),
    weeklyTarget: (m['weeklyTarget'] as num).toInt(),
    weekStart: (m['weekStart'] as num).toInt(),
    email: m['email'] as String?,
    status: InviteStatus.values.byName(m['status'] as String),
    createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
  );

  Map<String, dynamic> toMap() => {
    'coachId': coachId,
    'coachName': coachName,
    'type': type.name,
    'weeklyTarget': weeklyTarget,
    'weekStart': weekStart,
    // Emails are compared in lower case (Firebase stores them that way).
    'email': email?.trim().toLowerCase(),
    'status': status.name,
  };
}
