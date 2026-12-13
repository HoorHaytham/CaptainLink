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
      content: Text(linkTypeName(l10n, invite.type)),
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

/// "Have an invite code?": the client types the code the coach showed
/// under the QR (or sent them). The code is the invite's id, so it's one
/// read, then the same "Join?" question as a scan.
Future<bool> joinWithCode(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final invites = context.read<InviteService>();
  final field = TextEditingController();
  final raw = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.haveCode),
      content: TextField(
        controller: field,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(
          labelText: l10n.inviteCode,
          hintText: 'K7P-2QX',
        ),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, field.text),
          child: Text(l10n.join),
        ),
      ],
    ),
  );
  field.dispose();
  final code = Invite.codeFromInput(raw ?? '');
  if (code.isEmpty || !context.mounted) return false;
  Invite? invite;
  try {
    invite = await invites.get(code);
  } catch (_) {
    invite = null; // e.g. offline: same message, they can try again
  }
  if (!context.mounted) return false;
  if (invite == null || invite.status != InviteStatus.open) {
    showSnack(context, l10n.noInviteForCode);
    return false;
  }
  return confirmAndJoin(context, invite);
}
