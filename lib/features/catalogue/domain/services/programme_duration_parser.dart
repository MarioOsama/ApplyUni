import 'package:apply_uni_app/core/utils/digits.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';

/// Reads a programme's `duration` text (spec 005, data-model §1; Maro,
/// 2026-11-07).
abstract final class ProgrammeDurationParser {
  // Western, Arabic-Indic or Persian digits, with an optional decimal part.
  static final RegExp _number = RegExp(
    r'^[0-9٠-٩۰-۹]+(\.[0-9٠-٩۰-۹]+)?$',
  );

  // Above this, a bare number isn't a number of years ("5200" was seen).
  static const int _maxYears = 10;

  /// The duration [raw] describes:
  ///
  /// - a bare number in Western or Arabic-Indic digits, with an optional
  ///   `.`, where 0 < value ≤ 10 → [DurationYears];
  /// - a bare number above 10 or at most 0 → null (left out);
  /// - null or blank → null;
  /// - any other text → [DurationText], trimmed.
  static ProgrammeDuration? parse(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!_number.hasMatch(text)) return DurationText(text);
    final years = num.parse(westernDigits(text));
    if (years <= 0 || years > _maxYears) return null;
    return DurationYears(years);
  }
}
