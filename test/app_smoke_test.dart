import 'package:captain_link/app/l10n/gen/app_localizations.dart';
import 'package:captain_link/app/theme.dart';
import 'package:captain_link/widgets/placeholder_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds a screen in English and in Arabic and checks the text
/// direction flips. Run with:  flutter test
void main() {
  Widget app(Locale locale) => MaterialApp(
    locale: locale,
    theme: buildTheme(Brightness.light, arabic: locale.languageCode == 'ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const PlaceholderScreen(title: 'Test', step: 1),
  );

  testWidgets('English is left-to-right', (tester) async {
    await tester.pumpWidget(app(const Locale('en')));
    final ctx = tester.element(find.text('Test'));
    expect(Directionality.of(ctx), TextDirection.ltr);
    expect(find.text('Coming in step 1'), findsOneWidget);
  });

  testWidgets('Arabic is right-to-left', (tester) async {
    await tester.pumpWidget(app(const Locale('ar')));
    final ctx = tester.element(find.text('Test'));
    expect(Directionality.of(ctx), TextDirection.rtl);
    expect(find.text('قريبًا في الخطوة 1'), findsOneWidget);
  });
}
