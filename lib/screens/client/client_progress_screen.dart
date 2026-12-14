import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/theme.dart';
import '../../models/link.dart';
import '../../models/progress.dart';
import '../../models/workout.dart';
import '../../providers/session_provider.dart';
import '../../services/workout_service.dart';
import '../../widgets/assessments_view.dart';
import '../../widgets/client_links.dart';
import '../../widgets/format.dart';
import '../../widgets/progress_photos.dart';
import '../../widgets/states.dart';
import '../../widgets/sparkline.dart';

/// Client "Progress" tab (SPEC §5): level-up card, per-exercise trend,
/// personal bests, and private progress photos. All numbers come from
/// the pure functions in models/progress.dart (unit tested).
class ClientProgressScreen extends StatelessWidget {
  const ClientProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uid = context.watch<SessionProvider>().user?.uid;
    if (uid == null) return const SizedBox.shrink();
    return Scaffold(
      body: SafeArea(
        child: ClientLinks(
          builder: (context, links) {
            final link = (links == null || links.isEmpty) ? null : links.first;
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 120),
              children: [
                Text(
                  l10n.tabProgress,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                if (link != null)
                  _WorkoutProgress(key: ValueKey(link.id), link: link),
                if (link != null)
                  _Assessments(key: ValueKey('a${link.id}'), linkId: link.id),
                ProgressPhotosSection(uid: uid, link: link),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WorkoutProgress extends StatefulWidget {
  const _WorkoutProgress({super.key, required this.link});

  final Link link;

  @override
  State<_WorkoutProgress> createState() => _WorkoutProgressState();
}

class _WorkoutProgressState extends State<_WorkoutProgress> {
  late final Stream<List<Workout>> _history = context
      .read<WorkoutService>()
      .watch(widget.link.id, limit: 60);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<List<Workout>>(
      stream: _history,
      builder: (context, snap) {
        final state = snapshotState(snap);
        if (state != null) return state;
        final history = snap.data ?? const <Workout>[];
        if (!history.any((w) => w.isFinished)) {
          return EmptyState(
            icon: Icons.trending_up,
            message: l10n.noProgressYet,
          );
        }
        final bests = Progress.bests(history);
        // Trends: exercises done at least twice, so there's a line to draw.
        final trends =
            [
                for (final name in bests.keys)
                  (name, Progress.trend(name, history)),
              ].where((t) => t.$2.length >= 2).toList()
              // most recently trained first
              ..sort((a, b) => b.$2.last.date.compareTo(a.$2.last.date));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LevelUpCard(events: Progress.levelUps(history)),
            if (trends.isNotEmpty) ...[
              _Title(l10n.trends),
              for (final (name, points) in trends.take(6))
                _TrendCard(name: name, points: points),
            ],
            _Title(l10n.personalBests),
            Card(
              margin: const EdgeInsets.only(bottom: 24),
              child: Column(
                children: [
                  for (final MapEntry(key: name, value: set) in bests.entries)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.emoji_events_outlined),
                      title: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        setSummary(context, set),
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

/// Berry card: how many level ups, and the latest three.
class _LevelUpCard extends StatelessWidget {
  const _LevelUpCard({required this.events});

  final List<LevelUpEvent> events;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final onCard = scheme.onPrimary;
    return Card(
      color: scheme.primary,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: c.progress,
                  child: Icon(Icons.arrow_upward, color: c.onProgress),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.levelUpCount(events.length),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: onCard),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (events.isEmpty)
              Text(l10n.levelUpCardEmpty, style: TextStyle(color: onCard))
            else
              for (final e in events.take(3))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${e.set.exercise} · ${setSummary(context, e.set)} · '
                    '${shortDate(context, e.date)}',
                    style: TextStyle(color: onCard),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// One exercise: sparkline + first → latest value.
class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.name, required this.points});

  final String name;
  final List<TrendPoint> points;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    String v(double x) => formatKg(x);
    final first = points.first.value, last = points.last.value;
    final up = last > first;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${v(first)} → ${v(last)}',
                    style: TextStyle(color: up ? null : c.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Sparkline(values: [for (final p in points) p.value]),
            ),
          ],
        ),
      ),
    );
  }
}

/// The coach's assessments of me, read-only (SPEC §4 "view own").
/// Hidden until the coach has made one.
class _Assessments extends StatelessWidget {
  const _Assessments({super.key, required this.linkId});

  final String linkId;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: AssessmentsList(
      linkId: linkId,
      header: Text(
        AppLocalizations.of(context).tabAssessments,
        style: Theme.of(context).textTheme.titleMedium,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );
}
