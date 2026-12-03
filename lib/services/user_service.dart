import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

/// Reads and writes the `users` collection in Firestore.
class UserService {
  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');

  Future<void> create(AppUser user) => _users.doc(user.uid).set({
    ...user.toMap(),
    'createdAt': FieldValue.serverTimestamp(),
  });

  /// Live copy of one user doc: emits again whenever the doc changes.
  /// Emits null if the doc doesn't exist (yet).
  Stream<AppUser?> watch(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((s) => s.exists ? AppUser.fromMap(s.id, s.data()!) : null);

  Future<void> updateName(String uid, String name) =>
      _users.doc(uid).update({'name': name});

  Future<void> updatePhoto(String uid, String photoUrl) =>
      _users.doc(uid).update({'photoUrl': photoUrl});
}
