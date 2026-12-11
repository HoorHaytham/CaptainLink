import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/link.dart';
import '../providers/session_provider.dart';
import '../services/link_service.dart';
import 'states.dart';

/// Gives a client screen "my coach link(s)", live. Ended links are left
/// out, and active ones come first, so `links.first` is the main coach.
/// [builder] gets null while loading. If loading fails, an error with
/// Retry is shown instead of the builder.
class ClientLinks extends StatefulWidget {
  const ClientLinks({super.key, required this.builder});

  final Widget Function(BuildContext context, List<Link>? links) builder;

  @override
  State<ClientLinks> createState() => _ClientLinksState();
}

class _ClientLinksState extends State<ClientLinks> {
  Stream<List<Link>>? _links;
  String? _uid;

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<SessionProvider>().user?.uid;
    if (uid == null) return widget.builder(context, null);
    if (uid != _uid) {
      _uid = uid; // a different person signed in: new stream
      _links = context.read<LinkService>().watchForClient(uid);
    }
    return StreamBuilder<List<Link>>(
      stream: _links,
      builder: (context, snap) {
        if (snap.hasError && !snap.hasData) {
          return ErrorState(
            error: snap.error,
            // A Firestore listener is dead after an error: listen again.
            onRetry: () => setState(() {
              _links = context.read<LinkService>().watchForClient(uid);
            }),
          );
        }
        final list = snap.data
          ?..removeWhere((l) => l.status == LinkStatus.ended)
          ..sort((a, b) => (a.isActive ? 0 : 1).compareTo(b.isActive ? 0 : 1));
        return widget.builder(context, list);
      },
    );
  }
}
