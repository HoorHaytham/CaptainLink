import 'package:cloud_firestore/cloud_firestore.dart';

/// In-gym: the coach runs the sessions, the client can NOT see the plan.
/// Remote: the client gets the full plan and logs workouts alone.
enum LinkType { inGym, remote }

enum LinkStatus { pending, active, paused, ended }

/// One coach + one client. Document id = "{coachId}_{clientId}"
/// (see [Link.idFor]) so each pair has exactly one link.
class Link {
  const Link({
    required this.id,
    required this.inviteId,
    required this.coachId,
    required this.clientId,
    required this.type,
    required this.status,
    required this.weeklyTarget,
    required this.weekStart,
    this.nextSessionAt,
    this.nextSessionConfirmed = false,
    this.nextSessionDayOnly = false,
    this.packageTotal,
    this.packageLeft,
    this.packageConfirmed = false,
    this.createdAt,
  });

  static String idFor(String coachId, String clientId) =>
      '${coachId}_$clientId';

  final String id;
  final String inviteId; // the invite this link came from (rules check it)
  final String coachId;
  final String clientId;
  final LinkType type;
  final LinkStatus status;
  final int weeklyTarget; // sessions per week, e.g. 3
  final int weekStart; // DateTime.monday (1) … DateTime.sunday (7)
  final DateTime? nextSessionAt;
  final bool nextSessionConfirmed;

  /// The coach picked a day but no time (decided Dec 15): [nextSessionAt]
  /// is that day at midnight and the UI shows the date only.
  final bool nextSessionDayOnly;
  final int? packageTotal; // in-gym only
  final int? packageLeft;
  final bool packageConfirmed;
  final DateTime? createdAt;

  bool get isActive => status == LinkStatus.active;

  /// The session time only counts as "next" while it is still ahead.
  /// Once it has passed (or the session is running) the UI shows "no
  /// session set" until the coach sends a new time. A day without a time
  /// stays "next" for that whole day. [now] is for tests.
  DateTime? upcomingSession([DateTime? now]) {
    final at = nextSessionAt;
    if (at == null) return null;
    final until = nextSessionDayOnly ? at.add(const Duration(days: 1)) : at;
    return until.isAfter(now ?? DateTime.now()) ? at : null;
  }

  bool get clientSeesPlan => type == LinkType.remote;

  factory Link.fromMap(String id, Map<String, dynamic> m) {
    final next = m['nextSession'] as Map<String, dynamic>?;
    final pkg = m['package'] as Map<String, dynamic>?;
    return Link(
      id: id,
      inviteId: m['inviteId'] as String? ?? '',
      coachId: m['coachId'] as String,
      clientId: m['clientId'] as String,
      type: LinkType.values.byName(m['type'] as String),
      status: LinkStatus.values.byName(m['status'] as String),
      weeklyTarget: (m['weeklyTarget'] as num).toInt(),
      weekStart: (m['weekStart'] as num).toInt(),
      nextSessionAt: (next?['at'] as Timestamp?)?.toDate(),
      nextSessionConfirmed: next?['confirmed'] as bool? ?? false,
      nextSessionDayOnly: next?['dayOnly'] as bool? ?? false,
      packageTotal: (pkg?['total'] as num?)?.toInt(),
      packageLeft: (pkg?['left'] as num?)?.toInt(),
      packageConfirmed: pkg?['confirmed'] as bool? ?? false,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'inviteId': inviteId,
    'coachId': coachId,
    'clientId': clientId,
    'type': type.name,
    'status': status.name,
    'weeklyTarget': weeklyTarget,
    'weekStart': weekStart,
    if (nextSessionAt != null)
      'nextSession': {
        'at': Timestamp.fromDate(nextSessionAt!),
        'confirmed': nextSessionConfirmed,
        if (nextSessionDayOnly) 'dayOnly': true,
      },
    if (packageTotal != null)
      'package': {
        'total': packageTotal,
        'left': packageLeft ?? packageTotal,
        'confirmed': packageConfirmed,
      },
  };
}
