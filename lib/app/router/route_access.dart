import 'package:apply_uni_app/app/router/app_routes.dart';

/// Who may open a location (contracts/auth-routing.md, "Routes added").
enum RouteAccess {
  /// The auth screens: open with or without a session.
  public,

  /// Open to guests too: the tab roots, the launch location that redirects
  /// to Explore, notifications and every catalogue screen (under
  /// `/explore/`).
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
  // Contact us: a guest may write too (spec 009 FR-052a).
  AppRoutes.contactPath,
};

/// The catalogue's screens sit under this prefix (spec 005).
const String _explorePrefix = '${AppRoutes.explorePath}/';

/// The access class of [path], or of a location's path when it carries a
/// query (spec 005 contracts/catalogue-routing.md §2). The rules, in order:
///
/// 1. the auth screens are public;
/// 1b. so are the social sign-in's three in-flow screens (spec 009);
/// 2. `/`, the tab roots, `/notifications` and `/contact` are
///    guest-allowed;
/// 3. any catalogue path (under `/explore/`) is guest-allowed, including
///    spec 006's pick-universities and compare screens;
/// 4. anything else is account-only, so later specs are protected by
///    default: spec 006's `/apply` screens and spec 009's `/profile/…`
///    screens are. Account created is account-only too: it needs a new
///    account.
///
/// Spec 006 removed the old rule that made a catalogue path ending in
/// `apply` (P.6) account-only.
RouteAccess accessOf(String path) {
  final uri = Uri.tryParse(path);
  final bare = uri?.path ?? path;
  if (AppRoutes.authPaths.contains(bare)) return RouteAccess.public;
  // The social sign-in's in-flow screens: opened signed out, guarded by the
  // pending sign-in itself, and never a return path (spec 009 R17).
  if (AppRoutes.socialFlowPaths.contains(bare)) return RouteAccess.public;
  if (_guestAllowedPaths.contains(bare)) return RouteAccess.guestAllowed;
  if (bare.startsWith(_explorePrefix)) return RouteAccess.guestAllowed;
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
/// The three in-flow social sign-in screens (`/complete-account`,
/// `/link-account`, `/link-existing`) aren't either: each needs the pending
/// sign-in that a new session no longer holds (spec 009 R17).
///
/// The own-account reset (`/profile/change-password/reset` and below) isn't
/// either: its steps live in a flow that a new sign-in can't resume, so
/// returning there would drop the student on reset step 1 (spec 004
/// contracts/recovery-routing.md §1).
///
/// A document's preview is `/documents/<digits>` (a file id, at most nine
/// digits). Any other segment, such as the old `/documents/passport`, is
/// refused even though the route's pattern matches it: the route would only
/// redirect it to My documents (spec 007 contracts/routing-and-slots.md §1).
bool isValidReturnPath(String? from, RouteMatcher matches) {
  if (from == null || !from.startsWith('/')) return false;
  final uri = Uri.tryParse(from);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return false;
  if (AppRoutes.authPaths.contains(uri.path) ||
      uri.path == AppRoutes.accountCreatedPath ||
      AppRoutes.socialFlowPaths.contains(uri.path) ||
      _isOwnAccountReset(uri.path) ||
      _isBadDocumentPreview(uri.path)) {
    return false;
  }
  return matches(from);
}

final RegExp _documentIdPattern = RegExp(r'^[0-9]{1,9}$');

/// Whether [segment] is a file id in a preview path: digits only, one to
/// nine of them (spec 007 contracts/routing-and-slots.md §1).
bool isDocumentPreviewId(String? segment) =>
    segment != null && _documentIdPattern.hasMatch(segment);

// Whether [path] sits under `/documents/` with a segment that is not a file
// id.
bool _isBadDocumentPreview(String path) {
  const prefix = '${AppRoutes.documentsPath}/';
  if (!path.startsWith(prefix)) return false;
  return !isDocumentPreviewId(path.substring(prefix.length));
}

bool _isOwnAccountReset(String path) =>
    path == AppRoutes.changePasswordResetPath ||
    path.startsWith('${AppRoutes.changePasswordResetPath}/');
