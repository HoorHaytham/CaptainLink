import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';
import '../models/chat_message.dart';
import '../models/link.dart';
import '../models/progress_photo.dart';
import '../services/chat_service.dart';
import '../services/photo_service.dart';
import 'format.dart';

/// One message. Mine on the end side (right in English, left in
/// Arabic: "end" follows the reading direction), theirs on the start.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.link,
    required this.isLatestSessionCard,
  });

  final ChatMessage message;
  final bool mine;
  final Link link;
  final bool isLatestSessionCard;

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final chat = context.read<ChatService>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.deleteForBoth),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (yes == true) await chat.deleteMedia(link.id, message);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final m = message;
    final isCard = m.isCard;
    final Widget body = switch (m.type) {
      MessageType.text => Text(
        m.text,
        style: TextStyle(color: mine ? scheme.onPrimary : null),
      ),
      MessageType.image => _ChatImage(path: m.path!),
      MessageType.voice => _VoicePlayer(message: m, mine: mine),
      MessageType.sessionTime => _SessionCard(
        message: m,
        link: link,
        canConfirm: !mine && isLatestSessionCard,
      ),
      MessageType.workoutDay => _WorkoutDayCard(message: m),
      MessageType.photo => _PhotoCard(message: m),
      MessageType.nudge => _NudgeCard(message: m),
    };
    final time = TimeOfDay.fromDateTime(m.createdAt).format(context);
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * (isCard ? 0.8 : 0.7),
        ),
        child: GestureDetector(
          // Long-press my own photo/voice note → delete (SPEC §4).
          onLongPress: mine && m.hasMedia ? () => _delete(context) : null,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 3),
            padding: m.type == MessageType.image
                ? const EdgeInsets.all(4)
                : const EdgeInsets.fromLTRB(14, 10, 14, 8),
            decoration: BoxDecoration(
              color: isCard
                  ? Theme.of(context).cardColor
                  : mine
                  ? scheme.primary
                  : Theme.of(context).cardColor,
              border: Border.all(color: c.border),
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(18),
                topEnd: const Radius.circular(18),
                bottomStart: Radius.circular(mine ? 18 : 4),
                bottomEnd: Radius.circular(mine ? 4 : 18),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                body,
                const SizedBox(height: 2),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11,
                    color: mine && !isCard
                        ? scheme.onPrimary.withValues(alpha: 0.7)
                        : c.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Image from the private bucket (signed link). Tap = full screen.
class _ChatImage extends StatelessWidget {
  const _ChatImage({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: context.read<ChatService>().url(path),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(
            width: 200,
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final url = snap.data!;
        return GestureDetector(
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => Dialog(
              clipBehavior: Clip.antiAlias,
              child: InteractiveViewer(child: Image.network(url)),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(url, width: 220, fit: BoxFit.cover),
          ),
        );
      },
    );
  }
}

/// "📸 Progress photo · date" (decided Dec 13). Listens to the photo:
/// once the client stops sharing it says so instead of showing it.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final photos = context.read<PhotoService>();
    final taken = message.takenAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.progressPhotoCard(
            taken == null ? '' : shortDate(context, taken),
          ),
          style: text.titleSmall,
        ),
        const SizedBox(height: 8),
        StreamBuilder<ProgressPhoto?>(
          stream: photos.watchOne(message.photoId ?? ''),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final p = snap.data;
            if (p == null || p.sharedPath == null) {
              return Text(
                l10n.photoNoLongerShared,
                style: text.bodyMedium?.copyWith(color: c.muted),
              );
            }
            return _SignedImage(url: photos.url(p.sharedPath!), size: 220);
          },
        ),
      ],
    );
  }
}

/// A square thumbnail of a chat picture or shared progress photo, for
/// the Media grid (#27). Same tap-to-zoom as in the chat.
class ChatThumb extends StatelessWidget {
  const ChatThumb({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m.type == MessageType.image) {
      return _SignedImage(url: context.read<ChatService>().url(m.path!));
    }
    final photos = context.read<PhotoService>();
    return StreamBuilder<ProgressPhoto?>(
      stream: photos.watchOne(m.photoId ?? ''),
      builder: (context, snap) {
        final p = snap.data;
        if (p?.sharedPath == null) {
          final c = Theme.of(context).extension<AppColors>()!;
          return Container(
            decoration: BoxDecoration(
              color: c.soft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.hide_image_outlined, color: c.onSoft),
          );
        }
        return _SignedImage(url: photos.url(p!.sharedPath!));
      },
    );
  }
}

/// A picture from a signed link; tap = full screen with pinch zoom.
/// [size] null = fill the space it's given (grid tiles).
class _SignedImage extends StatelessWidget {
  const _SignedImage({required this.url, this.size});

  final Future<String> url;
  final double? size;

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: url,
    builder: (context, snap) {
      if (!snap.hasData) {
        return const SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final u = snap.data!;
      return GestureDetector(
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => Dialog(
            clipBehavior: Clip.antiAlias,
            child: InteractiveViewer(child: Image.network(u)),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.network(
            u,
            width: size ?? double.infinity,
            height: size ?? double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      );
    },
  );
}

/// ▶ / ❚❚ + progress bar + length. One AudioPlayer per bubble, made
/// only when first played, and released in dispose().
class _VoicePlayer extends StatefulWidget {
  const _VoicePlayer({required this.message, required this.mine});

  final ChatMessage message;
  final bool mine;

  @override
  State<_VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends State<_VoicePlayer> {
  AudioPlayer? _player;
  final _subs = <StreamSubscription<Object?>>[];
  bool _playing = false;
  Duration _pos = Duration.zero;

  Future<void> _toggle() async {
    final chat = context.read<ChatService>();
    if (_player == null) {
      final p = AudioPlayer();
      _player = p;
      _subs.addAll([
        p.onPositionChanged.listen((d) => setState(() => _pos = d)),
        p.onPlayerStateChanged.listen(
          (s) => setState(() => _playing = s == PlayerState.playing),
        ),
        p.onPlayerComplete.listen((_) => setState(() => _pos = Duration.zero)),
      ]);
    }
    if (_playing) {
      await _player!.pause();
    } else if (_pos > Duration.zero) {
      await _player!.resume();
    } else {
      await _player!.play(UrlSource(await chat.url(widget.message.path!)));
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player?.dispose();
    super.dispose();
  }

  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = widget.mine ? scheme.onPrimary : scheme.primary;
    final total = widget.message.length;
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (_pos.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    return SizedBox(
      width: 200,
      child: Row(
        children: [
          IconButton(
            onPressed: _toggle,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, color: color),
          ),
          Expanded(
            child: LinearProgressIndicator(
              value: progress,
              color: color,
              backgroundColor: color.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _fmt(_playing || _pos > Duration.zero ? _pos : total),
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }
}

/// "Next session: Thu 6:00 PM" + Confirm (client) / status (coach).
class _SessionCard extends StatefulWidget {
  const _SessionCard({
    required this.message,
    required this.link,
    required this.canConfirm,
  });

  final ChatMessage message;
  final Link link;
  final bool canConfirm; // client, and this is the newest time card

  @override
  State<_SessionCard> createState() => _SessionCardState();
}

class _SessionCardState extends State<_SessionCard> {
  bool _busy = false;

  Future<void> _confirm() async {
    final chat = context.read<ChatService>();
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).saveFailed;
    setState(() => _busy = true);
    try {
      await chat.confirmSession(widget.link, widget.message);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = Theme.of(context).extension<AppColors>()!;
    final m = widget.message;
    final at = m.sessionAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.event, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              l10n.sessionCardTitle,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          at == null ? '…' : sessionTime(context, at, dayOnly: m.dayOnly),
          style: Theme.of(context).textTheme.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        if (m.confirmed)
          Chip(
            avatar: Icon(Icons.check, color: c.onProgress, size: 18),
            label: Text(l10n.sessionConfirmed),
            backgroundColor: c.progress,
            labelStyle: TextStyle(color: c.onProgress),
          )
        else if (widget.canConfirm && widget.link.isActive)
          FilledButton(
            onPressed: _busy ? null : _confirm,
            child: Text(l10n.confirmSession),
          )
        else
          Text(l10n.waitingForClient, style: TextStyle(color: c.muted)),
      ],
    );
  }
}

/// "Workout: Push" + the exercises, as the coach sent them.
class _WorkoutDayCard extends StatelessWidget {
  const _WorkoutDayCard({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              Icons.fitness_center,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.workoutDayCard(message.dayName),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (final line in message.lines)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text('• $line'),
          ),
      ],
    );
  }
}

/// The coach's check-in (in-gym Nudge): why it was sent, and an invite
/// to answer right here in the chat.
class _NudgeCard extends StatelessWidget {
  const _NudgeCard({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = message.quietDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              Icons.waving_hand_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.nudgeCardTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(days == null ? l10n.nudgeCardNoWorkout : l10n.nudgeCardBody(days)),
      ],
    );
  }
}
