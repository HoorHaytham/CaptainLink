import 'package:captain_link/main.dart';
import 'package:captain_link/models/user_role.dart';
import 'package:captain_link/providers/dev_session_provider.dart';
import 'package:captain_link/providers/settings_provider.dart';
import 'package:captain_link/services/prefs_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Changing theme or language must NOT move the user to another page.
void main() {
  testWidgets('settings change keeps the current page', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PrefsService.load();
    final settings = SettingsProvider(prefs);
    final session = DevSessionProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: session),
        ],
        child: const CaptainLinkApp(),
      ),
    );
    session.signInAs(UserRole.coach);
    await tester.pumpAndSettle();
    expect(find.text('Clients'), findsWidgets);

    // Open the Profile tab.
    await tester.tap(find.bySemanticsLabel('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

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
