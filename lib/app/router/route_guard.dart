import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// A rule that can send navigation somewhere else before a page is shown.
///
/// Guards are registered with `AppRouter.create(guards: ...)`. On every
/// navigation, and whenever the router's `refreshListenable` notifies, the
/// router asks them in registration order:
///
/// - Return a location (for example `/login`) to redirect there.
/// - Return null to let navigation continue; the next guard is asked.
///
/// The first non-null result wins and the guards after it are not asked.
/// A redirect is itself navigation, so the guards run again on the target:
/// a guard must return null once the location is the one it wants, or the
/// router loops until its redirect limit.
///
/// This is the single extension point for the launch decision: spec 003
/// adds an `AuthGuard` here (contracts/app-shell.md).
// A class, not a function type, so guards with dependencies (AuthGuard
// reads the session) can be registered in get_it and mocked in tests.
// ignore: one_member_abstracts
abstract class RouteGuard {
  /// Returns where to redirect for [state], or null for no redirect.
  String? redirect(BuildContext context, GoRouterState state);
}
