import 'dart:async';

import 'package:flutter/foundation.dart';

/// Keeps the splash on screen for a short minimum time, even when the
/// login is known at once. Without it the splash would flash for a few
/// milliseconds and its animation would never be seen. The router
/// listens to it (refreshListenable) and moves on once [done] is true.
class SplashGate extends ChangeNotifier {
  SplashGate({Duration minimum = const Duration(milliseconds: 1600)}) {
    _timer = Timer(minimum, () {
      done = true;
      notifyListeners();
    });
  }

  late final Timer _timer;
  bool done = false;

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
