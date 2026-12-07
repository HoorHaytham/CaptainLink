import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Weekly goal ring: "2/3" in the middle, lime ring that fills up.
/// TweenAnimationBuilder animates from the old value to the new one,
/// so when a workout is logged on the other phone the ring fills live.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.done,
    required this.target,
    this.size = 48,
  });

  final int done;
  final int target;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final value = target == 0 ? 0.0 : (done / target).clamp(0.0, 1.0);
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: v,
                strokeWidth: size / 9,
                strokeCap: StrokeCap.round,
                color: c.progress,
                backgroundColor: c.border,
              ),
            ),
            Text(
              '$done/$target',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}
