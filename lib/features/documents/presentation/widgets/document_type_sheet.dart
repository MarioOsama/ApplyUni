import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_picker_sheet.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:flutter/widgets.dart';

/// Opens D.2, "What are you uploading?": Passport or Attachment, each a row
/// with its icon, a hint and a chevron.
///
/// Returns the tapped type, or null when the sheet is dismissed. A type in
/// [disabled] can't be chosen, and its row says why under its name: the
/// passport is "Uploading…" (its replacement is going up), and the
/// attachment names the limit, "You can keep up to [maxAttachments]
/// attachments. Delete one to add another." (token-drawn state, approved by
/// Maro 2026-11-29). A disabled row takes no taps and is announced as
/// disabled. Nothing is marked as selected: this is a choice of what to do
/// next, not a setting.
Future<DocumentType?> showDocumentTypeSheet(
  BuildContext context, {
  required Set<DocumentType> disabled,
  int maxAttachments = DocumentsStatus.defaultMaxAttachments,
}) {
  final l10n = context.l10n;
  return showAppPickerSheet<DocumentType>(
    context,
    title: l10n.documentsPickTypeTitle,
    selected: null,
    closeLabel: l10n.actionClose,
    items: [
      for (final type in DocumentType.values)
        AppPickerItem(
          label: switch (type) {
            DocumentType.passport => l10n.documentsPassport,
            DocumentType.attachment => l10n.documentsAttachment,
          },
          icon: switch (type) {
            DocumentType.passport => AppIcons.idCard,
            DocumentType.attachment => AppIcons.paperclip,
          },
          value: type,
          enabled: !disabled.contains(type),
          subLabel: switch (type) {
            DocumentType.passport when disabled.contains(type) =>
              l10n.documentsUploading,
            DocumentType.passport => l10n.documentsPassportHint,
            DocumentType.attachment when disabled.contains(type) =>
              l10n.documentsAttachmentLimitNote(maxAttachments),
            DocumentType.attachment => l10n.documentsAttachmentHint,
          },
        ),
    ],
  );
}
