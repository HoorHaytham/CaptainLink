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
/// Picture links that failed to load: the open dataset is missing about
/// 1 in 7 of its GIFs (the server answers 404). Saved on the phone (see
/// main.dart), so next time those exercises show without an image area
/// straight away.
final missingImages = ValueNotifier<Set<String>>({});

/// True when this exercise has a picture that is known to work (or not
/// tried yet): the coach's photo or a library GIF.
bool hasImage(Exercise e) => shownImage(e) != null;

/// The first picture of this exercise that isn't known to be broken
/// (photo, else GIF, else YouTube thumbnail), or null.
String? shownImage(Exercise e) =>
    e.imageUrls.where((u) => !missingImages.value.contains(u)).firstOrNull;

class ExerciseGif extends StatelessWidget {
  const ExerciseGif(this.exercise, {super.key, this.animate = true});

  final Exercise exercise;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final url = shownImage(exercise);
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
          // Missing (404) or no signal: remember a missing picture so the
          // tile drops its image area. Done after this frame: listeners
          // rebuild, and a rebuild can't start in the middle of a build.
          errorBuilder: (_, error, _) {
            if (error is NetworkImageLoadException && error.statusCode == 404) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => missingImages.value = {...missingImages.value, url},
              );
            }
            return Center(
              child: Icon(Icons.fitness_center, size: 32, color: c.onSoft),
            );
          },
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
        // Rebuilt when a picture turns out to be missing: the tile then
        // shows only its text, bigger, instead of an empty image box.
        child: ValueListenableBuilder<Set<String>>(
          valueListenable: missingImages,
          builder: (context, _, _) => hasImage(exercise)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: ExerciseGif(exercise, animate: false)),
                    _label(text, c, sub, 2),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [_label(text, c, sub, 5, big: true)],
                ),
        ),
      ),
    );
  }

  Widget _label(
    TextTheme text,
    AppColors c,
    String sub,
    int lines, {
    bool big = false,
  }) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exercise.name,
          maxLines: lines,
          overflow: TextOverflow.ellipsis,
          style: big ? text.titleMedium : text.titleSmall,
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
  );
}
