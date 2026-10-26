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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Tab pages paint their own background; this only shows if one
      // doesn't fill the body.
      backgroundColor: AppColors.ghost,
      body: child,
      bottomNavigationBar: AppTabBar(
        currentIndex: currentIndex,
        onTap: onTabSelected,
        items: tabs,
      ),
    );
  }
}
