import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/route_guard.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/features/home/presentation/pages/home_page.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Builds the app's [GoRouter].
///
/// Later specs plug in through [RouteGuard]s and a `refreshListenable`
/// without changing the route table (contracts/app-shell.md). Any location
/// without a route shows [NotFoundPage].
abstract final class AppRouter {
  /// Creates the router, starting at [AppRoutes.homePath].
  ///
  /// [flavor] is passed to the pages that show flavor-dependent options,
  /// and [errorReporter] to the home page's test error button, so no widget
  /// has to read either from the service locator.
  ///
  /// [guards] run on every navigation, in order, and the first non-null
  /// result is the redirect (see [RouteGuard]). When [refreshListenable]
  /// notifies, the guards run again on the current location; spec 003
  /// passes the session state here, so signing out leaves protected pages.
  static GoRouter create({
    required Flavor flavor,
    required ErrorReporter errorReporter,
    List<RouteGuard> guards = const [],
    Listenable? refreshListenable,
  }) {
    return GoRouter(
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
        GoRoute(
          name: AppRoutes.home,
          path: AppRoutes.homePath,
          builder: (_, _) => BlocProvider<ConnectivityCubit>(
            // The only getIt call site: a route-scoped cubit (CLAUDE.md §4).
            create: (_) => sl<ConnectivityCubit>(),
            child: HomePage(flavor: flavor, errorReporter: errorReporter),
          ),
        ),
      ],
    );
  }
}
