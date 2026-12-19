import 'package:apply_uni_app/features/compare/domain/entities/add_to_comparison_result.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';

/// The comparison the student builds (spec 006, US8).
///
/// It lives in memory only and never calls the server: the programmes are
/// public catalogue data. Nothing here can fail, so nothing answers an
/// `Either`.
abstract interface class ComparisonRepository {
  /// The comparison now.
  Comparison get current;

  /// Every later change of the comparison.
  Stream<Comparison> watch();

  /// Appends [entry] unless three are in or it is in already.
  AddToComparisonResult add(ComparedProgramme entry);

  /// Removes the programme with [programmeId], when it is in.
  void remove(int programmeId);

  /// Makes the comparison exactly [entries] (the first three, unique).
  void replace(List<ComparedProgramme> entries);

  /// Swaps the stored programme or logo that has [entry]'s id; nothing
  /// when it was removed meanwhile.
  void update(ComparedProgramme entry);
}
