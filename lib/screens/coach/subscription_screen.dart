import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/theme.dart';
import '../../models/app_user.dart';
import '../../models/link.dart';
import '../../models/tier.dart';
import '../../providers/session_provider.dart';
import '../../services/link_service.dart';
import '../../services/user_service.dart';
import '../../widgets/format.dart';
import '../auth/auth_helpers.dart';

/// Coach plans (SPEC §7). No real payments in the course version: the
/// tier is a field the rules let the coach change, but never to a plan
/// smaller than their active clients.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  late final Stream<List<Link>> _links = context
      .read<LinkService>()
      .watchForCoach(context.read<SessionProvider>().user!.uid);
  bool _busy = false;

  /// Lapse rule "paused, never cut off": going down to a smaller plan,
  /// the coach picks who stays active; the others are paused (they keep
  /// plan + history, read-only). Order matters: pause FIRST (each pause
  /// frees a seat on the counter), THEN switch, because the rules refuse
  /// a tier below the current counter.
  Future<void> _switch(AppUser me, List<Link> links, Tier to) async {
    final l10n = AppLocalizations.of(context);
    final users = context.read<UserService>();
    final service = context.read<LinkService>();
    final active = links.where((l) => l.isActive).toList();
    final max = to.maxClients;

    var toPause = <Link>[];
    if (max != null && active.length > max) {
      final keep = await showDialog<Set<String>>(
        context: context,
        builder: (_) => _KeepDialog(tier: to, active: active, max: max),
      );
      if (keep == null) return; // cancelled: nothing changed
      toPause = [
        for (final l in active)
          if (!keep.contains(l.id)) l,
      ];
    }
    setState(() => _busy = true);
    try {
      for (final l in toPause) {
        await service.setPaused(l, paused: true);
      }
      await users.setTier(me.uid, to);
      if (mounted) showSnack(context, l10n.tierChanged(tierName(to)));
    } catch (_) {
      if (mounted) showSnack(context, l10n.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final me = context.watch<SessionProvider>().user;
    if (me == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.subscription,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: StreamBuilder<List<Link>>(
        stream: _links,
        builder: (context, snap) {
          final links = snap.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              if (_busy || links == null) const LinearProgressIndicator(),
              Text(
                l10n.subscriptionNote,
                style: text.bodyMedium?.copyWith(color: c.muted),
              ),
              const SizedBox(height: 16),
              for (final t in Tier.values)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: t == me.tier
                      ? RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: c.progress, width: 2),
                        )
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tierName(t),
                                style: text.headlineSmall,
                              ),
                            ),
                            Text(
                              l10n.tierPrice(egp(t.priceEgp)),
                              style: text.labelLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t.maxClients == null
                              ? l10n.tierNoLimit
                              : l10n.tierClients(t.maxClients!),
                          style: text.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          t.isPaid
                              ? l10n.tierFeaturesPaid
                              : l10n.tierFeaturesFree,
                          style: text.bodyMedium?.copyWith(color: c.muted),
                        ),
                        const SizedBox(height: 12),
                        if (t == me.tier)
                          Chip(label: Text(l10n.tierCurrent))
                        else
                          OutlinedButton(
                            onPressed: _busy || links == null
                                ? null
                                : () => _switch(me, links, t),
                            child: Text(l10n.tierSwitch(tierName(t))),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// "Choose who stays active": tick up to [max] clients.
class _KeepDialog extends StatefulWidget {
  const _KeepDialog({
    required this.tier,
    required this.active,
    required this.max,
  });

  final Tier tier;
  final List<Link> active;
  final int max;

  @override
  State<_KeepDialog> createState() => _KeepDialogState();
}

class _KeepDialogState extends State<_KeepDialog> {
  late final Set<String> _keep = {
    for (final l in widget.active.take(widget.max)) l.id,
  };
  // Names come from each client's user doc (readable: we're linked).
  late final Map<String, Future<AppUser?>> _names = {
    for (final l in widget.active)
      l.id: context.read<UserService>().watch(l.clientId).first,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pausing = widget.active.length - _keep.length;
    return AlertDialog(
      title: Text(l10n.downgradeTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.downgradeBody(tierName(widget.tier), widget.max)),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final l in widget.active)
                    FutureBuilder<AppUser?>(
                      future: _names[l.id],
                      builder: (context, snap) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _keep.contains(l.id),
                        title: Text(
                          snap.data?.name ?? '…',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          linkTypeName(l10n, l.type),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        // Can't tick more than the plan allows.
                        onChanged:
                            _keep.contains(l.id) || _keep.length < widget.max
                            ? (v) => setState(
                                () => v == true
                                    ? _keep.add(l.id)
                                    : _keep.remove(l.id),
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _keep),
          child: Text(l10n.downgradeConfirm(pausing)),
        ),
      ],
    );
  }
}

/// 1199 → "1,199" (thousands separator, digits as in the rest of the app).
String egp(int n) =>
    n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
