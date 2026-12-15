import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/chat_message.dart';
import '../models/link.dart';
import '../models/plan.dart';
import 'push_service.dart';

/// Chat per link: messages in Firestore `chats/{linkId}/messages`,
/// images and voice notes in the private Supabase bucket `chat`.
class ChatService {
  ChatService(this._push);

  final PushService _push;
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> _col(String linkId) =>
      _db.collection('chats').doc(linkId).collection('messages');
  StorageFileApi get _bucket => Supabase.instance.client.storage.from('chat');

  /// Newest first (the list is drawn bottom-up, like any chat app).
  /// My own new message has no server time yet (createdAt = null until
  /// the server answers): ChatMessage.fromMap uses "now" meanwhile.
  Stream<List<ChatMessage>> watch(String linkId, {int limit = 100}) =>
      _col(linkId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map(
            (q) => [
              for (final d in q.docs) ChatMessage.fromMap(d.id, d.data()),
            ],
          );

  Map<String, dynamic> _msg(String me, MessageType t, Map payload) => {
    'senderId': me,
    'type': t.name,
    'payload': payload,
    'createdAt': FieldValue.serverTimestamp(),
  };

  /// After the server has the message, push it to the other person.
  /// (The Future of a Firestore write completes once the server has it,
  /// so the Edge Function can already read the doc.)
  void _pushed(String linkId, String msgId) =>
      _push.notify(linkId, PushKind.chat, id: msgId);

  Future<void> sendText(String linkId, String me, String text) async {
    final doc = await _col(linkId)
        .add(_msg(me, MessageType.text, {'text': text}));
    _pushed(linkId, doc.id);
  }

  /// Upload first, then the message: it never points at a missing file.
  Future<void> sendImage(String linkId, String me, Uint8List bytes) =>
      _sendFile(linkId, me, bytes, MessageType.image, 'jpg', 'image/jpeg');

  Future<void> sendVoice(
    String linkId,
    String me,
    Uint8List bytes,
    Duration length,
  ) => _sendFile(
    linkId,
    me,
    bytes,
    MessageType.voice,
    'm4a',
    'audio/mp4',
    extra: {'ms': length.inMilliseconds},
  );

  Future<void> _sendFile(
    String linkId,
    String me,
    Uint8List bytes,
    MessageType type,
    String ext,
    String mime, {
    Map<String, dynamic> extra = const {},
  }) async {
    final doc = _col(linkId).doc();
    final path = '$linkId/$me/${doc.id}.$ext';
    await _bucket.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: mime),
    );
    await doc.set(_msg(me, type, {'path': path, ...extra}));
    _pushed(linkId, doc.id);
  }

  /// Coach: "Set session time". The card and the link's next session
  /// change together (batch), both still unconfirmed. [dayOnly] = a day
  /// without a time (the coach skipped the time).
  Future<void> sendSessionTime(
    Link link,
    DateTime at, {
    bool dayOnly = false,
  }) async {
    final b = _db.batch();
    final ts = Timestamp.fromDate(at);
    final card = _col(link.id).doc();
    b.set(
      card,
      _msg(link.coachId, MessageType.sessionTime, {
        'at': ts,
        'confirmed': false,
        if (dayOnly) 'dayOnly': true,
      }),
    );
    b.update(_db.collection('links').doc(link.id), {
      'nextSession': {
        'at': ts,
        'confirmed': false,
        if (dayOnly) 'dayOnly': true,
      },
    });
    await b.commit();
    _pushed(link.id, card.id);
  }

  /// Client: "Confirm". Card + link in one batch.
  /// The coach gets a push "… confirmed" (same card id, now confirmed).
  Future<void> confirmSession(Link link, ChatMessage card) async {
    final b = _db.batch();
    b.update(_col(link.id).doc(card.id), {
      'payload.confirmed': true,
      // Server time: the push function only announces a FRESH confirm.
      'payload.confirmedAt': FieldValue.serverTimestamp(),
    });
    b.update(_db.collection('links').doc(link.id), {
      'nextSession.confirmed': true,
    });
    await b.commit();
    _pushed(link.id, card.id);
  }

  /// Coach: "Send workout day". Copied as text on purpose: an in-gym
  /// client can't read the plan, so we send only this one day.
  Future<void> sendWorkoutDay(String linkId, String me, PlanDay day) async {
    final doc = await _col(linkId).add(
      _msg(me, MessageType.workoutDay, {
        'dayName': day.name,
        'lines': [
          for (final e in day.exercises) '${e.name} · ${e.sets} × ${e.target}',
        ],
      }),
    );
    _pushed(linkId, doc.id);
  }

  /// Coach: Nudge for an in-gym client (decided Dec 15). A check-in card
  /// in the chat, not just a push, so the client can answer why they've
  /// been away. [days] since the last workout, null = none yet.
  Future<void> sendNudge(String linkId, String me, int? days) async {
    final doc = await _col(linkId)
        .add(_msg(me, MessageType.nudge, {'days': ?days}));
    _pushed(linkId, doc.id);
  }

  /// "Delete own chat media": message first (it disappears for both),
  /// then the file.
  Future<void> deleteMedia(String linkId, ChatMessage m) async {
    await _col(linkId).doc(m.id).delete();
    if (m.path != null) await _bucket.remove([m.path!]);
  }

  // Signed links last 1 hour; keep them so scrolling doesn't re-ask.
  final _urls = <String, Future<String>>{};

  Future<String> url(String path) => _urls.putIfAbsent(
    path,
    () => _bucket.createSignedUrl(path, 3600).catchError((Object e) {
      _urls.remove(path);
      throw e;
    }),
  );
}
