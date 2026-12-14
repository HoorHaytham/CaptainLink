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
/// background, the logo (white weights, lime chain) and name, a small
/// loading bar and a line about training that changes every 3 s. The
/// logo rises and fades in; leaving is a fade too (router.dart).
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
  );

  // A random line to start with, then the next one every 3 s.
  int _quote = Random().nextInt(5);
  Timer? _quoteTimer;

  // Escape hatch: signed in, but the profile never arrives (deleted
  // account, no signal). Then, after 8 s, explain it and offer Sign out
  // instead of leaving the user stuck here. A normal start never sees it.
  bool _slow = false;
  Timer? _slowTimer;

  @override
  void initState() {
    super.initState();
    _intro.forward();
    _quoteTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => setState(() => _quote = (_quote + 1) % 5),
    );
    _slowTimer = Timer(
      const Duration(seconds: 8),
      () => setState(() => _slow = true),
    );
  }

  @override
  void dispose() {
    _quoteTimer?.cancel();
    _slowTimer?.cancel();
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
    final text = Theme.of(context).textTheme;
    final quotes = [
      l10n.splashQuote1,
      l10n.splashQuote2,
      l10n.splashQuote3,
      l10n.splashQuote4,
      l10n.splashQuote5,
    ];
    final logo = _part(0, 0.6);
    final rest = _part(0.4, 1);
    final faint = Colors.white.withValues(alpha: 0.85);

    // Light status bar icons on the dark berry background.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _berry,
        body: SafeArea(
          // A Column is only as wide as its widest child, and the page
          // puts it at the start edge. Full width = everything centred.
          child: SizedBox(
            width: double.infinity,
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
                    child: const Column(
                      children: [
                        LogoSymbol(
                          width: 110,
                          plates: Colors.white,
                          chain: _lime,
                        ),
                        SizedBox(height: 16),
                        Wordmark(captain: Colors.white),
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
                if (_slow) ...[
                  Text(
                    l10n.accountNotLoading,
                    style: text.bodySmall?.copyWith(color: faint),
                  ),
                  TextButton(
                    onPressed: () => context.read<AuthService>().signOut(),
                    style: TextButton.styleFrom(foregroundColor: _lime),
                    child: Text(l10n.signOut),
                  ),
                ],
                FadeTransition(
                  opacity: rest,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(32, 8, 32, 28),
                    // AnimatedSwitcher cross-fades when the line changes
                    // (the key tells it this is a new child).
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: Text(
                        quotes[_quote],
                        key: ValueKey(_quote),
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(color: faint),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
