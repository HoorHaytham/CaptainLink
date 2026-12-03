import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../providers/session_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';

/// Profile + settings, shared by coach (tab) and client (tap avatar).
/// Name is editable; the photo comes in step 2b (Supabase Storage).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, String uid, String now) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: now);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.editName),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || !context.mounted) return;
    // We only write to Firestore. The live users/{uid} stream sends the
    // new name back to SessionProvider, and this screen rebuilds.
    await context.read<UserService>().updateName(uid, name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // context.watch: rebuild this screen when settings or the user change.
    final settings = context.watch<SettingsProvider>();
    final user = context.watch<SessionProvider>().user;
    final current = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 110),
          children: [
            if (user != null) ...[
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    child: Text(
                      user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                      style: text.headlineSmall,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: text.titleLarge),
                        Text(user.email, style: text.bodyMedium),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.editName,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _editName(context, user.uid, user.name),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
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
              onPressed: () => context.read<AuthService>().signOut(),
              icon: const Icon(Icons.logout),
              label: Text(l10n.signOut),
            ),
          ],
        ),
      ),
    );
  }
}
