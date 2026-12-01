import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_picker_sheet.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:flutter/widgets.dart';

/// Opens D.3, "Add your passport" / "Add an attachment": where the file
/// comes from, as the camera, the photo library or the files app.
///
/// Returns the tapped [PickSource], or null when the sheet is dismissed.
/// The line under the title gives the format and size limit; for an
/// Attachment it adds the note "Add one file at a time. You can keep up to
/// [maxAttachments] attachments." on a second line, which the frame doesn't
/// draw (strings for review). The camera row's hint follows the [type].
Future<PickSource?> showDocumentSourceSheet(
  BuildContext context, {
  required DocumentType type,
  int maxAttachments = DocumentsStatus.defaultMaxAttachments,
}) {
  final l10n = context.l10n;
  final passport = type == DocumentType.passport;
  return showAppPickerSheet<PickSource>(
    context,
    title: passport
        ? l10n.documentsAddPassportTitle
        : l10n.documentsAddAttachmentTitle,
    message: passport
        ? l10n.documentsSourceHint
        : '${l10n.documentsSourceHint}\n'
              '${l10n.documentsAttachmentNote(maxAttachments)}',
    selected: null,
    closeLabel: l10n.actionClose,
    items: [
      AppPickerItem(
        label: l10n.documentsSourceCamera,
        subLabel: passport
            ? l10n.documentsSourceCameraPassportHint
            : l10n.documentsSourceCameraAttachmentHint,
        icon: AppIcons.camera,
        value: PickSource.camera,
      ),
      AppPickerItem(
        label: l10n.documentsSourcePhotos,
        subLabel: l10n.documentsSourcePhotosHint,
        icon: AppIcons.image,
        value: PickSource.photos,
      ),
      AppPickerItem(
        label: l10n.documentsSourceFile,
        subLabel: l10n.documentsSourceFileHint,
        icon: AppIcons.folder,
        value: PickSource.files,
      ),
    ],
  );
}
