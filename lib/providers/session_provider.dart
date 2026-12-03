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
  }) {
    _authSub = uidChanges.listen(_onUid);
  }

  /// Gives the live users/{uid} doc. Passed in, so tests can fake it.
  final Stream<AppUser?> Function(String uid) watchUser;
  StreamSubscription<String?>? _authSub;
  StreamSubscription<AppUser?>? _userSub;

  bool _loading = true; // true until we know who (if anyone) is signed in
  AppUser? _user;

  bool get loading => _loading;
  AppUser? get user => _user;
  UserRole? get role => _user?.role;

  void _onUid(String? uid) {
    _userSub?.cancel(); // stop listening to the previous person's doc
    _user = null;

    if (uid == null) {
      _loading = false; // signed out
      notifyListeners();
      return;
    }

    _loading = true; // signed in, but we don't know the role yet
    notifyListeners();
    _userSub = watchUser(uid).listen(
      (user) {
        // Right after sign-up the doc may not exist for a moment: wait.
        if (user == null) return;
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
    super.dispose();
  }
}
