import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../models/app_user.dart';
import '../../models/invite.dart';
import '../../models/link.dart';
import '../../services/invite_service.dart';
import '../../widgets/format.dart';
import '../../widgets/invite_qr_dialog.dart';
import '../auth/auth_helpers.dart';

enum _Method { qr, email }

/// Opens the "Add client" sheet (L3: bottom sheet + user input).
/// The coach picks type, weekly target, week start and how to invite.
Future<void> showAddClientSheet(BuildContext context, AppUser coach) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // lets the sheet grow above the keyboard
    // Open on the ROOT navigator: each tab has its own navigator below
    // the floating nav bar, so a sheet opened there would sit under it.
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) => _AddClientSheet(coach: coach),
  );
}

class _AddClientSheet extends StatefulWidget {
  const _AddClientSheet({required this.coach});

  final AppUser coach;

  @override
  State<_AddClientSheet> createState() => _AddClientSheetState();
}

class _AddClientSheetState extends State<_AddClientSheet> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  LinkType _type = LinkType.inGym;
  int _target = 3;
  int _weekStart = DateTime.saturday; // most Egyptian gyms start on Saturday
  _Method _method = _Method.qr;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final invites = context.read<InviteService>();
    final byEmail = _method == _Method.email;
    final email = _email.text.trim();
    // Grab the navigator BEFORE the await: after it, this sheet's
    // context may already be gone. nav.context = the screen under the
    // sheet, where the snack/QR dialog will show.
    final nav = Navigator.of(context);
    final screen = nav.context;
    setState(() => _busy = true);
    try {
      final id = await invites.create(
        Invite(
          id: '',
          coachId: widget.coach.uid,
          coachName: widget.coach.name,
          type: _type,
          weeklyTarget: _target,
          weekStart: _weekStart,
          email: byEmail ? email : null,
        ),
      );
      if (!screen.mounted) return;
      // Close the sheet first, then show the result on the screen below.
      nav.pop();
      if (byEmail) {
        showSnack(screen, l10n.inviteSentTo(email));
      } else {
        await showInviteQr(screen, id);
      }
    } catch (e) {
      if (mounted) showSnack(context, l10n.authErrGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // viewInsets.bottom = keyboard height, so the button stays visible.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(20, 0, 20, 20 + keyboard),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.addClient, style: text.headlineSmall),
              const SizedBox(height: 20),

              Text(l10n.clientType, style: text.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<LinkType>(
                segments: [
                  ButtonSegment(
                    value: LinkType.inGym,
                    label: Text(l10n.typeInGym),
                    icon: const Icon(Icons.fitness_center),
                  ),
                  ButtonSegment(
                    value: LinkType.remote,
                    label: Text(l10n.typeRemote),
                    icon: const Icon(Icons.wifi),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
              const SizedBox(height: 6),
              Text(
                _type == LinkType.inGym
                    ? l10n.typeInGymHint
                    : l10n.typeRemoteHint,
                style: text.bodySmall,
              ),
              const SizedBox(height: 20),

              // Weekly target: − 3 + stepper (1 to 7, same limits as the rules).
              Row(
                children: [
                  Expanded(
                    child: Text(l10n.weeklyTarget, style: text.titleMedium),
                  ),
                  IconButton.outlined(
                    onPressed: _target > 1
                        ? () => setState(() => _target--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      '$_target',
                      textAlign: TextAlign.center,
                      style: text.headlineSmall,
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: _target < 7
                        ? () => setState(() => _target++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<int>(
                initialValue: _weekStart,
                decoration: InputDecoration(labelText: l10n.weekStartsOn),
                items: [
                  // Saturday first: the usual order in Egypt.
                  for (final d in const [6, 7, 1, 2, 3, 4, 5])
                    DropdownMenuItem(
                      value: d,
                      child: Text(weekdayName(context, d)),
                    ),
                ],
                onChanged: (d) => setState(() => _weekStart = d!),
              ),
              const SizedBox(height: 20),

              Text(l10n.inviteHow, style: text.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<_Method>(
                segments: [
                  ButtonSegment(
                    value: _Method.qr,
                    label: Text(l10n.inviteByQr),
                    icon: const Icon(Icons.qr_code_2),
                  ),
                  ButtonSegment(
                    value: _Method.email,
                    label: Text(l10n.inviteByEmail),
                    icon: const Icon(Icons.mail_outline),
                  ),
                ],
                selected: {_method},
                onSelectionChanged: (s) => setState(() => _method = s.first),
              ),
              // AnimatedSize: the email box slides in/out smoothly.
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                child: _method == _Method.email
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: l10n.clientEmail,
                          ),
                          validator: (v) => validateEmail(l10n, v),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 24),

              BusyButton(
                busy: _busy,
                label: l10n.createInvite,
                onPressed: _create,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
