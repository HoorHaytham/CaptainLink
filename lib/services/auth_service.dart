import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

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
  ///
  /// At start-up the saved login is checked with the server (reload):
  /// if the account was deleted in the meantime, we sign out at once
  /// instead of trusting the saved login until its token runs out (up
  /// to an hour). No signal = keep the saved login (offline use).
  Stream<String?> uidChanges() => _auth.authStateChanges().asyncMap((u) async {
    if (u == null) return null;
    try {
      await u.reload();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'user-disabled') {
        accountGone = true;
        await _auth.signOut(); // emits null next
        return null;
      }
    } catch (_) {
      // offline or a slow network: carry on with the saved login
    }
    return u.uid;
  });

  /// The saved login's account no longer exists (shown on log-in once).
  bool accountGone = false;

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
    late String uid; // set in the try, or by the repair below
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      uid = cred.user!.uid;
    } on FirebaseAuthException catch (e) {
      if (e.code != 'email-already-in-use') rethrow;
      // Repair: the login exists but its profile doesn't (sign-up
      // stopped half-way, or the profile was deleted). With the right
      // password we sign in and create the missing profile, instead of
      // leaving the account stuck forever on the loading screen.
      try {
        final cred = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        uid = cred.user!.uid;
      } on FirebaseAuthException {
        throw e; // wrong password: "email already in use" as usual
      }
      if (await _users.exists(uid)) {
        await _auth.signOut();
        rethrow; // a complete account: they should log in instead
      }
    }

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

  /// Returns the signed-in uid.
  Future<String> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user!.uid;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  /// Removes this phone's push token from the profile FIRST (we still
  /// need to be signed in for the rules to allow it), then signs out.
  Future<void> signOut() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      try {
        // Same token flow as NotificationService (see the note there).
        // ignore: deprecated_member_use
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await _users
              .removeDevice(uid, token)
              .timeout(const Duration(seconds: 5));
        }
      } catch (_) {
        // Offline / no Play services: still sign out.
      }
    }
    await _auth.signOut();
  }
}
