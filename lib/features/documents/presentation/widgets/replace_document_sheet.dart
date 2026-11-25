import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_confirm_sheet.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:flutter/widgets.dart';

/// Opens D.9, "Replace your passport?" / "Replace your attachment?": the
/// slot already holds [currentName], and the new file replaces it once it is
/// uploaded.
///
/// Returns `true` for "Replace", `false` for "Keep the current one" and
/// null when the sheet is dismissed. The file name is shown left to right
/// inside the sentence. The icon is the type's own, as D.2 draws it.
Future<bool?> showReplaceDocumentSheet(
  BuildContext context, {
  required DocumentType type,
  required String currentName,
}) {
  final l10n = context.l10n;
  final passport = type == DocumentType.passport;
  return showAppConfirmSheet(
    context,
    icon: passport ? AppIcons.idCard : AppIcons.paperclip,
    title: passport
        ? l10n.documentsReplacePassportTitle
        : l10n.documentsReplaceAttachmentTitle,
    body: passport
        ? l10n.documentsReplacePassportBody(ltr(currentName))
        : l10n.documentsReplaceAttachmentBody(ltr(currentName)),
    confirmLabel: l10n.documentsReplace,
    cancelLabel: l10n.documentsKeepCurrent,
  );
}
