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
