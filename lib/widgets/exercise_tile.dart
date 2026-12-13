import 'package:flutter/material.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';
import '../models/exercise.dart';
import 'exercise_terms.dart';

/// The exercise's GIF on a white box (the GIFs have white backgrounds,
/// so the box stays white in dark mode too). Custom exercises have no
/// GIF and show an icon instead.
///
/// [animate] false = a still picture (the GIF's first frame). The grid
/// uses that, so the library is calm and light; the GIF only moves once
/// the coach opens the exercise.
class ExerciseGif extends StatelessWidget {
  const ExerciseGif(this.exercise, {super.key, this.animate = true});

  final Exercise exercise;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final url = exercise.gifUrl;
    if (url == null) {
      return ColoredBox(
        color: c.soft,
        child: Center(
          child: Icon(Icons.fitness_center, size: 40, color: c.onSoft),
        ),
      );
    }
    return ColoredBox(
      color: Colors.white,
      // TickerMode switches animations off for everything below it. An
      // animated image then shows its first frame and stops (Flutter's
      // Image widget checks TickerMode itself).
      child: TickerMode(
        enabled: animate,
        // Image.network (L5) downloads the GIF. Flutter keeps recent
        // images in memory, so scrolling back doesn't re-download.
        child: Image.network(
          url,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          // While downloading: a small spinner instead of an empty box.
          loadingBuilder: (context, child, progress) => progress == null
              ? child
              : const Center(
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
          // No signal: an icon instead of a red error box.
          errorBuilder: (_, _, _) =>
              const Center(child: Icon(Icons.image_not_supported_outlined)),
        ),
      ),
    );
  }
}

/// One square tile in the library grid: GIF, name, body part.
class ExerciseTile extends StatelessWidget {
  const ExerciseTile({super.key, required this.exercise, required this.onTap});

  final Exercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final text = Theme.of(context).textTheme;
    final sub = [
      if (exercise.custom) AppLocalizations.of(context).customTag,
      for (final b in exercise.bodyParts) exerciseTerm(context, b),
    ].join(' · ');
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ExerciseGif(exercise, animate: false)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                  if (sub.isNotEmpty)
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: c.muted),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
