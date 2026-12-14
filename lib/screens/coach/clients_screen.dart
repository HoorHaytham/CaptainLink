import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../widgets/tour.dart';
import '../../app/redirect.dart';
import '../../app/theme.dart';
import '../../models/app_user.dart';
import '../../models/invite.dart';
import '../../models/link.dart';
import '../../models/week.dart';
import '../../models/workout.dart';
import '../../providers/session_provider.dart';
import '../../services/combine_latest.dart';
import '../../services/invite_service.dart';
import '../../services/link_service.dart';
import '../../services/plan_service.dart';
import '../../services/push_service.dart';
import '../../services/share_latest.dart';
import '../../services/user_service.dart';
import '../../services/workout_service.dart';
import '../../widgets/adaptive_shell.dart';
import '../../widgets/first_run.dart';
import '../../widgets/format.dart';
import '../../widgets/invite_qr_dialog.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/states.dart';
import '../../widgets/user_avatar.dart';
import '../auth/auth_helpers.dart';
import 'add_client_sheet.dart';

enum _Filter { all, inGym, remote, behind }

/// Coach home: client list (SPEC §5).
///
/// StreamProvider (L6/L8): turns the live Firestore query of my links
/// into a value that widgets below can `watch`. When a client accepts
/// an invite on their phone, the new link arrives here by itself.
class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  int _attempt = 0; // Retry: a new key = a new provider = a new listener

  @override
  Widget build(BuildContext context) {
    final me = context.watch<SessionProvider>().user;
    if (me == null) return const SizedBox.shrink();
    // Each event is wrapped in an AsyncSnapshot, so the screen can tell
    // "loading", "my links" and "failed" apart (see widgets/states.dart).
    // Without catchError, Provider would throw the error at the reader.
    return StreamProvider<AsyncSnapshot<List<Link>>>(
      key: ValueKey(_attempt),
      initialData: const AsyncSnapshot.waiting(),
      create: (ctx) =>
          asSnapshots(ctx.read<LinkService>().watchForCoach(me.uid)),
      catchError: snapshotError<List<Link>>,
      child: _ClientsView(me: me, onRetry: () => setState(() => _attempt++)),
    );
  }
}

class _ClientsView extends StatefulWidget {
  const _ClientsView({required this.me, required this.onRetry});

  final AppUser me;
  final VoidCallback onRetry;

  @override
  State<_ClientsView> createState() => _ClientsViewState();
}

class _ClientsViewState extends State<_ClientsView> {
  _Filter _filter = _Filter.all;

  @override
  void initState() {
    super.initState();
    showIntroOnce(
      context,
      uid: widget.me.uid,
      name: widget.me.name,
      coach: true,
    );
  }

  void _onAdd() {
    final me = widget.me;
    if (me.canAddClient) {
      showAddClientSheet(context, me);
      return;
    }
    // At the limit: say so here, before the client even tries.
    // (The real check is on the server, in the accept rules.)
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.limitReachedTitle),
        content: Text(
          l10n.limitReachedBody(tierName(me.tier), me.tier.maxClients ?? 0),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.ok)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final me = widget.me;
    final snap = context.watch<AsyncSnapshot<List<Link>>>();
    final links = snap.data;

    // Ended links leave the list; paused ones stay (read-only, SPEC §7).
    final shown = (links ?? [])
        .where((l) => l.status != LinkStatus.ended)
        .where(
          (l) => switch (_filter) {
            _Filter.inGym => l.type == LinkType.inGym,
            _Filter.remote => l.type == LinkType.remote,
            _ => true, // "behind" is decided per row (needs its workouts)
          },
        )
        .toList();

    final max = me.tier.maxClients;
    final count = max == null
        ? l10n.clientCountUnlimited(me.activeClientCount, tierName(me.tier))
        : l10n.clientCount(me.activeClientCount, max, tierName(me.tier));

    return Scaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: AdaptiveShell.barSpace(context)),
        child: KeyedSubtree(
          key: TourKeys.clientsAdd,
          child: FloatingActionButton.extended(
            onPressed: _onAdd,
            icon: const Icon(Icons.person_add_alt_1),
            label: Text(l10n.addClient),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 180),
          children: [
            Text(l10n.tabClients, style: text.headlineMedium),
            const SizedBox(height: 4),
            Text(count, style: text.bodyMedium),
            const SizedBox(height: 16),
            KeyedSubtree(
              key: TourKeys.clientsStart,
              child: _NeedsYou(links: links),
            ),
            Wrap(
              key: TourKeys.clientsFilters,
              spacing: 8,
              children: [
                for (final f in _Filter.values)
                  ChoiceChip(
                    label: Text(switch (f) {
                      _Filter.all => l10n.filterAll,
                      _Filter.inGym => l10n.typeInGym,
                      _Filter.remote => l10n.typeRemote,
                      _Filter.behind => l10n.filterBehind,
                    }),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _PendingInvites(coachId: me.uid),
            if (links == null)
              snapshotState(snap, onRetry: widget.onRetry) ??
                  const LoadingState()
            else if (links.isEmpty)
              EmptyState(
                icon: Icons.group_add_outlined,
                message: l10n.noClientsYet,
              )
            else if (shown.isEmpty)
              EmptyState(
                icon: Icons.filter_alt_off_outlined,
                message: l10n.noClientsInFilter,
              )
            else
              for (final link in shown)
                // A key per link: if the list order changes, each row
                // keeps its own streams instead of swapping them.
                _ClientRow(
                  key: ValueKey(link.id),
                  link: link,
                  onlyBehind: _filter == _Filter.behind,
                ),
          ],
        ),
      ),
    );
  }
}

/// Open invites, with "show QR" and "cancel". Hidden when there are none.
/// "Needs you": what the coach still has to do for each active client.
/// - any client with no plan yet → Build plan
/// - an in-gym client with no upcoming session time → Set time
/// The card is hidden when the list is empty, so it never nags.
/// Paused clients are skipped: their link is read-only (SPEC §7).
class _NeedsYou extends StatefulWidget {
  const _NeedsYou({required this.links});

  final List<Link>? links;

  @override
  State<_NeedsYou> createState() => _NeedsYouState();
}

class _NeedsYouState extends State<_NeedsYou> {
  static const _maxRows = 5;

  // One stream per client: [their user doc, their plan], all merged.
  // Rebuilt only when the set of active clients changes, not on every
  // link update (a new session time doesn't need new listeners).
  String? _key;
  Stream<List<List<Object?>>>? _data;

  List<Link> get _active =>
      (widget.links ?? const <Link>[]).where((l) => l.isActive).toList();

  void _listen(List<Link> active) {
    final key = active.map((l) => l.id).join(',');
    if (key == _key) return;
    _key = key;
    final users = context.read<UserService>();
    final plans = context.read<PlanService>();
    _data = combineLatest([
      for (final l in active)
        combineLatest<Object?>([users.watch(l.clientId), plans.watch(l.id)]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final active = _active;
    // No clients yet: nothing to need (and no listeners to open).
    if (active.isEmpty) return const SizedBox.shrink();
    _listen(active);
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<List<List<Object?>>>(
      stream: _data,
      builder: (context, snap) {
        final data = snap.data;
        // Wait for every stream (and a matching list) before deciding.
        if (data == null || data.length != active.length) {
          return const SizedBox.shrink();
        }
        final rows = <Widget>[];
        for (final (i, link) in active.indexed) {
          final name = (data[i][0] as AppUser?)?.name.split(' ').first ?? '…';
          final hasPlan = data[i][1] != null;
          if (!hasPlan) {
            rows.add(
              _NeedRow(
                icon: Icons.event_note_outlined,
                text: l10n.needNoPlan(name),
                action: l10n.needBuild,
                onTap: () => context.go('/coach/clients/${link.id}/plan'),
              ),
            );
          }
          if (link.type == LinkType.inGym && link.upcomingSession() == null) {
            rows.add(
              _NeedRow(
                icon: Icons.schedule,
                text: l10n.needNoTime(name),
                action: l10n.needSetTime,
                onTap: () => context.go('/coach/clients/${link.id}/chat'),
              ),
            );
          }
        }
        if (rows.isEmpty) return const SizedBox.shrink();
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.needsYou,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                ...rows.take(_maxRows),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NeedRow extends StatelessWidget {
  const _NeedRow({
    required this.icon,
    required this.text,
    required this.action,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(icon, color: c.muted),
      title: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: TextButton(onPressed: onTap, child: Text(action)),
    );
  }
}

class _PendingInvites extends StatelessWidget {
  const _PendingInvites({required this.coachId});

  final String coachId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final invites = context.read<InviteService>();
    return StreamBuilder<List<Invite>>(
      stream: invites.watchOpenForCoach(coachId),
      builder: (context, snap) {
        final list = snap.data ?? [];
        if (list.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 0),
                  child: Text(
                    l10n.pendingInvites,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                for (final inv in list)
                  ListTile(
                    leading: Icon(
                      inv.email == null ? Icons.qr_code_2 : Icons.mail_outline,
                    ),
                    // QR invites wait too: the client may install the app
                    // later and type the code. Tap = show QR + code again.
                    title: Text(
                      inv.email ?? l10n.codeLabel(Invite.showCode(inv.id)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      l10n.waitingFor(linkTypeName(l10n, inv.type)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: inv.email == null
                        ? () => showInviteQr(context, inv.id)
                        : null,
                    trailing: IconButton(
                      tooltip: l10n.cancelInvite,
                      icon: const Icon(Icons.close),
                      onPressed: () => invites.cancel(inv.id),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One client: photo, name, type, weekly ring, and
/// in-gym → next session time / remote → last workout (SPEC §5).
class _ClientRow extends StatefulWidget {
  const _ClientRow({super.key, required this.link, required this.onlyBehind});

  final Link link;
  final bool onlyBehind;

  @override
  State<_ClientRow> createState() => _ClientRowState();
}

class _ClientRowState extends State<_ClientRow> {
  // Streams are made ONCE here, not in build(): build runs often, and a
  // new stream each time would re-subscribe to Firestore every rebuild.
  late final Stream<AppUser?> _client;
  late final Stream<List<Workout>> _thisWeek;
  late final Stream<List<Workout>> _last;

  @override
  void initState() {
    super.initState();
    final l = widget.link;
    _client = context.read<UserService>().watch(l.clientId);
    final workouts = context.read<WorkoutService>();
    _thisWeek = workouts.watchSince(
      l.id,
      Week.startOf(DateTime.now(), l.weekStart),
    );
    // Two widgets read it (last workout text + Nudge): share one listener.
    _last = shareLatest(workouts.watch(l.id, limit: 3));
  }

  bool _nudged = false; // one tap per visit: no spamming the client

  /// SPEC §5: one-tap Nudge for a client with no workout in 7 days.
  /// The server writes the text ("Your coach is checking in…").
  void _nudge() {
    context.read<PushService>().notify(widget.link.id, PushKind.nudge);
    setState(() => _nudged = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).nudgeSent)),
    );
  }

  /// Long-press menu. Only "Remove client" for now.
  Future<void> _actions() async {
    final l10n = AppLocalizations.of(context);
    final links = context.read<LinkService>();
    final client = await context
        .read<UserService>()
        .watch(widget.link.clientId)
        .first;
    if (!mounted) return;
    final name = client?.name ?? '';
    final pick = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true, // above the floating nav bar
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                name,
                style: Theme.of(ctx).textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ListTile(
              leading: Icon(
                Icons.person_remove_outlined,
                color: Theme.of(ctx).colorScheme.error,
              ),
              title: Text(
                l10n.removeClient,
                style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );
    if (pick != true || !mounted) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.removeClientTitle(name)),
        content: Text(l10n.removeClientBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.remove),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await links.remove(widget.link);
      if (mounted) showSnack(context, l10n.clientRemoved(name));
    } catch (_) {
      if (mounted) showSnack(context, l10n.authErrGeneric);
    }
  }

  /// Active link and no FINISHED workout in the last 7 days.
  static bool _quiet(List<Workout> recent) {
    final last = recent.where((w) => w.isFinished).firstOrNull;
    return last == null || DateTime.now().difference(last.date).inDays >= 7;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = Theme.of(context).extension<AppColors>()!;
    final link = widget.link;

    return StreamBuilder<List<Workout>>(
      stream: _thisWeek,
      builder: (context, weekSnap) {
        // Only finished sessions count towards the week.
        final done = weekSnap.data?.where((w) => w.isFinished).length ?? 0;
        final behind = Week.isBehind(
          done: done,
          target: link.weeklyTarget,
          now: DateTime.now(),
          weekStart: link.weekStart,
        );
        if (widget.onlyBehind && !behind) return const SizedBox.shrink();

        return Opacity(
          opacity: link.isActive ? 1 : 0.5, // paused = greyed out
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.go('$coachHome/${link.id}'),
              // Long press: actions for this client (decided Dec 14).
              onLongPress: _actions,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    StreamBuilder<AppUser?>(
                      stream: _client,
                      builder: (context, s) => UserAvatar(
                        name: s.data?.name ?? '',
                        photoUrl: s.data?.photoUrl,
                        radius: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StreamBuilder<AppUser?>(
                            stream: _client,
                            builder: (context, s) => Text(
                              s.data?.name ?? '…',
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            linkTypeName(l10n, link.type),
                            style: TextStyle(color: c.muted),
                          ),
                          const SizedBox(height: 2),
                          if (link.type == LinkType.inGym)
                            Text(
                              link.upcomingSession() == null
                                  ? l10n.noSessionSet
                                  : l10n.nextSession(
                                      sessionTime(
                                        context,
                                        link.upcomingSession()!,
                                      ),
                                    ),
                            )
                          else
                            StreamBuilder<List<Workout>>(
                              stream: _last,
                              builder: (context, s) {
                                final last = s.data
                                    ?.where((w) => w.isFinished)
                                    .firstOrNull;
                                return Text(
                                  last == null
                                      ? l10n.noWorkoutsYet
                                      : l10n.lastWorkout(
                                          daysAgo(context, last.date),
                                        ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    if (link.isActive)
                      StreamBuilder<List<Workout>>(
                        stream: _last,
                        builder: (context, s) {
                          if (!s.hasData || !_quiet(s.data!)) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: TextButton.icon(
                              onPressed: _nudged ? null : _nudge,
                              icon: const Icon(
                                Icons.notifications_active_outlined,
                              ),
                              label: Text(l10n.nudge),
                            ),
                          );
                        },
                      ),
                    ProgressRing(done: done, target: link.weeklyTarget),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
