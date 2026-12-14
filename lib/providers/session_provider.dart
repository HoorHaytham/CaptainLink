import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/user_role.dart';

/// Who is signed in, and as what role. Replaces step 1's fake session.
///
/// It listens to TWO live streams, one after the other:
///   1. Firebase Auth: which uid is signed in (or null)
///   2. Firestore users/{uid}: that person's name + role
/// Every change calls notifyListeners(), which re-runs the router guard
/// and rebuilds screens that `watch` this provider.
class SessionProvider extends ChangeNotifier {
  SessionProvider({
    required Stream<String?> uidChanges,
    required this.watchUser,
    this.onMissingProfile,
    this.profileGrace = const Duration(seconds: 6),
  }) {
    _authSub = uidChanges.listen(_onUid);
  }

  /// Gives the live users/{uid} doc. Passed in, so tests can fake it.
  final Stream<AppUser?> Function(String uid) watchUser;

  /// Called when someone is signed in but has no profile (deleted, or a
  /// sign-up that stopped half-way): main.dart signs them out, so the app
  /// shows log-in with a message instead of loading forever.
  final Future<void> Function()? onMissingProfile;

  /// How long a missing profile may take to appear: right after sign-up
  /// the login exists a moment before its profile is written.
  final Duration profileGrace;
  Timer? _graceTimer;

  /// Why the user was sent back to log-in (shown there once).
  bool _profileMissing = false;
  bool get profileMissing => _profileMissing;
  void clearNotice() => _profileMissing = false;
  StreamSubscription<String?>? _authSub;
  StreamSubscription<AppUser?>? _userSub;

  bool _loading = true; // true until we know who (if anyone) is signed in
  AppUser? _user;

  bool get loading => _loading;
  AppUser? get user => _user;
  UserRole? get role => _user?.role;

  void _onUid(String? uid) {
    _userSub?.cancel(); // stop listening to the previous person's doc
    _graceTimer?.cancel();
    _user = null;

    if (uid == null) {
      _loading = false; // signed out
      notifyListeners();
      return;
    }

    _loading = true; // signed in, but we don't know the role yet
    _profileMissing = false;
    notifyListeners();
    // No profile within the grace time = there is none: give up.
    _graceTimer = Timer(profileGrace, () {
      if (_user != null) return;
      _profileMissing = true;
      onMissingProfile?.call();
    });
    _userSub = watchUser(uid).listen(
      (user) {
        // Right after sign-up the doc may not exist for a moment: wait
        // (the grace timer above decides when waiting is pointless).
        if (user == null) return;
        _graceTimer?.cancel();
        _user = user;
        _loading = false;
        notifyListeners();
      },
      onError: (Object _) {
        _loading = false; // e.g. no permission: fall back to the login page
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    _graceTimer?.cancel();
    super.dispose();
  }
}
