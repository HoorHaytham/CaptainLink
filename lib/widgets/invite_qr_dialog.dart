import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../models/invite.dart';

/// Shows an invite as a big QR code for the client to scan (in-gym).
/// The QR only holds the invite id: no phone number, no email.
Future<void> showInviteQr(BuildContext context, String inviteId) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // QR codes need dark-on-light to scan well, so the box stays
          // white even in dark mode.
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            // Fixed size: AlertDialog measures its content first
            // ("intrinsic size"), and QrImageView can't answer that (it
            // uses a LayoutBuilder). A SizedBox answers for it.
            child: SizedBox.square(
              dimension: 240,
              child: QrImageView(
                data: Invite.qrData(inviteId),
                backgroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.scanToJoin, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          // The same invite as a short code, for a client who doesn't have
          // the app yet: they install it later and type the code.
          Text(
            l10n.orTypeCode,
            textAlign: TextAlign.center,
            style: Theme.of(ctx).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          // Tap to copy (Clipboard), e.g. to paste it into WhatsApp.
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Clipboard.setData(ClipboardData(text: Invite.showCode(inviteId)));
              ScaffoldMessenger.of(ctx)
                  .showSnackBar(SnackBar(content: Text(l10n.copied)));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Codes are Latin letters: keep them left to right.
                  Text(
                    Invite.showCode(inviteId),
                    textDirection: TextDirection.ltr,
                    style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                      letterSpacing: 3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.copy, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.ok)),
      ],
    ),
  );
}
