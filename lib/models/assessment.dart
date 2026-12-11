import 'package:cloud_firestore/cloud_firestore.dart';

/// One measurement in the template (SPEC §5 "Assessments").
/// [key] is what's saved in Firestore, so it never changes or gets
/// translated; the screen shows a translated label for it.
enum Metric {
  weight('kg'),
  bodyFat('%'),
  muscle('kg'),
  waist('cm'),
  hips('cm'),
  chest('cm'),
  arm('cm'),
  thigh('cm');

  const Metric(this.unit);

  final String unit;
  String get key => name;
}

/// A result the coach added by hand ("Grip strength 42 kg").
class CustomResult {
  const CustomResult(this.name, this.value, this.unit);

  final String name;
  final num value;
  final String unit;

  factory CustomResult.fromMap(Map<String, dynamic> m) => CustomResult(
    m['name'] as String? ?? '',
    m['value'] as num? ?? 0,
    m['unit'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {'name': name, 'value': value, 'unit': unit};
}

/// links/{linkId}/assessments/{id}: nested under the link, like workouts,
/// so the rules check "is this my client?" straight from the path.
/// Files (PDF/images) live in the private Supabase bucket `assessments`
/// under {linkId}/{id}/…; Firestore keeps only their paths.
class Assessment {
  const Assessment({
    required this.id,
    required this.linkId,
    required this.date,
    this.results = const {},
    this.custom = const [],
    this.note = '',
    this.filePath,
    this.fileName,
    this.photoPaths = const [],
  });

  final String id;
  final String linkId;
  final DateTime date;
  final Map<String, num> results; // Metric.key → value
  final List<CustomResult> custom;
  final String note;
  final String? filePath; // uploaded report (PDF or image)
  final String? fileName; // its original name, to show
  final List<String> photoPaths;

  /// SPEC §9 `source`: made from the template, or from an uploaded file.
  String get source => filePath != null ? 'file' : 'template';
  bool get fileIsPdf => fileName?.toLowerCase().endsWith('.pdf') ?? false;

  num? value(Metric m) => results[m.key];

  factory Assessment.fromMap(
    String id,
    String linkId,
    Map<String, dynamic> m,
  ) => Assessment(
    id: id,
    linkId: linkId,
    date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
    results: {
      for (final e in (m['results'] as Map<String, dynamic>? ?? {}).entries)
        if (e.value is num) e.key: e.value as num,
    },
    custom: [
      for (final c in m['custom'] as List? ?? const [])
        CustomResult.fromMap(Map<String, dynamic>.from(c as Map)),
    ],
    note: m['note'] as String? ?? '',
    filePath: m['filePath'] as String?,
    fileName: m['fileName'] as String?,
    photoPaths: [
      for (final p in m['photoPaths'] as List? ?? const []) p as String,
    ],
  );

  Map<String, dynamic> toMap() => {
    'date': Timestamp.fromDate(date),
    'source': source,
    'results': results,
    'custom': [for (final c in custom) c.toMap()],
    'note': note,
    'filePath': filePath,
    'fileName': fileName,
    'photoPaths': photoPaths,
  };
}

/// "Compared with the previous one" (SPEC §5): the change since the
/// assessment just before [current] that also measured the same thing.
/// [all] is newest first. Returns null when there's nothing to compare.
num? changeSince(List<Assessment> all, Assessment current, Metric m) {
  final now = current.value(m);
  if (now == null) return null;
  for (final older in all.where((a) => a.date.isBefore(current.date))) {
    final before = older.value(m);
    if (before != null) return now - before;
  }
  return null;
}

/// "80,5" or "٨٠٫٥" (Arabic keyboard) → 80.5. Empty/invalid → null.
num? parseNum(String s) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final b = StringBuffer();
  for (final ch in s.trim().split('')) {
    final i = arabic.indexOf(ch);
    b.write(
      i >= 0
          ? '$i'
          : (ch == ',' || ch == '٫')
          ? '.'
          : ch,
    );
  }
  return num.tryParse(b.toString());
}
