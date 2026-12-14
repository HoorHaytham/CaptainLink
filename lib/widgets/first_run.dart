import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';
import '../providers/settings_provider.dart';
import 'tour.dart';

/// Shows the intro pages once per account, the first time a home screen
/// opens. Called from initState, so it waits for the first frame: a route
/// can't be pushed while the screen is still being built.
void showIntroOnce(
  BuildContext context, {
  required String uid,
  required String name,
  required bool coach,
}) {
  final settings = context.read<SettingsProvider>();
  if (settings.introSeen(uid)) return;
  // Saved right away: even if the app is closed mid-intro, it won't come
  // back every launch.
  settings.markIntroSeen(uid);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    // rootNavigator: cover the bottom bar too. fullscreenDialog: slides up
    // like a sheet, and swipe-back from the edge doesn't skip it by mistake.
    Navigator.of(context, rootNavigator: true)
        .push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => IntroScreen(name: name, coach: coach),
          ),
        )
        // Then the guided tour over the real screens (decided Dec 14).
        // Once, like the intro; Profile → "Take the tour" replays it.
        .then((_) {
          if (context.mounted) startTour(context, uid: uid, coach: coach);
        });
  });
}

/// 4 swipeable pages: what the app does for this role. Skip or finish.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.name, required this.coach});

  final String name;
  final bool coach;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  // PageController: lets the Next button move the PageView, and tells us
  // which page is showing (for the dots).
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  List<(IconData, String, String)> _content(AppLocalizations l10n) {
    final first = widget.name.split(' ').first;
    return widget.coach
        ? [
            (
              Icons.sports_gymnastics,
              l10n.introCoachTitle1(first),
              l10n.introCoachBody1,
            ),
            (Icons.qr_code_2, l10n.introCoachTitle2, l10n.introCoachBody2),
            (Icons.edit_note, l10n.introCoachTitle3, l10n.introCoachBody3),
            (Icons.bolt, l10n.introCoachTitle4, l10n.introCoachBody4),
          ]
        : [
            (
              Icons.waving_hand_outlined,
              l10n.introClientTitle1(first),
              l10n.introClientBody1,
            ),
            (
              Icons.qr_code_scanner,
              l10n.introClientTitle2,
              l10n.introClientBody2,
            ),
            (Icons.bolt, l10n.introClientTitle3, l10n.introClientBody3),
            (
              Icons.chat_bubble_outline,
              l10n.introClientTitle4,
              l10n.introClientBody4,
            ),
          ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final pages = _content(l10n);
    final last = _page == pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: last ? null : () => Navigator.pop(context),
                child: Text(last ? '' : l10n.introSkip),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final (icon, title, body) in pages)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 56,
                            backgroundColor: c.soft,
                            child: Icon(icon, size: 52, color: c.onSoft),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            title,
                            style: text.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            body,
                            style: text.bodyLarge?.copyWith(color: c.muted),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            // Dots: the current page is a longer pill.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    width: i == _page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page ? scheme.primary : c.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: last
                      ? () => Navigator.pop(context)
                      : () => _pages.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        ),
                  child: Text(last ? l10n.introStart : l10n.introNext),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One step of the "Getting started" card. [done] comes from real data
/// (a link exists, a plan exists…), so steps tick themselves.
class StartStep {
  const StartStep(this.title, {required this.done, this.onTap});

  final String title;
  final bool done;
  final VoidCallback? onTap;
}

/// "Getting started": a few steps that tick themselves. Hidden for good
/// when every step is done or the user closes it (saved per account).
class GettingStartedCard extends StatelessWidget {
  const GettingStartedCard({super.key, required this.uid, required this.steps});

  final String uid;
  final List<StartStep> steps;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    if (settings.startHidden(uid) || steps.every((s) => s.done)) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final done = steps.where((s) => s.done).length;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.gettingStarted,
                    style: text.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  l10n.stepsDone(done, steps.length),
                  style: text.bodySmall?.copyWith(color: c.muted),
                ),
                IconButton(
                  tooltip: l10n.close,
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => settings.hideStart(uid),
                ),
              ],
            ),
            for (final s in steps)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  s.done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: s.done ? c.progress : c.muted,
                ),
                title: Text(
                  s.title,
                  style: s.done
                      ? TextStyle(
                          color: c.muted,
                          decoration: TextDecoration.lineThrough,
                        )
                      : null,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: s.done || s.onTap == null
                    ? null
                    : const Icon(Icons.chevron_right),
                onTap: s.done ? null : s.onTap,
              ),
          ],
        ),
      ),
    );
  }
}
