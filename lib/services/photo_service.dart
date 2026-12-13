import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/progress_photo.dart';
import 'push_service.dart';

/// Progress photos: file in Supabase Storage (private bucket `progress`),
/// details in Firestore `photos/{id}`. Both sides have their own rules:
/// Firestore decides who sees the LIST, Storage who can open the FILE.
class PhotoService {
  PhotoService(this._push);

  final PushService _push;

  CollectionReference<Map<String, dynamic>> get _photos =>
      FirebaseFirestore.instance.collection('photos');
  StorageFileApi get _bucket =>
      Supabase.instance.client.storage.from('progress');

  /// The client's own photos, newest first. (Sorted here instead of with
  /// orderBy: equality + orderBy would need a composite index.)
  Stream<List<ProgressPhoto>> watchMine(String uid) =>
      _photos.where('clientId', isEqualTo: uid).snapshots().map(_sorted);

  /// What a client shared with this coach. The query must ask for
  /// sharedWithCoach == true, or the rules reject the whole query.
  Stream<List<ProgressPhoto>> watchShared(String coachId, String clientId) =>
      _photos
          .where('coachId', isEqualTo: coachId)
          .where('clientId', isEqualTo: clientId)
          .where('sharedWithCoach', isEqualTo: true)
          .snapshots()
          .map(_sorted);

  /// Upload first, then the doc: a doc never points at a missing file.
  Future<void> add(String uid, Uint8List bytes) async {
    final doc = _photos.doc(); // new random id, before writing
    final path = '$uid/${doc.id}.jpg';
    await _bucket.uploadBinary(
      path,
      bytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    await doc.set({
      'clientId': uid,
      'path': path,
      'sharedWithCoach': false,
      'coachId': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// "Send to coach": copy the file into the coach's shared folder,
  /// then flip the flag (rules check we have an active link).
  ///
  /// Also posts a "📸 Progress photo · date" card in the chat (decided
  /// Dec 13). Batch: the share and the card happen together or not at all.
  Future<void> share(ProgressPhoto p, String coachId) async {
    final shared = 'shared/$coachId/${p.clientId}/${p.id}.jpg';
    await _bucket.copy(p.path, shared);
    // link id = coach uid + "_" + client uid (SPEC §9)
    final linkId = '${coachId}_${p.clientId}';
    final db = FirebaseFirestore.instance;
    final card = db.collection('chats').doc(linkId).collection('messages');
    await (db.batch()
          ..update(_photos.doc(p.id), {
            'sharedWithCoach': true,
            'coachId': coachId,
            'sharedPath': shared,
            // Server time: the push function only announces a FRESH share.
            'sharedAt': FieldValue.serverTimestamp(),
          })
          ..set(card.doc(), {
            'senderId': p.clientId,
            'type': 'photo',
            'payload': {
              'photoId': p.id,
              'path': shared,
              'takenAt': Timestamp.fromDate(p.createdAt),
            },
            'createdAt': FieldValue.serverTimestamp(),
          }))
        .commit();
    _push.notify(linkId, PushKind.photo, id: p.id);
  }

  /// One photo, live. For the coach the read is refused once the client
  /// stops sharing (rules), so an error = "no longer shared" = null.
  Stream<ProgressPhoto?> watchOne(String id) => _photos
      .doc(id)
      .snapshots()
      .map<ProgressPhoto?>(
        (s) => s.exists ? ProgressPhoto.fromMap(s.id, s.data()!) : null,
      )
      // A refused read becomes a value (null), not a stuck stream.
      .transform(
        StreamTransformer<ProgressPhoto?, ProgressPhoto?>.fromHandlers(
          handleError: (_, _, sink) => sink.add(null),
        ),
      )
      .map((p) => p != null && p.sharedWithCoach ? p : null);

  /// "Stop sharing": flag off first (coach's list drops it at once),
  /// then delete the copy so an old link stops working too.
  Future<void> unshare(ProgressPhoto p) async {
    await _photos.doc(p.id).update({
      'sharedWithCoach': false,
      'sharedPath': null,
    });
    if (p.sharedPath != null) await _bucket.remove([p.sharedPath!]);
  }

  Future<void> delete(ProgressPhoto p) async {
    await _photos.doc(p.id).delete();
    await _bucket.remove([p.path, ?p.sharedPath]);
  }

  // Signed links last 1 hour; keep them so a rebuild doesn't ask again.
  final _urls = <String, Future<String>>{};

  /// A temporary link to a private file. Supabase only signs it if the
  /// storage policies let this user read the file.
  Future<String> url(String path) => _urls.putIfAbsent(
    path,
    () => _bucket.createSignedUrl(path, 3600).catchError((Object e) {
      _urls.remove(path); // don't keep a failure; try again next time
      throw e;
    }),
  );

  List<ProgressPhoto> _sorted(QuerySnapshot<Map<String, dynamic>> q) =>
      [for (final d in q.docs) ProgressPhoto.fromMap(d.id, d.data())]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}
