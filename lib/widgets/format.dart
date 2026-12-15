import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../models/assessment.dart';
import '../models/link.dart';
import '../models/plan.dart';
import '../models/tier.dart';
import '../models/workout.dart';

/// Small helpers that turn data into text in the current language.
/// intl's DateFormat uses the app's locale, so Arabic gets Arabic names.

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// 6 → "Saturday" / "السبت". Any date with that weekday works, so we
/// use the week of Jan 1 2024 (a Monday).
String weekdayName(BuildContext context, int weekday, {bool short = false}) {
  final date = DateTime(2024, 1, weekday); // 1 = Mon … 7 = Sun
  return (short
          ? DateFormat.E(_locale(context))
          : DateFormat.EEEE(_locale(context)))
      .format(date);
}

/// "Tue, Dec 8 · 6:30 PM", or just "Tue, Dec 8" when the coach set a
/// day without a time ([dayOnly]).
String sessionTime(BuildContext context, DateTime t, {bool dayOnly = false}) {
  final l = _locale(context);
  final day = DateFormat.MMMEd(l).format(t);
  return dayOnly ? day : '$day · ${DateFormat.jm(l).format(t)}';
}

String shortDate(BuildContext context, DateTime t) =>
    DateFormat.MMMEd(_locale(context)).format(t);

/// "today" / "yesterday" / "3 days ago"
String daysAgo(BuildContext context, DateTime t) {
  final now = DateTime.now();
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(t.year, t.month, t.day)).inDays;
  return AppLocalizations.of(context).daysAgo(days < 0 ? 0 : days);
}

String linkTypeName(AppLocalizations l10n, LinkType type) =>
    type == LinkType.inGym ? l10n.typeInGym : l10n.typeRemote;

/// Tier names stay in English (they're product names, like "Pro").
String tierName(Tier t) => switch (t) {
  Tier.free => 'Free',
  Tier.pro => 'Pro',
  Tier.studio => 'Studio',
  Tier.unlimited => 'Unlimited',
};

/// 40 → "40", 42.5 → "42.5" (no ".0" on whole kilos).
String formatKg(double kg) =>
    kg == kg.roundToDouble() ? kg.toStringAsFixed(0) : '$kg';

/// A unit in the app's language: kg → كجم, s → ث, cm → سم (#33: no
/// English left in Arabic). With an Arabic unit the text reads right
/// to left on its own ("80 كجم × 8"), so it needs no ltr().
String unitText(BuildContext context, String u) {
  if (Localizations.localeOf(context).languageCode != 'ar') return u;
  return switch (u) {
    'kg' => 'كجم',
    's' => 'ث',
    'cm' => 'سم',
    _ => u,
  };
}

/// A plan exercise's target in the app's language: "8–12" (kept in
/// order inside Arabic by ltr()), "10", or "45 s" / "45 ث".
String targetText(BuildContext context, PlanExercise e) => switch (e.type) {
  ExerciseType.repRange => ltr('${e.repMin ?? 8}–${e.repMax ?? 12}'),
  ExerciseType.fixedReps => '${e.reps ?? 10}',
  ExerciseType.time => '${e.seconds ?? 45} ${unitText(context, 's')}',
};

/// "3 × 8–12".
String setsTimesTarget(BuildContext context, PlanExercise e) =>
    '${e.sets} × ${targetText(context, e)}';

/// ", " in English, "، " in Arabic.
String listSeparator(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar' ? '، ' : ', ';

/// "80 kg" / "80 كجم".
String kgText(BuildContext context, num kg) =>
    '${formatKg(kg.toDouble())} ${unitText(context, 'kg')}';

/// "40 kg × 12", "× 12" (no weight) or "45 s" (timed).
String setText(BuildContext context, {num? weight, int? reps, int? seconds}) =>
    [
      if (weight != null) kgText(context, weight),
      if (reps != null) '× $reps',
      if (seconds != null) '$seconds ${unitText(context, 's')}',
    ].join(' ');

String setSummary(BuildContext context, SetLog s) => s.seconds != null
    ? setText(context, seconds: s.seconds)
    : setText(context, weight: s.weight, reps: s.reps ?? 0);

/// Translated name of a template measurement.
String metricName(AppLocalizations l10n, Metric m) => switch (m) {
  Metric.weight => l10n.metricWeight,
  Metric.bodyFat => l10n.metricBodyFat,
  Metric.muscle => l10n.metricMuscle,
  Metric.waist => l10n.metricWaist,
  Metric.hips => l10n.metricHips,
  Metric.chest => l10n.metricChest,
  Metric.arm => l10n.metricArm,
  Metric.thigh => l10n.metricThigh,
};

/// 80 → "80", 80.25 → "80.3" (one decimal is plenty for a body).
String formatValue(num v) {
  final r = (v * 10).round() / 10;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}

/// Keeps "3 × 8–12" or "40 kg × 10" in reading order inside Arabic text.
/// In a right-to-left line the numbers and symbols get reordered
/// ("12–8 × 3"); LRI … PDI (Unicode "left-to-right isolate") marks the
/// part as one left-to-right block. Invisible on screen.
String ltr(String s) => '\u2066$s\u2069';
