import 'package:apply_uni_app/app/dev/compare/compare_preview_entry.dart';
import 'package:apply_uni_app/app/dev/dev_language_switch.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_host.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The dev-only Compare screens at `/dev/compare` (spec 006, T079).
///
/// It opens the comparison (C.1 – C.3, C.6) and P.1's compare button (C.4,
/// C.5) in each state Maro reviews, without the server. Each entry runs on
/// an in-memory comparison and catalogue ([PreviewHost]): it sends no
/// request, never reads the student's own comparison and never touches the
/// app's session. The app language switch shows them in Arabic.
///
/// Dev builds only, like Dev tools. Labels are English (research R15 of
/// spec 002).
class ComparePreviewPage extends StatelessWidget {
  /// Creates the page.
  const ComparePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final headingStyle = context.appText.heading;
    return AppScaffold(
      navBar: AppAppBar.back(
        title: 'Compare screens',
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
                for (final entry in ComparePreviewEntry.values)
                  AppListRow(
                    title: entry.title,
                    subtitle: entry.subtitle,
                    leading: const AppRowLeading.icon(AppIcons.columns3),
                    trailing: AppRowTrailing.chevron,
                    onTap: () => _open(context, entry),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, ComparePreviewEntry entry) {
    // Not awaited: it completes when the entry is left.
    // ignore: discarded_futures
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PreviewHost(scenario: entry.scenario),
      ),
    );
  }
}
