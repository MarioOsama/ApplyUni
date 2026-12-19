import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:flutter/widgets.dart';

/// The line over a group's card on My documents (D.1): the group's label at
/// the start ("Passport", "Attachments") and a counter at the end.
///
/// The counter says how much the group holds: "1 of 1" for the passport and
/// "{n} files" for the attachments. It is left out while the group holds no
/// stored file (a first upload is still going up), so it never reads "0
/// files". [count] is the number of stored files. The label takes the room
/// the counter leaves and wraps, so a large text size or a long translation
/// never overflows.
class DocumentGroupHeader extends StatelessWidget {
  /// Creates the header for the group of [type] holding [count] stored
  /// files.
  const DocumentGroupHeader({
    required this.type,
    required this.count,
    super.key,
  });

  /// The group's type.
  final DocumentType type;

  /// How many files of the type are stored.
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (type) {
      DocumentType.passport => l10n.documentsPassport,
      DocumentType.attachment => l10n.documentsAttachmentsGroup,
    };
    final counter = count == 0
        ? null
        : switch (type) {
            DocumentType.passport => l10n.documentsGroupCountOf(
              count,
              DocumentsStatus.maxPassportFiles,
            ),
            DocumentType.attachment => l10n.documentsFilesCount(count),
          };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              label,
              style: context.appText.bodyStrong.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
          ),
        ),
        if (counter != null) ...[
          SizedBox(width: AppSpacing.s12),
          Text(
            counter,
            style: context.appText.caption.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
