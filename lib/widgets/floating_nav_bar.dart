import 'package:flutter/material.dart';

import '../app/theme.dart';

class NavItem {
  const NavItem(this.icon, this.label, {this.picture});
  final IconData icon;
  final String label;

  /// Drawn instead of [icon] when set, e.g. the user's avatar on the
  /// Profile tab. Gets the size the icon would have.
  final Widget Function(double size)? picture;
}

/// The dark floating bottom bar from the wireframes: the active tab is a
/// lime pill with icon + label, the others are icons only.
/// A Row flips by itself in Arabic (RTL), so the first tab sits on the right.
///
/// [vertical]: the same bar standing on the start side, for wide screens
/// (landscape, tablets), where a bottom bar would eat the short height.
/// Icons only there; the label is the tooltip.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.vertical = false,
  });

  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final labelStyle = Theme.of(context).textTheme.labelMedium;

    final buttons = [
      for (var i = 0; i < items.length; i++)
        _NavButton(
          item: items[i],
          active: i == currentIndex,
          onTap: () => onTap(i),
          colors: c,
          labelStyle: labelStyle,
          showLabel: !vertical,
        ),
    ];

    return SafeArea(
      minimum: vertical
          ? const EdgeInsets.symmetric(vertical: 12)
          : const EdgeInsets.fromLTRB(16, 0, 16, 20),
      // Start side (left in English, right in Arabic): needs a
      // directional Padding, SafeArea.minimum only knows left/right.
      child: Padding(
        padding: vertical
            ? const EdgeInsetsDirectional.only(start: 12)
            : EdgeInsets.zero,
        child: Container(
          height: vertical ? null : 64,
          width: vertical ? 68 : null,
          padding: vertical
              ? const EdgeInsets.symmetric(vertical: 12)
              : const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: c.nav,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.navBorder),
            boxShadow: const [
              BoxShadow(
                color: Color(0x381B1118),
                blurRadius: 30,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: vertical
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final b in buttons)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: b,
                      ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  // Only the active pill may shrink (its label gets "…"),
                  // so on a small phone with big text nothing overflows.
                  // The icon buttons are laid out first; it gets the rest.
                  children: [
                    for (var i = 0; i < buttons.length; i++)
                      i == currentIndex
                          ? Flexible(child: buttons[i])
                          : buttons[i],
                  ],
                ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.onTap,
    required this.colors,
    required this.labelStyle,
    required this.showLabel,
  });

  final NavItem item;
  final bool active;
  final VoidCallback onTap;
  final AppColors colors;
  final TextStyle? labelStyle;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final withLabel = active && showLabel;
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      child: Tooltip(
        message: showLabel ? '' : item.label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: 46,
            constraints: const BoxConstraints(minWidth: 52),
            padding: EdgeInsets.symmetric(horizontal: withLabel ? 16 : 0),
            decoration: BoxDecoration(
              color: active ? colors.progress : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (item.picture case final picture?)
                  // The tab's name is the label, not the initials inside.
                  ExcludeSemantics(child: picture(active ? 24 : 28))
                else
                  Icon(
                    item.icon,
                    size: active ? 20 : 22,
                    color: active ? colors.onProgress : colors.navMuted,
                  ),
                if (withLabel) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle?.copyWith(color: colors.onProgress),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
