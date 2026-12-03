import 'user_role.dart';

/// One person in the app = one `users/{uid}` document in Firestore.
/// Plain Dart class: Firestore gives us a Map, `fromMap` turns it into this.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? photoUrl; // null until the user adds a photo (step 2b)

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      // Saved as the text 'coach' / 'client'; byName turns it back into the enum.
      role: UserRole.values.byName(map['role'] as String),
      photoUrl: map['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'role': role.name,
    'photoUrl': photoUrl,
  };
}
