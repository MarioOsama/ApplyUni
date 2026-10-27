import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// The dev-only routes and entry point, handed to the router from outside.
///
/// The gallery, the Dev tools page and the tab test sub-screens live in
/// `lib/app/dev/`, which only `main_dev.dart` may import (research R11,
/// FR-049). So the router can't build them itself: `main_dev.dart` builds a
/// [DevRoutes] and passes it through `bootstrap` to `AppRouter.create`,
/// while `main_prod.dart` passes nothing. With nothing referencing
/// `lib/app/dev/` from the prod entry point, the compiler drops that code
/// from prod builds entirely, rather than merely leaving it unroutable.
///
/// This file must therefore never import `lib/app/dev/`; the token scan
/// (`tool/check_design_tokens.dart`) fails CI if it does.
@immutable
class DevRoutes {
  /// Creates the dev routes that `main_dev.dart` passes to the router.
  const DevRoutes({
    required this.routes,
    required this.tabSubRoutes,
    required this.entry,
  });

  /// Top-level routes on the root navigator (`/dev`, `/dev/gallery`,
  /// `/dev/flow`), so they cover the tab bar.
  final List<RouteBase> routes;

  /// The routes nested under the given tab's root (its `dev-sub` sample
  /// screen), so they open inside that tab's branch with the tab bar
  /// visible.
  final List<RouteBase> Function(AppTab tab) tabSubRoutes;

  /// Builds the "Dev tools" entry that the tab placeholder pages show; with
  /// no [DevRoutes] (prod), no entry is shown.
  final WidgetBuilder entry;
}

/// The app services the dev pages use, handed over by `bootstrap` after DI
/// (contracts/auth-routing.md, "Dev routes get their services from
/// bootstrap"), so no dev widget reads the service locator (CLAUDE.md §4).
@immutable
class DevServices {
  /// Creates the services.
  const DevServices({required this.simulateSessionExpiry});

  /// Signals that the server rejected the session, as a 401 on the current
  /// token would (spec 003, US5).
  final VoidCallback simulateSessionExpiry;
}
