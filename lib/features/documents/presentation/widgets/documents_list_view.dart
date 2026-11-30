import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_group.dart';
import 'package:flutter/widgets.dart';

/// D.1's content: the Passport group, then the Attachments group, each only
/// when it holds a file or has an upload (running or failed), then the
/// privacy note.
///
/// It always scrolls, even when it fits, so a pull to refresh reaches it. It
/// has no side padding: the page's body already insets it. While [offline]
/// the trash buttons are disabled, and so is a file's while it is in
/// [deleting].
class DocumentsListView extends StatelessWidget {
  /// Creates the list for [status].
  const DocumentsListView({
    required this.status,
    required this.offline,
    required this.onCancelUpload,
    required this.onRetryUpload,
    required this.onDismissUpload,
    required this.onDelete,
    this.uploads = const [],
    this.deleting = const {},
    this.banner,
    this.onOpen,
    super.key,
  });

  /// What the student has uploaded.
  final DocumentsStatus status;

  /// Whether the phone has no connection.
  final bool offline;

  /// The uploads in progress, one job per file.
  final List<UploadJob> uploads;

  /// Stops an upload under way; gets the job's id.
  final ValueChanged<int> onCancelUpload;

  /// Sends a failed upload again; gets the job's id.
  final ValueChanged<int> onRetryUpload;

  /// Removes a failed upload's row; gets the job's id.
  final ValueChanged<int> onDismissUpload;

  /// D.6's rejection banner, drawn above the first group; null draws none.
  final Widget? banner;

  /// Opens a file's preview; gets the tapped file. Null makes the rows not
  /// tappable.
  final ValueChanged<StoredDocument>? onOpen;

  /// Deletes a document; gets the file. Every stored row draws a trash
  /// button.
  final ValueChanged<StoredDocument> onDelete;

  /// The ids of the files whose delete request is running: their trash is
  /// disabled.
  final Set<int> deleting;

  // The group's files and the uploads that draw a row: a cancelled job is on
  // its way out and draws nothing.
  (List<StoredDocument>, List<UploadJob>) _group(DocumentType type) {
    final documents = switch (type) {
      DocumentType.passport => [?status.passport],
      DocumentType.attachment => status.attachments,
    };
    final jobs = [
      for (final job in uploads)
        if (job.type == type && job.state is! UploadJobCancelled) job,
    ];
    return (documents, jobs);
  }

  @override
  Widget build(BuildContext context) {
    final groups = [
      for (final type in DocumentType.values)
        if (_group(type) case (
          final documents,
          final jobs,
        ) when documents.isNotEmpty || jobs.isNotEmpty)
          DocumentGroup(
            key: ValueKey(type),
            type: type,
            documents: documents,
            jobs: jobs,
            onOpen: onOpen,
            onDelete: onDelete,
            deleting: deleting,
            onCancelUpload: onCancelUpload,
            onRetryUpload: onRetryUpload,
            onDismissUpload: onDismissUpload,
            offline: offline,
            maxAttachments: status.maxAttachments,
          ),
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.only(
        top: AppSpacing.s16,
        bottom: AppSpacing.sectionGap,
      ),
      children: [
        if (banner case final banner?) ...[
          banner,
          SizedBox(height: AppSpacing.sectionGap),
        ],
        for (final group in groups) ...[
          group,
          SizedBox(height: AppSpacing.sectionGap),
        ],
        AppBanner.info(body: context.l10n.documentsPrivacyNote),
      ],
    );
  }
}
