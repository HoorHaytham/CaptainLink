import 'dart:async';

import 'package:captain_link/main.dart';
import 'package:captain_link/models/app_user.dart';
import 'package:captain_link/models/invite.dart';
import 'package:captain_link/models/link.dart';
import 'package:captain_link/models/user_role.dart';
import 'package:captain_link/providers/session_provider.dart';
import 'package:captain_link/providers/settings_provider.dart';
import 'package:captain_link/services/auth_service.dart';
import 'package:captain_link/services/invite_service.dart';
import 'package:captain_link/services/link_service.dart';
import 'package:captain_link/services/notifications.dart';
import 'package:captain_link/services/prefs_service.dart';
import 'package:captain_link/services/storage_service.dart';
import 'package:captain_link/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Clients screen reads these; in tests they just return "no data".
class _NoLinks extends LinkService {
  @override
  Stream<List<Link>> watchForCoach(String coachId) => Stream.value(const []);
}

class _NoInvites extends InviteService {
  @override
  Stream<List<Invite>> watchOpenForCoach(String coachId) =>
      Stream.value(const []);
}

/// Push needs Firebase Messaging (not in tests): attach does nothing.
class _NoPush extends NotificationService {
  _NoPush(super.users);

  @override
  void attach({
    required GoRouter router,
    required SessionProvider session,
    required GlobalKey<ScaffoldMessengerState> messenger,
    required String Function() lang,
  }) {}
}

/// Changing theme or language must NOT move the user to another page.
/// Firebase is replaced by two fake streams we control.
void main() {
  testWidgets('settings change keeps the current page', (tester) async {
    // This coach already saw the intro pages (they'd cover the list).
    SharedPreferences.setMockInitialValues({'intro_seen_u1': true});
    final prefs = await PrefsService.load();
    final settings = SettingsProvider(prefs);
    final uid = StreamController<String?>();
    final userDoc = StreamController<AppUser?>();
    final session = SessionProvider(
      uidChanges: uid.stream,
      watchUser: (_) => userDoc.stream,
    );
    final users = UserService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          Provider.value(value: users),
          Provider.value(value: AuthService(users, StorageService())),
          Provider<LinkService>.value(value: _NoLinks()),
          Provider<InviteService>.value(value: _NoInvites()),
          Provider<NotificationService>.value(value: _NoPush(users)),
          ChangeNotifierProvider.value(value: session),
        ],
        child: const CaptainLinkApp(),
      ),
    );

    // "Sign in" a coach through the fake streams.
    uid.add('u1');
    await tester.pump();
    userDoc.add(
      const AppUser(
        uid: 'u1',
        name: 'Sam',
        email: 's@x.co',
        role: UserRole.coach,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Clients'), findsWidgets);

    // Open the Profile tab.
    await tester.tap(find.bySemanticsLabel('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Sam'), findsOneWidget);

    // Switch to Arabic: still on Settings, now in Arabic.
    settings.setLocale(const Locale('ar'));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsOneWidget);

    // Switch to dark: still on Settings.
    settings.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
