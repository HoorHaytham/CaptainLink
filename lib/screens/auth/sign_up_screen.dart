import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/redirect.dart';
import '../../models/user_role.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/photo_picker.dart';
import '../../widgets/user_avatar.dart';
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
  Uint8List? _photo; // picked but not uploaded yet (uploaded on sign up)
  bool _busy = false;

  Future<void> _pickPhoto() async {
    final bytes = await pickProfilePhoto(context);
    if (bytes != null) setState(() => _photo = bytes);
  }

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
        photo: _photo,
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
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 24),
              Row(
                children: [
                  const AppLogo(size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(l10n.createAccount, style: text.headlineMedium),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _pickPhoto,
                      child: UserAvatar(
                        name: _name.text,
                        localBytes: _photo,
                        radius: 44,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: Text(
                        _photo == null ? l10n.addPhoto : l10n.changePhoto,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 24),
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
