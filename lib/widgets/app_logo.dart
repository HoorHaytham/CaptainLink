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

/// The logo's symbol (dumbbell whose bar is a chain link), drawn in code
/// from the same shapes as the SVG, so it is sharp at any size and can
/// take any colour (all lime on the berry splash).
class LogoSymbol extends StatelessWidget {
  const LogoSymbol({
    super.key,
    this.width = 120,
    required this.plates,
    required this.chain,
  });

  final double width;
  final Color plates; // weights and bar ends
  final Color chain; // the two links + the middle bar

  @override
  Widget build(BuildContext context) => CustomPaint(
    // The SVG is 202 × 100 units: keep that shape.
    size: Size(width, width * 100 / 202),
    painter: _SymbolPainter(plates, chain),
  );
}

class _SymbolPainter extends CustomPainter {
  _SymbolPainter(this.plates, this.chain);

  final Color plates;
  final Color chain;

  @override
  void paint(Canvas canvas, Size size) {
    // Work in SVG units (202 × 100); scale them to the widget's size.
    canvas.scale(size.width / 202);
    RRect r(double x, double y, double w, double h, double rad) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(rad),
        );

    // 1) The two chain links: outlined rounded rectangles...
    canvas.saveLayer(const Rect.fromLTWH(0, 0, 202, 100), Paint());
    final link = Paint()
      ..color = chain
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas
      ..drawRRect(r(59, 38, 34, 24, 12), link)
      ..drawRRect(r(109, 38, 34, 24, 12), link);
    // ...with gaps cut where the bar passes through them (the SVG's
    // mask). BlendMode.clear erases pixels inside this layer only.
    final cut = Paint()..blendMode = BlendMode.clear;
    canvas
      ..drawRect(const Rect.fromLTWH(46, 41, 27, 18), cut)
      ..drawRect(const Rect.fromLTWH(128, 41, 27, 18), cut)
      ..drawRRect(r(74, 41, 54, 18, 9), cut)
      ..restore();

    // 2) Bar pieces and the middle link.
    final p = Paint()..color = plates;
    canvas
      ..drawRect(const Rect.fromLTWH(50, 45, 19, 10), p)
      ..drawRect(const Rect.fromLTWH(132, 45, 19, 10), p)
      ..drawRRect(r(78, 45, 46, 10, 5), Paint()..color = chain);

    // 3) Weights, mirrored left and right: (x, y, w, h, radius).
    const left = [
      (0.0, 43.0, 6.0, 14.0, 3.0),
      (6.0, 0.0, 19.0, 100.0, 5.0),
      (28.0, 13.0, 15.0, 74.0, 4.0),
      (45.0, 30.0, 6.0, 40.0, 2.0),
    ];
    for (final (x, y, w, h, rad) in left) {
      canvas
        ..drawRRect(r(x, y, w, h, rad), p)
        ..drawRRect(r(202 - x - w, y, w, h, rad), p);
    }
  }

  @override
  bool shouldRepaint(_SymbolPainter old) =>
      old.plates != plates || old.chain != chain;
}

/// "CaptainLink" in the logo's colours: "Captain" + "Link" in lime.
/// The brand name stays Latin and left-to-right in both languages.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 40, required this.captain});

  final double size;
  final Color captain; // berry on light, white on berry/dark

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: 'Captain',
          style: TextStyle(color: captain),
        ),
        const TextSpan(
          text: 'Link',
          style: TextStyle(color: Color(0xFFB5D043)),
        ),
      ],
      style: TextStyle(
        fontFamily: 'Syne',
        fontSize: size,
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation.weight(700)],
        letterSpacing: -0.5,
        height: 1.1,
      ),
    ),
    textDirection: TextDirection.ltr,
  );
}

/// Symbol and name side by side (log-in screen), coloured for the
/// current theme: berry + lime on light, white + lime on dark.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 34});

  final double size; // the name's font size; the symbol follows it

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final main = dark ? Colors.white : Theme.of(context).colorScheme.primary;
    return Directionality(
      textDirection: TextDirection.ltr, // same order in Arabic
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LogoSymbol(
            width: size * 1.9,
            plates: main,
            chain: const Color(0xFFB5D043),
          ),
          SizedBox(width: size * 0.35),
          Flexible(
            child: Wordmark(size: size, captain: main),
          ),
        ],
      ),
    );
  }
}
