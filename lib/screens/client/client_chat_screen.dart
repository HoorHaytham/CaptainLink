import 'package:flutter/material.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../widgets/client_links.dart';
import '../shared/chat_screen.dart';

/// Client's Chat tab: straight into the chat with my coach.
class ClientChatScreen extends StatelessWidget {
  const ClientChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ClientLinks(
      builder: (context, links) {
        if (links == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (links.isEmpty) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  AppLocalizations.of(context).noCoachYet,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return ChatScreen(
          key: ValueKey(links.first.id),
          linkId: links.first.id,
          inShell: true,
        );
      },
    );
  }
}
