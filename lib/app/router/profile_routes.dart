import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/route_placeholder_page.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:go_router/go_router.dart';

/// Spec 009's screens outside the tab roots: Profile details, Connected
/// accounts, Delete account and its identity step, and Contact us
/// (contracts/ui-routes.md).
///
/// They are top level, on the root navigator, so they cover the tab bar.
/// `accessOf` makes `/profile/…` account-only and `/contact` open to guests.
/// Each builds a [RoutePlaceholderPage] until its story replaces it.
abstract final class ProfileRoutes {
  /// The top-level routes.
  static List<RouteBase> rootRoutes() => [
    GoRoute(
      name: AppRoutes.profileDetails,
      path: AppRoutes.profileDetailsPath,
      builder: (context, _) =>
          RoutePlaceholderPage(title: context.l10n.profileDetailsTitle),
    ),
    GoRoute(
      name: AppRoutes.connectedAccounts,
      path: AppRoutes.connectedAccountsPath,
      builder: (context, _) =>
          RoutePlaceholderPage(title: context.l10n.connectedTitle),
    ),
    GoRoute(
      name: AppRoutes.deleteAccount,
      path: AppRoutes.deleteAccountPath,
      builder: (context, _) =>
          RoutePlaceholderPage(title: context.l10n.deleteAccountTitle),
    ),
    GoRoute(
      name: AppRoutes.deleteAccountConfirm,
      path: AppRoutes.deleteAccountConfirmPath,
      builder: (context, _) =>
          RoutePlaceholderPage(title: context.l10n.deleteAccountConfirmTitle),
    ),
    GoRoute(
      name: AppRoutes.contact,
      path: AppRoutes.contactPath,
      builder: (context, _) =>
          RoutePlaceholderPage(title: context.l10n.contactTitle),
    ),
  ];
}
