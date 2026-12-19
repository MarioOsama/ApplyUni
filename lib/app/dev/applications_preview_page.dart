import 'package:apply_uni_app/app/dev/applications/applications_preview_entry.dart';
import 'package:apply_uni_app/app/dev/applications/applications_preview_host.dart';
import 'package:apply_uni_app/app/dev/dev_language_switch.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The dev-only Applications screens at `/dev/applications` (spec 007,
/// T066).
///
/// It opens the Applications tab (MA.1, MA.3 – MA.6) and one application's
/// page (MA.2, MA.7) in each state Maro reviews: the cards, a refresh that
/// fails, the phone going offline, the empty, loading, error and offline
/// states, details with and without what the catalogue adds, and not found
/// for a missing id and for an id that is not a number. Each entry runs on
/// its own in-memory applications and catalogue ([ApplicationsPreviewHost]):
/// it sends no request, never reads the student's own applications and never
/// touches the app's session. The app language switch shows them in Arabic.
///
/// Dev builds only, like Dev tools. Labels are English (research R15 of
/// spec 002).
class ApplicationsPreviewPage extends StatelessWidget {
  /// Creates the page.
  const ApplicationsPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final headingStyle = context.appText.heading;
    return AppScaffold(
      navBar: AppAppBar.back(
        title: 'Applications screens',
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
                for (final entry in ApplicationsPreviewEntry.all)
                  AppListRow(
                    title: entry.title,
                    subtitle: entry.subtitle,
                    leading: const AppRowLeading.icon(AppIcons.send),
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

  void _open(BuildContext context, ApplicationsPreviewEntry entry) {
    // Not awaited: it completes when the entry is left.
    // ignore: discarded_futures
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ApplicationsPreviewHost(entry: entry),
      ),
    );
  }
}
