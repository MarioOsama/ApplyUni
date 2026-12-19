import 'package:apply_uni_app/features/compare/domain/entities/add_to_comparison_result.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:equatable/equatable.dart';

/// What [Comparison.add] answers: the result, and the comparison after it
/// (the same one when nothing was added).
typedef ComparisonAddition = ({
  AddToComparisonResult result,
  Comparison comparison,
});

/// The programmes the student compares (spec 006, data-model §4.1): 0 to
/// [max], unique by programme id, in the order added.
///
/// Immutable: every change answers a new comparison.
class Comparison extends Equatable {
  const Comparison._(this.entries);

  /// A comparison of [entries]: the first [max] with a new id, in order.
  ///
  /// Anything past the third and any repeated id is dropped, so no caller
  /// can build a comparison that breaks the rule.
  factory Comparison.of(Iterable<ComparedProgramme> entries) {
    final seen = <int>{};
    final kept = <ComparedProgramme>[];
    for (final entry in entries) {
      if (kept.length == max) break;
      if (seen.add(entry.id)) kept.add(entry);
    }
    return Comparison._(List.unmodifiable(kept));
  }

  /// No programme.
  static const Comparison empty = Comparison._([]);

  /// How many programmes fit: the table has room for three columns.
  static const int max = 3;

  /// The programmes, in the order added.
  final List<ComparedProgramme> entries;

  /// How many programmes are in.
  int get length => entries.length;

  /// Whether no programme is in.
  bool get isEmpty => entries.isEmpty;

  /// Whether [max] programmes are in.
  bool get isFull => entries.length >= max;

  /// Whether the programme with [programmeId] is in.
  bool contains(int programmeId) => entries.any((e) => e.id == programmeId);

  /// Appends [entry]: `added`, or `full` at [max], or `alreadyIn`. The
  /// last two leave the comparison as it is.
  ComparisonAddition add(ComparedProgramme entry) {
    if (contains(entry.id)) {
      return (result: AddToComparisonResult.alreadyIn, comparison: this);
    }
    if (isFull) {
      return (result: AddToComparisonResult.full, comparison: this);
    }
    return (
      result: AddToComparisonResult.added,
      comparison: Comparison._(List.unmodifiable([...entries, entry])),
    );
  }

  /// Without the programme with [programmeId]; this one when it isn't in.
  Comparison remove(int programmeId) {
    if (!contains(programmeId)) return this;
    return Comparison._(
      List.unmodifiable(entries.where((e) => e.id != programmeId)),
    );
  }

  /// Exactly [replacements]: the first [max] with a new id, in order (F.2).
  Comparison replaceWith(Iterable<ComparedProgramme> replacements) =>
      Comparison.of(replacements);

  /// Swaps the stored entry that has [entry]'s id for [entry], in place:
  /// the refresh's fresher programme or logo. This one when it isn't in.
  Comparison update(ComparedProgramme entry) {
    if (!contains(entry.id)) return this;
    return Comparison._(
      List.unmodifiable(entries.map((e) => e.id == entry.id ? entry : e)),
    );
  }

  @override
  List<Object?> get props => [entries];
}
