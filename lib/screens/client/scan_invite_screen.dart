import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/redirect.dart';
import '../../models/invite.dart';
import '../../services/invite_service.dart';
import '../auth/auth_helpers.dart';
import 'join_coach.dart';

/// Camera screen that reads the coach's QR code (device capability).
/// mobile_scanner asks for the camera permission the first time.
class ScanInviteScreen extends StatefulWidget {
  const ScanInviteScreen({super.key});

  @override
  State<ScanInviteScreen> createState() => _ScanInviteScreenState();
}

class _ScanInviteScreenState extends State<ScanInviteScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  // The camera reports the same code many times per second; this flag
  // makes sure we handle one code at a time.
  bool _handling = false;

  @override
  void dispose() {
    _controller.dispose(); // frees the camera
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handling || capture.barcodes.isEmpty) return;
    _handling = true;
    final l10n = AppLocalizations.of(context);
    try {
      final id = Invite.idFromQr(capture.barcodes.first.rawValue);
      if (id == null) {
        showSnack(context, l10n.notAnInvite);
        return;
      }
      final invite = await context.read<InviteService>().get(id);
      if (!mounted) return;
      if (invite == null || invite.status != InviteStatus.open) {
        showSnack(context, l10n.inviteGone);
        return;
      }
      await _controller.stop(); // freeze the camera while asking
      if (!mounted) return;
      final joined = await confirmAndJoin(context, invite);
      if (!mounted) return;
      if (joined) {
        context.go(clientHome);
      } else {
        await _controller.start();
      }
    } finally {
      // Small pause so a refused code isn't re-read instantly.
      await Future<void>.delayed(const Duration(seconds: 2));
      _handling = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // SPEC §12: swipe back
        title: Text(
          l10n.scanCoachQr,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          // A square frame + hint so the user knows where to aim.
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          PositionedDirectional(
            start: 24,
            end: 24,
            bottom: 48,
            child: Text(
              l10n.pointCamera,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
