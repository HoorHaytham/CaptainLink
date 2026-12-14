import 'dart:async';

/// Merges several streams into one that emits the latest value of each,
/// as a list in the same order. It first emits once every stream has
/// sent something, then again whenever any of them changes.
///
/// Used by the coach's "Needs you" card: one name stream and one plan
/// stream per client become a single list the card can read at once.
/// An empty list of streams emits one empty list.
Stream<List<T>> combineLatest<T>(List<Stream<T>> streams) {
  if (streams.isEmpty) return Stream.value(<T>[]);
  final values = List<T?>.filled(streams.length, null);
  final has = List<bool>.filled(streams.length, false);
  final subs = <StreamSubscription<T>>[];
  late final StreamController<List<T>> out;
  var done = 0;

  out = StreamController<List<T>>(
    onListen: () {
      for (final (i, s) in streams.indexed) {
        subs.add(
          s.listen(
            (v) {
              values[i] = v;
              has[i] = true;
              if (has.every((h) => h)) out.add(List<T>.from(values));
            },
            onError: out.addError,
            onDone: () {
              if (++done == streams.length) out.close();
            },
          ),
        );
      }
    },
    onPause: () => [for (final s in subs) s.pause()],
    onResume: () => [for (final s in subs) s.resume()],
    onCancel: () => Future.wait([for (final s in subs) s.cancel()]),
  );
  return out.stream;
}
