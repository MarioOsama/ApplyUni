import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/account_routes.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/applications_routes.dart';
import 'package:apply_uni_app/app/router/apply_routes.dart';
import 'package:apply_uni_app/app/router/auth_routes.dart';
import 'package:apply_uni_app/app/router/catalogue_routes.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/app/router/documents_routes.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/profile_routes.dart';
import 'package:apply_uni_app/app/router/recovery_email_handoff.dart';
import 'package:apply_uni_app/app/router/route_guard.dart';
import 'package:apply_uni_app/app/router/saved_pick_bottom.dart';
import 'package:apply_uni_app/app/router/shell_page.dart';
import 'package:apply_uni_app/app/router/social_flow_routes.dart';
import 'package:apply_uni_app/app/router/tab_root_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_picks_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Builds the app's [GoRouter]: the tabbed shell, the launch redirect and,
/// in the dev build only, the dev routes (contracts/app-shell.md).
///
/// Later specs plug in through [RouteGuard]s and a `refreshListenable`
/// without changing the route table. Any location without a route shows
/// [NotFoundPage].
abstract final class AppRouter {
  /// The root navigator's key, which the router created by [create] owns.
  ///
  /// It is static so flow and detail routes can set `parentNavigatorKey:
  /// AppRouter.rootNavigatorKey` and cover the tab bar (FR-034) without
  /// being handed the router. A [GlobalKey] can be mounted only once, so
  /// only one router from [create] may be on screen at a time; tests build
  /// one router per test and dispose it.
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  /// Creates the router, starting at [AppRoutes.homePath].
  ///
  /// [flavor] is passed to the pages that show flavor-dependent options,
  /// and [errorReporter] to the signed-in Profile page's test error button,
  /// so no widget has to read either from the service locator.
  ///
  /// [guards] run on every navigation, in order, and the first non-null
  /// result is the redirect (see [RouteGuard]). When [refreshListenable]
  /// notifies, the guards run again on the current location; spec 003
  /// passes the session state here, so signing out leaves protected pages.
  ///
  /// [onboarding] is marked as seen when Sign in or Create account is
  /// reached (spec 003, FR-033); the session's guard reads it.
  ///
  /// [dev] adds the dev-only routes and the placeholders' "Dev tools"
  /// entry. Only `main_dev.dart` passes it (research R11), so it must be
  /// null in any other flavor.
  static GoRouter create({
    required Flavor flavor,
    required ErrorReporter errorReporter,
    List<RouteGuard> guards = const [],
    Listenable? refreshListenable,
    OnboardingStatus? onboarding,
    DevRoutes? dev,
  }) {
    assert(
      dev == null || flavor == Flavor.dev,
      'Dev routes are only for the dev flavor (FR-049).',
    );
    // One per router: Sign in and the link screens fill it, the reset flow
    // empties it (spec 004 contracts/recovery-routing.md §2).
    final recoveryEmail = RecoveryEmailHandoff();
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      // A route pushed by the platform (a deep link, `flutter run --route`)
      // takes precedence over this, which is what makes deep links open the
      // right page. Don't set overridePlatformDefaultLocation.
      initialLocation: AppRoutes.homePath,
      refreshListenable: refreshListenable,
      redirect: (context, state) {
        for (final guard in guards) {
          final target = guard.redirect(context, state);
          if (target != null) return target;
        }
        return null;
      },
      errorBuilder: (_, _) => const NotFoundPage(),
      routes: [
        // `/` stays the launch location so the guards above decide on it
        // first (spec 003's AuthGuard); only when they let it through does
        // this route-level redirect open the Explore tab (research R10).
        GoRoute(
          name: AppRoutes.home,
          path: AppRoutes.homePath,
          redirect: (_, _) => AppRoutes.explorePath,
        ),
        StatefulShellRoute.indexedStack(
          builder: (_, _, navigationShell) => MultiBlocProvider(
            // Route-scoped cubits from getIt (CLAUDE.md §4). The shell
            // provides them, so every tab page and sub-screen shares one
            // connectivity watcher, and Explore's selection bar (spec 006,
            // AP.5) one selection, for the shell's lifetime.
            providers: [
              BlocProvider<ConnectivityCubit>(
                create: (_) => sl<ConnectivityCubit>(),
              ),
              BlocProvider<SelectionCubit>(create: (_) => sl<SelectionCubit>()),
              // Saved's list and F.2's pick mode (spec 006 US7, US8). The
              // shell provides it, not the Saved tab, because the shell's
              // bottom slot swaps the tab bar for the Compare bar while the
              // student is picking. Lazy, and read only for a signed-in
              // student on Saved, so a guest never makes it (nor its
              // `Wishlist` request); it loads the list when first read.
              BlocProvider<SavedCubit>(
                create: (_) {
                  final cubit = sl<SavedCubit>();
                  unawaited(cubit.start());
                  return cubit;
                },
              ),
              // The Applications tab's list (spec 007 US1). The shell provides
              // it, like Saved's, and it is lazy: only the signed-in
              // Applications tab reads it, so a guest never makes it (nor
              // its `Application/mine` request). It does not load here: the
              // page loads once when it is first built, which only a
              // signed-in student reaches, so a student who signs in after
              // another one never sees the earlier list.
              BlocProvider<ApplicationsCubit>(
                create: (_) => sl<ApplicationsCubit>(),
              ),
              // The summary line of Profile's "My documents" row (spec 007
              // US4). Lazy, and read only by that row on a signed-in
              // Profile, so a guest never makes it (nor its
              // `Documents/mine` request). It does not load here: the row
              // loads it once in its `initState`.
              BlocProvider<DocumentsSummaryCubit>(
                create: (_) => sl<DocumentsSummaryCubit>(),
              ),
              // Runs F.2's "Compare {n} programmes" for the bar above; the
              // Saved feature never meets compare. Created when first used.
              BlocProvider<ComparePicksCubit>(
                create: (_) => sl<ComparePicksCubit>(),
              ),
            ],
            child: ShellPage(
              navigationShell: navigationShell,
              exploreBar: const SelectionBar(onContinue: continueToApply),
              savedBottom: SavedPickBottom.builder,
            ),
          ),
          // AppTab's order is the branch order, which ShellPage relies on.
          branches: [
            for (final tab in AppTab.values)
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    name: tab.routeName,
                    path: tab.path,
                    builder: (_, _) => tab == AppTab.explore
                        // Explore is the catalogue (spec 005, U.1).
                        ? CatalogueRoutes.explorePage(devEntry: dev?.entry)
                        : TabRootPage(
                            tab: tab,
                            flavor: flavor,
                            errorReporter: errorReporter,
                            devEntry: dev?.entry,
                          ),
                    // Nested, so the dev sub-screen and the field results
                    // open inside the branch with the tab bar visible; the
                    // other catalogue screens cover it (spec 005).
                    routes: [
                      ...?dev?.tabSubRoutes(tab),
                      if (tab == AppTab.explore) ...[
                        ...CatalogueRoutes.exploreChildren(),
                        ...ApplyRoutes.exploreChildren(),
                      ],
                      // One application's details covers the tab bar (spec
                      // 007 US2); account-only.
                      if (tab == AppTab.applications)
                        ...ApplicationsRoutes.applicationsChildren(),
                    ],
                  ),
                ],
              ),
          ],
        ),
        // The auth screens: top level, on the root navigator, outside the
        // shell (contracts/auth-routing.md).
        ...AuthRoutes.routes(
          dev,
          onboarding: onboarding,
          recoveryEmail: recoveryEmail,
        ),
        // Google and Apple sign-in's in-flow screens (spec 009): public, and
        // never a return path. They hand an email to the same password reset.
        ...SocialFlowRoutes.rootRoutes(recoveryEmail: recoveryEmail),
        // The account screens (spec 004): top level too, so they cover the
        // tab bar; account-only by default.
        ...AccountRoutes.routes(),
        // Notifications (spec 005 G.6, spec 008 N.2): top level, guest-allowed.
        ...CatalogueRoutes.rootRoutes(),
        // The application form, Review and Sent (spec 006): top level, on
        // the root navigator, account-only by default.
        ...ApplyRoutes.rootRoutes(),
        // My documents (spec 007): top level, on the root navigator,
        // account-only by default.
        ...DocumentsRoutes.rootRoutes(),
        // Profile details, Connected accounts, Delete account and Contact us
        // (spec 009): top level; `/contact` is guest-allowed, the rest
        // account-only.
        ...ProfileRoutes.rootRoutes(),
        // Top level, on the root navigator, so they cover the tab bar.
        ...?dev?.routes,
      ],
    );
  }
}
