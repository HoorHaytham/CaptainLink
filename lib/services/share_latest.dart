import 'dart:async';

/// Lets several widgets share ONE Firestore listener, and gives a widget
/// that starts listening late the latest value straight away.
///
/// Why: Firestore's `snapshots()` is a broadcast stream. A second
/// listener (e.g. a tab opened later) gets nothing until the data
/// changes again, so it would show a spinner forever on quiet data.
/// Here we remember the last value and replay it to each new listener.
/// When the last listener leaves, the Firestore listener is cancelled.
Stream<T> shareLatest<T>(Stream<T> source) {
  final listeners = <MultiStreamController<T>>{};
  StreamSubscription<T>? sub;
  late T last;
  var hasLast = false;

  return Stream<T>.multi((c) {
    if (hasLast) c.add(last); // the late listener catches up at once
    listeners.add(c);
    sub ??= source.listen(
      (v) {
        last = v;
        hasLast = true;
        for (final l in [...listeners]) {
          l.add(v);
        }
      },
      onError: (Object e, StackTrace s) {
        for (final l in [...listeners]) {
          l.addError(e, s);
        }
      },
    );
    c.onCancel = () {
      listeners.remove(c);
      if (listeners.isEmpty) {
        sub?.cancel();
        sub = null;
        hasLast = false; // next listener starts a fresh Firestore listener
      }
    };
  });
}
