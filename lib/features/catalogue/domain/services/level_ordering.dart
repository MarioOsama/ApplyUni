import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';

/// Puts levels in study order and hides the empty ones (spec 005, research
/// R7, FR-010).
///
/// The match is by English name, case-insensitive, because prod's ids
/// aren't known.
abstract final class LevelOrdering {
  static const List<String> _studyOrder = [
    'certificate',
    'foundation',
    'diploma',
    'bachelor',
    'masters',
    'phd',
    'doctor',
  ];

  // Unknown names rank after every known one, in catalogue order.
  static const int _unknownRank = 100;

  /// [levels] in study order: Certificate, Foundation, Diploma, Bachelor,
  /// Masters, Phd, Doctor; any other name after them, in catalogue order.
  static List<Level> ordered(List<Level> levels) {
    int rank(int index) {
      final known = _studyOrder.indexOf(
        levels[index].nameEn.trim().toLowerCase(),
      );
      return known >= 0 ? known : _unknownRank + index;
    }

    final indexes = List.generate(levels.length, (i) => i)
      ..sort((a, b) => rank(a).compareTo(rank(b)));
    return [for (final i in indexes) levels[i]];
  }

  /// The levels whose total in [totals] is above 0, in study order
  /// (International Schools is hidden today).
  static List<Level> visible(List<Level> levels, Map<int, int> totals) => [
    for (final level in ordered(levels))
      if ((totals[level.id] ?? 0) > 0) level,
  ];
}
