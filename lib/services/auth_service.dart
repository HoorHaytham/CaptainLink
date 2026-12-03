import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../models/user_role.dart';
import 'user_service.dart';

/// Everything about logging in and out, in one place (L8).
/// Screens call these methods; they never touch FirebaseAuth directly.
class AuthService {
  AuthService(this._users);

  final UserService _users;

  // A getter, not a field: FirebaseAuth is only touched when used,
  // so tests can create AuthService without starting Firebase.
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Emits the signed-in user's id, or null when signed out.
  /// Firebase saves the login on the phone, so after an app restart
  /// this emits the same id again (persistent session).
  Stream<String?> uidChanges() => _auth.authStateChanges().map((u) => u?.uid);

  String? get currentEmail => _auth.currentUser?.email;

  /// 1) create the login, 2) save the profile + role in `users/{uid}`.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _users.create(
      AppUser(uid: cred.user!.uid, name: name, email: email, role: role),
    );
  }

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();
}
