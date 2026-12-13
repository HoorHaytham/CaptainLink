import 'package:flutter/material.dart';

/// The CaptainLink logo: dumbbell + chain link (coach and client linked)
/// on berry, as a rounded square like the phone icon. Same picture in
/// light and dark mode, since it brings its own background.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.22),
    child: Image.asset(
      'assets/logo/app_icon.png',
      width: size,
      height: size,
      // A label for screen readers (TalkBack).
      semanticLabel: 'CaptainLink',
    ),
  );
}
