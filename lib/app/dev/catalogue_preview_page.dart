import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_entry.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_host.dart';
import 'package:apply_uni_app/app/dev/dev_language_switch.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The dev-only Catalogue screens at `/dev/catalogue` (spec 005, T074).
///
/// It opens each 005 screen in each state Maro reviews (T075): loading,
/// empty, error, offline, not found, P.10 with every part, the unlisted
/// university, G.3 and the level sheet, without the server. Each entry
/// runs on an in-memory catalogue ([CataloguePreviewHost]): it sends no
/// request, fills no cache and never touches the app's session. The app
/// language switch shows them in Arabic.
///
/// Dev builds only, like Dev tools. Labels are English (research R15 of
/// spec 002).
class CataloguePreviewPage extends StatelessWidget {
  /// Creates the page.
  const CataloguePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final headingStyle = context.appText.heading;
    return AppScaffold(
      navBar: AppAppBar.back(
        title: 'Catalogue screens',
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
                for (final entry in CataloguePreviewEntry.values)
                  AppListRow(
                    title: entry.title,
                    subtitle: entry.subtitle,
                    leading: const AppRowLeading.icon(AppIcons.building2),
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

  void _open(BuildContext context, CataloguePreviewEntry entry) {
    // Not awaited: it completes when the entry is left.
    // ignore: discarded_futures
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CataloguePreviewHost(entry: entry),
      ),
    );
  }
}
