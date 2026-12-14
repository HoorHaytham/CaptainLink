import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';
import '../models/link.dart';
import '../providers/session_provider.dart';
import '../screens/auth/auth_helpers.dart';
import '../services/link_service.dart';
import 'format.dart';
import 'number_sheet.dart';

/// The gear on the client page: weekly target, week start, and
/// pause / resume (SPEC §7 "paused, never cut off").
Future<void> showLinkSettings(BuildContext context, Link link) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true, // above the floating nav bar
      showDragHandle: true,
      builder: (_) => _LinkSettings(linkId: link.id),
    );

class _LinkSettings extends StatefulWidget {
  const _LinkSettings({required this.linkId});

  final String linkId;

  @override
  State<_LinkSettings> createState() => _LinkSettingsState();
}

class _LinkSettingsState extends State<_LinkSettings> {
  // Live: the sheet updates itself after each change.
  late final Stream<Link?> _link = context.read<LinkService>().watch(
    widget.linkId,
  );
  bool _busy = false;

  Future<void> _run(Future<void> Function() job) async {
    final failed = AppLocalizations.of(context).saveFailed;
    setState(() => _busy = true);
    try {
      await job();
    } catch (_) {
      if (mounted) showSnack(context, failed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _target(Link link) async {
    final l10n = AppLocalizations.of(context);
    final service = context.read<LinkService>();
    final v = await showNumberSheet(
      context,
      title: l10n.weeklyTarget,
      fields: [NumField(l10n.weeklyTarget, link.weeklyTarget, min: 1, max: 7)],
    );
    if (v == null) return;
    await _run(
      () => service.update(link.id, {'weeklyTarget': v.first.toInt()}),
    );
  }

  Future<void> _weekStart(Link link) async {
    final l10n = AppLocalizations.of(context);
    final service = context.read<LinkService>();
    final day = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.weekStartsOn),
        children: [
          // Saturday first: the usual week start in Egypt.
          for (final d in const [6, 7, 1, 2, 3, 4, 5])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, d),
              child: Text(
                weekdayName(context, d),
                style: d == link.weekStart
                    ? const TextStyle(fontWeight: FontWeight.w700)
                    : null,
              ),
            ),
        ],
      ),
    );
    if (day == null || day == link.weekStart) return;
    await _run(() => service.update(link.id, {'weekStart': day}));
  }

  Future<void> _pauseOrResume(Link link) async {
    final l10n = AppLocalizations.of(context);
    final service = context.read<LinkService>();
    final me = context.read<SessionProvider>().user;
    if (link.isActive) {
      final yes = await confirmDialog(
        context,
        title: l10n.pauseClient,
        body: l10n.pauseExplain,
        action: l10n.pauseClient,
      );
      if (!yes) return;
      return _run(() => service.setPaused(link, paused: true));
    }
    // Resuming takes a seat again: same limit as adding a client.
    if (me != null && !me.canAddClient) {
      return showSnack(
        context,
        l10n.limitReachedBody(tierName(me.tier), me.tier.maxClients ?? 0),
      );
    }
    await _run(() => service.setPaused(link, paused: false));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    return StreamBuilder<Link?>(
      stream: _link,
      builder: (context, snap) {
        final link = snap.data;
        if (link == null) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final editable = link.isActive && !_busy; // paused = read-only
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.clientSettings,
                  style: text.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  enabled: editable,
                  title: Text(
                    l10n.weeklyTarget,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    '${link.weeklyTarget}',
                    style: text.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => _target(link),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  enabled: editable,
                  title: Text(
                    l10n.weekStartsOn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    weekdayName(context, link.weekStart),
                    style: text.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => _weekStart(link),
                ),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  l10n.pauseExplain,
                  style: text.bodyMedium?.copyWith(color: c.muted),
                ),
                const SizedBox(height: 12),
                if (_busy) const LinearProgressIndicator(),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _pauseOrResume(link),
                  icon: Icon(
                    link.isActive
                        ? Icons.pause_circle_outline
                        : Icons.play_circle_outline,
                  ),
                  label: Text(
                    link.isActive ? l10n.pauseClient : l10n.resumeClient,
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
