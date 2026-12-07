/// Week maths for the weekly target (SPEC §5 "Week tracking").
/// Each link has its own week start day (e.g. Saturday in Egypt),
/// using Dart's numbering: DateTime.monday = 1 … DateTime.sunday = 7.
class Week {
  const Week._();

  /// Midnight of the day the current week started.
  /// Example: weekStart = Saturday, today = Tuesday → last Saturday.
  static DateTime startOf(DateTime now, int weekStart) {
    final today = DateTime(now.year, now.month, now.day);
    // How many days ago was the start day? (0 = today is the start day)
    final back = (now.weekday - weekStart) % 7; // Dart's % is never negative
    return today.subtract(Duration(days: back));
  }

  /// The 7 days of the current week, in order, starting with [weekStart].
  static List<DateTime> daysOf(DateTime now, int weekStart) {
    final start = startOf(now, weekStart);
    return [for (var i = 0; i < 7; i++) start.add(Duration(days: i))];
  }

  /// Is the client behind this week?
  /// We don't wait until the week is over: by day N of 7 they should
  /// have done about N/7 of the target, rounded DOWN so nobody is
  /// "behind" on the first day.
  /// Example: target 3, day 4 of the week → expected 1 (12/7 = 1.7).
  static bool isBehind({
    required int done,
    required int target,
    required DateTime now,
    required int weekStart,
  }) {
    final dayOfWeek = (now.weekday - weekStart) % 7 + 1; // 1..7
    final expected = (target * dayOfWeek) ~/ 7;
    return done < expected;
  }

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
