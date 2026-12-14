import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../widgets/tour.dart';
import '../../models/app_user.dart';
import '../../models/user_role.dart';
import '../../providers/session_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/auth_service.dart';
import '../../services/demo_seed.dart';
import '../../services/push_service.dart';
import '../../services/storage_service.dart';
import '../../services/user_service.dart';
import '../../widgets/format.dart';
import '../../widgets/photo_picker.dart';
import '../../widgets/text_prompt.dart';
import '../../widgets/user_avatar.dart';
import '../auth/auth_helpers.dart';
import '../coach/subscription_screen.dart';

/// Profile + settings, shared by coach (tab) and client (tap avatar).
/// Name and photo are editable.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, String uid, String now) async {
    final l10n = AppLocalizations.of(context);
    final name = await showTextPrompt(
      context,
      title: l10n.editName,
      label: l10n.name,
      initial: now,
    );
    if (name == null || !context.mounted) return;
    // We only write to Firestore. The live users/{uid} stream sends the
    // new name back to SessionProvider, and this screen rebuilds.
    await context.read<UserService>().updateName(uid, name);
  }

  Future<void> _loadDemoData(BuildContext context, AppUser user) async {
    try {
      final msg = await context.read<DemoSeed>().run(user);
      if (context.mounted) showSnack(context, msg);
    } catch (e) {
      if (context.mounted) showSnack(context, 'Demo data failed: $e');
    }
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
                  _EditableAvatar(user: user),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: text.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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
              const SizedBox(height: 24),
              // Coaches only: plan + client limit (SPEC §7).
              if (user.role == UserRole.coach)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.workspace_premium_outlined),
                    title: Text(
                      l10n.subscription,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      tierName(user.tier),
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () =>
                        Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SubscriptionScreen(),
                          ),
                        ),
                  ),
                ),
              const SizedBox(height: 24),
            ],
            Text(l10n.settings, style: text.headlineMedium),
            const SizedBox(height: 24),
            Column(
              key: TourKeys.profileSettings,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.theme,
                  style: text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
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
                Text(
                  l10n.language,
                  style: text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  // Language names stay in their own language on purpose.
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ar', label: Text('العربية')),
                  ],
                  selected: {current},
                  onSelectionChanged: (s) {
                    settings.setLocale(Locale(s.first));
                    // Pushes are written by the server in this language.
                    if (user != null) {
                      context.read<UserService>().updateLang(user.uid, s.first);
                    }
                  },
                ),
              ],
            ),
            // The guided tour, only until it has run once (decided Dec 14).
            if (user != null && !settings.tourSeen(user.uid)) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => startTour(
                  context,
                  uid: user.uid,
                  coach: user.role == UserRole.coach,
                ),
                icon: const Icon(Icons.tour_outlined),
                label: Text(l10n.takeTour),
              ),
            ],
            const SizedBox(height: 32),
            // Demo helpers: never in a normal release build (see _demoTools).
            if (_demoTools && user != null) ...[
              FilledButton.tonalIcon(
                onPressed: () => _loadDemoData(context, user),
                icon: const Icon(Icons.science_outlined),
                label: const Text('Load demo data (debug)'),
              ),
              const SizedBox(height: 12),
              // The server waits 5 s, so there's time to leave the app
              // and see the notification in the tray (one-phone testing).
              FilledButton.tonalIcon(
                onPressed: () {
                  context.read<PushService>().notify('', PushKind.test);
                  showSnack(context, l10n.nudgeSent);
                },
                icon: const Icon(Icons.notifications_outlined),
                label: Text('${l10n.sendTestPush} (debug)'),
              ),
              const SizedBox(height: 12),
            ],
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

/// The profile photo with a small camera badge. Tap → camera/gallery →
/// upload to Supabase → save the link in Firestore.
/// Stateful only to show a spinner while uploading.
class _EditableAvatar extends StatefulWidget {
  const _EditableAvatar({required this.user});

  final AppUser user;

  @override
  State<_EditableAvatar> createState() => _EditableAvatarState();
}

class _EditableAvatarState extends State<_EditableAvatar> {
  bool _uploading = false;

  Future<void> _change() async {
    final l10n = AppLocalizations.of(context);
    final storage = context.read<StorageService>();
    final users = context.read<UserService>();
    final bytes = await pickProfilePhoto(context);
    if (bytes == null) return;

    setState(() => _uploading = true);
    try {
      final url = await storage.uploadAvatar(widget.user.uid, bytes);
      await users.updatePhoto(widget.user.uid, url);
      // No setState for the picture: the live user doc brings the new
      // photoUrl back through SessionProvider.
    } catch (_) {
      if (mounted) showSnack(context, l10n.photoUploadFailed);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).changePhoto,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _uploading ? null : _change,
        child: Stack(
          alignment: Alignment.center,
          children: [
            UserAvatar(name: widget.user.name, photoUrl: widget.user.photoUrl),
            if (_uploading) const CircularProgressIndicator(),
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: scheme.primary,
                child: Icon(
                  Icons.photo_camera,
                  size: 14,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The demo buttons show in debug builds, and in a fast release build for
/// the emulators made with --dart-define=DEMO_TOOLS=true. A normal
/// release build (the one for users) never has them.
const _demoTools = kDebugMode || bool.fromEnvironment('DEMO_TOOLS');
