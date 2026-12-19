import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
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
  /// Creates the services. [push] defaults to [DevPushServices.none], which
  /// answers nothing, so a dev page built without it (a test) still works.
  const DevServices({
    required this.simulateSessionExpiry,
    required this.socialAuth,
    this.push = DevPushServices.none,
  });

  /// Signals that the server rejected the session, as a 401 on the current
  /// token would (spec 003, US5).
  final VoidCallback simulateSessionExpiry;

  /// What the Notifications dev tools read and change (spec 008, T052).
  final DevPushServices push;

  /// The Google and Apple sign-in the "Firebase sign-in token" action runs
  /// (spec 009, T010, research R20). Built for the dev flavor only.
  final SocialAuthService socialAuth;
}

/// The push service as Dev tools needs it (spec 008, research R20), handed
/// over by `bootstrap` so no dev widget reads the service locator.
///
/// The push address is personal data: [address] hands it to the one caller
/// that copies it to the clipboard, and nothing here logs or shows it.
@immutable
class DevPushServices {
  /// Creates the services.
  const DevPushServices({
    required this.addressSent,
    required this.address,
    required this.showPrePromptAgain,
  });

  /// Services that find nothing: no address was sent, none is held, and
  /// there is no flag to clear.
  static const DevPushServices none = DevPushServices(
    addressSent: _no,
    address: _noAddress,
    showPrePromptAgain: _nothing,
  );

  /// Whether the push address was sent with the last successful sign-in and
  /// has not been cancelled since (the "address in use" flag, R7). A
  /// sign-out that cancels it makes this false again.
  final Future<bool> Function() addressSent;

  /// The phone's push address, fetched when it is not held yet; null when the
  /// phone has none.
  final Future<String?> Function() address;

  /// Forgets that the pre-prompt (N.6) was shown, so it is due again.
  final Future<void> Function() showPrePromptAgain;

  static Future<bool> _no() async => false;
  static Future<String?> _noAddress() async => null;
  static Future<void> _nothing() async {}
}
