import 'package:cloud_firestore/cloud_firestore.dart';

/// A progress photo (`photos/{id}`). The picture itself is in Supabase
/// Storage at [path]; while it's shared, a copy sits at [sharedPath]
/// so the coach can open it (SPEC §4: private by default).
class ProgressPhoto {
  const ProgressPhoto({
    required this.id,
    required this.clientId,
    required this.path,
    required this.createdAt,
    this.sharedWithCoach = false,
    this.coachId,
    this.sharedPath,
  });

  final String id;
  final String clientId;
  final String path;
  final DateTime createdAt;
  final bool sharedWithCoach;
  final String? coachId;
  final String? sharedPath;

  factory ProgressPhoto.fromMap(String id, Map<String, dynamic> m) =>
      ProgressPhoto(
        id: id,
        clientId: m['clientId'] as String,
        path: m['path'] as String,
        // Right after adding, the server time isn't back yet: use now.
        createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        sharedWithCoach: m['sharedWithCoach'] as bool? ?? false,
        coachId: m['coachId'] as String?,
        sharedPath: m['sharedPath'] as String?,
      );
}
