import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/tab_message_page.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// What a guest sees on Saved, Applications and Profile (FR-041,
/// contracts/auth-routing.md): the tab's icon, the guest title, what an
/// account is needed for there, and "Sign in" and "Create account".
///
/// Both buttons push their screen with the tab as the return location, so
/// back returns to the tab as a guest (US8 #4) and finishing returns to it
/// signed in (US8 #3). Specs 005, 007 and 010 keep showing it to guests
/// when they replace the placeholders.
class GuestTabPrompt extends StatelessWidget {
  /// Creates the prompt for [tab]. Explore is open to guests, so it has
  /// none.
  const GuestTabPrompt({required this.tab, super.key})
    : assert(tab != AppTab.explore, 'Guests may use Explore.');

  /// The tab the prompt stands in for.
  final AppTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final router = GoRouter.of(context);
    void open(String path) =>
        unawaited(router.push(AppRoutes.withFrom(path, tab.path)));

    return TabMessagePage(
      tab: tab,
      child: AppEmptyState(
        icon: tab.icon,
        title: l10n.guestPromptTitle,
        body: _body(l10n),
        primaryLabel: l10n.guestPromptSignIn,
        onPrimary: () => open(AppRoutes.signInPath),
        secondaryLabel: l10n.guestPromptCreateAccount,
        onSecondary: () => open(AppRoutes.signUpPath),
      ),
    );
  }

  String _body(AppLocalizations l10n) => switch (tab) {
    AppTab.saved => l10n.guestPromptSavedBody,
    AppTab.applications => l10n.guestPromptApplicationsBody,
    // Explore is excluded by the constructor's assert.
    AppTab.profile || AppTab.explore => l10n.guestPromptProfileBody,
  };
}
