import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../models/chat_message.dart';
import '../../models/link.dart';
import '../../providers/session_provider.dart';
import '../../widgets/chat_bubbles.dart';
import '../../widgets/format.dart';
import '../../widgets/states.dart';

/// Chat Media (rehearsal #27): every picture (chat photos and shared
/// progress photos) as a grid, and every voice note as a list.
/// It reuses the chat's own message stream, so there is no extra read.
class ChatMediaScreen extends StatelessWidget {
  const ChatMediaScreen({
    super.key,
    required this.link,
    required this.messages,
  });

  final Link link;
  final Stream<List<ChatMessage>> messages; // newest first

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, // swipe back (SPEC §12)
          titleSpacing: 20,
          title: Text(
            l10n.chatMedia,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.mediaPhotos),
              Tab(text: l10n.mediaVoice),
            ],
          ),
        ),
        body: StreamBuilder<List<ChatMessage>>(
          stream: messages,
          builder: (context, snap) {
            final state = snapshotState(snap);
            if (state != null) return state;
            final all = snap.data!;
            final pictures = [
              for (final m in all)
                if (m.type == MessageType.image || m.type == MessageType.photo)
                  m,
            ];
            final voices = [
              for (final m in all)
                if (m.type == MessageType.voice) m,
            ];
            return TabBarView(
              children: [
                _Pictures(pictures: pictures),
                _Voices(voices: voices, link: link),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Pictures extends StatelessWidget {
  const _Pictures({required this.pictures});

  final List<ChatMessage> pictures;

  @override
  Widget build(BuildContext context) {
    if (pictures.isEmpty) {
      return EmptyState(
        icon: Icons.photo_outlined,
        message: AppLocalizations.of(context).noMediaYet,
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 140,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: pictures.length,
      itemBuilder: (_, i) =>
          ChatThumb(key: ValueKey(pictures[i].id), message: pictures[i]),
    );
  }
}

class _Voices extends StatelessWidget {
  const _Voices({required this.voices, required this.link});

  final List<ChatMessage> voices;
  final Link link;

  @override
  Widget build(BuildContext context) {
    if (voices.isEmpty) {
      return EmptyState(
        icon: Icons.mic_none,
        message: AppLocalizations.of(context).noMediaYet,
      );
    }
    final me = context.watch<SessionProvider>().user?.uid;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        for (final m in voices) ...[
          Text(shortDate(context, m.createdAt), style: text.labelMedium),
          // The same bubble as in the chat: play, progress, length.
          ChatBubble(
            key: ValueKey(m.id),
            message: m,
            mine: m.senderId == me,
            link: link,
            isLatestSessionCard: false,
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
