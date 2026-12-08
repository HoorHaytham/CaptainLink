import 'package:flutter/material.dart';

import '../app/theme.dart';

/// A tiny line chart of an exercise's trend (no chart package needed).
///
/// CustomPaint gives us a canvas; our CustomPainter draws on it with
/// lines and circles. [shouldRepaint] tells Flutter to redraw only when
/// the numbers actually change.
class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.values, this.height = 40});

  final List<double> values;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparkPainter(
          values,
          line: Theme.of(context).colorScheme.primary,
          dot: c.progress,
        ),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, {required this.line, required this.dot});

  final List<double> values;
  final Color line;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final lo = values.reduce((a, b) => a < b ? a : b);
    final hi = values.reduce((a, b) => a > b ? a : b);
    final span = hi - lo == 0 ? 1 : hi - lo; // flat line: avoid ÷ 0
    const pad = 5.0;

    // Value → point: x spreads the workouts evenly, y = higher is better.
    Offset at(int i) => Offset(
      values.length == 1
          ? size.width / 2
          : pad + i * (size.width - 2 * pad) / (values.length - 1),
      size.height - pad - (values[i] - lo) / span * (size.height - 2 * pad),
    );

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    // The latest value gets a lime dot.
    canvas.drawCircle(at(values.length - 1), 4.5, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.values != values || old.line != line;
}
