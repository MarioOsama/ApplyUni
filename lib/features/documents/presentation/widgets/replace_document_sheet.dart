import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_confirm_sheet.dart';
import 'package:flutter/widgets.dart';

/// Opens D.9, "Replace your passport?": the passport already holds
/// [currentName], and the new file replaces it once it is uploaded. Only the
/// passport is replaced; an attachment adds a file and never asks.
///
/// Returns `true` for "Replace", `false` for "Keep the current one" and
/// null when the sheet is dismissed. The file name is shown left to right
/// inside the sentence. The icon is the passport's own, as D.2 draws it.
Future<bool?> showReplaceDocumentSheet(
  BuildContext context, {
  required String currentName,
}) {
  final l10n = context.l10n;
  return showAppConfirmSheet(
    context,
    icon: AppIcons.idCard,
    title: l10n.documentsReplacePassportTitle,
    body: l10n.documentsReplacePassportBody(ltr(currentName)),
    confirmLabel: l10n.documentsReplace,
    cancelLabel: l10n.documentsKeepCurrent,
  );
}
