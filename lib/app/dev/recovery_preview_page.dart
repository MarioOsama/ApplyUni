import 'package:apply_uni_app/app/dev/dev_language_switch.dart';
import 'package:apply_uni_app/app/dev/recovery/recovery_preview_entry.dart';
import 'package:apply_uni_app/app/dev/recovery/recovery_preview_host.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The dev-only Recovery screens at `/dev/recovery` (spec 004, T049).
///
/// It opens the reset flow's pages, and Sign in's "password updated"
/// banner, in every state Maro reviews (T050), without a real email. Each
/// entry runs on in-memory stubs ([RecoveryPreviewHost]): it sends no
/// request, saves nothing and never touches the app's session. The app
/// language switch shows them in Arabic.
///
/// Dev builds only, like Dev tools. Labels are English (research R15 of
/// spec 002).
class RecoveryPreviewPage extends StatelessWidget {
  /// Creates the page; the entries' countdowns run on [ticker], a
  /// [PeriodicTicker] by default.
  const RecoveryPreviewPage({this.ticker, super.key});

  /// The countdowns' ticker.
  final Ticker? ticker;

  @override
  Widget build(BuildContext context) {
    final headingStyle = context.appText.heading;
    return AppScaffold(
      navBar: AppAppBar.back(
        title: 'Recovery screens',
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
                for (final entry in RecoveryPreviewEntry.values)
                  AppListRow(
                    title: entry.title,
                    subtitle: entry.subtitle,
                    leading: const AppRowLeading.icon(AppIcons.keyRound),
                    trailing: AppRowTrailing.chevron,
                    onTap: () => _open(context, entry),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.sectionGap),
            Text('Messages', style: headingStyle),
            SizedBox(height: AppSpacing.s12),
            AppListCard(
              rows: [
                AppListRow(
                  title: 'Show "Password updated"',
                  subtitle: 'The snackbar Profile shows after a change',
                  leading: const AppRowLeading.icon(AppIcons.circleCheck),
                  // An action, not a link: no chevron.
                  trailing: AppRowTrailing.none,
                  onTap: () => showAppSnackbar(
                    context,
                    message: context.l10n.passwordUpdatedSnackbar,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, RecoveryPreviewEntry entry) {
    // Not awaited: it completes when the entry is left.
    // ignore: discarded_futures
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecoveryPreviewHost(
          entry: entry,
          ticker: ticker ?? const PeriodicTicker(),
        ),
      ),
    );
  }
}
