import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../widgets/adaptive_shell.dart';
import '../providers/session_provider.dart';
import 'user_service.dart';

/// L8: called in a separate isolate when a push arrives while the app is
/// in the background or closed. Must be a TOP-LEVEL function (not a
/// method), and `vm:entry-point` stops the compiler from removing it.
/// Our pushes are "notification + data" messages, so Android already
/// shows them in the tray by itself: nothing to do here except log.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  debugPrint('push in background: ${message.data}');
}

/// The phone side of push notifications (L8 part 2):
/// - registers this phone's token on the signed-in user's profile,
/// - shows a push that arrives while the app is OPEN (Android doesn't),
/// - opens the right screen when a notification is tapped.
///
/// The server puts that screen in `data.route`, e.g. `/client/chat`.
class NotificationService {
  NotificationService(this._users);

  final UserService _users;
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  late final GoRouter _router;
  late final SessionProvider _session;
  late final GlobalKey<ScaffoldMessengerState> _messenger;
  late final String Function() _lang;

  String? _registeredUid; // whose profile holds this phone's token
  String? _pendingRoute; // tapped before we knew who is signed in
  StreamSubscription<String>? _tokenRefresh;

  /// Called once, after the router exists.
  void attach({
    required GoRouter router,
    required SessionProvider session,
    required GlobalKey<ScaffoldMessengerState> messenger,
    required String Function() lang,
  }) {
    _router = router;
    _session = session;
    _messenger = messenger;
    _lang = lang;

    session.addListener(_onSession);
    _onSession();

    // App open → Android shows nothing, so we show it ourselves.
    FirebaseMessaging.onMessage.listen(_showInApp);
    // App in the background → user tapped the notification.
    FirebaseMessaging.onMessageOpenedApp.listen(_open);
    // App was CLOSED → the tap started it. Asked once, at startup.
    _fcm.getInitialMessage().then((m) {
      if (m != null) _open(m);
    });
  }

  bool get _signedIn => !_session.loading && _session.user != null;

  void _onSession() {
    final uid = _session.user?.uid;
    if (uid == null) {
      _registeredUid = null;
      _tokenRefresh?.cancel();
    } else if (uid != _registeredUid) {
      _registeredUid = uid;
      _register(uid);
    }

    // A tap that started the app: wait until the session is known,
    // otherwise the route guard would send us to the splash/login page
    // and the link would be lost. After the frame, the guard has already
    // moved us home; then we go to the tapped screen.
    final route = _pendingRoute;
    if (_signedIn && route != null) {
      _pendingRoute = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _router.go(route));
    }
  }

  Future<void> _register(String uid) async {
    try {
      // Android 13+: shows "Allow CaptainLink to send notifications?".
      await _fcm.requestPermission();
      // firebase_messaging 17 offers a newer register()/Installation-ID
      // flow; we keep L8's token flow on purpose: the FCM HTTP v1 API we
      // send with on the server targets exactly this token.
      // ignore: deprecated_member_use
      final token = await _fcm.getToken();
      if (token == null || _registeredUid != uid) return;
      await _users.addDevice(uid, token, _lang());

      // L8: "this token changes sometimes" → save the new one too.
      await _tokenRefresh?.cancel();
      // ignore: deprecated_member_use
      _tokenRefresh = _fcm.onTokenRefresh.listen((t) {
        if (_registeredUid == uid) _users.addDevice(uid, t, _lang());
      });
    } catch (e) {
      debugPrint('push registration failed: $e'); // e.g. no Play services
    }
  }

  void _open(RemoteMessage m) {
    final route = m.data['route'];
    if (route is! String || !route.startsWith('/')) return;
    if (_signedIn) {
      _router.go(route); // the route guard still checks the role
    } else {
      _pendingRoute = route;
    }
  }

  void _showInApp(RemoteMessage m) {
    final n = m.notification;
    final context = _messenger.currentContext;
    if (n == null || context == null) return;

    final route = m.data['route'];
    final target = route is String ? route : null;
    // Already looking at that chat: the new message is right there.
    final here = _router.routerDelegate.currentConfiguration.uri.path;
    if (target == here) return;

    final l10n = AppLocalizations.of(context);
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // A SnackBar with an action stays until tapped by default
          // (persist = action != null). A passing notice shouldn't.
          persist: false,
          duration: const Duration(seconds: 6),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            AdaptiveShell.barSpace(context) + 8, // above the bar
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                n.title ?? '',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (n.body != null) Text(n.body!),
            ],
          ),
          action: target == null
              ? null
              : SnackBarAction(
                  label: l10n.open,
                  onPressed: () => _router.go(target),
                ),
        ),
      );
  }
}
