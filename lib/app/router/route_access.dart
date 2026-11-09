import 'package:apply_uni_app/app/router/app_routes.dart';

/// Who may open a location (contracts/auth-routing.md, "Routes added").
enum RouteAccess {
  /// The auth screens: open with or without a session.
  public,

  /// Open to guests too: the tab roots, the launch location that redirects
  /// to Explore, notifications and the catalogue's screens except Apply.
  guestAllowed,

  /// Needs a signed-in student.
  accountOnly,
}

/// The paths guests may open outside the catalogue.
const Set<String> _guestAllowedPaths = {
  // `/` only redirects to Explore. As account-only, a plain launch would go
  // to Sign in with `from=/` before Welcome could open (rules 9 and 11).
  AppRoutes.homePath,
  AppRoutes.explorePath,
  AppRoutes.savedPath,
  AppRoutes.applicationsPath,
  AppRoutes.profilePath,
  AppRoutes.notificationsPath,
};

/// The catalogue's screens sit under this prefix (spec 005).
const String _explorePrefix = '${AppRoutes.explorePath}/';

/// The last segment of the Apply location, the catalogue's one
/// account-only screen.
const String _applySegment = 'apply';

/// The access class of [path], or of a location's path when it carries a
/// query (spec 005 contracts/catalogue-routing.md §2). The rules, in order:
///
/// 1. the auth screens are public;
/// 2. `/`, the tab roots and `/notifications` are guest-allowed;
/// 3. a catalogue path ending in `apply` is account-only;
/// 4. any other catalogue path (under `/explore/`) is guest-allowed;
/// 5. anything else is account-only, so later specs are protected by
///    default. Account created is account-only too: it needs a new account.
RouteAccess accessOf(String path) {
  final uri = Uri.tryParse(path);
  final bare = uri?.path ?? path;
  if (AppRoutes.authPaths.contains(bare)) return RouteAccess.public;
  if (_guestAllowedPaths.contains(bare)) return RouteAccess.guestAllowed;
  if (bare.startsWith(_explorePrefix)) {
    final segments = uri?.pathSegments ?? const <String>[];
    final last = segments.lastWhere(
      (segment) => segment.isNotEmpty,
      orElse: () => '',
    );
    return last == _applySegment
        ? RouteAccess.accountOnly
        : RouteAccess.guestAllowed;
  }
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
