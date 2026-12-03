import 'package:flutter/foundation.dart';

import '../models/user_role.dart';

/// TEMPORARY stand-in for real sign-in, until step 2 (Firebase Auth).
/// Lets us test the router: "signed in as coach / client / signed out".
class DevSessionProvider extends ChangeNotifier {
  UserRole? _role; // null = signed out

  UserRole? get role => _role;
  bool get signedIn => _role != null;

  void signInAs(UserRole role) {
    _role = role;
    notifyListeners(); // the router listens and re-runs its redirect
  }

  void signOut() {
    _role = null;
    notifyListeners();
  }
}
