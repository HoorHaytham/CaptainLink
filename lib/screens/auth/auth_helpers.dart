import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/theme.dart';
import '../../widgets/app_logo.dart';

/// Form checks shared by log-in and sign-up. A validator returns
/// null when the field is OK, or the error text to show under it.
String? validateEmail(AppLocalizations l10n, String? v) {
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '');
  return ok ? null : l10n.errEmailInvalid;
}

String? validatePassword(AppLocalizations l10n, String? v) =>
    (v ?? '').length >= 6 ? null : l10n.errPasswordShort;

/// Firebase answers with an error CODE (e.g. 'invalid-credential').
/// We turn the code into a friendly message in the user's language.
String authErrorText(AppLocalizations l10n, Object error) {
  if (error is! FirebaseAuthException) return l10n.authErrGeneric;
  return switch (error.code) {
    'email-already-in-use' => l10n.authErrEmailInUse,
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => l10n.authErrWrongLogin,
    'invalid-email' => l10n.errEmailInvalid,
    'weak-password' => l10n.authErrWeakPassword,
    'network-request-failed' => l10n.authErrNetwork,
    'too-many-requests' => l10n.authErrTooMany,
    _ => l10n.authErrGeneric,
  };
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// "Are you sure?" dialog. True only if the user taps [action].
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final l10n = AppLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return yes ?? false;
}

/// Filled button that shows a small spinner while [busy] is true
/// and can't be tapped twice.
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.busy,
    required this.label,
    required this.onPressed,
  });

  final bool busy;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : Text(label),
    );
  }
}

/// The log-in / sign-up layout: the form sits in the middle of the
/// screen (no big empty area at the bottom) and still scrolls when the
/// keyboard or a small phone leaves too little room. The trick:
/// a scroll view whose content is AT LEAST as tall as the screen
/// (ConstrainedBox minHeight), so the Column inside can centre itself.
class CenteredForm extends StatelessWidget {
  const CenteredForm({super.key, required this.children});

  final List<Widget> children;

  /// A tablet (shortest side 600 dp+, upright OR sideways): the brand
  /// panel beside the form. Same layout in both directions, so turning
  /// the tablet mid-sign-up changes nothing. Phones: the form alone.
  static bool _split(Size s) => s.shortestSide >= 600;

  /// True when the brand panel shows, so a screen can drop its own logo.
  static bool isSplit(BuildContext context) =>
      _split(MediaQuery.sizeOf(context));

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final form = SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight - 32),
          child: Center(
            // Not wider than 480 dp on a tablet or in landscape.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      );
      if (!_split(MediaQuery.sizeOf(context))) return form;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(child: _BrandPanel()),
          Expanded(child: form),
        ],
      );
    },
  );
}

/// The berry half of the wide log-in / sign-up screen: the logo, the
/// tagline big, and what the app does in three lines.
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    Widget point(IconData icon, String label) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withValues(alpha: 0.12),
            child: Icon(icon, color: c.progress),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: text.titleMedium?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(16, 16, 0, 16),
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(28),
      ),
      // Centred in the full height; scrolls if it ever doesn't fit.
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LogoSymbol(width: 120, plates: Colors.white, chain: c.progress),
                const SizedBox(height: 16),
                const Wordmark(size: 44, captain: Colors.white),
                const SizedBox(height: 32),
                Text(
                  l10n.welcome,
                  style: text.displaySmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 40),
                point(Icons.assignment_outlined, l10n.authPointPlan),
                point(Icons.bolt, l10n.authPointLive),
                point(Icons.auto_awesome, l10n.authPointAi),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
