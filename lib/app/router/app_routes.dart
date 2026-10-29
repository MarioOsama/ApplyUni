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

  /// Name of the Welcome screen (A.1).
  static const String welcome = 'welcome';

  /// Path of the Welcome screen, on the root navigator.
  static const String welcomePath = '/welcome';

  /// Name of the How it works screen (A.2).
  static const String howItWorks = 'howItWorks';

  /// Path of the How it works screen, on the root navigator.
  static const String howItWorksPath = '/welcome/how-it-works';

  /// Name of the Create account screen (A.3).
  static const String signUp = 'signUp';

  /// Path of the Create account screen, on the root navigator. Takes
  /// [fromQuery] and [stepQuery].
  static const String signUpPath = '/sign-up';

  /// Name of the Account created screen (A.4).
  static const String accountCreated = 'accountCreated';

  /// Path of the Account created screen, on the root navigator. Takes
  /// [fromQuery].
  static const String accountCreatedPath = '/account-created';

  /// Name of the Sign in screen (A.5, A.10).
  static const String signIn = 'signIn';

  /// Path of the Sign in screen, on the root navigator. Takes [fromQuery]
  /// and [reasonQuery].
  static const String signInPath = '/sign-in';

  /// Name of the first password-reset step, the email (A.6, spec 004).
  static const String forgotPassword = 'forgotPassword';

  /// Path of the first password-reset step, on the root navigator. Takes
  /// [fromQuery].
  static const String forgotPasswordPath = '/forgot-password';

  /// Name of the password-reset code step (A.7).
  static const String forgotPasswordCode = 'forgotPasswordCode';

  /// Path of the password-reset code step.
  static const String forgotPasswordCodePath = '/forgot-password/code';

  /// Name of the password-reset new-password step (A.8).
  static const String forgotPasswordNew = 'forgotPasswordNew';

  /// Path of the password-reset new-password step.
  static const String forgotPasswordNewPath = '/forgot-password/new-password';

  /// Name of the password-updated screen (A.9).
  static const String forgotPasswordDone = 'forgotPasswordDone';

  /// Path of the password-updated screen.
  static const String forgotPasswordDonePath = '/forgot-password/done';

  /// Name of Change password (A.15, spec 004).
  static const String changePassword = 'changePassword';

  /// Path of Change password, on the root navigator so it covers the tab
  /// bar. Account-only.
  static const String changePasswordPath = '/profile/change-password';

  /// Name of the own-account reset's email step (FR-027).
  static const String changePasswordReset = 'changePasswordReset';

  /// Path of the own-account reset's email step. Account-only.
  static const String changePasswordResetPath =
      '/profile/change-password/reset';

  /// Name of the own-account reset's code step.
  static const String changePasswordResetCode = 'changePasswordResetCode';

  /// Path of the own-account reset's code step.
  static const String changePasswordResetCodePath =
      '/profile/change-password/reset/code';

  /// Name of the own-account reset's new-password step.
  static const String changePasswordResetNew = 'changePasswordResetNew';

  /// Path of the own-account reset's new-password step.
  static const String changePasswordResetNewPath =
      '/profile/change-password/reset/new-password';

  /// The paths of the public auth screens, open with or without a session.
  ///
  /// [accountCreatedPath] isn't one: it needs a new account. The four
  /// password-reset steps are: signed-out students and guests reset from
  /// them (spec 004 contracts/recovery-routing.md §1).
  static const Set<String> authPaths = {
    welcomePath,
    howItWorksPath,
    signUpPath,
    signInPath,
    forgotPasswordPath,
    forgotPasswordCodePath,
    forgotPasswordNewPath,
    forgotPasswordDonePath,
  };

  /// Query key of the location to return to after signing in.
  static const String fromQuery = 'from';

  /// [path] with the return location [from] as its [fromQuery], or [path]
  /// alone when [from] is null.
  static String withFrom(String path, String? from) => Uri(
    path: path,
    queryParameters: from == null ? null : {fromQuery: from},
  ).toString();

  /// Query key of why Sign in opened; see [reasonExpired].
  static const String reasonQuery = 'reason';

  /// The [reasonQuery] value for an expired session.
  static const String reasonExpired = 'expired';

  /// Query key of the onboarding step Create account shows (`3` from How
  /// it works).
  static const String stepQuery = 'step';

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

  /// Name of the dev-only Recovery screens (spec 004, T049).
  static const String devRecovery = 'devRecovery';

  /// Path of the dev-only Recovery screens, on the root navigator.
  static const String devRecoveryPath = '/dev/recovery';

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
