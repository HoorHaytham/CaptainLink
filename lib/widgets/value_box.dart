import 'package:flutter/material.dart';

import '../app/theme.dart';

/// A big value you tap to change: "Sets 3", "kg 60", "Reps 10".
/// Large on purpose: it's used mid-workout with sweaty thumbs.
/// Used by the plan builder and the live session table.
class ValueBox extends StatelessWidget {
  const ValueBox({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.highlight = false,
  });

  final String label;
  final String value;
  final VoidCallback? onTap; // null = read-only
  final bool highlight; // the row being logged right now

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final primary = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(
                color: highlight ? primary : c.border,
                width: highlight ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(label, style: text.labelSmall?.copyWith(color: c.muted)),
                // Numbers read left to right, also in Arabic ("8–12").
                Text(
                  value,
                  textDirection: TextDirection.ltr,
                  style: text.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
