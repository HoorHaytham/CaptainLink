import 'package:cloud_firestore/cloud_firestore.dart';

/// What a chat bubble holds (SPEC §9: type + payload).
enum MessageType { text, image, voice, sessionTime, workoutDay, photo, nudge }

/// One message in `chats/{linkId}/messages/{id}`.
/// [payload] depends on [type]:
/// - text: {text}
/// - image: {path}            (file in the private `chat` bucket)
/// - voice: {path, ms}        (ms = length, shown before playing)
/// - sessionTime: {at, confirmed, dayOnly?}   coach proposes, client confirms
/// - workoutDay: {dayName, lines}   one plan day, copied as text, so an
///   in-gym client sees that day without access to the whole plan.
/// - photo: {photoId, path, takenAt}   a progress photo the client shared
///   (path = the shared copy). Shows "no longer shared" once unshared.
/// - nudge: {days?}   in-gym check-in from the coach (decided Dec 15):
///   "No workout in 8 days. Everything OK?" The client answers in the chat.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.type,
    required this.payload,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final MessageType type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  String get text => payload['text'] as String? ?? '';
  String? get path => payload['path'] as String?;
  Duration get length => Duration(milliseconds: payload['ms'] as int? ?? 0);
  DateTime? get sessionAt => (payload['at'] as Timestamp?)?.toDate();
  bool get confirmed => payload['confirmed'] as bool? ?? false;
  bool get dayOnly => payload['dayOnly'] as bool? ?? false; // no time set
  String get dayName => payload['dayName'] as String? ?? '';
  List<String> get lines => [
    for (final l in payload['lines'] as List? ?? const []) l as String,
  ];

  String? get photoId => payload['photoId'] as String?;
  DateTime? get takenAt => (payload['takenAt'] as Timestamp?)?.toDate();
  int? get quietDays => payload['days'] as int?; // null = never trained

  bool get hasMedia => type == MessageType.image || type == MessageType.voice;
  bool get isCard =>
      type == MessageType.sessionTime ||
      type == MessageType.workoutDay ||
      type == MessageType.photo ||
      type == MessageType.nudge;

  factory ChatMessage.fromMap(String id, Map<String, dynamic> m) => ChatMessage(
    id: id,
    senderId: m['senderId'] as String,
    type: MessageType.values.byName(m['type'] as String),
    payload: Map<String, dynamic>.from(m['payload'] as Map? ?? const {}),
    // Our own message before the server answers: no time yet → now.
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );
}
