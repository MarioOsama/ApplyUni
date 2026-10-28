import 'package:apply_uni_app/app/router/app_routes.dart';

/// Who may open a location (contracts/auth-routing.md, "Routes added").
enum RouteAccess {
  /// The auth screens: open with or without a session.
  public,

  /// Open to guests too: the tab roots, and the launch location that
  /// redirects to Explore.
  guestAllowed,

  /// Needs a signed-in student.
  accountOnly,
}

/// Paths guests may open. Later specs add their guest-allowed routes here
/// (005's Explore sub-screens, for example).
const Set<String> _guestAllowedPaths = {
  // `/` only redirects to Explore. As account-only, a plain launch would go
  // to Sign in with `from=/` before Welcome could open (rules 9 and 11).
  AppRoutes.homePath,
  AppRoutes.explorePath,
  AppRoutes.savedPath,
  AppRoutes.applicationsPath,
  AppRoutes.profilePath,
};

/// The access class of [path], or of a location's path when it carries a
/// query.
///
/// A path not in the table is account-only, so later specs are protected
/// by default. Account created is account-only too: it needs a new account.
RouteAccess accessOf(String path) {
  final bare = Uri.tryParse(path)?.path ?? path;
  if (AppRoutes.authPaths.contains(bare)) return RouteAccess.public;
  if (_guestAllowedPaths.contains(bare)) return RouteAccess.guestAllowed;
  return RouteAccess.accountOnly;
}

/// Whether the router has a route for a path.
typedef RouteMatcher = bool Function(String path);

/// Whether [from] may be reopened after signing in (FR-028, US4 #3).
///
/// It must be a path in this app, with no scheme or host, that isn't an
/// auth route or Account created (either would loop back through the
/// guard), and that [matches] finds a route for.
///
/// The own-account reset (`/profile/change-password/reset` and below) isn't
/// either: its steps live in a flow that a new sign-in can't resume, so
/// returning there would drop the student on reset step 1 (spec 004
/// contracts/recovery-routing.md §1).
bool isValidReturnPath(String? from, RouteMatcher matches) {
  if (from == null || !from.startsWith('/')) return false;
  final uri = Uri.tryParse(from);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return false;
  if (AppRoutes.authPaths.contains(uri.path) ||
      uri.path == AppRoutes.accountCreatedPath ||
      _isOwnAccountReset(uri.path)) {
    return false;
  }
  return matches(from);
}

bool _isOwnAccountReset(String path) =>
    path == AppRoutes.changePasswordResetPath ||
    path.startsWith('${AppRoutes.changePasswordResetPath}/');
