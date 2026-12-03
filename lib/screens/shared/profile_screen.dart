import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../providers/dev_session_provider.dart';
import '../../providers/settings_provider.dart';

/// Profile + settings, shared by coach (tab) and client (tap avatar).
/// For now: theme, language, sign out. Profile photo comes in step 2.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // context.watch: rebuild this screen when settings change.
    final settings = context.watch<SettingsProvider>();
    final current = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 110),
          children: [
            Text(l10n.settings, style: text.headlineMedium),
            const SizedBox(height: 24),
            Text(l10n.theme, style: text.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => settings.setThemeMode(s.first),
            ),
            const SizedBox(height: 24),
            Text(l10n.language, style: text.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              // Language names stay in their own language on purpose.
              segments: const [
                ButtonSegment(value: 'en', label: Text('English')),
                ButtonSegment(value: 'ar', label: Text('العربية')),
              ],
              selected: {current},
              onSelectionChanged: (s) => settings.setLocale(Locale(s.first)),
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () => context.read<DevSessionProvider>().signOut(),
              icon: const Icon(Icons.logout),
              label: Text(l10n.signOut),
            ),
          ],
        ),
      ),
    );
  }
}
