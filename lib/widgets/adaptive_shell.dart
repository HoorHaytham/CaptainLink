import 'package:flutter/material.dart';

import 'floating_nav_bar.dart';

/// The frame around the tabs (L4 responsive layout):
/// - narrow (portrait phone): floating bar at the bottom;
/// - wide (landscape, tablet): the same bar standing on the start side,
///   and the content centred with a readable max width.
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.child,
  });

  /// L4 breakpoint: from 600 dp wide a screen counts as "wide".
  static const wideFrom = 600.0;

  /// The bar goes to the side only in LANDSCAPE (wide and wider than tall):
  /// there height is short and width is plenty. A tablet held upright is
  /// 800 dp wide but tall, so it keeps the bottom bar like a phone
  /// (decided Dec 14).
  static bool sideBar(Size size) =>
      size.width >= wideFrom && size.width > size.height;

  /// Only a very wide screen (a desktop window) gets a centred column:
  /// a tablet in landscape (about 1,280 dp) uses its whole width instead
  /// of leaving empty bands on both sides (decided Dec 14).
  static const maxContentWidth = 1400.0;

  /// Room the floating bottom bar takes over a tab's content, for
  /// buttons that must sit above it. 0 when the bar is on the side.
  static double barSpace(BuildContext context) =>
      sideBar(MediaQuery.sizeOf(context)) ? 0 : 88;

  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = sideBar(constraints.biggest);
        // ONE tree shape for both layouts: if `child` moved to another
        // place in the tree on rotation, Flutter would rebuild it from
        // scratch and every tab would lose its state (even a live
        // session). Only the bars come and go; the keyed content stays.
        return Scaffold(
          extendBody: true, // content scrolls behind the floating bar
          body: Row(
            // Row follows the reading direction: the side bar is on the
            // left in English and on the right in Arabic, no extra code.
            children: [
              if (wide)
                FloatingNavBar(
                  items: items,
                  currentIndex: currentIndex,
                  onTap: onTap,
                  vertical: true,
                ),
              Expanded(
                key: const ValueKey('content'),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      // Long lines are hard to read on very wide screens.
                      maxWidth: maxContentWidth,
                    ),
                    child: child,
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : FloatingNavBar(
                  items: items,
                  currentIndex: currentIndex,
                  onTap: onTap,
                ),
        );
      },
    );
  }
}
