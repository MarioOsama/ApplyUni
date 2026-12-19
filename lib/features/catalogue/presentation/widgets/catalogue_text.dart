import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// How the catalogue's numbers, fees, durations and names read (spec 005,
/// research R16).
///
/// Values the server sends as text stay as sent, isolated so an Arabic
/// paragraph can't reorder them. Numbers use Western digits in both
/// languages, as 002–004 do.
abstract final class CatalogueText {
  static final NumberFormat _counts = NumberFormat.decimalPattern('en');

  /// [count] with Western digits and a comma: "2,565" in both languages.
  static String formatCount(int count) => _counts.format(count);

  /// A programme's length: "{n} years" for a number of years (1.5 keeps its
  /// decimal, 2.0 reads as 2), or the catalogue's text as sent, LTR.
  static String durationText(
    AppLocalizations l10n,
    ProgrammeDuration duration,
  ) => switch (duration) {
    DurationYears(:final years) when years == years.truncate() =>
      l10n.durationYears(years.toInt()),
    DurationYears(:final years) => l10n.durationYearsDecimal(_number(years)),
    DurationText(:final text) => ltr(text),
  };

  /// A programme's yearly fee, as sent, in "{fee} / year".
  static String feeText(AppLocalizations l10n, String fee) =>
      l10n.programmeFeePerYear(ltr(fee));

  /// A university's lowest yearly fee, as sent, in "from {fee} / year".
  static String feeFromText(AppLocalizations l10n, String fee) =>
      l10n.universityFromFee(ltr(fee));

  /// [level]'s name in the app's language: its Arabic name in Arabic (its
  /// English one when it has none), its English name otherwise.
  static String levelName(Level level, Locale locale) =>
      locale.languageCode == 'ar' ? level.arabicName : level.nameEn;

  /// The fee card's scholarship line: the catalogue's text when there is
  /// one, else "{n}% scholarship" (Maro, 2026-11-07).
  static String scholarshipText(
    AppLocalizations l10n,
    Scholarship scholarship,
  ) {
    final text = scholarship.text;
    if (text != null) return isolate(text);
    // The entity asserts a text or a percentage: one of them is set.
    final percentage = scholarship.percentage ?? 0;
    return l10n.programmeScholarshipPercent(_number(percentage));
  }

  // 30.0 → "30", 12.5 → "12.5", in Western digits.
  static String _number(num value) =>
      value == value.truncate() ? value.toInt().toString() : value.toString();
}
