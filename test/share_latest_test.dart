import 'dart:async';

import 'package:captain_link/services/share_latest.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a late listener gets the latest value at once', () async {
    final source = StreamController<int>.broadcast();
    final shared = shareLatest(source.stream);

    final first = <int>[];
    final s1 = shared.listen(first.add);
    source.add(1);
    await pumpEventQueue();

    final late = <int>[];
    final s2 = shared.listen(late.add);
    await pumpEventQueue();
    expect(late, [1]); // a plain broadcast stream would give []

    source.add(2);
    await pumpEventQueue();
    expect(first, [1, 2]);
    expect(late, [1, 2]);
    await s1.cancel();
    await s2.cancel();
  });

  test('one source listener, cancelled when everyone leaves', () async {
    var listens = 0;
    var cancels = 0;
    final source = StreamController<int>.broadcast(
      onListen: () => listens++,
      onCancel: () => cancels++,
    );
    final shared = shareLatest(source.stream);
    final a = shared.listen((_) {});
    final b = shared.listen((_) {});
    expect(listens, 1);
    await a.cancel();
    expect(cancels, 0);
    await b.cancel();
    expect(cancels, 1);
  });
}
