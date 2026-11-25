import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:flutter/widgets.dart';

/// The text of an application's labels, for the card's second line and the
/// details' (MA.1, MA.2; spec 007).
extension ApplicationLabelsText on ApplicationLabels {
  /// The level's name in the app's language: Arabic in `ar`, English
  /// otherwise; null when the level is unknown.
  ///
  /// The catalogue's own picker lives in its presentation layer, which a
  /// feature may not import (CLAUDE.md §4).
  String? levelNameFor(Locale locale) {
    final level = this.level;
    if (level == null) return null;
    return locale.languageCode == 'ar' ? level.arabicName : level.nameEn;
  }

  /// "field · level" in the app's language, leaving out the part that is
  /// null, with no stray dot; null when both are.
  ///
  /// The field is isolated, as the catalogue's names are, so it keeps its
  /// own direction inside the other language. The space before the dot is
  /// a no-break space, so a wrapped line never starts with the dot.
  String? lineFor(Locale locale) {
    // A blank name is no name: nothing empty is drawn (PTS).
    final field = _nonBlank(fieldName);
    final level = _nonBlank(levelNameFor(locale));
    return switch ((field, level)) {
      (null, null) => null,
      (final String f, null) => isolate(f),
      (null, final String l) => l,
      (final String f, final String l) => '${isolate(f)} · $l',
    };
  }
}

String? _nonBlank(String? text) =>
    text == null || text.trim().isEmpty ? null : text;
