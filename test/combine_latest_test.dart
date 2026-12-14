import 'dart:async';

import 'package:captain_link/services/combine_latest.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('waits for every stream, then emits on each change', () async {
    final a = StreamController<int>();
    final b = StreamController<int>();
    final got = <List<int>>[];
    final sub = combineLatest([a.stream, b.stream]).listen(got.add);

    a.add(1);
    await pumpEventQueue();
    expect(got, isEmpty); // b hasn't sent anything yet

    b.add(10);
    a.add(2);
    await pumpEventQueue();
    expect(got, [
      [1, 10],
      [2, 10],
    ]);

    await sub.cancel();
    expect(a.hasListener, isFalse); // cancelling closes the inner listeners
  });

  test('no streams: one empty list', () async {
    expect(await combineLatest(<Stream<int>>[]).first, isEmpty);
  });
}
