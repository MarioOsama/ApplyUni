import 'package:apply_uni_app/core/utils/arabic_folding.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';

/// Searches universities by name on the phone (spec 005, research R11,
/// FR-005 – FR-009).
///
/// The text never leaves the phone and is never logged (FR-040).
abstract final class UniversitySearch {
  /// [universities] split into the ones whose name contains [query] and
  /// the rest, both in catalogue order.
  ///
  /// Both sides are trimmed, folded with `foldArabic` (alef forms, taa
  /// marbuta, alef maqsura) and lower-cased. An empty query matches every
  /// university.
  static ({List<University> matches, List<University> others}) split(
    List<University> universities,
    String query,
  ) {
    final needle = _normalise(query);
    if (needle.isEmpty) return (matches: universities, others: const []);
    final matches = <University>[];
    final others = <University>[];
    for (final university in universities) {
      (_normalise(university.name).contains(needle) ? matches : others).add(
        university,
      );
    }
    return (matches: matches, others: others);
  }

  static String _normalise(String text) =>
      foldArabic(text.trim()).toLowerCase();
}
