import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/long_day_format.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:flutter/widgets.dart';

/// The second line of a stored document, "PDF · 8 October 2026", shared by
/// D.1's rows and the preview's footer (spec 007).
///
/// The file type is Latin in both languages and reads left to right; the
/// date is written with the active locale. Each part is left out when it is
/// unknown, and with neither the result is null. The server sends no size.
String? documentMeta(BuildContext context, StoredDocument document) {
  final kind = switch (document.kind) {
    FileKind.unknown => null,
    final known => known.name.toUpperCase(),
  };
  final uploadedOn = document.uploadedOn;
  final date = uploadedOn == null
      ? null
      : formatLongDay(uploadedOn, Localizations.localeOf(context));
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
