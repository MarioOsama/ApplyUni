/// Route names and paths, so navigation never spells them inline.
///
/// Navigate by name (`context.goNamed(AppRoutes.home)`); the path constants
/// exist for the router table and deep links.
abstract final class AppRoutes {
  /// Name of the home route.
  static const String home = 'home';

  /// Path of the home route, which is also the launch location.
  static const String homePath = '/';
}
