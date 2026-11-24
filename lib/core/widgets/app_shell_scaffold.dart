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
/// [bottomBuilder], when given, decides what fills the bottom slot: it gets
/// the default (the tab bar, with [aboveTabBar] over it) and returns it or
/// something else instead, such as spec 006's F.2 "Compare {n} programmes"
/// bar while Saved is picking. The slot stays the scaffold's own
/// `bottomNavigationBar`, so a snackbar floats above whatever it returns
/// and the body keeps its bottom inset removed.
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
    this.bottomBuilder,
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

  /// Builds the bottom slot from the default [Widget] it is given, or null
  /// to keep the default.
  ///
  /// The widget it returns is the only thing in the slot, so when it
  /// replaces the tab bar it must pad the bottom inset itself, as
  /// `AppActionBar` does. It may change what it returns as its own state
  /// changes; the scaffold and [child] are not rebuilt for that.
  final Widget Function(BuildContext context, Widget defaultBottom)?
  bottomBuilder;

  @override
  Widget build(BuildContext context) {
    final tabBar = AppTabBar(
      currentIndex: currentIndex,
      onTap: onTabSelected,
      items: tabs,
    );
    final defaultBottom = switch (aboveTabBar) {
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
    };
    final builder = bottomBuilder;
    return Scaffold(
      // Tab pages paint their own background; this only shows if one
      // doesn't fill the body.
      backgroundColor: AppColors.ghost,
      body: child,
      bottomNavigationBar: builder == null
          ? defaultBottom
          : Builder(builder: (context) => builder(context, defaultBottom)),
    );
  }
}
