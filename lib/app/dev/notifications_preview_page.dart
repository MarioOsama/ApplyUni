import 'dart:async';

import 'package:apply_uni_app/app/dev/dev_language_switch.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_entry.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_host.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_push_banner_preview.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/pre_prompt_sheet.dart';
import 'package:flutter/material.dart';

/// The dev-only Notifications screens at `/dev/notifications` (spec 008,
/// T029).
///
/// It opens the notifications list (N.2, N.4, N.7, N.10 – N.13) in each
/// state Maro reviews, over the PROVISIONAL fixture's notifications
/// (research R2) and a stub server ([NotificationsPreviewHost]): it sends
/// no request, never reads the student's own notifications and never
/// touches the app's session. N.6 (the sheet) and N.8 (the banner for a push
/// that arrives while the app is open) are in their own section. The app
/// language switch shows them in Arabic.
///
/// Dev builds only, like Dev tools. Labels are English (research R15 of
/// spec 002).
class NotificationsPreviewPage extends StatelessWidget {
  /// Creates the page.
  const NotificationsPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final headingStyle = context.appText.heading;
    return AppScaffold(
      navBar: AppAppBar.back(
        title: 'Notifications screens',
        onBack: () => Navigator.of(context).maybePop(),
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
            Text('Screens', style: headingStyle),
            SizedBox(height: AppSpacing.s12),
            AppListCard(
              rows: [
                for (final entry in NotificationsPreviewEntry.all)
                  AppListRow(
                    title: entry.title,
                    subtitle: entry.subtitle,
                    leading: const AppRowLeading.icon(AppIcons.bell),
                    trailing: AppRowTrailing.chevron,
                    onTap: () => _open(context, entry),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.sectionGap),
            Text('Sheet and banner', style: headingStyle),
            SizedBox(height: AppSpacing.s12),
            AppListCard(
              rows: [
                AppListRow(
                  title: 'N.6 Notifications pre-prompt',
                  subtitle: 'The sheet; its buttons only close it',
                  leading: const AppRowLeading.icon(AppIcons.bellRing),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => unawaited(showPrePromptSheet(context)),
                ),
                AppListRow(
                  title: 'N.8 Push banner',
                  subtitle: 'Buttons that send a push while the app is open',
                  leading: const AppRowLeading.icon(AppIcons.bellRing),
                  trailing: AppRowTrailing.chevron,
                  onTap: () => _openBanner(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openBanner(BuildContext context) {
    // Not awaited: it completes when the preview is left.
    // ignore: discarded_futures
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const NotificationsPushBannerPreview(),
      ),
    );
  }

  void _open(BuildContext context, NotificationsPreviewEntry entry) {
    // Not awaited: it completes when the entry is left.
    // ignore: discarded_futures
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsPreviewHost(entry: entry),
      ),
    );
  }
}
