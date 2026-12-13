/// "upward facing dog" → "Upward Facing Dog", "sara" → "Sara".
///
/// Only the first letter of each word changes; the rest is kept, so
/// "McGill curl-up" and "3/4 sit-up" stay as they are. Arabic has no
/// capitals, so Arabic text passes through unchanged.
///
/// Used where names are READ (fromMap / fromJson), so old data shows
/// correctly too, and both sides of a name match (plan ↔ workout sets).
String titleCase(String s) => s.trim().replaceAllMapped(
  RegExp(r'(^|[\s(/-])(\p{Ll})', unicode: true),
  (m) => '${m[1]}${m[2]!.toUpperCase()}',
);

/// A form of [s] for searching, so the same word typed differently still
/// matches: lower case, Arabic vowel marks (tashkeel) and tatweel removed,
/// and the letter forms people mix up made one: أ إ آ → ا, ة → ه, ى → ي.
/// "إطالة" and "اطاله" both become "اطاله".
String searchKey(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[ً-ْـ]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .trim();
