import 'package:flutter/material.dart';

import '../app/l10n/gen/app_localizations.dart';

/// A simple screen for tabs we have not built yet.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.step,
    this.actions = const [],
  });

  final String title;
  final int step; // BUILD_PLAN step that will build this screen
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          // bottom padding keeps content above the floating nav bar
          padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 110),
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: text.headlineMedium)),
                ...actions,
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.comingSoon(step), style: text.bodyLarge),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
