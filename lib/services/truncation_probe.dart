import 'dart:async';

import 'package:flutter/rendering.dart';

/// Debug aid, only in builds made with --dart-define=TRUNCATION_CHECK=true.
/// Once a second it walks everything on screen and prints each text that
/// was cut ("Session finis…") to the device log as `TRUNCATED: …`, so a
/// sweep through the app on a phone and a tablet lists every cut text.
class TruncationProbe {
  static const enabled = bool.fromEnvironment('TRUNCATION_CHECK');
  static final _seen = <String>{};

  static void start() {
    if (!enabled) return;
    Timer.periodic(const Duration(seconds: 1), (_) {
      for (final view in RendererBinding.instance.renderViews) {
        _visit(view);
      }
    });
  }

  static void _visit(RenderObject o) {
    if (o is RenderParagraph && o.hasSize && o.didExceedMaxLines) {
      final text = o.text.toPlainText();
      if (_seen.add(text)) {
        // ignore: avoid_print
        print('TRUNCATED: "$text" (width ${o.size.width.round()})');
      }
    }
    o.visitChildren(_visit);
  }
}
