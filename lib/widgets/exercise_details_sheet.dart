import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';
import '../models/coach_edit.dart';
import '../models/exercise.dart';
import '../models/plan.dart';
import '../providers/library_provider.dart';
import 'exercise_tile.dart';
import 'exercise_terms.dart';

/// Bottom sheet with the big GIF, muscles, equipment and the steps.
/// [onDelete] is given only for the coach's own custom exercises.
/// [onPick] (plan builder) adds an "Add to day" button.
/// [plan] = opened from a plan: its "How to do it" uses the coach's own
/// steps when there are some, and [forClient] respects the coach's
/// show/hide switch (#34).
Future<void> showExerciseDetails(
  BuildContext context,
  Exercise e, {
  Future<void> Function()? onDelete,
  void Function(Exercise)? onPick,
  void Function(Exercise)? onEdit,
  PlanExercise? plan,
  bool forClient = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true, // above the floating nav bar
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => ConstrainedBox(
      // At most 85% of the screen; the rest scrolls inside.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
      ),
      child: _needsFetch(e)
          // A plan only keeps the id + name: fetch the rest once.
          ? FutureBuilder<Exercise>(
              future: ctx.read<LibraryProvider>().details(e.id),
              // The fetched details + the coach's photo/steps we had.
              builder: (_, snap) => _Details(
                snap.data?.withEdit(_coachPart(e)) ?? e,
                onDelete: onDelete,
                onPick: onPick,
                onEdit: onEdit,
                plan: plan,
                forClient: forClient,
                loading: snap.connectionState == ConnectionState.waiting,
              ),
            )
          : _Details(
              e,
              onDelete: onDelete,
              onPick: onPick,
              onEdit: onEdit,
              plan: plan,
              forClient: forClient,
            ),
    ),
  );
}

CoachEdit? _coachPart(Exercise e) => e.photoUrl == null && e.coachSteps == null
    ? null
    : CoachEdit(exerciseId: e.id, photoUrl: e.photoUrl, steps: e.coachSteps);

bool _needsFetch(Exercise e) =>
    !e.custom && e.id.isNotEmpty && e.instructions.isEmpty;

class _Details extends StatelessWidget {
  const _Details(
    this.e, {
    this.onDelete,
    this.onPick,
    this.onEdit,
    this.plan,
    this.forClient = false,
    this.loading = false,
  });

  final Exercise e;
  final Future<void> Function()? onDelete;
  final void Function(Exercise)? onPick;
  final void Function(Exercise)? onEdit;
  final PlanExercise? plan;
  final bool forClient;
  final bool loading;

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final nav = Navigator.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteExerciseTitle(e.name)),
        content: Text(l10n.deleteExerciseBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await onDelete!();
    nav.pop(); // close the sheet
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    Widget chips(String title, List<String> values) => values.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final v in values)
                      Chip(label: Text(exerciseTerm(context, v))),
                  ],
                ),
              ],
            ),
          );

    // From a plan: that plan's copy of the video; from the library: mine.
    final youtube = plan?.youtube ?? e.youtube;
    final video = plan?.videoUrl ?? e.videoUrl;

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
      children: [
        // Edit (coach, from the Library): a pencil in the top corner
        // (top left in English, top right in Arabic: "start" follows
        // the reading direction). Opens the full editor.
        if (onEdit != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: IconButton.filledTonal(
                tooltip: l10n.editExercise,
                onPressed: () {
                  Navigator.pop(context);
                  onEdit!(e);
                },
                icon: const Icon(Icons.edit_outlined),
              ),
            ),
          ),
        // No picture (missing GIF, custom without a photo): no image box.
        ValueListenableBuilder<Set<String>>(
          valueListenable: missingImages,
          builder: (context, _, _) => hasImage(e)
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(height: 260, child: ExerciseGif(e)),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        // One line: a long name shrinks a little instead of wrapping
        // (the sheet's heading, so it stays readable in full).
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(e.name, style: text.headlineSmall, maxLines: 1),
        ),
        if (onPick != null) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context); // close the sheet first
              onPick!(e);
            },
            icon: const Icon(Icons.add),
            label: Text(l10n.addToDay),
          ),
        ],
        chips(l10n.bodyPart, e.bodyParts),
        chips(l10n.targetMuscles, e.targetMuscles),
        chips(l10n.equipment, e.equipments),
        if (youtube != null || video != null)
          _VideoCard(youtube: youtube, video: video),
        if (e.note.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(e.note, style: text.bodyLarge),
        ],
        if (loading)
          const Padding(
            padding: EdgeInsets.only(top: 20),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          _HowToDoIt(exercise: e, plan: plan, forClient: forClient),
        if (onDelete != null) ...[
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _confirmDelete(context),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.delete),
            ),
          ),
        ],
      ],
    );
  }
}

/// "How to do it" as a collapsed section (rehearsal #34). From a plan,
/// the coach's own steps win over the library's; without them the
/// library steps show, marked "English" when the app is in Arabic.
/// A client never sees it when the coach switched it off.
class _HowToDoIt extends StatelessWidget {
  const _HowToDoIt({required this.exercise, this.plan, this.forClient = false});

  final Exercise exercise;
  final PlanExercise? plan;
  final bool forClient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final p = plan;
    final hidden = p != null && !p.showSteps;
    if (hidden && forClient) return const SizedBox.shrink();
    // From a plan: that plan's steps. From the library: my default steps.
    final coach =
        p?.coachSteps ??
        [
          for (final l in (exercise.coachSteps ?? '').split('\n'))
            if (l.trim().isNotEmpty) l.trim(),
        ];
    final steps = coach.isNotEmpty ? coach : exercise.steps;
    if (steps.isEmpty) return const SizedBox.shrink();
    final english =
        coach.isEmpty && Localizations.localeOf(context).languageCode == 'ar';
    final tags = [
      if (english) l10n.stepsEnglish,
      if (hidden) l10n.stepsHidden,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            l10n.howToDoIt,
            style: text.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: tags.isEmpty
              ? null
              : Text(tags, style: text.labelSmall?.copyWith(color: c.muted)),
          childrenPadding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
          children: [
            for (final (i, s) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${i + 1}.',
                        style: text.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      // Library steps are English even in an Arabic app:
                      // keep them left to right so they read normally.
                      child: Text(
                        s,
                        style: text.bodyMedium,
                        textDirection: coach.isEmpty ? TextDirection.ltr : null,
                      ),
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

/// The coach's video (decided Dec 14): a card with YouTube's still
/// frame (when it's a YouTube link) and a play button. Opens in the
/// phone's YouTube app / video player (url_launcher), which plays
/// better than anything we'd build in a day. Both can be there.
class _VideoCard extends StatelessWidget {
  const _VideoCard({this.youtube, this.video});

  final String? youtube;
  final String? video;

  Future<void> _open(BuildContext context, String url) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) {
      messenger?.showSnackBar(SnackBar(content: Text(l10n.cantOpenLink)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final thumb = youtubeThumb(youtube);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (thumb != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => _open(context, youtube!),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        thumb,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: Colors.black12),
                      ),
                      const Center(
                        child: Icon(
                          Icons.play_circle_fill,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (video != null) ...[
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () => _open(context, video!),
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.watchVideo),
            ),
          ],
          if (youtube != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _open(context, youtube!),
              icon: const Icon(Icons.open_in_new),
              label: Text(thumb != null ? l10n.openVideoLink : l10n.openLink),
            ),
          ],
        ],
      ),
    );
  }
}
