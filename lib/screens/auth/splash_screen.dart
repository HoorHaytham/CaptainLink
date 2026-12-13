import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_logo.dart';

const _berry = Color(0xFF7A1042);
const _lime = Color(0xFFB5D043);

/// Shown while we find out who is signed in and their role: berry
/// background, the lime logo and name, a small loading bar and a line
/// about training at the bottom. The logo rises and fades in; leaving
/// is a fade too (router.dart), so the app appears smoothly.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // One controller drives the whole entrance (0 → 1 in 900 ms). Each
  // part uses its own slice of it (Interval), so they come in one by one.
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  // A different line each launch, chosen once (not on every rebuild).
  final _quote = Random().nextInt(5);

  // Escape hatch: if the profile never loads (no signal, deleted
  // account), "Sign out" appears after a while.
  bool _slow = false;
  late final _slowTimer = Timer(
    const Duration(seconds: 8),
    () => setState(() => _slow = true),
  );

  @override
  void initState() {
    super.initState();
    _slowTimer; // start it (late fields start when first read)
  }

  @override
  void dispose() {
    _slowTimer.cancel();
    _intro.dispose();
    super.dispose();
  }

  Animation<double> _part(double from, double to) => CurvedAnimation(
    parent: _intro,
    curve: Interval(from, to, curve: Curves.easeOutCubic),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final quotes = [
      l10n.splashQuote1,
      l10n.splashQuote2,
      l10n.splashQuote3,
      l10n.splashQuote4,
      l10n.splashQuote5,
    ];
    final logo = _part(0, 0.6);
    final rest = _part(0.4, 1);

    // Light status bar icons on the dark berry background.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _berry,
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 5),
              // Logo + name: fade in while rising 24 px into place.
              FadeTransition(
                opacity: logo,
                child: AnimatedBuilder(
                  animation: logo,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, 24 * (1 - logo.value)),
                    child: child,
                  ),
                  child: Column(
                    children: [
                      const LogoSymbol(width: 96, plates: _lime, chain: _lime),
                      const SizedBox(height: 16),
                      // The brand name is Latin in both languages.
                      const Wordmark(captain: Colors.white),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Loading bar: thin, rounded, lime on a faint track.
              FadeTransition(
                opacity: rest,
                child: SizedBox(
                  width: 120,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      color: _lime,
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      semanticsLabel: l10n.loadingAccount,
                    ),
                  ),
                ),
              ),
              const Spacer(flex: 6),
              AnimatedOpacity(
                opacity: _slow ? 1 : 0,
                duration: const Duration(milliseconds: 400),
                child: TextButton(
                  onPressed: _slow
                      ? () => context.read<AuthService>().signOut()
                      : null,
                  style: TextButton.styleFrom(foregroundColor: Colors.white70),
                  child: Text(l10n.signOut),
                ),
              ),
              FadeTransition(
                opacity: rest,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 8, 32, 28),
                  child: Text(
                    quotes[_quote],
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
