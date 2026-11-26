import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_group.dart';
import 'package:flutter/widgets.dart';

/// D.1's content: the Passport group, then the Attachment group, each only
/// when its slot holds a file or has an upload (running or failed), then the
/// privacy note.
///
/// It always scrolls, even when it fits, so a pull to refresh reaches it. It
/// has no side padding: the page's body already insets it. While [offline]
/// the trash buttons are disabled, and so is a slot's while it is in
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
    this.uploads = const {},
    this.deleting = const {},
    this.banner,
    this.onOpen,
    super.key,
  });

  /// What the student has uploaded.
  final DocumentsStatus status;

  /// Whether the phone has no connection.
  final bool offline;

  /// The uploads in progress, by slot.
  final Map<DocumentType, UploadJob> uploads;

  /// Stops an upload under way; gets the slot's type.
  final ValueChanged<DocumentType> onCancelUpload;

  /// Sends a failed upload again; gets the slot's type.
  final ValueChanged<DocumentType> onRetryUpload;

  /// Removes a failed upload's row; gets the slot's type.
  final ValueChanged<DocumentType> onDismissUpload;

  /// D.6's rejection banner, drawn above the first group; null draws none.
  final Widget? banner;

  /// Opens a document's preview; null makes the rows not tappable.
  final ValueChanged<DocumentType>? onOpen;

  /// Deletes a document; gets the slot's type. Every stored row draws a
  /// trash button.
  final ValueChanged<DocumentType> onDelete;

  /// The slots whose delete request is running: their trash is disabled.
  final Set<DocumentType> deleting;

  (StoredDocument?, UploadJob?) _group(DocumentType type) {
    final job = uploads[type];
    return (status.of(type), job?.state is UploadJobCancelled ? null : job);
  }

  @override
  Widget build(BuildContext context) {
    final groups = [
      for (final type in DocumentType.values)
        // A cancelled job is on its way out and draws nothing.
        if (_group(type) case (
          final document,
          final job,
        ) when document != null || job != null)
          DocumentGroup(
            key: ValueKey(type),
            type: type,
            document: document,
            job: job,
            onOpen: onOpen,
            onDelete: onDelete,
            deleting: deleting.contains(type),
            onCancelUpload: onCancelUpload,
            onRetryUpload: onRetryUpload,
            onDismissUpload: onDismissUpload,
            offline: offline,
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
