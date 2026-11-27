import 'package:apply_uni_app/app/dev/apply/apply_preview_entry.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_host.dart';
import 'package:apply_uni_app/app/dev/dev_language_switch.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_entry.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_host.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The dev-only My documents screens at `/dev/documents` (spec 007, T066).
///
/// It opens My documents (D.1, D.10 – D.13), the upload flow's sheets and
/// messages (D.2 – D.7, D.9), the delete confirmation (D.8), Profile's row
/// (D.14) and a document's preview (D.15 – D.19) in each state Maro
/// reviews, and Review's documents notice. Each entry runs on its own
/// in-memory documents, uploads and picker ([DocumentsPreviewHost]): it
/// sends no request, picks no file, never reads the student's own documents
/// and never touches the app's session. The app language switch shows them
/// in Arabic.
///
/// Review's notice is spec 006's screen, so those rows open the Apply
/// previews' own entries ([ApplyPreviewHost]) instead of a second copy.
///
/// Dev builds only, like Dev tools. Labels are English (research R15 of
/// spec 002).
class DocumentsPreviewPage extends StatelessWidget {
  /// Creates the page.
  const DocumentsPreviewPage({super.key});

  /// The titles of the Apply previews' entries that show Review's documents
  /// notice, in the order Maro reviews them.
  static const List<String> reviewNoticeTitles = [
    'AP.9 token-drawn: documents needed, both',
    'AP.9 token-drawn: documents needed, passport',
    'AP.9 token-drawn: documents needed, attachment',
  ];

  @override
  Widget build(BuildContext context) {
    final headingStyle = context.appText.heading;
    final reviewEntries = [
      for (final title in reviewNoticeTitles)
        ApplyPreviewEntry.all.firstWhere((entry) => entry.title == title),
    ];
    return AppScaffold(
      navBar: AppAppBar.back(
        title: 'My documents screens',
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
                for (final entry in DocumentsPreviewEntry.all)
                  AppListRow(
                    title: entry.title,
                    subtitle: entry.subtitle,
                    leading: const AppRowLeading.icon(AppIcons.folder),
                    trailing: AppRowTrailing.chevron,
                    onTap: () => _open(
                      context,
                      DocumentsPreviewHost(entry: entry),
                    ),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.sectionGap),
            Text("Review's documents notice", style: headingStyle),
            SizedBox(height: AppSpacing.s12),
            AppListCard(
              rows: [
                for (final entry in reviewEntries)
                  AppListRow(
                    title: entry.title,
                    subtitle: entry.subtitle,
                    leading: const AppRowLeading.icon(AppIcons.fileText),
                    trailing: AppRowTrailing.chevron,
                    onTap: () => _open(
                      context,
                      ApplyPreviewHost(entry: entry),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget host) {
    // Not awaited: it completes when the entry is left.
    // ignore: discarded_futures
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => host));
  }
}
