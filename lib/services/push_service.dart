import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// What happened, so the server can pick the text and who gets it.
enum PushKind { chat, finished, photo, nudge, test }

/// Asks our Supabase Edge Function `push` to notify the OTHER person on
/// a link. (L8 used a Firebase Cloud Function triggered by Firestore;
/// that needs the paid Blaze plan, so the app calls the server itself
/// right after it writes.)
///
/// We only send WHAT happened (link, kind, doc id), never the text:
/// the server reads the real doc, checks we're a member of the link,
/// and writes the message in the receiver's language. So a modified app
/// can't push made-up text to someone it isn't linked with.
class PushService {
  /// Fire-and-forget: a push failing (offline, server down) must never
  /// stop a chat message or a workout from being saved.
  void notify(String linkId, PushKind kind, {String? id}) {
    final call = Supabase.instance.client.functions.invoke(
      'push',
      body: {'linkId': linkId, 'kind': kind.name, 'id': ?id},
    );
    unawaited(
      call.then<void>(
        (_) {},
        onError: (Object e) => debugPrint('push ${kind.name} failed: $e'),
      ),
    );
  }
}
