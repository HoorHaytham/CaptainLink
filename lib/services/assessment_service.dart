import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/assessment.dart';

/// Assessments (SPEC §5): details in Firestore
/// links/{linkId}/assessments/{id}, files in the private Supabase bucket
/// `assessments` at {linkId}/{id}/…  Same split as progress photos:
/// Firestore rules decide who sees the list, Storage policies who can
/// open the file (both people of the link; only the coach uploads).
class AssessmentService {
  CollectionReference<Map<String, dynamic>> _col(String linkId) =>
      FirebaseFirestore.instance
          .collection('links')
          .doc(linkId)
          .collection('assessments');
  StorageFileApi get _bucket =>
      Supabase.instance.client.storage.from('assessments');

  /// Newest first, live.
  Stream<List<Assessment>> watch(String linkId) => _col(linkId)
      .orderBy('date', descending: true)
      .snapshots()
      .map(
        (q) => [
          for (final d in q.docs) Assessment.fromMap(d.id, linkId, d.data()),
        ],
      );

  /// A fresh id, before anything is written: files are uploaded into
  /// that id's folder first, so the doc never points at a missing file.
  String newId(String linkId) => _col(linkId).doc().id;

  /// Saves (creates or replaces) the assessment's details.
  Future<void> save(Assessment a) =>
      _col(a.linkId)
          .doc(a.id)
          .set({...a.toMap(), 'updatedAt': FieldValue.serverTimestamp()});

  /// Deletes the doc first (it disappears for both at once), then files.
  Future<void> delete(Assessment a) async {
    await _col(a.linkId).doc(a.id).delete();
    final files = [?a.filePath, ...a.photoPaths];
    if (files.isNotEmpty) await _bucket.remove(files);
  }

  /// Uploads one file into the assessment's folder; returns its path.
  Future<String> upload({
    required String linkId,
    required String id,
    required String name, // e.g. "report.pdf" or "photo_1712.jpg"
    required Uint8List bytes,
  }) async {
    final path = '$linkId/$id/$name';
    await _bucket.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(upsert: true, contentType: _type(name)),
    );
    return path;
  }

  /// Removes a file the coach took off the assessment before saving.
  Future<void> removeFile(String path) => _bucket.remove([path]);

  // Signed links last 1 hour; cache them like PhotoService does.
  final _urls = <String, Future<String>>{};

  Future<String> url(String path) => _urls.putIfAbsent(
    path,
    () => _bucket.createSignedUrl(path, 3600).catchError((Object e) {
      _urls.remove(path);
      throw e;
    }),
  );

  static String _type(String name) {
    final n = name.toLowerCase();
    if (n.endsWith('.pdf')) return 'application/pdf';
    if (n.endsWith('.png')) return 'image/png';
    return 'image/jpeg';
  }
}
