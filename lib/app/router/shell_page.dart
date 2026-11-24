import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/app_shell_scaffold.dart';
import 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// The tabbed shell's page: binds go_router's [StatefulNavigationShell] to
/// the plain-valued [AppShellScaffold] (research R10).
///
/// The tabs come from [AppTab.values], whose order is also the shell
/// route's branch order, so tab index `i` is always branch `i`.
///
/// System back follows R10: inside a branch the branch's own navigator pops
/// first, so this page only sees a back press at a branch root. There it
/// goes to Explore (branch 0) from any other tab, and at Explore's root it
/// lets the pop through so the system closes the app.
///
/// [exploreBar] sits above the tab bar while Explore's branch is current
/// (its root and the field results): spec 006's selection bar (AP.5,
/// FR-006 names Explore among the tab screens).
///
/// [savedBottom] decides the bottom slot while the Saved tab is current: spec
/// 006's F.2 swaps the tab bar for its Compare bar there (`SavedPickBottom`).
/// The other tabs always keep the tab bar.
class ShellPage extends StatelessWidget {
  /// Creates the shell page around [navigationShell].
  const ShellPage({
    required this.navigationShell,
    this.exploreBar,
    this.savedBottom,
    super.key,
  });

  /// The shell route's navigation state and the current branch's navigator.
  final StatefulNavigationShell navigationShell;

  /// A bar above the tab bar on Explore, or null for none.
  final Widget? exploreBar;

  /// Builds the bottom slot on the Saved tab from the tab bar it is given,
  /// or null to keep the tab bar there.
  final Widget Function(BuildContext context, Widget tabBar)? savedBottom;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentIndex = navigationShell.currentIndex;
    return PopScope(
      // Only Explore's root may close the app; any other tab root goes back
      // to Explore first (US3 #5).
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: AppShellScaffold(
        currentIndex: currentIndex,
        // Re-tapping the active tab resets its branch to the root (FR-036);
        // tapping another tab restores that branch's stack as it was left.
        onTabSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        tabs: [
          for (final tab in AppTab.values)
            AppTabItem(icon: tab.icon, label: tab.label(l10n)),
        ],
        aboveTabBar: AppTab.values[currentIndex] == AppTab.explore
            ? exploreBar
            : null,
        bottomBuilder: AppTab.values[currentIndex] == AppTab.saved
            ? savedBottom
            : null,
        child: navigationShell,
      ),
    );
  }
}
