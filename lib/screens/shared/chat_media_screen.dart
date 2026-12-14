import 'package:flutter/material.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../models/chat_message.dart';
import '../../widgets/chat_bubbles.dart';
import '../../widgets/states.dart';

/// Chat Media: every picture in the chat (chat photos and shared progress
/// photos) as a grid. Pictures only (decided Dec 14: no voice notes here).
/// It reuses the chat's own message stream (shared with shareLatest, so
/// it shows at once), so there is no extra read.
class ChatMediaScreen extends StatelessWidget {
  const ChatMediaScreen({super.key, required this.messages});

  final Stream<List<ChatMessage>> messages; // newest first

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // swipe back (SPEC §12)
        titleSpacing: 20,
        title: Text(
          l10n.chatMedia,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: StreamBuilder<List<ChatMessage>>(
        stream: messages,
        builder: (context, snap) {
          final state = snapshotState(snap);
          if (state != null) return state;
          final pictures = [
            for (final m in snap.data!)
              if (m.type == MessageType.image || m.type == MessageType.photo) m,
          ];
          if (pictures.isEmpty) {
            return EmptyState(
              icon: Icons.photo_outlined,
              message: l10n.noMediaYet,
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
        },
      ),
    );
  }
}
