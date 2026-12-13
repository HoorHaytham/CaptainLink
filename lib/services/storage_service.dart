import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Uploads files to Supabase Storage (our "storage backend", brief §3C).
/// Supabase knows who we are because main.dart hands it the Firebase
/// login token on every request.
class StorageService {
  // Getter: Supabase is only touched when used (tests don't start it).
  SupabaseClient get _db => Supabase.instance.client;

  /// Saves the photo as avatars/{uid}/avatar.jpg (replacing the old one)
  /// and returns its public link.
  Future<String> uploadAvatar(String uid, Uint8List bytes) async {
    final bucket = _db.storage.from('avatars');
    final path = '$uid/avatar.jpg';
    await bucket.uploadBinary(
      path,
      bytes,
      fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
    );
    // Same path every time, so add a version number to the link:
    // otherwise phones would keep showing the old cached picture.
    final version = DateTime.now().millisecondsSinceEpoch;
    return '${bucket.getPublicUrl(path)}?v=$version';
  }

  /// The coach's own exercise photo, in the coach's folder of the same
  /// public bucket as profile photos (clients see it in plans without a
  /// signed link): avatars/{uid}/exercises/{exerciseId}.jpg. The storage
  /// policies already let only that uid write in its folder.
  Future<String> uploadExercisePhoto(
    String uid,
    String exerciseId,
    Uint8List bytes,
  ) async {
    final bucket = _db.storage.from('avatars');
    final path = '$uid/exercises/$exerciseId.jpg';
    await bucket.uploadBinary(
      path,
      bytes,
      fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
    );
    final version = DateTime.now().millisecondsSinceEpoch;
    return '${bucket.getPublicUrl(path)}?v=$version';
  }
}
