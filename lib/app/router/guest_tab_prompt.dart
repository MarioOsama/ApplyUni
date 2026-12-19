import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/tab_message_page.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// What a guest sees on Saved (G.4) and Applications (G.5): the tab's name
/// over what it holds, the tab's icon in a bubble, why an account is
/// needed there, and "Sign in" and "Create an account" (005 US8,
/// contracts/catalogue-routing.md §5). Profile has its own page
/// (`GuestProfileTabPage`, ST.2).
///
/// Both buttons push their screen with the tab as the return location, so
/// back returns to the tab as a guest (003 US8 #4) and finishing returns to
/// it signed in (003 US8 #3). The tab bar stays, with the tab active.
/// Specs 006 and 008 keep showing it to guests when they build the tabs.
class GuestTabPrompt extends StatelessWidget {
  /// Creates the prompt for [tab], Saved or Applications.
  const GuestTabPrompt({required this.tab, super.key})
    : assert(
        tab == AppTab.saved || tab == AppTab.applications,
        'Guests may use Explore; Profile is GuestProfileTabPage.',
      );

  /// The tab the prompt stands in for.
  final AppTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final router = GoRouter.of(context);
    void open(String path) =>
        unawaited(router.push(AppRoutes.withFrom(path, tab.path)));
    final isSaved = tab == AppTab.saved;

    return TabMessagePage(
      tab: tab,
      subtitle: isSaved
          ? l10n.guestSavedEyebrow
          : l10n.guestApplicationsEyebrow,
      atTop: true,
      child: AppEmptyState(
        icon: tab.icon,
        title: isSaved ? l10n.guestSavedTitle : l10n.guestApplicationsTitle,
        body: isSaved ? l10n.guestSavedBody : l10n.guestApplicationsBody,
        primaryLabel: l10n.guestPromptSignIn,
        onPrimary: () => open(AppRoutes.signInPath),
        secondaryLabel: l10n.accountPromptCreateAccount,
        onSecondary: () => open(AppRoutes.signUpPath),
      ),
    );
  }
}
