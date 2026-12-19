// dart:ui, not package:flutter, so this stays usable from domain-style code
// (CLAUDE.md §4): Locale and TextDirection are plain value types.
import 'dart:ui';

/// A language the app's UI can be shown in.
///
/// [en] is the default: it applies whenever nothing was saved and the
/// device's first preferred language isn't Arabic (CLAUDE.md §9).
enum AppLanguage {
  /// English, written left to right. The default.
  en,

  /// Arabic, written right to left.
  ar;

  /// The locale passed to `MaterialApp.locale` and `intl`.
  ///
  /// Language only, no region: the app ships one translation per language.
  Locale get locale => Locale(name);

  /// The text direction of this language.
  TextDirection get direction => switch (this) {
    AppLanguage.en => TextDirection.ltr,
    AppLanguage.ar => TextDirection.rtl,
  };

  /// The language whose code is exactly [code] (`'en'` or `'ar'`), or `null`
  /// when [code] is `null` or unsupported.
  ///
  /// The match is exact because only this enum's names are ever stored; any
  /// other value (another language, a region-qualified code, a value left
  /// by an older build) is treated as "nothing saved".
  static AppLanguage? tryParse(String? code) {
    for (final language in values) {
      if (language.name == code) return language;
    }
    return null;
  }
}
