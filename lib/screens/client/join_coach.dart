import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../models/invite.dart';
import '../../providers/session_provider.dart';
import '../../services/invite_service.dart';
import '../../widgets/format.dart';
import '../auth/auth_helpers.dart';

/// Asks "Join {coach}?" and, on yes, accepts the invite.
/// Used by the email invite list AND the QR scanner, so both paths
/// behave the same. Returns true if the client joined.
Future<bool> confirmAndJoin(BuildContext context, Invite invite) async {
  final l10n = AppLocalizations.of(context);
  final me = context.read<SessionProvider>().user;
  final invites = context.read<InviteService>();
  if (me == null) return false;

  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.joinCoachTitle(invite.coachName)),
      content: Text(
        l10n.inviteDetails(
          linkTypeName(l10n, invite.type),
          invite.weeklyTarget,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.accept),
        ),
      ],
    ),
  );
  if (yes != true || !context.mounted) return false;

  try {
    await invites.accept(invite, me.uid);
    if (context.mounted) showSnack(context, l10n.joined(invite.coachName));
    return true;
  } catch (_) {
    // The rules refused the batch. From the app we can't tell which
    // check failed (that's on purpose: rules don't explain themselves),
    // so one message covers "already used" and "coach is full".
    if (context.mounted) showSnack(context, l10n.joinFailed);
    return false;
  }
}
