import 'package:captain_link/models/week.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 2026-12-08 is a Tuesday.
  final tuesday = DateTime(2026, 12, 8, 18, 30);

  test('week that starts on Saturday began last Saturday', () {
    expect(Week.startOf(tuesday, DateTime.saturday), DateTime(2026, 12, 5));
  });

  test('on the start day itself the week starts today', () {
    expect(Week.startOf(tuesday, DateTime.tuesday), DateTime(2026, 12, 8));
  });

  test('daysOf gives 7 days from the start day', () {
    final days = Week.daysOf(tuesday, DateTime.saturday);
    expect(days.length, 7);
    expect(days.first.weekday, DateTime.saturday);
    expect(days.last.weekday, DateTime.friday);
  });

  group('isBehind (target 3, week starts Saturday)', () {
    bool behind(int done, DateTime now) => Week.isBehind(
      done: done,
      target: 3,
      now: now,
      weekStart: DateTime.saturday,
    );

    test('nobody is behind on the first day', () {
      expect(behind(0, DateTime(2026, 12, 5)), isFalse); // Saturday
    });
    test('day 4 with 0 sessions is behind, with 1 is fine', () {
      expect(behind(0, tuesday), isTrue);
      expect(behind(1, tuesday), isFalse);
    });
    test('last day needs the full target', () {
      final friday = DateTime(2026, 12, 11);
      expect(behind(2, friday), isTrue);
      expect(behind(3, friday), isFalse);
    });
  });
}
