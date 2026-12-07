import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../models/app_user.dart';
import '../../models/invite.dart';
import '../../models/link.dart';
import '../../providers/session_provider.dart';
import '../../services/invite_service.dart';
import '../../services/link_service.dart';
import '../../services/user_service.dart';
import '../../widgets/format.dart';
import '../../widgets/user_avatar.dart';
import 'join_coach.dart';

/// Client home. For now (step 4): my coach, invites waiting for me,
/// and "Scan your coach's QR". The workout part comes in step 8.
/// Tapping the avatar opens Profile/Settings (clients have no Profile tab).
class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  Stream<List<Link>>? _links;
  Stream<List<Invite>>? _invites;
  String? _uid;

  /// (Re)open the streams when the signed-in user changes.
  void _ensureStreams(AppUser me) {
    if (_uid == me.uid) return;
    _uid = me.uid;
    _links = context.read<LinkService>().watchForClient(me.uid);
    _invites = context.read<InviteService>().watchOpenForEmail(me.email);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final me = context.watch<SessionProvider>().user;
    if (me == null) return const SizedBox.shrink();
    _ensureStreams(me);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 110),
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.tabHome, style: text.headlineMedium)),
                IconButton(
                  tooltip: l10n.tabProfile,
                  onPressed: () => context.go('/client/home/profile'),
                  icon: UserAvatar(
                    name: me.name,
                    photoUrl: me.photoUrl,
                    radius: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // My coach(es): active or paused links.
            StreamBuilder<List<Link>>(
              stream: _links,
              builder: (context, snap) {
                final links = (snap.data ?? [])
                    .where((l) => l.status != LinkStatus.ended)
                    .toList();
                return Column(
                  children: [for (final l in links) _CoachCard(link: l)],
                );
              },
            ),

            // Invites sent to my email.
            StreamBuilder<List<Invite>>(
              stream: _invites,
              builder: (context, snap) {
                final list = snap.data ?? [];
                if (list.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.invitesForYou, style: text.titleMedium),
                      const SizedBox(height: 8),
                      for (final inv in list)
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.mail_outline),
                            title: Text(l10n.inviteFrom(inv.coachName)),
                            subtitle: Text(
                              l10n.inviteDetails(
                                linkTypeName(l10n, inv.type),
                                inv.weeklyTarget,
                              ),
                            ),
                            trailing: FilledButton(
                              onPressed: () => confirmAndJoin(context, inv),
                              child: Text(l10n.accept),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.go('/client/home/scan'),
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(l10n.scanCoachQr),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.comingSoon(8), style: text.bodyLarge),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Your coach: Name · In-gym". Reads the coach's user doc, which the
/// rules allow only because we're linked.
class _CoachCard extends StatefulWidget {
  const _CoachCard({required this.link});

  final Link link;

  @override
  State<_CoachCard> createState() => _CoachCardState();
}

class _CoachCardState extends State<_CoachCard> {
  late final Stream<AppUser?> _coach = context.read<UserService>().watch(
    widget.link.coachId,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<AppUser?>(
      stream: _coach,
      builder: (context, s) {
        final coach = s.data;
        return Card(
          child: ListTile(
            leading: UserAvatar(
              name: coach?.name ?? '',
              photoUrl: coach?.photoUrl,
              radius: 22,
            ),
            title: Text(coach?.name ?? '…'),
            subtitle: Text(
              '${l10n.myCoach} · ${linkTypeName(l10n, widget.link.type)}',
            ),
          ),
        );
      },
    );
  }
}
