import 'package:cloud_firestore/cloud_firestore.dart';

/// The AI weekly summary of one client (SPEC §8): summaries/{linkId}_{week}.
/// Written ONLY by our Supabase function `summary` (Gemini); the app just
/// reads it. [week] is the week's first day, e.g. "2026-12-05".
class WeeklySummary {
  const WeeklySummary({
    required this.headline,
    required this.sessions,
    this.wins = const [],
    this.stalled = const [],
    this.missed = '',
    required this.focus,
    this.focusThisWeek = false,
    this.createdAt,
    this.lang = 'en',
  });

  final String headline;
  final String sessions; // "2 of 3 sessions, 3 days left"
  final List<String> wins; // level ups + personal bests
  final List<String> stalled; // exercises stuck for 3 sessions
  final String missed; // empty when on track
  final String focus; // one concrete thing to work on
  final bool focusThisWeek; // days still left: "this week", else "next"
  final DateTime? createdAt;
  final String lang; // 'en' | 'ar': the language it was written in

  factory WeeklySummary.fromMap(Map<String, dynamic> m) => WeeklySummary(
    headline: m['headline'] as String? ?? '',
    sessions: m['sessions'] as String? ?? '',
    wins: [for (final w in m['wins'] as List? ?? const []) w as String],
    stalled: [for (final s in m['stalled'] as List? ?? const []) s as String],
    missed: m['missed'] as String? ?? '',
    focus: m['focus'] as String? ?? '',
    focusThisWeek: m['focusFor'] == 'thisWeek',
    createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    lang: m['lang'] as String? ?? 'en',
  );

  /// The doc id part for a week: its first day as yyyy-mm-dd.
  static String weekKey(DateTime start) =>
      '${start.year}-${_two(start.month)}-${_two(start.day)}';
  static String _two(int n) => n.toString().padLeft(2, '0');
}
