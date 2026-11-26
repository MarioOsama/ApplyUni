import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_confirm_sheet.dart';
import 'package:flutter/widgets.dart';

/// Opens D.8, "Delete this document?": the file called [name] leaves the
/// student's documents, and what universities receive from now on.
///
/// Returns `true` for "Delete", `false` for "Cancel" and null when the sheet
/// is dismissed. The frame draws the name on its own bold line between the
/// title and the body: it is the first line of the body, set in bold through
/// the sheet's `emphasis`, left to right in both languages. Pass the type's
/// label ("Passport" or "Attachment") when the file's name is not known.
Future<bool?> showDeleteDocumentSheet(
  BuildContext context, {
  required String name,
}) {
  final l10n = context.l10n;
  final isolated = ltr(name);
  return showAppConfirmSheet(
    context,
    icon: AppIcons.trash2,
    title: l10n.documentsDeleteTitle,
    body: '$isolated\n${l10n.documentsDeleteBody}',
    emphasis: isolated,
    confirmLabel: l10n.documentsDelete,
    cancelLabel: l10n.documentsDeleteCancel,
  );
}
