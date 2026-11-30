import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_group_header.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_meta.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/upload_row.dart';
import 'package:flutter/widgets.dart';

/// One type's group on My documents (D.1): the group's label and counter,
/// "Passport · 1 of 1" or "Attachments · {n} files", over a card with the
/// type's files and its uploads.
///
/// The group may hold stored [documents] (one passport, or the attachments
/// in the server's order), upload [jobs] (at most one for the passport, any
/// number for the attachments), or both:
/// - a first upload has only jobs, so the card holds their upload rows
///   (D.4, or D.5 once one failed) in place of stored rows;
/// - a replacement, or more attachments, has both, so the stored rows stay,
///   and the upload rows come under them in the same card until the new
///   files are done (FR-018).
///
/// A cancelled job draws no row. The stored row shows the file's name (always
/// left to right), an icon for its kind, and a second line
/// "{PDF|JPG|PNG} · {date}"; the part the server didn't give is left out, and
/// with neither there is no second line. The server sends no size.
///
/// [onOpen] makes the rows tappable and gets the file that was tapped; null
/// makes them plain content. [onDelete] draws a trash button per file and
/// gets that file; null draws no button at all. A trash is drawn disabled
/// (the row still opens) while [offline], while its file is in [deleting]
/// (its request is running) and, for the passport only, while the passport's
/// upload is running, since a replacement is on its way; a failed upload
/// doesn't count.
/// An attachment upload adds a file and leaves the others' trash alone.
///
/// [onCancelUpload], [onRetryUpload] and [onDismissUpload] are the upload
/// rows' buttons and get the job's id. [maxAttachments] is the most the
/// server allows, which the limit row of a refused attachment names.
///
/// A type with no file and no upload has no group: the page leaves it out.
class DocumentGroup extends StatelessWidget {
  /// Creates the group for [type], which holds [documents], [jobs], or
  /// both.
  const DocumentGroup({
    required this.type,
    required this.onCancelUpload,
    required this.onRetryUpload,
    required this.onDismissUpload,
    this.documents = const [],
    this.jobs = const [],
    this.onOpen,
    this.onDelete,
    this.offline = false,
    this.deleting = const {},
    this.maxAttachments = DocumentsStatus.defaultMaxAttachments,
    super.key,
  }) : assert(
         documents.length > 0 || jobs.length > 0,
         'A group needs a file or an upload.',
       );

  /// The group's type.
  final DocumentType type;

  /// The stored files, in the server's order; empty while the first upload
  /// is under way.
  final List<StoredDocument> documents;

  /// The uploads of this type, oldest first.
  final List<UploadJob> jobs;

  /// Stops the upload under way; gets the job's id.
  final ValueChanged<int> onCancelUpload;

  /// Sends the failed upload again; gets the job's id.
  final ValueChanged<int> onRetryUpload;

  /// Removes the failed upload's row; gets the job's id.
  final ValueChanged<int> onDismissUpload;

  /// Opens the file's preview; gets the tapped file. Null makes the rows not
  /// tappable.
  final ValueChanged<StoredDocument>? onOpen;

  /// Deletes a file; null draws no trash button.
  final ValueChanged<StoredDocument>? onDelete;

  /// Whether the phone has no connection: the trash is disabled.
  final bool offline;

  /// The ids of the files whose delete request is running: their trash is
  /// disabled.
  final Set<int> deleting;

  /// The most attachments the server lets the student keep.
  final int maxAttachments;

  @override
  Widget build(BuildContext context) {
    final onOpen = this.onOpen;
    final onDelete = this.onDelete;
    // A passport going up replaces the stored one: deleting it now would race
    // the replacement. An attachment going up only adds a file. A failed job
    // is idle, as `_running` in the route has it.
    final replacing =
        type == DocumentType.passport &&
        jobs.any(
          (job) =>
              job.state is! UploadJobFailed && job.state is! UploadJobCancelled,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DocumentGroupHeader(type: type, count: documents.length),
        SizedBox(height: AppSpacing.s12),
        AppListCard(
          rows: [
            for (final document in documents)
              _storedRow(
                context,
                document,
                onOpen: onOpen,
                onDelete: onDelete,
                deleteEnabled:
                    !offline && !replacing && !deleting.contains(document.id),
              ),
            // A cancelled job is on its way out: an empty row would still
            // take a hairline.
            for (final job in jobs)
              if (job.state is! UploadJobCancelled)
                UploadRow(
                  key: ValueKey('upload-${job.id}'),
                  job: job,
                  maxAttachments: maxAttachments,
                  onCancel: () => onCancelUpload(job.id),
                  onRetry: () => onRetryUpload(job.id),
                  onDismiss: () => onDismissUpload(job.id),
                ),
          ],
        ),
      ],
    );
  }

  AppFileRow _storedRow(
    BuildContext context,
    StoredDocument document, {
    required ValueChanged<StoredDocument>? onOpen,
    required ValueChanged<StoredDocument>? onDelete,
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
      onTap: onOpen == null ? null : () => onOpen(document),
      semanticLabel: onOpen == null ? null : l10n.documentsOpenLabel(name),
      // No trash without a handler; while disabled, the trash stays drawn but
      // takes no taps.
      deleteLabel: onDelete == null ? null : l10n.documentsDeleteLabel(name),
      onDelete: onDelete == null || !deleteEnabled
          ? null
          : () => onDelete(document),
    );
  }
}
