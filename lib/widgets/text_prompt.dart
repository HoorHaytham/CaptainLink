import 'package:flutter/material.dart';

import '../app/l10n/gen/app_localizations.dart';

/// Small dialog asking for one line of text. Returns the trimmed text, or
/// null on Cancel. Used for day names and the profile name.
Future<String?> showTextPrompt(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
  int? maxLength,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextPrompt(
    title: title,
    label: label,
    initial: initial,
    maxLength: maxLength,
  ),
);

/// Owns its TextEditingController so it is disposed in [State.dispose],
/// i.e. only after the dialog's closing animation has finished. Disposing
/// it when showDialog's Future completes is too early: the dialog still
/// rebuilds while it fades out and would touch a dead controller.
class _TextPrompt extends StatefulWidget {
  const _TextPrompt({
    required this.title,
    required this.label,
    required this.initial,
    this.maxLength,
  });
  final String title, label, initial;
  final int? maxLength;

  @override
  State<_TextPrompt> createState() => _TextPromptState();
}

class _TextPromptState extends State<_TextPrompt> {
  final _form = GlobalKey<FormState>();
  late final _ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _done() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _ctrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _ctrl,
          autofocus: true,
          maxLength: widget.maxLength,
          decoration: InputDecoration(labelText: widget.label),
          validator: (v) =>
              (v?.trim() ?? '').isEmpty ? l10n.fieldRequired : null,
          onFieldSubmitted: (_) => _done(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _done, child: Text(l10n.save)),
      ],
    );
  }
}
