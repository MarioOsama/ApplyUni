/// Route names and paths, so navigation never spells them inline.
///
/// Navigate by name (`context.goNamed(AppRoutes.explore)`); the path
/// constants exist for the router table and deep links
/// (contracts/app-shell.md).
abstract final class AppRoutes {
  /// Name of the home route.
  static const String home = 'home';

  /// Path of the home route, which is also the launch location.
  ///
  /// It stays the launch location so the guard chain still decides on it
  /// first (spec 003's `AuthGuard`); a route-level redirect then sends it to
  /// [explorePath] (research R10).
  static const String homePath = '/';

  /// Name of the Explore tab's root route (branch 0).
  static const String explore = 'explore';

  /// Path of the Explore tab's root route.
  static const String explorePath = '/explore';

  /// Name of the Saved tab's root route (branch 1).
  static const String saved = 'saved';

  /// Path of the Saved tab's root route.
  static const String savedPath = '/saved';

  /// Name of the Applications tab's root route (branch 2).
  static const String applications = 'applications';

  /// Path of the Applications tab's root route.
  static const String applicationsPath = '/applications';

  /// Name of the Profile tab's root route (branch 3).
  static const String profile = 'profile';

  /// Path of the Profile tab's root route.
  static const String profilePath = '/profile';

  /// Name of the dev-only Dev tools page.
  ///
  /// The dev routes exist only when `main_dev.dart` passes them in
  /// (research R11); in prod these locations reach the not-found page.
  static const String devTools = 'devTools';

  /// Path of the dev-only Dev tools page, on the root navigator.
  static const String devToolsPath = '/dev';

  /// Name of the dev-only component gallery.
  static const String devGallery = 'devGallery';

  /// Path of the dev-only component gallery, on the root navigator.
  static const String devGalleryPath = '/dev/gallery';

  /// Name of the dev-only sample flow screen, which covers the tab bar.
  static const String devFlow = 'devFlow';

  /// Path of the dev-only sample flow screen, on the root navigator.
  static const String devFlowPath = '/dev/flow';

  /// Name stem of the dev-only sample sub-screen nested in each tab.
  ///
  /// go_router rejects two routes with the same name, and this sub-screen
  /// is nested once per tab, so each copy is named with [devTabSubOf].
  static const String devTabSub = 'devTabSub';

  /// Path of the dev-only tab sub-screen, relative to its tab's root
  /// (`/<tab>/dev-sub`), so it stays inside the branch and keeps the tab
  /// bar visible.
  static const String devTabSubPath = 'dev-sub';

  /// The unique route name of the dev sub-screen nested in the tab whose
  /// root route is named [tabName] (for example [explore]).
  ///
  /// It takes the name, not an `AppTab`, so this file depends on nothing
  /// and `AppTab` can depend on it.
  static String devTabSubOf(String tabName) => '$devTabSub-$tabName';
}
