import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';
import 'number_sheet.dart' show formatNum;

/// An inline number for the live session table: − value +.
/// Tap − / + to nudge by [step], or tap the number to type it with the
/// number keyboard. No bottom sheet: it stays in the row (rehearsal #32).
///
/// The text box keeps its own TextEditingController. When the value
/// changes from outside (a nudge, or the row above carrying down), the
/// box shows the new value, unless the user is typing in it right now.
class NumCell extends StatefulWidget {
  const NumCell({
    super.key,
    required this.value,
    required this.onChanged,
    this.step = 1,
    this.decimal = false,
    this.max = 999,
    this.emptyText = '—',
    this.highlight = false,
    this.enabled = true,
  });

  final num? value; // null = empty (e.g. no weight)
  final ValueChanged<num?> onChanged;
  final num step;
  final bool decimal; // kg can be 42.5; reps can't
  final num max;
  final String emptyText;
  final bool highlight; // the row being logged now
  final bool enabled;

  @override
  State<NumCell> createState() => _NumCellState();
}

class _NumCellState extends State<NumCell> {
  // The cell's own current value. It changes at once on a tap, while the
  // parent's value may come back later (a done set goes through
  // Firestore), so two quick taps both count and nothing saves twice.
  late num? _value = widget.value;
  late final _controller = TextEditingController(text: _show(_value));
  final _focus = FocusNode();

  String _show(num? v) => v == null || v == 0 ? '' : formatNum(v);

  @override
  void initState() {
    super.initState();
    // Leaving the box = done typing: save what's there.
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
    });
  }

  @override
  void didUpdateWidget(NumCell old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _value = widget.value;
      if (!_focus.hasFocus) _controller.text = _show(_value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _commit() {
    final raw = _controller.text.trim().replaceAll(',', '.');
    final parsed = raw.isEmpty
        ? null
        : (widget.decimal ? double.tryParse(raw) : int.tryParse(raw));
    final clamped = parsed?.clamp(0, widget.max);
    final v = clamped == 0 ? null : clamped;
    _controller.text = _show(v);
    if (v == _value) return; // Done + losing focus: save only once
    _value = v;
    widget.onChanged(v);
  }

  void _nudge(int dir) {
    _focus.unfocus();
    final next = ((_value ?? 0) + dir * widget.step).clamp(0, widget.max);
    final v = next == 0 ? null : next;
    if (v == _value) return;
    setState(() {
      _value = v;
      _controller.text = _show(v);
    });
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final primary = Theme.of(context).colorScheme.primary;
    final style = Theme.of(context).textTheme.titleMedium;

    Widget nudge(IconData icon, int dir) => InkWell(
      onTap: widget.enabled ? () => _nudge(dir) : null,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 28,
        height: 44,
        child: Icon(icon, size: 18, color: c.muted),
      ),
    );

    return Container(
      height: 46,
      decoration: BoxDecoration(
        border: Border.all(
          color: widget.highlight ? primary : c.border,
          width: widget.highlight ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          nudge(Icons.remove, -1),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              enabled: widget.enabled,
              textAlign: TextAlign.center,
              style: style,
              keyboardType: TextInputType.numberWithOptions(
                decimal: widget.decimal,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(widget.decimal ? r'[0-9.,]' : r'[0-9]'),
                ),
              ],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _commit(),
              // A plain box inside our own border.
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: widget.emptyText,
              ),
            ),
          ),
          nudge(Icons.add, 1),
        ],
      ),
    );
  }
}
