import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Rest countdown between sets (+15 s, Skip). Vibrates when it ends.
///
/// It stores WHEN the rest ends, not "seconds left": a Timer can fire
/// late (app in the background, slow frame), but the end time is
/// always right. The 1 s ticker only redraws the number.
class RestTimer extends ChangeNotifier {
  RestTimer({DateTime Function()? clock, this.onDone})
    : _now = clock ?? DateTime.now;

  final DateTime Function() _now; // tests pass a fake clock
  final VoidCallback? onDone;
  DateTime? _endsAt;
  Timer? _ticker;

  bool get running => _endsAt != null;

  /// When the rest ends (shared with the other phone through the workout).
  DateTime? get endsAt => _endsAt;

  int get secondsLeft {
    final end = _endsAt;
    if (end == null) return 0;
    final ms = end.difference(_now()).inMilliseconds;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  void start(int seconds) {
    if (seconds <= 0) return;
    _endsAt = _now().add(Duration(seconds: seconds));
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    notifyListeners();
  }

  void addSeconds(int s) {
    if (_endsAt == null) return;
    _endsAt = _endsAt!.add(Duration(seconds: s));
    notifyListeners();
  }

  void skip() => _stop();

  /// Called every second (and directly by tests).
  void tick() {
    if (!running) return;
    if (secondsLeft == 0) {
      _stop();
      // Device capability: vibration (no extra package or permission).
      HapticFeedback.vibrate();
      onDone?.call();
    } else {
      notifyListeners();
    }
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
