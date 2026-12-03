import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../models/user_role.dart';
import '../../providers/dev_session_provider.dart';

/// Placeholder log-in. Step 2 replaces the dev buttons with Firebase Auth.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // context.read: get the provider once, without rebuilding on changes.
    final session = context.read<DevSessionProvider>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(l10n.appTitle, style: text.displaySmall),
              const SizedBox(height: 8),
              Text(l10n.welcome, style: text.bodyLarge),
              const Spacer(),
              FilledButton(
                onPressed: () => session.signInAs(UserRole.coach),
                child: Text(l10n.devContinueAsCoach),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => session.signInAs(UserRole.client),
                child: Text(l10n.devContinueAsClient),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
