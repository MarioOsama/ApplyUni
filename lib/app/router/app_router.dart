import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/features/home/presentation/pages/home_page.dart';
import 'package:go_router/go_router.dart';

/// Builds the app's [GoRouter].
///
/// Guards, `refreshListenable` and the not-found page are added in US4
/// (contracts/app-shell.md).
abstract final class AppRouter {
  /// Creates the router, starting at [AppRoutes.homePath].
  ///
  /// [flavor] is passed to the pages that show flavor-dependent options,
  /// and [errorReporter] to the home page's test error button, so no widget
  /// has to read either from the service locator.
  static GoRouter create({
    required Flavor flavor,
    required ErrorReporter errorReporter,
  }) {
    return GoRouter(
      initialLocation: AppRoutes.homePath,
      routes: [
        GoRoute(
          name: AppRoutes.home,
          path: AppRoutes.homePath,
          builder: (_, _) =>
              HomePage(flavor: flavor, errorReporter: errorReporter),
        ),
      ],
    );
  }
}
