import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/route_placeholder_page.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:go_router/go_router.dart';

/// The three in-flow screens of Google and Apple sign-in (spec 009
/// contracts/ui-routes.md): Complete your account, "You already have an
/// account" and "Link your existing account".
///
/// Top level, on the root navigator, beside Account created. `accessOf`
/// makes them public and `isValidReturnPath` refuses them as a return path.
/// Each builds a [RoutePlaceholderPage] until its story replaces it; the
/// pending-sign-in guard comes with those stories.
abstract final class SocialFlowRoutes {
  /// The top-level routes.
  static List<RouteBase> rootRoutes() => [
    GoRoute(
      name: AppRoutes.completeAccount,
      path: AppRoutes.completeAccountPath,
      builder: (context, _) =>
          RoutePlaceholderPage(title: context.l10n.completeAccountTitle),
    ),
    GoRoute(
      name: AppRoutes.linkAccount,
      path: AppRoutes.linkAccountPath,
      builder: (context, _) =>
          RoutePlaceholderPage(title: context.l10n.linkAccountTitle),
    ),
    GoRoute(
      name: AppRoutes.linkExisting,
      path: AppRoutes.linkExistingPath,
      builder: (context, _) =>
          RoutePlaceholderPage(title: context.l10n.linkExistingTitle),
    ),
  ];
}
