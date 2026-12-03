import 'package:flutter/material.dart';

import '../app/theme.dart';

class NavItem {
  const NavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// The dark floating bottom bar from the wireframes: the active tab is a
/// lime pill with icon + label, the others are icons only.
/// A Row flips by itself in Arabic (RTL), so the first tab sits on the right.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final labelStyle = Theme.of(context).textTheme.labelMedium;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 8),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < items.length; i++)
              _NavButton(
                item: items[i],
                active: i == currentIndex,
                onTap: () => onTap(i),
                colors: c,
                labelStyle: labelStyle,
              ),
          ],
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
  });

  final NavItem item;
  final bool active;
  final VoidCallback onTap;
  final AppColors colors;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          height: 46,
          constraints: const BoxConstraints(minWidth: 52),
          padding: EdgeInsets.symmetric(horizontal: active ? 16 : 0),
          decoration: BoxDecoration(
            color: active ? colors.progress : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                size: active ? 20 : 22,
                color: active ? colors.onProgress : colors.navMuted,
              ),
              if (active) ...[
                const SizedBox(width: 8),
                Text(
                  item.label,
                  style: labelStyle?.copyWith(color: colors.onProgress),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
