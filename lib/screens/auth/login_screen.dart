import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/redirect.dart';
import '../../providers/session_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_logo.dart';
import 'auth_helpers.dart';

/// Email + password log-in (L8). On success we do NOT navigate here:
/// the session changes and the router guard moves us to the right home.
enum _Notice { accountGone, noProfile }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  // Why we're back here, if the app sent us (read once, then cleared).
  // Only WHICH message is kept; build() translates it in the app's
  // language.
  _Notice? _notice;

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionProvider>();
    final auth = context.read<AuthService>();
    if (auth.accountGone) {
      _notice = _Notice.accountGone;
    } else if (session.profileMissing) {
      _notice = _Notice.noProfile;
    }
    auth.accountGone = false;
    session.clearNotice();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final settings = context.read<SettingsProvider>();
    try {
      final uid = await context.read<AuthService>().signIn(
        _email.text.trim(),
        _password.text,
      );
      // Signing IN = an existing account: the intro and the tour are only
      // for a new sign-up, also on a phone this account never used. Saved
      // now, before the home screen opens (it first loads the profile).
      // Profile → "Take the tour" still replays it.
      settings.markIntroSeen(uid);
      settings.markTourSeen(uid);
    } catch (e) {
      if (mounted) showSnack(context, authErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (validateEmail(l10n, email) != null) {
      showSnack(context, l10n.enterEmailFirst);
      return;
    }
    try {
      await context.read<AuthService>().sendPasswordReset(email);
      if (mounted) showSnack(context, l10n.resetSent(email));
    } catch (e) {
      if (mounted) showSnack(context, authErrorText(l10n, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // Wide: the brand panel already shows the logo and the tagline.
    final split = CenteredForm.isSplit(context);

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: CenteredForm(
            children: [
              if (split)
                Text(l10n.logIn, style: text.headlineMedium)
              else ...[
                // Symbol + name side by side, in the logo's colours.
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BrandMark(),
                ),
                const SizedBox(height: 8),
                Text(l10n.welcome, style: text.bodyLarge),
              ],
              const SizedBox(height: 28),
              if (_notice != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Card(
                    color: Theme.of(context).colorScheme.errorContainer,
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(switch (_notice!) {
                        _Notice.accountGone => l10n.accountGone,
                        _Notice.noProfile => l10n.accountNoProfile,
                      }),
                    ),
                  ),
                ),
              TextFormField(
                controller: _email,
                decoration: InputDecoration(labelText: l10n.email),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                validator: (v) => validateEmail(l10n, v),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                decoration: InputDecoration(labelText: l10n.password),
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _logIn(),
                validator: (v) => validatePassword(l10n, v),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _forgotPassword,
                  child: Text(l10n.forgotPassword),
                ),
              ),
              const SizedBox(height: 8),
              BusyButton(busy: _busy, label: l10n.logIn, onPressed: _logIn),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go(signUpPath),
                child: Text(l10n.noAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
