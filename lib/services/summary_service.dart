import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/weekly_summary.dart';

/// The AI weekly summary (step 11). Reading is plain Firestore (rules:
/// only the coach); WRITING happens on the server, in the Supabase
/// function `summary`, which holds the Gemini key.
class SummaryService {
  final _db = FirebaseFirestore.instance;

  /// This week's summary of one client, live (null = not written yet).
  Stream<WeeklySummary?> watch(String linkId, DateTime weekStart) => _db
      .collection('summaries')
      .doc('${linkId}_${WeeklySummary.weekKey(weekStart)}')
      .snapshots()
      .map((s) => s.exists ? WeeklySummary.fromMap(s.data()!) : null);

  /// Asks the server to write it. Takes a few seconds (Gemini); the
  /// result arrives through [watch], so we only wait for success here.
  /// Throws [FunctionException] (e.g. 402 = not Pro, 429 = AI busy).
  /// [lang]: the language the app shows now, so the summary matches it.
  Future<void> generate(
    String linkId,
    DateTime weekStart, {
    required String lang,
  }) async {
    await Supabase.instance.client.functions.invoke(
      'summary',
      body: {
        'linkId': linkId,
        'week': WeeklySummary.weekKey(weekStart),
        // Midnight on THIS phone, in UTC: the server counts days from it,
        // so "Tuesday" means the coach's Tuesday, not the server's.
        'weekStart': weekStart.toUtc().toIso8601String(),
        'lang': lang,
      },
    );
  }
}
