import 'package:apply_uni_app/app/dev/gallery/gallery_samples.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The gallery's "File rows" section: [AppFileRow] in its three states
/// (spec 007, D.1, D.4, D.5), the texts in the active language.
class FileRowsSection extends StatelessWidget {
  /// Creates the section.
  const FileRowsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'File rows';

  static void _noop() {}

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const transcript = GallerySamples.fileName;
    const photo = GallerySamples.imageFileName;
    const long = GallerySamples.longFileName;
    final date = DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    ).format(GallerySamples.date);

    AppFileRow stored(String name, AppFileKind kind, {bool offline = false}) =>
        AppFileRow.stored(
          name: name,
          kind: kind,
          meta: l10n.documentsRowMeta('PDF', date),
          onTap: _noop,
          // Offline: the label alone draws the trash dimmed.
          onDelete: offline ? null : _noop,
          deleteLabel: l10n.documentsDeleteLabel(name),
        );

    AppFileRow uploading(String name, double? progress, String label) =>
        AppFileRow.uploading(
          name: name,
          kind: AppFileKind.pdf,
          progress: progress,
          progressLabel: label,
          onCancel: _noop,
          cancelLabel: l10n.documentsCancelUploadLabel(name),
        );

    AppFileRow failed(String name, {double? progress}) => AppFileRow.failed(
      name: name,
      kind: AppFileKind.pdf,
      message: l10n.documentsFailedNetwork,
      progress: progress,
      onRetry: _noop,
      retryLabel: l10n.documentsRetryLabel(name),
      retryText: l10n.documentsRetry,
      onDismiss: _noop,
      dismissLabel: l10n.documentsCloseFailedLabel(name),
    );

    final uploadingLabel =
        '${l10n.documentsUploading} ${l10n.documentsProgress(62)}';
    return GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          label: 'stored (D.1): image, document, generic file, in a card',
          child: AppListCard(
            rows: [
              stored(photo, AppFileKind.image),
              stored(transcript, AppFileKind.pdf),
              stored(transcript, AppFileKind.unknown),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'stored: trash disabled (offline), not tappable (no onTap)',
          tag: GalleryTag.derived,
          child: AppListCard(
            rows: [
              stored(transcript, AppFileKind.pdf, offline: true),
              AppFileRow.stored(
                name: photo,
                kind: AppFileKind.image,
                meta: l10n.documentsRowMeta('JPG', date),
              ),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'uploading (D.4): 62%, and indeterminate',
          child: AppListCard(
            rows: [
              uploading(transcript, 0.62, uploadingLabel),
              uploading(transcript, null, l10n.documentsUploading),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'failed (D.5): with the progress reached, and without',
          child: AppListCard(
            rows: [
              failed(transcript, progress: 0.45),
              failed(transcript),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'a 120-character name with no spaces, in every state',
          child: AppListCard(
            rows: [
              stored(long, AppFileKind.pdf),
              uploading(long, 0.3, uploadingLabel),
              failed(long, progress: 0.3),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'Pressed (forced)',
          tag: GalleryTag.derived,
          child: ForcedInteractionState(
            states: const {WidgetState.pressed},
            child: stored(photo, AppFileKind.image),
          ),
        ),
      ],
    );
  }
}
