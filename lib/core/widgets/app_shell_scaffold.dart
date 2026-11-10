import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
import 'package:flutter/material.dart';

/// The frame of the tabbed shell (S:Shell layout): the current tab's page
/// above an [AppTabBar].
///
/// The tab bar is hosted as [Scaffold.bottomNavigationBar] on purpose: the
/// Scaffold then removes the bottom safe area from [child]'s `MediaQuery`,
/// so a tab page's own scaffold doesn't pad the home-indicator inset a
/// second time. The tab bar pads it once, inside its white.
///
/// [aboveTabBar], when given, sits between the page and the tab bar, such
/// as spec 006's selection bar (AP.5). The tab bar keeps the inset, so the
/// widget sees none.
///
/// It takes plain values only, with no router types, so the router's shell
/// route binds it (`currentIndex` from the navigation shell, taps to
/// `goBranch`) and this widget stays testable on its own.
class AppShellScaffold extends StatelessWidget {
  /// Creates the shell frame around [child], with [tabs] in the tab bar.
  const AppShellScaffold({
    required this.currentIndex,
    required this.onTabSelected,
    required this.tabs,
    required this.child,
    this.aboveTabBar,
    super.key,
  });

  /// The index in [tabs] of the selected tab.
  final int currentIndex;

  /// Called with the index of the tapped tab, including the current one, so
  /// the caller can return a re-tapped tab to its root.
  final ValueChanged<int> onTabSelected;

  /// The tab bar's items, in start-to-end order.
  final List<AppTabItem> tabs;

  /// The current tab's content, usually its navigator.
  final Widget child;

  /// A widget above the tab bar, or null for none. It may build to nothing
  /// (a `SizedBox.shrink`), which leaves the shell as without it.
  final Widget? aboveTabBar;

  @override
  Widget build(BuildContext context) {
    final tabBar = AppTabBar(
      currentIndex: currentIndex,
      onTap: onTabSelected,
      items: tabs,
    );
    return Scaffold(
      // Tab pages paint their own background; this only shows if one
      // doesn't fill the body.
      backgroundColor: AppColors.ghost,
      body: child,
      bottomNavigationBar: switch (aboveTabBar) {
        null => tabBar,
        final above => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The tab bar below pads the inset; this one mustn't again.
            MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: above,
            ),
            tabBar,
          ],
        ),
      },
    );
  }
}
