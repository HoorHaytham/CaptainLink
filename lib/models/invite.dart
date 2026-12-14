import 'dart:math';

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
    this.packageSessions,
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

  /// In-gym + Pro (decided Dec 14): the session package the client
  /// starts with, so it's there before the first session is logged.
  /// null = no package (the coach can still add one later).
  final int? packageSessions;
  final InviteStatus status;
  final DateTime? createdAt;

  // What the QR code contains. The prefix lets the scanner tell our
  // codes apart from any other QR code (a menu, a website…).
  static const _qrPrefix = 'captainlink:invite:';
  static String qrData(String inviteId) => '$_qrPrefix$inviteId';

  // Short invite codes (decided Dec 13): the code IS the invite's id, so
  // the QR, the typed code and the email all lead to the same document.
  // 32 letters and digits without look-alikes (no O/0, I/1): a client
  // reading it off the coach's screen can't confuse them. 6 of them =
  // about a billion codes, too many to guess.
  static const codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static String newCode([Random? random]) {
    final r = random ?? Random.secure();
    return [
      for (var i = 0; i < 6; i++) codeAlphabet[r.nextInt(codeAlphabet.length)],
    ].join();
  }

  /// "K7P2QX" → "K7P-2QX" (easier to read out). Old long ids stay as is.
  static String showCode(String id) =>
      id.length == 6 ? '${id.substring(0, 3)}-${id.substring(3)}' : id;

  /// What the client typed → the id: "k7p 2qx", "K7P-2QX" → "K7P2QX".
  static String codeFromInput(String raw) =>
      raw.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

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
    packageSessions: (m['packageSessions'] as num?)?.toInt(),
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
    if (packageSessions != null) 'packageSessions': packageSessions,
    'status': status.name,
  };
}
