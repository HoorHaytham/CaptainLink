import 'tier.dart';
import 'user_role.dart';
import 'text_case.dart';

/// One person in the app = one `users/{uid}` document in Firestore.
/// Plain Dart class: Firestore gives us a Map, `fromMap` turns it into this.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
    this.tier = Tier.free,
    this.activeClientCount = 0,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? photoUrl; // null until the user adds a photo (step 2b)

  // Coach only. The counter moves +1 in the client's accept batch and
  // ±1 when the coach pauses/resumes a client, always together with that
  // link's change (see firestore.rules).
  final Tier tier;
  final int activeClientCount;

  bool get canAddClient => tier.hasRoomFor(activeClientCount);

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      name: titleCase(map['name'] as String? ?? ''),
      email: map['email'] as String? ?? '',
      // Saved as the text 'coach' / 'client'; byName turns it back into the enum.
      role: UserRole.values.byName(map['role'] as String),
      photoUrl: map['photoUrl'] as String?,
      tier: Tier.fromName(map['tier'] as String?),
      activeClientCount: (map['activeClientCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'role': role.name,
    'photoUrl': photoUrl,
    'tier': tier.name,
    'activeClientCount': activeClientCount,
  };
}
