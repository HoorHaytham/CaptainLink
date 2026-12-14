import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/redirect.dart';
import '../../models/app_user.dart';
import '../../models/link.dart';
import '../../providers/session_provider.dart';
import '../../services/link_service.dart';
import '../../services/user_service.dart';
import '../../widgets/format.dart';
import '../../widgets/states.dart';
import '../../widgets/user_avatar.dart';

/// Coach's Chat tab: one row per client; tap to open that chat.
class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  Stream<List<Link>>? _links;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uid = context.watch<SessionProvider>().user?.uid;
    if (uid == null) return const SizedBox.shrink();
    _links ??= context.read<LinkService>().watchForCoach(uid);
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<Link>>(
          stream: _links,
          builder: (context, snap) {
            final links = [
              for (final l in snap.data ?? const <Link>[])
                if (l.status != LinkStatus.ended) l,
            ];
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 120),
              children: [
                Text(
                  l10n.tabChat,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                if (snapshotState(
                      snap,
                      onRetry: () => setState(() => _links = null),
                    )
                    case final state?)
                  state
                else if (links.isEmpty)
                  EmptyState(
                    icon: Icons.forum_outlined,
                    message: l10n.noClientsYet,
                  ),
                for (final l in links) _ChatRow(key: ValueKey(l.id), link: l),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ChatRow extends StatefulWidget {
  const _ChatRow({super.key, required this.link});

  final Link link;

  @override
  State<_ChatRow> createState() => _ChatRowState();
}

class _ChatRowState extends State<_ChatRow> {
  late final Stream<AppUser?> _client = context.read<UserService>().watch(
    widget.link.clientId,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<AppUser?>(
      stream: _client,
      builder: (context, s) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          onTap: () => context.go('$coachChat/${widget.link.id}'),
          leading: UserAvatar(
            name: s.data?.name ?? '',
            photoUrl: s.data?.photoUrl,
            radius: 22,
          ),
          title: Text(
            s.data?.name ?? '…',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            linkTypeName(l10n, widget.link.type),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
