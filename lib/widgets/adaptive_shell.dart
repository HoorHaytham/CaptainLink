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

  /// L4 breakpoint: from 600 dp (a phone in landscape, a tablet) height
  /// is short and width is plenty, so the bar moves to the side.
  static const wideFrom = 600.0;

  /// Content wider than this is hard to read; centre it instead.
  static const maxContentWidth = 840.0;

  /// Room the floating bottom bar takes over a tab's content, for
  /// buttons that must sit above it. 0 when the bar is on the side.
  static double barSpace(BuildContext context) =>
      MediaQuery.sizeOf(context).width < wideFrom ? 88 : 0;

  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= wideFrom;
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
                      maxWidth: wide ? maxContentWidth : double.infinity,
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
