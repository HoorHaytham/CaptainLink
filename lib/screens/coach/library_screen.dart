import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../widgets/tour.dart';
import '../../app/theme.dart';
import '../../models/coach_edit.dart';
import '../../models/exercise.dart';
import '../../models/saved_workout.dart';
import '../../models/text_case.dart';
import '../../services/saved_workout_service.dart';
import 'exercise_editor.dart';
import '../../widgets/format.dart';
import '../../widgets/text_prompt.dart';
import '../../providers/library_provider.dart';
import '../../widgets/adaptive_shell.dart';
import '../../providers/session_provider.dart';
import '../../services/coach_edit_service.dart';
import '../../services/custom_exercise_service.dart';
import '../../widgets/exercise_details_sheet.dart';
import '../../widgets/exercise_tile.dart';
import '../../widgets/states.dart';
import '../../widgets/exercise_terms.dart';

enum _Source { library, saved }

/// Coach's Library tab (SPEC §5): the public GIF library from the REST
/// API, plus the coach's own custom exercises.
///
/// With [onPick] it becomes the plan builder's exercise picker: same
/// screen, and each exercise sheet gets an "Add to day" button.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.onPick});

  final void Function(Exercise)? onPick;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  _Source _source = _Source.library;
  final _scroll = ScrollController();
  late final _search = TextEditingController(
    text: context.read<LibraryProvider>().query,
  );
  Stream<List<Exercise>>? _mine;
  Stream<Map<String, CoachEdit>>? _edits; // my photos + steps
  String? _mineFor; // uid the stream was made for

  @override
  void initState() {
    super.initState();
    // "Infinite scroll": near the bottom of the grid, ask for 25 more.
    _scroll.addListener(() {
      final p = _scroll.position;
      if (_source == _Source.library && p.pixels > p.maxScrollExtent - 600) {
        context.read<LibraryProvider>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  /// New exercise = the same full editor as Edit, starting empty.
  Future<void> _addCustom(String uid) async {
    await showExerciseEditor(context, coachId: uid);
    if (mounted) setState(() => _source = _Source.library);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final me = context.watch<SessionProvider>().user;
    if (me == null) return const SizedBox.shrink();
    if (_mineFor != me.uid) {
      _mineFor = me.uid;
      _mine = context.read<CustomExerciseService>().watch(me.uid);
      _edits = context.read<CoachEditService>().watch(me.uid);
    }

    return Scaffold(
      // "New exercise" belongs to the exercises, not to Saved workouts.
      floatingActionButton: _source == _Source.saved
          ? null
          : Padding(
              padding: EdgeInsets.only(bottom: AdaptiveShell.barSpace(context)),
              child: FloatingActionButton.extended(
                key: TourKeys.libraryNew,
                onPressed: () => _addCustom(me.uid),
                icon: const Icon(Icons.add),
                label: Text(l10n.newExercise),
              ),
            ),
      body: SafeArea(
        // CustomScrollView = one scroll area made of "slivers": the
        // header parts and the grid scroll together as one page.
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 0),
              sliver: SliverList.list(
                children: [
                  Text(
                    widget.onPick == null ? l10n.tabLibrary : l10n.addExercise,
                    style: text.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  // Picking for a plan = single exercises only: no tabs.
                  if (widget.onPick == null)
                    SegmentedButton<_Source>(
                      key: TourKeys.librarySaved,
                      segments: [
                        ButtonSegment(
                          value: _Source.library,
                          label: Text(l10n.libraryBrowse),
                        ),
                        // Saved workouts and stretch sets (#18). Not while
                        // picking: the picker adds single exercises.
                        if (widget.onPick == null)
                          ButtonSegment(
                            value: _Source.saved,
                            label: Text(l10n.librarySaved),
                          ),
                      ],
                      showSelectedIcon: false,
                      selected: {_source},
                      onSelectionChanged: (s) =>
                          setState(() => _source = s.first),
                    ),
                  if (_source == _Source.library) ...[
                    const SizedBox(height: 12),
                    TextField(
                      key: TourKeys.librarySearch,
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.searchExercises,
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onChanged: context.read<LibraryProvider>().search,
                    ),
                    const SizedBox(height: 8),
                    const _BodyPartChips(),
                  ],
                  const SizedBox(height: 12),
                ],
              ),
            ),
            if (_source == _Source.library)
              _LibraryGrid(
                mine: _mine!,
                edits: _edits!,
                coachId: me.uid,
                onPick: widget.onPick,
              )
            else
              _SavedList(coachId: me.uid),
            // Room for the floating nav bar + FAB.
            const SliverToBoxAdapter(child: SizedBox(height: 180)),
          ],
        ),
      ),
    );
  }
}

/// "All · chest · back · …" filter. Names stay English like the library.
class _BodyPartChips extends StatelessWidget {
  const _BodyPartChips();

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final bp in [null, ...bodyPartNames])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(
                  bp == null ? l10n.filterAll : exerciseTerm(context, bp),
                ),
                selected: lib.bodyPart == bp,
                onSelected: (_) => lib.setBodyPart(bp),
              ),
            ),
        ],
      ),
    );
  }
}

/// Grid tiles at most 220 px wide: 2 columns on a phone, more on a
/// tablet, without us counting columns ourselves.
const _gridShape = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  mainAxisSpacing: 12,
  crossAxisSpacing: 12,
  childAspectRatio: 0.78,
);

/// One grid for everything (Hoor's call, Dec 13): the coach's own
/// exercises first, filtered by the same search and body part chips,
/// then the public library. Own ones carry the small "Custom" tag and
/// can be deleted from their sheet.
class _LibraryGrid extends StatelessWidget {
  const _LibraryGrid({
    required this.mine,
    required this.edits,
    required this.coachId,
    this.onPick,
  });

  final Stream<List<Exercise>> mine;
  final Stream<Map<String, CoachEdit>> edits;
  final String coachId;
  final void Function(Exercise)? onPick;

  /// The exercise sheet. Its pencil opens the editor; after Save the
  /// sheet opens again with the saved changes (not back to the grid).
  /// Close the editor without saving = back to the grid as before.
  void _open(
    BuildContext context,
    Exercise e,
    Map<String, Exercise> raw,
    Map<String, CoachEdit> edits,
    CustomExerciseService service,
  ) {
    showExerciseDetails(
      context,
      e,
      // Own exercises can be deleted, but not while picking.
      onDelete: e.custom && onPick == null
          ? () => service.delete(coachId, e.id)
          : null,
      onPick: onPick,
      onEdit: (x) async {
        final saved = await showExerciseEditor(
          context,
          coachId: coachId,
          exercise: raw[x.id] ?? x,
          edit: edits[x.id],
        );
        if (saved == null || !context.mounted) return;
        // Editing again must start from what was just saved: my latest
        // edit, and for my own exercise its new name/body part/note.
        final latest = await context
            .read<CoachEditService>()
            .watch(coachId)
            .first;
        if (!context.mounted) return;
        final base = saved.custom ? saved : raw[x.id] ?? x;
        _open(context, saved, {...raw, x.id: base}, latest, service);
      },
    );
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Exercise>>(
    stream: mine,
    // Own exercises failing to load must not hide the library.
    builder: (context, snap) => StreamBuilder<Map<String, CoachEdit>>(
      stream: edits,
      builder: (context, ed) =>
          _grid(context, snap.data ?? const [], ed.data ?? const {}),
    ),
  );

  Widget _grid(
    BuildContext context,
    List<Exercise> own,
    Map<String, CoachEdit> edits,
  ) {
    final l10n = AppLocalizations.of(context);
    final lib = context.watch<LibraryProvider>();
    // Own exercises may be named in Arabic: match loosely (see searchKey).
    final q = searchKey(lib.query);
    final bp = lib.bodyPart;
    final service = context.read<CustomExerciseService>();
    // Every exercise with my photo/steps on top (withEdit).
    final apiIds = {for (final e in lib.items) e.id};
    // The plain item (without my edit) by id: the editor needs it to
    // tell "renamed" from "the library's own name".
    final raw = <String, Exercise>{
      for (final e in own) e.id: e,
      for (final e in lib.items) e.id: e,
    };
    final items = [
      for (final e in own)
        if (searchKey(e.withEdit(edits[e.id]).name).contains(q) &&
            (bp == null || e.bodyParts.contains(bp)))
          e.withEdit(edits[e.id]),
      // Library exercises I renamed (maybe in Arabic): the API searches
      // its own English names, so find mine here too.
      if (q.isNotEmpty && bp == null)
        for (final ed in edits.values)
          if (ed.name != null &&
              !apiIds.contains(ed.exerciseId) &&
              !raw.containsKey(ed.exerciseId) &&
              searchKey(ed.name!).contains(q))
            Exercise(id: ed.exerciseId, name: ed.name!).withEdit(ed),
      for (final e in lib.items) e.withEdit(edits[e.id]),
    ];

    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: lib.loading
            ? const LoadingState()
            : EmptyState(
                icon: lib.offline ? Icons.cloud_off_outlined : Icons.search_off,
                message: lib.offline
                    ? l10n.libraryLoadFailed
                    : l10n.noExercisesFound,
                action: lib.offline
                    ? OutlinedButton.icon(
                        onPressed: lib.refresh,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.retry),
                      )
                    : null,
              ),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        if (lib.offline)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: _OfflineBanner(onRetry: lib.refresh),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          // SliverGrid.builder only builds the tiles on screen, so 500
          // loaded exercises don't mean 500 GIFs playing at once.
          sliver: SliverGrid.builder(
            gridDelegate: _gridShape,
            itemCount: items.length,
            itemBuilder: (context, i) => ExerciseTile(
              // The first tile is the tour's example exercise.
              key: i == 0 && onPick == null ? TourKeys.libraryGrid : null,
              exercise: items[i],
              onTap: () => _open(context, items[i], raw, edits, service),
            ),
          ),
        ),
        if (lib.loadingMore || (lib.loading && items.isNotEmpty))
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}

/// The coach's saved workout days, warm-ups and cool-downs (#15, #18),
/// grouped by kind. Open one to see what's in it; ⋮ renames or deletes.
/// Plans that used one keep their own copy.
class _SavedList extends StatefulWidget {
  const _SavedList({required this.coachId});

  final String coachId;

  @override
  State<_SavedList> createState() => _SavedListState();
}

class _SavedListState extends State<_SavedList> {
  late final Stream<List<SavedWorkout>> _all = context
      .read<SavedWorkoutService>()
      .watch(widget.coachId);

  Future<void> _menu(String action, SavedWorkout w) async {
    final l10n = AppLocalizations.of(context);
    final service = context.read<SavedWorkoutService>();
    if (action == 'rename') {
      final name = await showTextPrompt(
        context,
        title: l10n.editName,
        label: l10n.name,
        initial: w.name,
        maxLength: 60,
      );
      if (name != null) await service.rename(widget.coachId, w.id, name);
      return;
    }
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteExerciseTitle(w.name)),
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
    if (yes == true) await service.delete(widget.coachId, w.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return StreamBuilder<List<SavedWorkout>>(
      stream: _all,
      builder: (context, snap) {
        final state = snapshotState(snap);
        if (state != null) return SliverToBoxAdapter(child: state);
        final all = snap.data!;
        if (all.isEmpty) {
          return SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.bookmark_outline,
              message: l10n.noSavedYet,
            ),
          );
        }
        final groups = {
          l10n.savedDays: WorkoutKind.day,
          l10n.savedWarmups: WorkoutKind.warmup,
          l10n.savedCooldowns: WorkoutKind.cooldown,
        };
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.list(
            children: [
              for (final MapEntry(key: title, value: kind) in groups.entries)
                if (all.any((w) => w.kind == kind)) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: Text(title, style: text.titleMedium),
                  ),
                  for (final w in all.where((w) => w.kind == kind))
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        shape: const Border(),
                        collapsedShape: const Border(),
                        title: Text(w.name),
                        subtitle: Text(l10n.exercisesCount(w.exercises.length)),
                        trailing: PopupMenuButton<String>(
                          onSelected: (a) => _menu(a, w),
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'rename',
                              child: Text(l10n.editName),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(l10n.delete),
                            ),
                          ],
                        ),
                        childrenPadding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          0,
                          16,
                          12,
                        ),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (w.warmup.isNotEmpty)
                            Text(
                              '${l10n.warmupShort}: '
                              '${w.warmup.map((e) => e.name).join(listSeparator(context))}',
                              style: text.bodySmall,
                            ),
                          for (final e in w.exercises)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${e.name} · ${setsTimesTarget(context, e)}',
                              ),
                            ),
                          if (w.cooldown.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${l10n.cooldownShort}: '
                                '${w.cooldown.map((e) => e.name).join(listSeparator(context))}',
                                style: text.bodySmall,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final l10n = AppLocalizations.of(context);
    return Card(
      color: c.soft,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(Icons.cloud_off, color: c.onSoft),
        title: Text(l10n.libraryOffline, style: TextStyle(color: c.onSoft)),
        trailing: TextButton(onPressed: onRetry, child: Text(l10n.retry)),
      ),
    );
  }
}
