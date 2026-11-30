import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_file_row.dart';
import 'package:apply_uni_app/core/widgets/app_list_card_row.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:flutter/widgets.dart';

/// One upload of My documents as a row (D.4 and D.5): a progress bar while
/// the file is prepared and sent, or the failure with Retry and a close
/// button.
///
/// It is an [AppListCardRow], so it sits in an `AppListCard` next to stored
/// rows and takes the card's hairline. A cancelled job draws nothing; the
/// page leaves such jobs out of a card, since an empty row would still take
/// a hairline.
///
/// - Preparing, uploading and done: an `AppFileRow.uploading`. The bar is
///   indeterminate while the progress is unknown, and "Uploading…" gets the
///   percent once it is known. Done keeps the bar indeterminate: the server
///   has the file and the list is reloading.
/// - Failed: an `AppFileRow.failed` with the reason in words, a Retry pill
///   and a close button; the bar keeps how far the upload got. A file the
///   attachment limit refused (D.5's limit reason) has the close button only:
///   trying again would fail until a file is deleted.
class UploadRow extends StatelessWidget implements AppListCardRow {
  /// Creates the row for [job].
  ///
  /// [onCancel] stops an upload under way, [onRetry] sends a failed file
  /// again and [onDismiss] removes a failed row. [maxAttachments] is the
  /// most the server allows, which the limit reason names.
  const UploadRow({
    required this.job,
    required this.onCancel,
    required this.onRetry,
    required this.onDismiss,
    this.maxAttachments = DocumentsStatus.defaultMaxAttachments,
    this.divider = false,
    super.key,
  });

  /// The upload to show.
  final UploadJob job;

  /// Stops the upload.
  final VoidCallback onCancel;

  /// Sends the failed file again.
  final VoidCallback onRetry;

  /// Removes the failed row.
  final VoidCallback onDismiss;

  /// The most attachments the server lets the student keep.
  final int maxAttachments;

  /// Whether a hairline runs across the top of the row.
  final bool divider;

  @override
  UploadRow copyWith({bool? divider}) => UploadRow(
    job: job,
    onCancel: onCancel,
    onRetry: onRetry,
    onDismiss: onDismiss,
    maxAttachments: maxAttachments,
    divider: divider ?? this.divider,
    key: key,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = job.fileName;
    final kind = switch (FileKind.fromFileName(name)) {
      FileKind.pdf => AppFileKind.pdf,
      FileKind.jpg || FileKind.png => AppFileKind.image,
      FileKind.unknown => AppFileKind.unknown,
    };
    final row = switch (job.state) {
      UploadJobCancelled() => null,
      UploadJobFailed(:final failure) => AppFileRow.failed(
        name: name,
        kind: kind,
        message: switch (failure) {
          UploadFailure.network => l10n.documentsFailedNetwork,
          UploadFailure.timeout => l10n.documentsFailedTimeout,
          UploadFailure.tooLarge => l10n.documentsFailedTooLarge,
          UploadFailure.attachmentLimit => l10n.documentsFailedAttachmentLimit(
            maxAttachments,
          ),
          // sessionExpired never reaches a row (the session ends and the
          // job is dropped); the server line is the safe words if it did.
          UploadFailure.server ||
          UploadFailure.sessionExpired => l10n.documentsFailedServer,
        },
        // The limit has no Retry (Maro, 2026-11-29): it would fail again
        // until a file is deleted.
        retryText: failure == UploadFailure.attachmentLimit
            ? null
            : l10n.documentsRetry,
        retryLabel: failure == UploadFailure.attachmentLimit
            ? null
            : l10n.documentsRetryLabel(name),
        dismissLabel: l10n.documentsCloseFailedLabel(name),
        progress: job.progress,
        onRetry: failure == UploadFailure.attachmentLimit ? null : onRetry,
        onDismiss: onDismiss,
      ),
      UploadJobPreparing() ||
      UploadJobUploading() ||
      UploadJobDone() => _uploading(context, name: name, kind: kind),
    };
    return row?.copyWith(divider: divider) ?? const SizedBox.shrink();
  }

  AppFileRow _uploading(
    BuildContext context, {
    required String name,
    required AppFileKind kind,
  }) {
    final l10n = context.l10n;
    // From 100 % until the reply the job reports no progress, and a done
    // job has none to show: the bar sweeps and the label has no number.
    final progress = job.state is UploadJobDone ? null : job.progress;
    final percent = progress == null
        ? null
        : (progress * 100).floor().clamp(0, 100);
    return AppFileRow.uploading(
      name: name,
      kind: kind,
      progress: progress,
      // The percent is left to right, or Arabic would show "%62".
      progressLabel: percent == null
          ? l10n.documentsUploading
          : '${l10n.documentsUploading} '
                '${ltr(l10n.documentsProgress(percent))}',
      semanticLabel: percent == null
          ? null
          : l10n.documentsUploadingLabel(name, percent),
      cancelLabel: l10n.documentsCancelUploadLabel(name),
      onCancel: onCancel,
    );
  }
}
