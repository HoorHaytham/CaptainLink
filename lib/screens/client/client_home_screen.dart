import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../widgets/placeholder_screen.dart';

/// Client home placeholder. Tapping the avatar opens Profile/Settings
/// (clients have no Profile tab).
class ClientHomeScreen extends StatelessWidget {
  const ClientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScreen(
      title: l10n.tabHome,
      step: 8,
      actions: [
        IconButton(
          tooltip: l10n.tabProfile,
          onPressed: () => context.go('/client/home/profile'),
          icon: const CircleAvatar(child: Icon(Icons.person_outline)),
        ),
      ],
    );
  }
}
