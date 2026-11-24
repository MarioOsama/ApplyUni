import 'package:apply_uni_app/app/dev/apply/apply_preview_entry.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_host.dart';
import 'package:apply_uni_app/app/dev/dev_language_switch.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The dev-only Apply screens at `/dev/apply` (spec 006, T079).
///
/// It opens each apply screen (AP.1 – AP.13, G.3 from Continue, and the
/// token-drawn states) in each state Maro reviews (T085): the selection
/// bar and its sheet, Pick universities with its limit, loading, error and
/// offline, the form with its messages, Review sending, failed, offline
/// and with duplicates, and Sent. Each entry runs on its own in-memory
/// selection and catalogue ([ApplyPreviewHost]): it sends no request and
/// never touches the app's session or selection. The app language switch
/// shows them in Arabic.
///
/// Dev builds only, like Dev tools. Labels are English (research R15 of
/// spec 002).
class ApplyPreviewPage extends StatelessWidget {
  /// Creates the page.
  const ApplyPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final headingStyle = context.appText.heading;
    return AppScaffold(
      navBar: AppAppBar.back(
        title: 'Apply screens',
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
                for (final entry in ApplyPreviewEntry.all)
                  AppListRow(
                    title: entry.title,
                    subtitle: entry.subtitle,
                    leading: const AppRowLeading.icon(AppIcons.fileText),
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

  void _open(BuildContext context, ApplyPreviewEntry entry) {
    // Not awaited: it completes when the entry is left.
    // ignore: discarded_futures
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ApplyPreviewHost(entry: entry)),
    );
  }
}
