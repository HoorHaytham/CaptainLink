import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../models/user_role.dart';
import 'storage_service.dart';
import 'user_service.dart';

/// Everything about logging in and out, in one place (L8).
/// Screens call these methods; they never touch FirebaseAuth directly.
class AuthService {
  AuthService(this._users, this._storage);

  final UserService _users;
  final StorageService _storage;

  // A getter, not a field: FirebaseAuth is only touched when used,
  // so tests can create AuthService without starting Firebase.
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Emits the signed-in user's id, or null when signed out.
  /// Firebase saves the login on the phone, so after an app restart
  /// this emits the same id again (persistent session).
  Stream<String?> uidChanges() => _auth.authStateChanges().map((u) => u?.uid);

  String? get currentEmail => _auth.currentUser?.email;

  /// 1) create the login, 2) upload the photo (optional),
  /// 3) save the profile + role in `users/{uid}`.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    Uint8List? photo,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = cred.user!.uid;

    String? photoUrl;
    if (photo != null) {
      try {
        photoUrl = await _storage.uploadAvatar(uid, photo);
      } catch (_) {
        // A failed photo must not block the account: it can be added
        // later from Profile.
      }
    }
    await _users.create(
      AppUser(
        uid: uid,
        name: name,
        email: email,
        role: role,
        photoUrl: photoUrl,
      ),
    );
  }

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();
}
