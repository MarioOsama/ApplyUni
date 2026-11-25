import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_picker_sheet.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:flutter/widgets.dart';

/// Opens D.2, "What are you uploading?": Passport or Attachment, each a row
/// with its icon, a hint and a chevron.
///
/// Returns the tapped type, or null when the sheet is dismissed. A type in
/// [uploading] already has a file going up, so its row is disabled and says
/// "Uploading…" under its name; a disabled row takes no taps. Nothing is
/// marked as selected: this is a choice of what to do next, not a setting.
Future<DocumentType?> showDocumentTypeSheet(
  BuildContext context, {
  required Set<DocumentType> uploading,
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
          enabled: !uploading.contains(type),
          subLabel: uploading.contains(type)
              ? l10n.documentsUploading
              : switch (type) {
                  DocumentType.passport => l10n.documentsPassportHint,
                  DocumentType.attachment => l10n.documentsAttachmentHint,
                },
        ),
    ],
  );
}
