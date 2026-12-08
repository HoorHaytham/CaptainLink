import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/theme.dart';
import '../../models/exercise.dart';
import '../../providers/library_provider.dart';
import '../../providers/session_provider.dart';
import '../../services/custom_exercise_service.dart';
import '../../widgets/exercise_details_sheet.dart';
import '../../widgets/exercise_tile.dart';
import '../auth/auth_helpers.dart';

enum _Source { library, mine }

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

  Future<void> _addCustom(String uid) async {
    final e = await showDialog<Exercise>(
      context: context,
      builder: (_) => const _NewExerciseDialog(),
    );
    if (e == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<CustomExerciseService>().add(uid, e);
      setState(() => _source = _Source.mine);
    } catch (_) {
      if (mounted) showSnack(context, l10n.authErrGeneric);
    }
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
    }

    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 88), // above the nav bar
        child: FloatingActionButton.extended(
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
                  SegmentedButton<_Source>(
                    segments: [
                      ButtonSegment(
                        value: _Source.library,
                        label: Text(l10n.libraryBrowse),
                        icon: const Icon(Icons.public),
                      ),
                      ButtonSegment(
                        value: _Source.mine,
                        label: Text(l10n.libraryMine),
                        icon: const Icon(Icons.person_outline),
                      ),
                    ],
                    selected: {_source},
                    onSelectionChanged: (s) =>
                        setState(() => _source = s.first),
                  ),
                  if (_source == _Source.library) ...[
                    const SizedBox(height: 12),
                    TextField(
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
              _LibraryGrid(onPick: widget.onPick)
            else
              _MineGrid(stream: _mine!, coachId: me.uid, onPick: widget.onPick),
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
                label: Text(bp ?? l10n.filterAll),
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

class _LibraryGrid extends StatelessWidget {
  const _LibraryGrid({this.onPick});

  final void Function(Exercise)? onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lib = context.watch<LibraryProvider>();
    final items = lib.items;

    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: lib.loading
              ? const Center(child: CircularProgressIndicator())
              : _Message(
                  lib.offline ? l10n.libraryLoadFailed : l10n.noExercisesFound,
                  onRetry: lib.offline ? lib.refresh : null,
                ),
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
              exercise: items[i],
              onTap: () =>
                  showExerciseDetails(context, items[i], onPick: onPick),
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

class _MineGrid extends StatelessWidget {
  const _MineGrid({required this.stream, required this.coachId, this.onPick});

  final Stream<List<Exercise>> stream;
  final String coachId;
  final void Function(Exercise)? onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final service = context.read<CustomExerciseService>();
    return StreamBuilder<List<Exercise>>(
      stream: stream,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        final items = snap.data!;
        if (items.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: _Message(l10n.noCustomYet),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid.builder(
            gridDelegate: _gridShape,
            itemCount: items.length,
            itemBuilder: (context, i) => ExerciseTile(
              exercise: items[i],
              onTap: () => showExerciseDetails(
                context,
                items[i],
                // While picking, no deleting: one job per screen.
                onDelete: onPick == null
                    ? () => service.delete(coachId, items[i].id)
                    : null,
                onPick: onPick,
              ),
            ),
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

class _Message extends StatelessWidget {
  const _Message(this.text, {this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ],
    );
  }
}

/// Form for a custom exercise. Returns the new Exercise, or null on
/// Cancel. Saving happens in the screen, not here.
class _NewExerciseDialog extends StatefulWidget {
  const _NewExerciseDialog();

  @override
  State<_NewExerciseDialog> createState() => _NewExerciseDialogState();
}

class _NewExerciseDialogState extends State<_NewExerciseDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _note = TextEditingController();
  String? _bodyPart;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      Exercise(
        id: '',
        name: _name.text.trim(),
        bodyParts: [?_bodyPart],
        note: _note.text.trim(),
        custom: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.newExercise),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.exerciseName),
                // Same limits as firestore.rules, so the user sees the
                // problem here instead of a failed save.
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return l10n.fieldRequired;
                  if (t.length > 60) return l10n.nameTooLong;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: _bodyPart,
                decoration: InputDecoration(labelText: l10n.bodyPart),
                items: [
                  const DropdownMenuItem(value: null, child: Text('—')),
                  for (final bp in bodyPartNames)
                    DropdownMenuItem(value: bp, child: Text(bp)),
                ],
                onChanged: (v) => setState(() => _bodyPart = v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _note,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(labelText: l10n.noteOptional),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
