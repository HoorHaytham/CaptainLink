import 'package:captain_link/app/l10n/gen/app_localizations.dart';
import 'package:captain_link/app/theme.dart';
import 'package:captain_link/models/exercise.dart';
import 'package:captain_link/widgets/exercise_tile.dart';
import 'package:captain_link/widgets/states.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Texts that were cut on a phone ("Session finis…", long exercise names).
/// The same check runs in the app with --dart-define=TRUNCATION_CHECK=true.
List<String> cutTexts(WidgetTester tester) {
  final cut = <String>[];
  void visit(RenderObject o) {
    if (o is RenderParagraph && o.didExceedMaxLines) {
      cut.add(o.text.toPlainText());
    }
    o.visitChildren(visit);
  }

  visit(tester.binding.renderViews.first);
  return cut;
}

void main() {
  Widget app(Widget child, {String lang = 'en'}) => MaterialApp(
    locale: Locale(lang),
    theme: buildTheme(Brightness.light, arabic: lang == 'ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('a long exercise name fits in a phone-sized library tile', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 180,
          height: 230,
          child: ExerciseTile(
            exercise: const Exercise(
              id: 'x',
              name: 'Inverse Leg Curl (On Pull-Up Cable Machine)',
              custom: true,
            ),
            onTap: () {},
          ),
        ),
      ),
    );
    expect(cutTexts(tester), isEmpty);
  });

  testWidgets('an empty-state message wraps instead of being cut (Arabic)', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 220,
          child: EmptyState(
            icon: Icons.inbox,
            message: 'لا توجد تقييمات بعد لهذا المتدرب في هذا الأسبوع',
          ),
        ),
        lang: 'ar',
      ),
    );
    expect(cutTexts(tester), isEmpty);
  });
}
