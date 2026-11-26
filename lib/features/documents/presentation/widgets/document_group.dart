import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_meta.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/upload_row.dart';
import 'package:flutter/widgets.dart';

/// One slot of My documents (D.1): the group's label, "Passport" or
/// "Attachment", over a card with the slot's file and its upload.
///
/// Each type holds at most one file, so there is no counter and no list. The
/// slot may hold a stored [document], an upload [job], or both:
/// - a first upload has only the job, so the card holds its upload row
///   (D.4, or D.5 once it failed) in place of a stored row;
/// - a replacement has both, so the stored row stays, and the upload row
///   comes under it in the same card until the new file is done (FR-018).
///
/// A cancelled job draws no row. The stored row shows the file's name (always
/// left to right), an icon for its kind, and a second line
/// "{PDF|JPG|PNG} · {date}"; the part the server didn't give is left out, and
/// with neither there is no second line. The server sends no size.
///
/// [onOpen] makes the row tappable and gets the slot's type; null makes it
/// plain content. [onDelete] draws the trash button and gets the type; null
/// draws no button at all. The trash is drawn disabled (the row still opens)
/// while [offline], while [deleting] (this slot's request is running) and
/// while the slot's upload is running, since a replacement is on its way;
/// a failed upload doesn't count.
///
/// [onCancelUpload], [onRetryUpload] and [onDismissUpload] are the upload
/// row's buttons and get the slot's type.
///
/// A slot with no file and no upload has no group: the page leaves it out.
class DocumentGroup extends StatelessWidget {
  /// Creates the group for the [type] slot, which holds a [document], a
  /// [job], or both.
  const DocumentGroup({
    required this.type,
    required this.onCancelUpload,
    required this.onRetryUpload,
    required this.onDismissUpload,
    this.document,
    this.job,
    this.onOpen,
    this.onDelete,
    this.offline = false,
    this.deleting = false,
    super.key,
  }) : assert(
         document != null || job != null,
         'A group needs a file or an upload.',
       );

  /// The slot.
  final DocumentType type;

  /// The file in the slot; null while the first upload is under way.
  final StoredDocument? document;

  /// The upload of this slot, when there is one.
  final UploadJob? job;

  /// Stops the upload under way.
  final ValueChanged<DocumentType> onCancelUpload;

  /// Sends the failed upload again.
  final ValueChanged<DocumentType> onRetryUpload;

  /// Removes the failed upload's row.
  final ValueChanged<DocumentType> onDismissUpload;

  /// Opens the file's preview; null makes the row not tappable.
  final ValueChanged<DocumentType>? onOpen;

  /// Deletes the file; null draws no trash button.
  final ValueChanged<DocumentType>? onDelete;

  /// Whether the phone has no connection: the trash is disabled.
  final bool offline;

  /// Whether this slot's delete request is running: the trash is disabled.
  final bool deleting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onOpen = this.onOpen;
    final onDelete = this.onDelete;
    final job = this.job;
    // A file going up replaces the stored one: deleting it now would race the
    // replacement. A failed job is idle, as `_running` in the route has it.
    final uploading =
        job != null &&
        job.state is! UploadJobFailed &&
        job.state is! UploadJobCancelled;
    final deleteEnabled = !offline && !deleting && !uploading;
    final label = switch (type) {
      DocumentType.passport => l10n.documentsPassport,
      DocumentType.attachment => l10n.documentsAttachment,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            label,
            style: context.appText.bodyStrong.copyWith(
              color: context.appColors.textPrimary,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.s12),
        AppListCard(
          rows: [
            if (document case final document?)
              _storedRow(
                context,
                document,
                onOpen: onOpen,
                onDelete: onDelete,
                deleteEnabled: deleteEnabled,
              ),
            // A cancelled job is on its way out: an empty row would still
            // take a hairline.
            if (job case final job? when job.state is! UploadJobCancelled)
              UploadRow(
                job: job,
                onCancel: () => onCancelUpload(type),
                onRetry: () => onRetryUpload(type),
                onDismiss: () => onDismissUpload(type),
              ),
          ],
        ),
      ],
    );
  }

  AppFileRow _storedRow(
    BuildContext context,
    StoredDocument document, {
    required ValueChanged<DocumentType>? onOpen,
    required ValueChanged<DocumentType>? onDelete,
    required bool deleteEnabled,
  }) {
    final l10n = context.l10n;
    final name = document.fileName;
    return AppFileRow.stored(
      name: name,
      kind: switch (document.kind) {
        FileKind.pdf => AppFileKind.pdf,
        FileKind.jpg || FileKind.png => AppFileKind.image,
        FileKind.unknown => AppFileKind.unknown,
      },
      meta: documentMeta(context, document),
      onTap: onOpen == null ? null : () => onOpen(type),
      semanticLabel: onOpen == null ? null : l10n.documentsOpenLabel(name),
      // No trash without a handler; while disabled, the trash stays drawn but
      // takes no taps.
      deleteLabel: onDelete == null ? null : l10n.documentsDeleteLabel(name),
      onDelete: onDelete == null || !deleteEnabled
          ? null
          : () => onDelete(type),
    );
  }
}
