import 'dart:async';

import 'package:captain_link/app/l10n/gen/app_localizations.dart';
import 'package:captain_link/app/theme.dart';
import 'package:captain_link/widgets/adaptive_shell.dart';
import 'package:captain_link/widgets/floating_nav_bar.dart';
import 'package:captain_link/widgets/states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Step 13: loading/empty/error states, dark mode, Arabic and the
/// responsive shell (L4). Run with:  flutter test
void main() {
  Widget app(
    Widget home, {
    String lang = 'en',
    Brightness brightness = Brightness.light,
  }) => MaterialApp(
    locale: Locale(lang),
    theme: buildTheme(brightness, arabic: lang == 'ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: home),
  );

  /// Sets the virtual screen size in dp (like rotating the phone).
  void screen(WidgetTester tester, double width, double height) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.reset);
  }

  group('snapshotState', () {
    test('spinner while waiting, nothing once there is data', () {
      expect(
        snapshotState(const AsyncSnapshot<int>.waiting()),
        isA<LoadingState>(),
      );
      expect(
        snapshotState(const AsyncSnapshot.withData(ConnectionState.active, 1)),
        isNull,
      );
    });

    test('an error shows ErrorState', () {
      expect(
        snapshotState(
          const AsyncSnapshot<int>.withError(ConnectionState.active, 'x'),
        ),
        isA<ErrorState>(),
      );
    });

    test('loaded but null (e.g. no plan yet) is for the caller', () {
      expect(
        snapshotState(
          const AsyncSnapshot<int?>.withData(ConnectionState.active, null),
        ),
        isNull,
      );
    });
  });

  testWidgets('a failing stream shows the error in Arabic, and Retry '
      'listens again', (tester) async {
    var attempts = 0;
    Stream<List<int>> listen() {
      attempts++;
      // First try fails (like permission-denied), the retry works.
      return attempts == 1
          ? Stream.error(Exception('permission-denied'))
          : Stream.value(const []);
    }

    var stream = listen();
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, setState) => StreamBuilder<List<int>>(
            stream: stream,
            builder: (context, snap) {
              final list = snap.data;
              if (list == null) {
                return snapshotState(
                      snap,
                      onRetry: () => setState(() => stream = listen()),
                    ) ??
                    const LoadingState();
              }
              return const EmptyState(icon: Icons.inbox, message: 'empty');
            },
          ),
        ),
        lang: 'ar',
      ),
    );
    await tester.pump(); // deliver the error

    expect(find.text('تعذّر التحميل'), findsOneWidget);
    final retry = find.text('أعد المحاولة');
    expect(Directionality.of(tester.element(retry)), TextDirection.rtl);

    await tester.tap(retry);
    await tester.pump(); // new stream
    await tester.pump(); // its first value
    expect(attempts, 2);
    expect(find.text('empty'), findsOneWidget);
  });

  testWidgets('StreamProvider with asSnapshots hands the error to the '
      'screen instead of throwing it', (tester) async {
    final controller = StreamController<List<int>>();
    addTearDown(controller.close);
    await tester.pumpWidget(
      app(
        StreamProvider<AsyncSnapshot<List<int>>>(
          initialData: const AsyncSnapshot.waiting(),
          create: (_) => asSnapshots(controller.stream),
          catchError: snapshotError<List<int>>,
          child: Builder(
            builder: (context) {
              final snap = context.watch<AsyncSnapshot<List<int>>>();
              return snapshotState(snap) ?? Text('${snap.data!.length}');
            },
          ),
        ),
      ),
    );
    expect(find.byType(LoadingState), findsOneWidget);

    controller.add(const [1, 2]);
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    controller.addError(Exception('permission-denied'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text("Couldn't load this"), findsOneWidget);
  });

  testWidgets('dark mode: the empty state uses the dark brand colours', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const EmptyState(icon: Icons.inbox, message: 'Nothing yet'),
        brightness: Brightness.dark,
      ),
    );
    final circle = tester.widget<Container>(
      find.ancestor(
        of: find.byIcon(Icons.inbox),
        matching: find.byType(Container),
      ),
    );
    expect((circle.decoration! as BoxDecoration).color, AppColors.dark.soft);
  });

  group('responsive shell (L4)', () {
    // Five tabs (the client's bar) with an avatar on Profile: the most
    // crowded bar we have, so it's the one to test for overflow.
    final items = [
      const NavItem(Icons.people, 'Clients'),
      const NavItem(Icons.fitness_center, 'Library'),
      const NavItem(Icons.insights_outlined, 'Progress'),
      const NavItem(Icons.chat_bubble_outline, 'Chat'),
      NavItem(
        Icons.person_outline,
        'Profile',
        picture: (size) =>
            CircleAvatar(radius: size / 2, child: const Text('S')),
      ),
    ];
    Widget shell(Widget child, {String lang = 'en'}) => MaterialApp(
      locale: Locale(lang),
      theme: buildTheme(Brightness.light, arabic: lang == 'ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: AdaptiveShell(
        items: items,
        currentIndex: 0,
        onTap: (_) {},
        child: child,
      ),
    );

    testWidgets('portrait: bar at the bottom with the active label', (
      tester,
    ) async {
      screen(tester, 393, 830); // Pixel 4 in dp
      await tester.pumpWidget(shell(const SizedBox.expand()));
      final bar = tester.getRect(find.byType(FloatingNavBar));
      expect(bar.top, greaterThan(700));
      expect(find.text('Clients'), findsOneWidget);
    });

    testWidgets('landscape: bar on the side, labels become tooltips', (
      tester,
    ) async {
      screen(tester, 830, 393);
      await tester.pumpWidget(shell(const SizedBox.expand()));
      final bar = tester.getRect(find.byType(FloatingNavBar));
      expect(bar.left, lessThan(100));
      expect(find.text('Clients'), findsNothing);
      expect(find.byTooltip('Clients'), findsOneWidget);
    });

    testWidgets('tablet upright: bottom bar; tablet sideways: side bar', (
      tester,
    ) async {
      screen(tester, 800, 1280); // Pixel Tablet in dp, portrait
      await tester.pumpWidget(shell(const SizedBox.expand()));
      expect(
        tester.getRect(find.byType(FloatingNavBar)).top,
        greaterThan(1100),
      );
      screen(tester, 1280, 800); // rotated
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(FloatingNavBar)).left, lessThan(100));
    });

    testWidgets('Arabic landscape: the side bar is on the right', (
      tester,
    ) async {
      screen(tester, 830, 393);
      await tester.pumpWidget(shell(const SizedBox.expand(), lang: 'ar'));
      final bar = tester.getRect(find.byType(FloatingNavBar));
      expect(bar.right, greaterThan(730));
    });

    testWidgets('rotating keeps the screen state', (tester) async {
      screen(tester, 393, 830);
      await tester.pumpWidget(shell(const _Counter()));
      await tester.tap(find.text('0'));
      await tester.pump();
      expect(find.text('1'), findsOneWidget);

      screen(tester, 830, 393); // rotate to landscape
      await tester.pump();
      expect(find.byTooltip('Clients'), findsOneWidget); // layout changed
      expect(find.text('1'), findsOneWidget); // ...and the count survived
    });

    testWidgets('no overflow on a small phone with large text', (tester) async {
      screen(tester, 320, 640);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: shell(const SizedBox.expand()),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}

/// A widget with its own state, standing in for a real tab.
class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _n = 0;

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton(
      onPressed: () => setState(() => _n++),
      child: Text('$_n'),
    ),
  );
}
