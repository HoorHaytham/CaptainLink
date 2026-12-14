import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/l10n/gen/app_localizations.dart';

/// The guided tour (decided Dec 14): the app dims the screen, lights up
/// ONE real button at a time with a short bubble, and Next moves on,
/// switching tabs by itself. Shown once after the intro pages, and any
/// time from Profile → "Take the tour".
///
/// How it finds the buttons: each target on a screen is wrapped in a
/// KeyedSubtree with one of the GlobalKeys below. A GlobalKey can tell
/// us where its widget is on the screen (its RenderBox), which is all
/// the spotlight needs.
class TourKeys {
  // Coach
  static final clientsAdd = GlobalKey(debugLabel: 'tour.clientsAdd');
  static final clientsStart = GlobalKey(debugLabel: 'tour.clientsStart');
  static final clientsFilters = GlobalKey(debugLabel: 'tour.clientsFilters');
  static final librarySearch = GlobalKey(debugLabel: 'tour.librarySearch');
  static final libraryGrid = GlobalKey(debugLabel: 'tour.libraryGrid');
  static final libraryNew = GlobalKey(debugLabel: 'tour.libraryNew');
  static final librarySaved = GlobalKey(debugLabel: 'tour.librarySaved');
  // Client
  static final homeGreeting = GlobalKey(debugLabel: 'tour.homeGreeting');
  static final homeStart = GlobalKey(debugLabel: 'tour.homeStart');
  static final homeJoin = GlobalKey(debugLabel: 'tour.homeJoin');
  // Both (whole tabs like Plan or Chat have no target: the page itself
  // is the point, so it is only lightly dimmed under a centred bubble)
  static final profileSettings = GlobalKey(debugLabel: 'tour.profileSettings');
  static final profileTour = GlobalKey(debugLabel: 'tour.profileTour');
}

/// One stop of the tour: which tab, what to light up (null = just a
/// bubble in the middle), and the words.
class TourStep {
  const TourStep({
    required this.path,
    required this.title,
    required this.body,
    this.target,
    this.optional = false,
  });

  final String path;
  final GlobalKey? target;

  /// Only shown when its target is there (e.g. the checklist after it
  /// was closed, or "Join your coach" once the client has one).
  final bool optional;
  final String title;
  final String body;
}

List<TourStep> coachTour(AppLocalizations l) => [
  TourStep(
    path: '/coach/clients',
    target: TourKeys.clientsAdd,
    title: l.tourInviteTitle,
    body: l.tourInviteBody,
  ),
  TourStep(
    path: '/coach/clients',
    target: TourKeys.clientsStart,
    optional: true,
    title: l.tourChecklistTitle,
    body: l.tourChecklistBody,
  ),
  TourStep(
    path: '/coach/clients',
    target: TourKeys.clientsFilters,
    title: l.tourFiltersTitle,
    body: l.tourFiltersBody,
  ),
  TourStep(
    path: '/coach/clients',
    title: l.tourClientPageTitle,
    body: l.tourClientPageBody,
  ),
  TourStep(
    path: '/coach/library',
    target: TourKeys.librarySearch,
    title: l.tourSearchTitle,
    body: l.tourSearchBody,
  ),
  TourStep(
    path: '/coach/library',
    target: TourKeys.libraryGrid,
    title: l.tourExerciseTitle,
    body: l.tourExerciseBody,
  ),
  TourStep(
    path: '/coach/library',
    target: TourKeys.libraryNew,
    title: l.tourNewExerciseTitle,
    body: l.tourNewExerciseBody,
  ),
  TourStep(
    path: '/coach/library',
    target: TourKeys.librarySaved,
    title: l.tourSavedTitle,
    body: l.tourSavedBody,
  ),
  TourStep(
    path: '/coach/chat',
    title: l.tourChatTitle,
    body: l.tourChatBodyCoach,
  ),
  TourStep(
    path: '/coach/profile',
    target: TourKeys.profileSettings,
    title: l.tourSettingsTitle,
    body: l.tourSettingsBody,
  ),
  TourStep(
    path: '/coach/profile',
    target: TourKeys.profileTour,
    title: l.tourAgainTitle,
    body: l.tourAgainBody,
  ),
];

List<TourStep> clientTour(AppLocalizations l) => [
  TourStep(
    path: '/client/home',
    target: TourKeys.homeGreeting,
    title: l.tourHomeTitle,
    body: l.tourHomeBody,
  ),
  TourStep(
    path: '/client/home',
    target: TourKeys.homeStart,
    optional: true,
    title: l.tourChecklistTitle,
    body: l.tourChecklistBody,
  ),
  TourStep(
    path: '/client/home',
    target: TourKeys.homeJoin,
    optional: true,
    title: l.tourJoinTitle,
    body: l.tourJoinBody,
  ),
  TourStep(path: '/client/plan', title: l.tourPlanTitle, body: l.tourPlanBody),
  TourStep(
    path: '/client/progress',
    title: l.tourProgressTitle,
    body: l.tourProgressBody,
  ),
  TourStep(
    path: '/client/chat',
    title: l.tourChatTitle,
    body: l.tourChatBodyClient,
  ),
  TourStep(
    path: '/client/profile',
    target: TourKeys.profileSettings,
    title: l.tourSettingsTitle,
    body: l.tourSettingsBody,
  ),
  TourStep(
    path: '/client/profile',
    target: TourKeys.profileTour,
    title: l.tourAgainTitle,
    body: l.tourAgainBody,
  ),
];

/// Starts the tour on top of everything (the root Overlay, above the
/// nav bar and sheets). Ends on Skip or Done, back on the first tab.
void startTour(BuildContext context, {required bool coach}) {
  final l = AppLocalizations.of(context);
  // Drop optional stops whose target isn't on its page right now. These
  // all sit on the first tab, which is always built (other tabs keep
  // their widgets laid out offstage), so their size can be read here.
  final steps = (coach ? coachTour(l) : clientTour(l))
      .where((s) => !s.optional || _hasSize(s.target!))
      .toList();
  final router = GoRouter.of(context);
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Tour(
      steps: steps,
      router: router,
      onEnd: () {
        entry.remove();
        router.go(steps.first.path);
      },
    ),
  );
  overlay.insert(entry);
}

bool _hasSize(GlobalKey key) {
  final box = key.currentContext?.findRenderObject();
  return box is RenderBox && box.hasSize && !box.size.isEmpty;
}

class _Tour extends StatefulWidget {
  const _Tour({required this.steps, required this.router, required this.onEnd});

  final List<TourStep> steps;
  final GoRouter router;
  final VoidCallback onEnd;

  @override
  State<_Tour> createState() => _TourState();
}

class _TourState extends State<_Tour> {
  int _i = 0;
  Rect? _hole; // where the lit-up button is; null = no spotlight
  bool _ready = false; // false while switching tabs / measuring

  @override
  void initState() {
    super.initState();
    // Not during this first build: changing the route while the overlay
    // is being built is ignored, so start after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(0));
  }

  /// Goes to the step's tab, waits until its target is on screen (tabs
  /// build lazily, so it can take a few frames), scrolls it into view,
  /// then measures it. A target that never appears (e.g. no clients yet)
  /// just gets a bubble in the middle.
  Future<void> _show(int i) async {
    setState(() {
      _i = i;
      _ready = false;
    });
    final step = widget.steps[i];
    widget.router.go(step.path);
    Rect? hole;
    final key = step.target;
    if (key != null) {
      // Tabs stay alive offstage, so a target can exist before its tab
      // is shown: wait until it exists AND its tab is the visible one
      // (offstage tabs have tickers turned off).
      bool onScreen() {
        final c = key.currentContext;
        return c != null && c.mounted && TickerMode.valuesOf(c).enabled;
      }

      await Future<void>.delayed(const Duration(milliseconds: 100));
      for (var tries = 0; tries < 30 && !onScreen(); tries++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      final ctx = key.currentContext;
      if (ctx != null && ctx.mounted && onScreen()) {
        await Scrollable.ensureVisible(
          ctx,
          alignment: 0.3,
          duration: const Duration(milliseconds: 250),
        );
        // Let the page settle (tab switch, scroll) before measuring.
        await Future<void>.delayed(const Duration(milliseconds: 150));
        if (ctx.mounted) hole = _rectOf(ctx);
      }
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    if (!mounted || _i != i) return;
    setState(() {
      _hole = hole;
      _ready = true;
    });
  }

  Rect? _rectOf(BuildContext ctx) {
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    if (box.size.isEmpty) return null; // e.g. a hidden checklist
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _next() {
    if (_i == widget.steps.length - 1) {
      widget.onEnd();
    } else {
      _show(_i + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final screen = MediaQuery.sizeOf(context);
    final step = widget.steps[_i];
    final last = _i == widget.steps.length - 1;
    final hole = _hole?.inflate(8);
    // A tween can't animate to null, so "no hole" = an empty rect in the
    // middle: the spotlight shrinks away instead of jumping.
    final holeOrDot =
        hole ??
        Rect.fromCenter(
          center: screen.center(Offset.zero),
          width: 0,
          height: 0,
        );

    // The bubble goes below the lit-up button when it is in the top half
    // of the screen, above it otherwise; in the middle when there's none.
    final width = (screen.width - 32).clamp(0.0, 380.0);
    double? top, bottom;
    var left = (screen.width - width) / 2;
    if (hole != null) {
      if (hole.center.dy < screen.height / 2) {
        top = hole.bottom + 12;
      } else {
        bottom = screen.height - hole.top + 12;
      }
      left = (hole.center.dx - width / 2).clamp(
        16.0,
        screen.width - width - 16,
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Dim everything except the hole. Taps on the dim area are
          // swallowed, so nothing changes by accident mid-tour.
          Positioned.fill(
            child: GestureDetector(
              onTap: () {},
              child: TweenAnimationBuilder<Rect?>(
                tween: RectTween(end: holeOrDot),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                builder: (context, r, _) => CustomPaint(
                  painter: _DimPainter(
                    _ready ? r : null,
                    // A whole-page stop: dim lightly so the page shows.
                    light: _ready && hole == null,
                  ),
                ),
              ),
            ),
          ),
          if (_ready)
            Positioned(
              left: left,
              width: width,
              top: hole == null ? null : top,
              bottom: hole == null ? null : bottom,
              child: hole == null
                  ? SizedBox(
                      height: screen.height,
                      child: Center(child: _bubble(context, l, step, last)),
                    )
                  : _bubble(context, l, step, last),
            ),
        ],
      ),
    );
  }

  Widget _bubble(
    BuildContext context,
    AppLocalizations l,
    TourStep step,
    bool last,
  ) {
    final text = Theme.of(context).textTheme;
    return TweenAnimationBuilder<double>(
      key: ValueKey(_i), // fades in again for every step
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 250),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - t)),
          child: child,
        ),
      ),
      child: Card(
        elevation: 8,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.title,
                style: text.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(step.body, style: text.bodyMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    l.tourCount(_i + 1, widget.steps.length),
                    style: text.labelMedium,
                  ),
                  const Spacer(),
                  if (!last)
                    TextButton(onPressed: widget.onEnd, child: Text(l.skip)),
                  const SizedBox(width: 4),
                  FilledButton(
                    onPressed: _next,
                    child: Text(last ? l.tourDone : l.next),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paints the dark layer with a rounded hole over the target. Two
/// shapes in one Path with evenOdd = the inner one is cut out.
class _DimPainter extends CustomPainter {
  _DimPainter(this.hole, {this.light = false});

  final Rect? hole;
  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    if (hole != null && !hole!.isEmpty) {
      path.addRRect(RRect.fromRectAndRadius(hole!, const Radius.circular(16)));
    }
    final alpha = light ? 0.3 : 0.6;
    canvas.drawPath(
      path,
      Paint()..color = Colors.black.withValues(alpha: alpha),
    );
  }

  @override
  bool shouldRepaint(_DimPainter old) => old.hole != hole || old.light != light;
}
