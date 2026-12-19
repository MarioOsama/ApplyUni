import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// How the comparison prints a [Programme]'s values (spec 006, R10).
///
/// They read exactly as P.1 prints them, so a student sees the same words
/// on both screens. Compare can't import the catalogue's presentation, so
/// this is its own small copy; a parity test against P.1's widgets stops
/// the two drifting apart. Every method returns null for a value the
/// catalogue doesn't have.
abstract final class ComparisonText {
  /// The programme's name, always left to right (the frames draw names
  /// `dir="ltr"`).
  static String? name(Programme programme) => _present(programme.name, ltr);

  /// The yearly fee as sent, left to right: P.1's fee figure.
  static String? fee(Programme programme) => _present(programme.fee, ltr);

  /// "{n} years" for a number of years (1.5 keeps its decimal, 2.0 reads
  /// as 2), else the catalogue's text as sent, left to right.
  static String? duration(AppLocalizations l10n, Programme programme) {
    final duration = programme.duration;
    return switch (duration) {
      null => null,
      DurationYears(:final years) when years == years.truncate() =>
        l10n.durationYears(years.toInt()),
      DurationYears(:final years) => l10n.durationYearsDecimal(
        _number(years),
      ),
      DurationText(:final text) => ltr(text),
    };
  }

  /// The level's name in the app's language, looked up in [levels]; before
  /// the overview arrives, the English name the programme carries (as P.1).
  static String level(
    Programme programme,
    Locale locale,
    List<Level> levels,
  ) {
    for (final level in levels) {
      if (level.id == programme.level.id) {
        return locale.languageCode == 'ar' ? level.arabicName : level.nameEn;
      }
    }
    return programme.level.name;
  }

  /// The study mode as sent, left to right.
  static String? studyMode(Programme programme) =>
      _present(programme.studyMode, ltr);

  /// The intake months as sent, left to right.
  static String? intakes(Programme programme) =>
      _present(programme.intakes, ltr);

  /// The scholarship line P.1's fee card shows: the catalogue's text when
  /// there is one, else "{n}% scholarship".
  static String? scholarship(AppLocalizations l10n, Programme programme) {
    final scholarship = programme.scholarship;
    if (scholarship == null) return null;
    final text = scholarship.text;
    if (text != null) return isolate(text);
    // The entity asserts a text or a percentage: one of them is set.
    return l10n.programmeScholarshipPercent(
      _number(scholarship.percentage ?? 0),
    );
  }

  // Blank counts as missing; the entity already trims.
  static String? _present(String? value, String Function(String) wrap) =>
      value == null || value.trim().isEmpty ? null : wrap(value);

  // 30.0 → "30", 12.5 → "12.5", in Western digits.
  static String _number(num value) =>
      value == value.truncate() ? value.toInt().toString() : value.toString();
}
