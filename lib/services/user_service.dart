import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/tier.dart';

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
  /// Does this person have a profile yet? (One read.)
  Future<bool> exists(String uid) async => (await _users.doc(uid).get()).exists;

  Stream<AppUser?> watch(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((s) => s.exists ? AppUser.fromMap(s.id, s.data()!) : null);

  Future<void> updateName(String uid, String name) =>
      _users.doc(uid).update({'name': name});

  Future<void> updatePhoto(String uid, String photoUrl) =>
      _users.doc(uid).update({'photoUrl': photoUrl});

  /// This phone's push token (L8 "Option 1": target one device by token).
  /// A LIST, because one person may use two phones. arrayUnion adds it
  /// only if it isn't there yet. `lang` lets the server write the push
  /// in this person's language.
  Future<void> addDevice(String uid, String token, String lang) =>
      _users.doc(uid).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'lang': lang,
      });

  /// On sign-out: this phone must stop getting this person's pushes
  /// (important when two accounts share one phone, like in our demo).
  Future<void> removeDevice(String uid, String token) =>
      _users.doc(uid).update({
        'fcmTokens': FieldValue.arrayRemove([token]),
      });

  Future<void> updateLang(String uid, String lang) =>
      _users.doc(uid).update({'lang': lang});

  /// Coach switches plan (no real payment in the course version, SPEC §7).
  /// The rules refuse a tier that's smaller than the active clients, so
  /// a downgrade pauses the extra clients FIRST (see SubscriptionScreen).
  Future<void> setTier(String uid, Tier tier) =>
      _users.doc(uid).update({'tier': tier.name});
}
