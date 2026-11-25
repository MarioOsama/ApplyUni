import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_group.dart';
import 'package:flutter/widgets.dart';

/// D.1's content: the Passport group, then the Attachment group, each only
/// when its slot holds a file, then the privacy note.
///
/// It always scrolls, even when it fits, so a pull to refresh reaches it. It
/// has no side padding: the page's body already insets it. While [offline]
/// the trash buttons are disabled.
class DocumentsListView extends StatelessWidget {
  /// Creates the list for [status].
  const DocumentsListView({
    required this.status,
    required this.offline,
    this.onOpen,
    this.onDelete,
    super.key,
  });

  /// What the student has uploaded.
  final DocumentsStatus status;

  /// Whether the phone has no connection.
  final bool offline;

  /// Opens a document's preview; null makes the rows not tappable.
  final ValueChanged<DocumentType>? onOpen;

  /// Deletes a document; null draws no trash buttons.
  final ValueChanged<DocumentType>? onDelete;

  @override
  Widget build(BuildContext context) {
    // TODO(T045): an upload in progress, or one that failed, shows in its
    // slot as an uploading or failed row (D.4, D.5), and a slot with only an
    // upload gets its group.
    final groups = [
      for (final type in DocumentType.values)
        if (status.of(type) case final document?)
          DocumentGroup(
            key: ValueKey(type),
            type: type,
            document: document,
            onOpen: onOpen,
            onDelete: onDelete,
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
        for (final group in groups) ...[
          group,
          SizedBox(height: AppSpacing.sectionGap),
        ],
        AppBanner.info(body: context.l10n.documentsPrivacyNote),
      ],
    );
  }
}
