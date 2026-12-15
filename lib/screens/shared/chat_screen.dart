import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../app/theme.dart';
import '../../models/app_user.dart';
import '../../models/chat_message.dart';
import '../../models/link.dart';
import '../../models/plan.dart';
import '../../providers/session_provider.dart';
import '../../services/share_latest.dart';
import '../../services/chat_service.dart';
import '../../services/link_service.dart';
import '../../services/plan_service.dart';
import '../../services/user_service.dart';
import '../../widgets/chat_bubbles.dart';
import 'chat_media_screen.dart';
import '../../widgets/photo_picker.dart';
import '../../widgets/states.dart';
import '../../widgets/user_avatar.dart';

/// Chat for one link (SPEC §5 Shared): text, photos, voice notes, and
/// the coach's "Set session time" / "Send workout day" cards.
/// Same screen for both sides; [inShell] = drawn above the floating
/// bottom bar (client's Chat tab), so leave room for it.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.linkId, this.inShell = false});

  final String linkId;
  final bool inShell;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late Stream<Link?> _link = context.read<LinkService>().watch(widget.linkId);
  // shareLatest: the chat AND the Media screen listen to this one stream;
  // Media opens later, so it must get the latest list at once (a plain
  // Firestore stream gives a late listener nothing until a new message).
  late Stream<List<ChatMessage>> _messages = shareLatest(
    context.read<ChatService>().watch(widget.linkId),
  );

  // After an error a Firestore listener is dead: listen again.
  void _retry() => setState(() {
    _link = context.read<LinkService>().watch(widget.linkId);
    _messages = shareLatest(context.read<ChatService>().watch(widget.linkId));
  });
  Stream<AppUser?>? _other;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = context.watch<SessionProvider>().user?.uid;
    if (me == null) return const SizedBox.shrink();
    return StreamBuilder<Link?>(
      stream: _link,
      builder: (context, ls) {
        final link = ls.data;
        if (link == null) {
          // Loading, failed, or loaded but gone (no such link / no access).
          return Scaffold(
            body: snapshotState(ls, onRetry: _retry) ?? const ErrorState(),
          );
        }
        final otherId = me == link.coachId ? link.clientId : link.coachId;
        _other ??= context.read<UserService>().watch(otherId);
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false, // swipe back, no back button
            titleSpacing: 20,
            title: StreamBuilder<AppUser?>(
              stream: _other,
              builder: (context, us) => Row(
                children: [
                  UserAvatar(
                    name: us.data?.name ?? '',
                    photoUrl: us.data?.photoUrl,
                    radius: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      us.data?.name ?? '…',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              // Media (#27): every picture and voice note in one place.
              IconButton(
                tooltip: AppLocalizations.of(context).chatMedia,
                icon: const Icon(Icons.perm_media_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ChatMediaScreen(messages: _messages),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: StreamBuilder<List<ChatMessage>>(
                  stream: _messages,
                  builder: (context, ms) {
                    final list = ms.data;
                    if (list == null) {
                      return snapshotState(ms, onRetry: _retry) ??
                          const LoadingState();
                    }
                    if (list.isEmpty) {
                      return EmptyState(
                        icon: Icons.chat_bubble_outline,
                        message: l10n.noMessagesYet,
                      );
                    }
                    // Only the NEWEST time card can be confirmed (an old
                    // one would confirm the wrong time).
                    final latestCard = list
                        .where((m) => m.type == MessageType.sessionTime)
                        .firstOrNull
                        ?.id;
                    // reverse: newest at the bottom, list starts there,
                    // and new messages appear without scrolling.
                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: list.length,
                      itemBuilder: (context, i) => ChatBubble(
                        key: ValueKey(list[i].id),
                        message: list[i],
                        mine: list[i].senderId == me,
                        link: link,
                        isLatestSessionCard: list[i].id == latestCard,
                      ),
                    );
                  },
                ),
              ),
              if (link.isActive)
                _Composer(link: link, me: me, inShell: widget.inShell)
              else
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    widget.inShell ? 110 : 24,
                  ),
                  child: Text(l10n.chatReadOnly, textAlign: TextAlign.center),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Text field + send, or mic when empty; + menu for photo and cards.
class _Composer extends StatefulWidget {
  const _Composer({
    required this.link,
    required this.me,
    required this.inShell,
  });

  final Link link;
  final String me;
  final bool inShell;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _text = TextEditingController();
  final _rec = AudioRecorder();
  Timer? _ticker;
  DateTime? _recStart; // null = not recording
  bool _sending = false;

  bool get _recording => _recStart != null;

  @override
  void initState() {
    super.initState();
    // Redraw so the button switches between mic and send.
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _rec.dispose();
    _text.dispose();
    super.dispose();
  }

  /// Runs a send; shows "Couldn't send" if it fails.
  Future<void> _run(Future<void> Function() send) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).sendFailed;
    setState(() => _sending = true);
    try {
      await send();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  ChatService get _chat => context.read<ChatService>();

  void _sendText() {
    final t = _text.text.trim();
    if (t.isEmpty) return;
    _text.clear();
    // Not awaited on purpose: Firestore shows it at once (offline too).
    _run(() => _chat.sendText(widget.link.id, widget.me, t));
  }

  // ---- voice notes (microphone) ----
  Future<void> _startRecording() async {
    final messenger = ScaffoldMessenger.of(context);
    final denied = AppLocalizations.of(context).micDenied;
    // First time: Android shows "Allow CaptainLink to record audio?".
    if (!await _rec.hasPermission()) {
      messenger.showSnackBar(SnackBar(content: Text(denied)));
      return;
    }
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _rec.start(const RecordConfig(), path: path); // AAC in .m4a
    setState(() => _recStart = DateTime.now());
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  Future<void> _stopRecording({required bool send}) async {
    final started = _recStart!;
    _ticker?.cancel();
    setState(() => _recStart = null);
    final path = await _rec.stop();
    if (path == null) return;
    final file = File(path);
    final length = DateTime.now().difference(started);
    // Under a second = a mis-tap: drop it.
    if (send && length >= const Duration(seconds: 1)) {
      final bytes = await file.readAsBytes();
      await _run(
        () => _chat.sendVoice(widget.link.id, widget.me, bytes, length),
      );
    }
    if (await file.exists()) await file.delete();
  }

  // ---- + menu ----
  Future<void> _attach() async {
    final l10n = AppLocalizations.of(context);
    final isCoach = widget.me == widget.link.coachId;
    final choice = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_outlined),
              title: Text(l10n.sendPhoto),
              onTap: () => Navigator.pop(ctx, 'photo'),
            ),
            // Session time is for in-gym clients only (SPEC §4).
            if (isCoach && widget.link.type == LinkType.inGym)
              ListTile(
                leading: const Icon(Icons.event),
                title: Text(l10n.setSessionTime),
                onTap: () => Navigator.pop(ctx, 'time'),
              ),
            if (isCoach)
              ListTile(
                leading: const Icon(Icons.fitness_center),
                title: Text(l10n.sendWorkoutDay),
                onTap: () => Navigator.pop(ctx, 'day'),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'photo':
        await _sendPhoto();
      case 'time':
        await _sendSessionTime();
      case 'day':
        await _sendWorkoutDay();
    }
  }

  Future<void> _sendPhoto() async {
    final bytes = await pickProfilePhoto(context, maxSize: 1280);
    if (bytes == null) return;
    await _run(() => _chat.sendImage(widget.link.id, widget.me, bytes));
  }

  /// Date picker, then "a time or the day only?", then the time picker
  /// (L5 dialogs), then one batch. The time is optional (decided Dec 15):
  /// many in-gym clients just come on a day.
  Future<void> _sendSessionTime() async {
    final now = DateTime.now();
    final start = widget.link.nextSessionAt ?? now.add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: start.isBefore(now) ? now : start,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 60)),
    );
    if (date == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final withTime = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addTimeTitle),
        content: Text(l10n.addTimeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.dayOnly),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.pickTime),
          ),
        ],
      ),
    );
    if (withTime == null || !mounted) return; // dismissed = cancel
    if (!withTime) {
      final day = DateTime(date.year, date.month, date.day);
      await _run(() => _chat.sendSessionTime(widget.link, day, dayOnly: true));
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (time == null) return;
    final at = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    await _run(() => _chat.sendSessionTime(widget.link, at));
  }

  Future<void> _sendWorkoutDay() async {
    final l10n = AppLocalizations.of(context);
    final plan = await context.read<PlanService>().watch(widget.link.id).first;
    if (!mounted) return;
    final days = plan?.days ?? const <PlanDay>[];
    if (days.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.noPlanYet)));
      return;
    }
    final day = await showModalBottomSheet<PlanDay>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                l10n.pickDay,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            for (final d in days)
              ListTile(
                title: Text(
                  d.name.isEmpty ? l10n.dayNumber(d.order + 1) : d.name,
                ),
                subtitle: Text(l10n.exercisesCount(d.exercises.length)),
                onTap: () => Navigator.pop(ctx, d),
              ),
          ],
        ),
      ),
    );
    if (day == null) return;
    await _run(() => _chat.sendWorkoutDay(widget.link.id, widget.me, day));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = Theme.of(context).extension<AppColors>()!;
    // Keyboard open → it covers the bottom bar, so no extra room needed.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    // Full screen (coach): add the system gesture bar's height too.
    final bottom = keyboard
        ? 12.0
        : widget.inShell
        ? 104.0
        : 12.0 + MediaQuery.paddingOf(context).bottom;
    final secs = _recording
        ? DateTime.now().difference(_recStart!).inSeconds
        : 0;
    final clock = '${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}';

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 6, 12, bottom),
      child: Row(
        children: [
          if (_recording) ...[
            IconButton(
              tooltip: l10n.cancel,
              onPressed: () => _stopRecording(send: false),
              icon: const Icon(Icons.delete_outline),
            ),
            const Icon(Icons.fiber_manual_record, color: Colors.red, size: 14),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.recording(clock))),
          ] else ...[
            IconButton(
              onPressed: _sending ? null : _attach,
              icon: const Icon(Icons.add_circle_outline),
            ),
            Expanded(
              child: TextField(
                controller: _text,
                minLines: 1,
                maxLines: 4,
                maxLength: 2000,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _sendText(),
                decoration: InputDecoration(
                  hintText: l10n.typeMessage,
                  counterText: '', // hide "0/2000"
                  isDense: true,
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: c.border),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(width: 6),
          if (_sending)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (_recording)
            IconButton.filled(
              tooltip: l10n.send,
              onPressed: () => _stopRecording(send: true),
              icon: const Icon(Icons.send),
            )
          else if (_text.text.trim().isNotEmpty)
            IconButton.filled(
              tooltip: l10n.send,
              onPressed: _sendText,
              icon: const Icon(Icons.send),
            )
          else
            IconButton.filledTonal(
              tooltip: l10n.voiceNote,
              onPressed: _startRecording,
              icon: const Icon(Icons.mic_none),
            ),
        ],
      ),
    );
  }
}
