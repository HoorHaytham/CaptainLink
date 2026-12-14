import 'package:flutter/material.dart';

import '../app/l10n/gen/app_localizations.dart';

/// One number in the sheet: "Sets 3", "From 8", "Rest 90 s"…
class NumField {
  const NumField(
    this.label,
    this.value, {
    this.min = 0,
    this.max = 999,
    this.step = 1,
    this.unit = '',
    this.zeroText,
  });

  final String label;
  final num value;
  final num min;
  final num max;
  final num step;
  final String unit;
  final String? zeroText; // shown instead of "0" (e.g. "No weight")
}

/// "20.0" → "20", "22.5" → "22.5"
String formatNum(num v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// Bottom sheet with big − value + buttons (made for thumbs in a gym,
/// not a keyboard). Returns the new values, or null on dismiss.
///
/// [ordered]: for a rep range (From, To) the first value can never be
/// above the second; pushing one past the other moves both.
Future<List<num>?> showNumberSheet(
  BuildContext context, {
  required String title,
  required List<NumField> fields,
  bool ordered = false,
}) {
  return showModalBottomSheet<List<num>>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) =>
        _NumberSheet(title: title, fields: fields, ordered: ordered),
  );
}

class _NumberSheet extends StatefulWidget {
  const _NumberSheet({
    required this.title,
    required this.fields,
    required this.ordered,
  });

  final String title;
  final List<NumField> fields;
  final bool ordered;

  @override
  State<_NumberSheet> createState() => _NumberSheetState();
}

class _NumberSheetState extends State<_NumberSheet> {
  late final List<num> _values = [for (final f in widget.fields) f.value];

  void _change(int i, int direction) {
    final f = widget.fields[i];
    final next = (_values[i] + direction * f.step).clamp(f.min, f.max);
    setState(() {
      _values[i] = next;
      if (widget.ordered && _values.length == 2) {
        if (i == 0 && _values[0] > _values[1]) _values[1] = _values[0];
        if (i == 1 && _values[1] < _values[0]) _values[0] = _values[1];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: text.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          for (final (i, f) in widget.fields.indexed) ...[
            if (widget.fields.length > 1) Text(f.label, style: text.labelLarge),
            Row(
              children: [
                IconButton.filledTonal(
                  iconSize: 32,
                  onPressed: _values[i] > f.min ? () => _change(i, -1) : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Text(
                    _values[i] == 0 && f.zeroText != null
                        ? f.zeroText!
                        : '${formatNum(_values[i])}${f.unit}',
                    textAlign: TextAlign.center,
                    style: text.displaySmall,
                  ),
                ),
                IconButton.filledTonal(
                  iconSize: 32,
                  onPressed: _values[i] < f.max ? () => _change(i, 1) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.pop(context, _values),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
