import 'package:apply_uni_app/app/dev/dev_language_switch.dart';
import 'package:apply_uni_app/app/dev/dev_open_location.dart';
import 'package:apply_uni_app/app/dev/notifications/push_address_tools.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The dev-only Dev tools page at `/dev` (research R11, FR-039).
///
/// It gathers what a reviewer needs before the feature screens exist:
///
/// - the **app-wide** language switch, which drives `LocaleCubit`, so the
///   whole shell is checked in Arabic, not just one subtree;
/// - a link to each tab's test sub-screen, opened inside that tab's branch;
/// - a link to the component gallery;
/// - a link to the sample flow, which covers the tab bar;
/// - a link to the Recovery screens, spec 004's pages in every state
///   without a real email;
/// - a link to the Catalogue screens, spec 005's screens in every state
///   without the server;
/// - a link to the Apply screens, spec 006's apply flow in every state
///   without an account or the server;
/// - a link to the Saved screens and one to the Compare screens, spec 006's
///   Saved tab, heart and comparison in every state without an account or
///   the server;
/// - a link to the Applications screens and one to the My documents screens,
///   spec 007's Applications tab, application page, document list, upload
///   flow and preview in every state without an account or the server;
/// - a link to the Notifications screens, spec 008's list in every state
///   without an account or the server;
/// - the Notifications tools, spec 008's push checks on a dev build: whether
///   the last sign-in sent the push address, copying it for a test push
///   (never shown or logged), and showing the pre-prompt again;
/// - "Firebase sign-in token", spec 009's capture action: it signs in with
///   Google or Apple and logs a fresh ID token at debug level, never shown;
/// - "Open location", which goes to any app location, as opening a
///   university or programme by its identifier would (spec 005, US6);
/// - "Simulate session expiry", which ends the session as a 401 on the
///   current token would (spec 003, US5).
///
/// Dev builds only: nothing prod compiles imports `lib/app/dev/`. The
/// section and link labels are English because the page is never
/// user-facing (R15); only the title, shown on the entry button too, is
/// localized.
class DevToolsPage extends StatelessWidget {
  /// Creates the Dev tools page. [onSimulateSessionExpiry] comes from
  /// bootstrap's `DevServices`.
  const DevToolsPage({
    required this.onSimulateSessionExpiry,
    this.push = DevPushServices.none,
    super.key,
  });

  /// Signals that the session expired.
  final VoidCallback onSimulateSessionExpiry;

  /// The push service the Notifications tools read and change (spec 008,
  /// T052).
  final DevPushServices push;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final headingStyle = context.appText.heading;

    return AppScaffold(
      navBar: AppAppBar.back(
        title: l10n.devToolsLabel,
        onBack: () => _back(context),
      ),
      body: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.screenMargin,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('App language', style: headingStyle),
            SizedBox(height: AppSpacing.s12),
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: DevLanguageSwitch(),
            ),
            SizedBox(height: AppSpacing.sectionGap),
            Text('Test screens', style: headingStyle),
            SizedBox(height: AppSpacing.s12),
            AppListCard(
              rows: [
                AppListRow(
                  title: 'Component gallery',
                  subtitle: 'Every token and component, EN/AR, 1.0/1.3',
                  leading: const AppRowLeading.icon(AppIcons.palette),
                  trailing: AppRowTrailing.chevron,
                  // Pushed, like the flow: closing comes back here.
                  onTap: () => context.pushNamed(AppRoutes.devGallery),
                ),
                for (final tab in AppTab.values)
                  AppListRow(
                    title: '${tab.label(l10n)} test sub-screen',
                    subtitle: 'Inside the tab, with the tab bar',
                    leading: AppRowLeading.icon(tab.icon),
                    trailing: AppRowTrailing.chevron,
                    // Go, not push: the sub-screen lives in the tab's
                    // branch, so the shell is rebuilt with that branch at
                    // `/<tab>/dev-sub`, and back then pops to the tab root.
                    onTap: () => context.goNamed(
                      AppRoutes.devTabSubOf(tab.routeName),
                    ),
                  ),
                AppListRow(
                  title: 'Flow test',
                  subtitle: 'Covers the tab bar',
                  leading: const AppRowLeading.icon(AppIcons.send),
                  trailing: AppRowTrailing.chevron,
                  // Pushed on top of this page, so closing the flow comes
                  // back here; the flow's close pops and needs a page
                  // below it.
                  onTap: () => context.pushNamed(AppRoutes.devFlow),
                ),
                AppListRow(
                  title: 'Recovery screens',
                  subtitle: 'Reset and Sign in states, no email sent',
                  leading: const AppRowLeading.icon(AppIcons.keyRound),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => context.pushNamed(AppRoutes.devRecovery),
                ),
                AppListRow(
                  title: 'Catalogue screens',
                  subtitle: 'Every 005 screen and state, no server',
                  leading: const AppRowLeading.icon(AppIcons.building2),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => context.pushNamed(AppRoutes.devCatalogue),
                ),
                AppListRow(
                  title: 'Apply screens',
                  subtitle: 'Every 006 apply screen and state, no server',
                  leading: const AppRowLeading.icon(AppIcons.fileText),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => context.pushNamed(AppRoutes.devApply),
                ),
                AppListRow(
                  title: 'Saved screens',
                  subtitle: 'Every 006 Saved screen and state, no server',
                  leading: const AppRowLeading.icon(AppIcons.heart),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => context.pushNamed(AppRoutes.devSaved),
                ),
                AppListRow(
                  title: 'Compare screens',
                  subtitle: 'Every 006 Compare screen and state, no server',
                  leading: const AppRowLeading.icon(AppIcons.columns3),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => context.pushNamed(AppRoutes.devCompare),
                ),
                AppListRow(
                  title: 'Applications screens',
                  subtitle:
                      'Every 007 Applications screen and state, no server',
                  leading: const AppRowLeading.icon(AppIcons.send),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => context.pushNamed(AppRoutes.devApplications),
                ),
                AppListRow(
                  title: 'My documents screens',
                  subtitle: 'Every 007 document screen and state, no server',
                  leading: const AppRowLeading.icon(AppIcons.folder),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => context.pushNamed(AppRoutes.devDocuments),
                ),
                AppListRow(
                  title: 'Notifications screens',
                  subtitle: 'Every 008 list screen and state, no server',
                  leading: const AppRowLeading.icon(AppIcons.bell),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => context.pushNamed(AppRoutes.devNotifications),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sectionGap),
            Text('Open location', style: headingStyle),
            SizedBox(height: AppSpacing.s12),
            const DevOpenLocation(),
            SizedBox(height: AppSpacing.sectionGap),
            Text('Notifications', style: headingStyle),
            SizedBox(height: AppSpacing.s12),
            PushAddressTools(services: push),
            SizedBox(height: AppSpacing.sectionGap),
            Text('Sign-in', style: headingStyle),
            SizedBox(height: AppSpacing.s12),
            AppListCard(
              rows: [
                AppListRow(
                  title: 'Firebase sign-in token',
                  subtitle: 'Logs a Google or Apple ID token, for captures',
                  leading: const AppRowLeading.icon(AppIcons.lock),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => context.pushNamed(AppRoutes.devFirebaseToken),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sectionGap),
            Text('Session', style: headingStyle),
            SizedBox(height: AppSpacing.s12),
            AppListCard(
              rows: [
                AppListRow(
                  title: 'Simulate session expiry',
                  subtitle: 'As a 401 on the current token; signed in only',
                  leading: const AppRowLeading.icon(AppIcons.logOut),
                  // An action, not a link: no chevron.
                  trailing: AppRowTrailing.none,
                  onTap: onSimulateSessionExpiry,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Pops back to where the page was opened from (a tab, through the
  /// entry's push), or goes home when it was reached directly, such as by
  /// `flutter run --route /dev`, and there is nothing to pop.
  void _back(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.homePath);
    }
  }
}
