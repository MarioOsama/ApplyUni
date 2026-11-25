import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/long_day_format.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:flutter/widgets.dart';

/// One slot of My documents (D.1): the group's label, "Passport" or
/// "Attachment", over a card with the one file in it.
///
/// Each type holds at most one file, so there is no counter and no list. The
/// row shows the file's name (always left to right), an icon for its kind,
/// and a second line "{PDF|JPG|PNG} · {date}"; the part the server didn't
/// give is left out, and with neither there is no second line. The server
/// sends no size.
///
/// [onOpen] makes the row tappable and gets the slot's type; null makes it
/// plain content. [onDelete] draws the trash button and gets the type; null
/// draws no button at all. While [offline] a given [onDelete] is drawn
/// disabled, and the row still opens.
///
/// A slot with no file and no upload has no group: the page leaves it out.
class DocumentGroup extends StatelessWidget {
  /// Creates the group for the [type] slot holding [document].
  const DocumentGroup({
    required this.type,
    required this.document,
    this.onOpen,
    this.onDelete,
    this.offline = false,
    super.key,
  });

  /// The slot.
  final DocumentType type;

  /// The file in the slot.
  final StoredDocument document;

  /// Opens the file's preview; null makes the row not tappable.
  final ValueChanged<DocumentType>? onOpen;

  /// Deletes the file; null draws no trash button.
  final ValueChanged<DocumentType>? onDelete;

  /// Whether the phone has no connection: the trash is disabled.
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onOpen = this.onOpen;
    final onDelete = this.onDelete;
    final name = document.fileName;
    final label = switch (type) {
      DocumentType.passport => l10n.documentsPassport,
      DocumentType.attachment => l10n.documentsAttachment,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            label,
            style: context.appText.bodyStrong.copyWith(
              color: context.appColors.textPrimary,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.s12),
        AppListCard(
          rows: [
            AppFileRow.stored(
              name: name,
              kind: switch (document.kind) {
                FileKind.pdf => AppFileKind.pdf,
                FileKind.jpg || FileKind.png => AppFileKind.image,
                FileKind.unknown => AppFileKind.unknown,
              },
              meta: _meta(context),
              onTap: onOpen == null ? null : () => onOpen(type),
              semanticLabel: onOpen == null
                  ? null
                  : l10n.documentsOpenLabel(name),
              // No trash without a handler; offline, the trash stays
              // drawn but takes no taps.
              deleteLabel: onDelete == null
                  ? null
                  : l10n.documentsDeleteLabel(name),
              onDelete: onDelete == null || offline
                  ? null
                  : () => onDelete(type),
            ),
          ],
        ),
      ],
    );
  }

  // "PDF · 8 October 2026"; each part is left out when it is unknown.
  String? _meta(BuildContext context) {
    // The type is Latin in both languages: PDF, JPG, PNG.
    final kind = switch (document.kind) {
      FileKind.unknown => null,
      final known => known.name.toUpperCase(),
    };
    final uploadedOn = document.uploadedOn;
    final date = uploadedOn == null
        ? null
        : formatLongDay(uploadedOn, Localizations.localeOf(context));
    // The type is Latin in both languages, so it reads left to right.
    return switch ((kind, date)) {
      (final kind?, final date?) => context.l10n.documentsRowMeta(
        ltr(kind),
        date,
      ),
      (final kind?, null) => ltr(kind),
      (null, final date?) => date,
      (null, null) => null,
    };
  }
}
