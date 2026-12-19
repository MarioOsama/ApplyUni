import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// The four tabs of the app shell, in tab-bar order (data-model §8).
///
/// The declaration order is the branch order of the shell route and the
/// order of the tab bar, so it must match the design's TabBar; right-to-left
/// layouts mirror it on their own. Each tab carries everything the shell
/// and its placeholder page need, so neither spells a path, icon or string.
enum AppTab {
  /// Discover universities (spec 005).
  explore(
    icon: AppIcons.compass,
    path: AppRoutes.explorePath,
    routeName: AppRoutes.explore,
  ),

  /// Saved universities and programmes (spec 005, CLAUDE.md v1.7).
  saved(
    icon: AppIcons.heart,
    path: AppRoutes.savedPath,
    routeName: AppRoutes.saved,
  ),

  /// The student's applications and their status (spec 007).
  applications(
    icon: AppIcons.fileText,
    path: AppRoutes.applicationsPath,
    routeName: AppRoutes.applications,
  ),

  /// Profile and settings (spec 010).
  profile(
    icon: AppIcons.circleUser,
    path: AppRoutes.profilePath,
    routeName: AppRoutes.profile,
  );

  const AppTab({
    required this.icon,
    required this.path,
    required this.routeName,
  });

  /// The tab-bar icon, also used by the tab's placeholder page.
  final IconData icon;

  /// The path of the tab's branch root route.
  final String path;

  /// The name of the tab's branch root route.
  final String routeName;

  /// The tab's localized label, shown in the tab bar and as the
  /// placeholder page's title.
  String label(AppLocalizations l10n) => switch (this) {
    AppTab.explore => l10n.tabExplore,
    AppTab.saved => l10n.tabSaved,
    AppTab.applications => l10n.tabApplications,
    AppTab.profile => l10n.tabProfile,
  };

  /// The localized body of the tab's "coming soon" placeholder page, until
  /// the tab's own spec replaces it.
  String placeholderBody(AppLocalizations l10n) => switch (this) {
    AppTab.explore => l10n.placeholderExploreBody,
    AppTab.saved => l10n.placeholderSavedBody,
    AppTab.applications => l10n.placeholderApplicationsBody,
    AppTab.profile => l10n.placeholderProfileBody,
  };
}
