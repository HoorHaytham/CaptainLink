import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/redirect.dart';
import '../../models/user_role.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_logo.dart';
import 'auth_helpers.dart';

/// Sign up: name, email, password and the role (coach or client).
/// The role is picked once here and can't be changed later (security rule).
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.client;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await context.read<AuthService>().signUp(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        role: _role,
        // The profile photo is added later, from Profile (decided Dec 14).
      );
      // No navigation here: the router guard sends us home.
    } catch (e) {
      if (mounted) showSnack(context, authErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: CenteredForm(
            children: [
              // Wide: the brand panel already shows the logo.
              if (!CenteredForm.isSplit(context)) ...[
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BrandMark(size: 22),
                ),
                const SizedBox(height: 20),
              ],
              // One line: shrinks a little on a narrow phone instead of
              // wrapping (FittedBox.scaleDown never makes it bigger).
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.createAccount,
                  style: text.headlineMedium,
                  maxLines: 1,
                ),
              ),
              const SizedBox(height: 20),
              Text(l10n.iAmA, style: text.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<UserRole>(
                segments: [
                  ButtonSegment(
                    value: UserRole.coach,
                    label: Text(l10n.roleCoach),
                    icon: const Icon(Icons.sports),
                  ),
                  ButtonSegment(
                    value: UserRole.client,
                    label: Text(l10n.roleClient),
                    icon: const Icon(Icons.fitness_center),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: (s) => setState(() => _role = s.first),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: l10n.name),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.errNameEmpty : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                decoration: InputDecoration(labelText: l10n.email),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (v) => validateEmail(l10n, v),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                decoration: InputDecoration(labelText: l10n.password),
                obscureText: true,
                onFieldSubmitted: (_) => _signUp(),
                validator: (v) => validatePassword(l10n, v),
              ),
              const SizedBox(height: 24),
              BusyButton(busy: _busy, label: l10n.signUp, onPressed: _signUp),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go(loginPath),
                child: Text(l10n.haveAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
