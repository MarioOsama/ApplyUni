import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:apply_uni_app/app/router/route_guard.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Sends each location where the session allows (contracts/auth-routing.md,
/// "Guard rules"; first match wins).
///
/// 8. expired, anywhere but a public route → Sign in with the expired
///    message and the return location. Checked first, so an expiry on a
///    dev route ends there too (T054);
/// 1. dev routes in the dev flavor: no redirect;
/// 12. account deleted, anywhere but a public route → Welcome, whether or
///     not it was seen before (spec 009; checked right after rule 1, so
///     its toast shows there);
/// 2. a new account anywhere but Account created → Account created,
///    carrying the return location;
/// 3. signed in, on an auth route or Account created → the return
///    location when it is valid and allowed, else Explore;
/// 4. signed in, anywhere else: no redirect;
/// 5. a guest, on a guest-allowed or a public route: no redirect, so a
///    guest prompt or a link can open Sign in and Create account;
/// 6. a guest, on an account-only route → Sign in with the return
///    location (US4 #5);
/// 7. signed out, on a public route: no redirect;
/// 9. signed out, Welcome not yet seen, on a guest-allowed route (the plain
///    launch) → Welcome (FR-031);
/// 10. signed out, on a guest-allowed route → Sign in;
/// 11. signed out, on an account-only route → Sign in with the return
///     location.
///
/// A return location is kept only when [isValidReturnPath] accepts it: a
/// path with a route that isn't an auth route or Account created.
///
/// A screen pushed over a location doesn't change the router's location.
/// So when the guard re-runs on the location already shown, as when the
/// session expires, rule 8 returns to the screen on top (FR-028).
///
/// The guard can't remove a screen pushed over the location, so leaving
/// Sign in or Create account after "Continue as guest", or after signing in
/// on a pushed one, is `AuthScreenExit`'s (contracts/auth-routing.md).
class AuthGuard implements RouteGuard {
  /// Creates the guard.
  ///
  /// [authState] reads the current session; [onboarding] whether Welcome
  /// was seen. [isDevFlavor] lets the dev routes through (rule 1).
  ///
  /// [matcher] tells whether the router has a route for a path, for the
  /// return location. Without it the guard asks the router found in the
  /// redirect's context, and drops the return location when there is none.
  /// Tests pass a fake.
  AuthGuard({
    required AuthState Function() authState,
    required OnboardingStatus onboarding,
    required bool isDevFlavor,
    RouteMatcher? matcher,
  }) : _authState = authState,
       _onboarding = onboarding,
       _isDevFlavor = isDevFlavor,
       _matcher = matcher;

  final AuthState Function() _authState;
  final OnboardingStatus _onboarding;
  final bool _isDevFlavor;
  final RouteMatcher? _matcher;

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    final router = GoRouter.maybeOf(context);
    return redirectFor(
      state.uri,
      _matcher ?? _matcherFrom(context),
      shown: router == null ? null : _shownOver(router, state.uri),
    );
  }

  /// Where [location] leads for the current session, or `null` to stay.
  /// [matches] tells whether a return location has a route. [shown] is the
  /// screen on top when [location] is the one already shown; rule 8
  /// returns there, and rule 2 takes its return location from it.
  String? redirectFor(Uri location, RouteMatcher matches, {Uri? shown}) {
    final path = location.path;
    final access = accessOf(path);
    final session = _authState();

    // Rule 8: an expired session, at launch or during use, lands on Sign
    // in with the expired message, and comes back once signed in.
    if (session case Unauthenticated(
      reason: UnauthReason.expired,
    ) when access != RouteAccess.public) {
      final target = (shown ?? location).toString();
      return Uri(
        path: AppRoutes.signInPath,
        queryParameters: {
          AppRoutes.reasonQuery: AppRoutes.reasonExpired,
          if (isValidReturnPath(target, matches)) AppRoutes.fromQuery: target,
        },
      ).toString();
    }

    // Rule 1.
    if (_isDevFlavor && _isDevPath(path)) return null;

    switch (session) {
      case Authenticated(:final isNewAccount, :final returnAllowed):
        // Rule 2: keep Account created on screen until "Start exploring".
        // The return comes from the screen on top: a Create account pushed
        // over another screen carries its own `from` (spec 005 FR-027:
        // Apply's, not the P.1 below it).
        if (isNewAccount) {
          if (path == AppRoutes.accountCreatedPath) return null;
          return AppRoutes.withFrom(
            AppRoutes.accountCreatedPath,
            _returnTarget(shown ?? location, matches),
          );
        }
        // Rule 3.
        if (access == RouteAccess.public ||
            path == AppRoutes.accountCreatedPath) {
          final from = location.queryParameters[AppRoutes.fromQuery];
          return returnAllowed && isValidReturnPath(from, matches)
              ? from
              : AppRoutes.explorePath;
        }
        // Rule 4.
        return null;

      case Guest():
        return switch (access) {
          // Rule 5.
          RouteAccess.public || RouteAccess.guestAllowed => null,
          // Rule 6.
          RouteAccess.accountOnly => _signInReturningTo(location, matches),
        };

      case Unauthenticated(reason: UnauthReason.accountDeleted)
          when access != RouteAccess.public:
        // Rule 12.
        return AppRoutes.welcomePath;

      case Unauthenticated():
        return switch (access) {
          // Rule 7.
          RouteAccess.public => null,
          // Rules 9 and 10.
          RouteAccess.guestAllowed =>
            _onboarding.seen ? AppRoutes.signInPath : AppRoutes.welcomePath,
          // Rule 11: the target comes back after sign-in, even before
          // onboarding (FR-027 wins over FR-031).
          RouteAccess.accountOnly => _signInReturningTo(location, matches),
        };
    }
  }

  /// Where a new account returns once Account created is done: the `from`
  /// of the auth route it came through, or the location it was sent from.
  /// Neither is kept unless it is a valid return path.
  static String? _returnTarget(Uri location, RouteMatcher matches) {
    final candidate = accessOf(location.path) == RouteAccess.public
        ? location.queryParameters[AppRoutes.fromQuery]
        : location.toString();
    return isValidReturnPath(candidate, matches) ? candidate : null;
  }

  /// Sign in, returning to [location] once signed in when it is a valid
  /// return path.
  static String _signInReturningTo(Uri location, RouteMatcher matches) {
    final target = location.toString();
    return AppRoutes.withFrom(
      AppRoutes.signInPath,
      isValidReturnPath(target, matches) ? target : null,
    );
  }

  /// The dev-only routes: `/dev`, everything under it, and each tab's
  /// `dev-sub` screen.
  static bool _isDevPath(String path) =>
      path == AppRoutes.devToolsPath ||
      path.startsWith('${AppRoutes.devToolsPath}/') ||
      path.endsWith('/${AppRoutes.devTabSubPath}');

  /// The screen on top of [router] when [location] is its location, or
  /// `null`. They differ when a screen was pushed over it.
  static Uri? _shownOver(GoRouter router, Uri location) {
    final delegate = router.routerDelegate;
    final shown = delegate.currentConfiguration;
    if (shown.isEmpty || shown.uri != location) return null;
    return delegate.state.uri;
  }

  /// A [RouteMatcher] that asks [router]'s route table.
  static RouteMatcher matcherOf(GoRouter router) => (path) {
    final uri = Uri.tryParse(path);
    return uri != null && !router.configuration.findMatch(uri).isError;
  };

  static RouteMatcher _matcherFrom(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    return router == null ? (_) => false : matcherOf(router);
  }
}
