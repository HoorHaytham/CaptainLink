import 'package:captain_link/models/assessment.dart';
import 'package:flutter_test/flutter_test.dart';

Assessment _a(String id, DateTime date, Map<String, num> results) =>
    Assessment(id: id, linkId: 'l', date: date, results: results);

void main() {
  group('changeSince (compare with the previous assessment)', () {
    final jan = _a('jan', DateTime(2026, 1, 1), {'weight': 84, 'waist': 90});
    final feb = _a('feb', DateTime(2026, 2, 1), {'weight': 82});
    final mar = _a('mar', DateTime(2026, 3, 1), {'weight': 81, 'waist': 87});
    final all = [mar, feb, jan]; // newest first, like the stream

    test('change since the one just before', () {
      expect(changeSince(all, mar, Metric.weight), -1);
      expect(changeSince(all, feb, Metric.weight), -2);
    });
    test('skips assessments that did not measure it', () {
      expect(changeSince(all, mar, Metric.waist), -3); // vs January
    });
    test('the first one, or a missing value, has nothing to compare', () {
      expect(changeSince(all, jan, Metric.weight), isNull);
      expect(changeSince(all, feb, Metric.waist), isNull);
    });
  });

  group('parseNum (typed by the coach)', () {
    test('dot, comma and Arabic digits', () {
      expect(parseNum('80.5'), 80.5);
      expect(parseNum('80,5'), 80.5);
      expect(parseNum('٨٠٫٥'), 80.5);
      expect(parseNum(' 72 '), 72);
    });
    test('empty or junk is null', () {
      expect(parseNum(''), isNull);
      expect(parseNum('abc'), isNull);
    });
  });
}
