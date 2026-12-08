import 'package:captain_link/providers/rest_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // HapticFeedback channel

  late DateTime now;
  late RestTimer timer;
  var done = 0;

  setUp(() {
    now = DateTime(2026, 12, 8, 18);
    done = 0;
    timer = RestTimer(clock: () => now, onDone: () => done++);
  });
  tearDown(() => timer.dispose());

  test('counts down from the end time', () {
    timer.start(90);
    expect(timer.secondsLeft, 90);
    now = now.add(const Duration(seconds: 30));
    expect(timer.secondsLeft, 60);
  });

  test('+15 s pushes the end time', () {
    timer.start(30);
    timer.addSeconds(15);
    expect(timer.secondsLeft, 45);
  });

  test('ends once at zero; skip stops without "done"', () {
    timer.start(10);
    now = now.add(const Duration(seconds: 10));
    timer.tick();
    timer.tick();
    expect(timer.running, isFalse);
    expect(done, 1);

    timer.start(10);
    timer.skip();
    expect(timer.running, isFalse);
    expect(done, 1);
  });
}
