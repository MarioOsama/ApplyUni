import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:equatable/equatable.dart';

/// Everything Explore shows, loaded as one (spec 005 U.1, research R4).
class ExploreOverview extends Equatable {
  /// Creates an [ExploreOverview].
  const ExploreOverview({
    required this.universities,
    required this.levels,
    required this.fields,
    required this.totalProgrammes,
    required this.programmesPerLevel,
  });

  /// Every university, in catalogue order.
  final List<University> universities;

  /// The levels with programmes, in study order.
  final List<Level> levels;

  /// Every field, in catalogue order.
  final List<Field> fields;

  /// How many programmes the catalogue has.
  final int totalProgrammes;

  /// How many programmes each level has, by level id; every catalogue level
  /// is a key, hidden ones with 0.
  final Map<int, int> programmesPerLevel;

  /// The programme count for [levelId], or [totalProgrammes] for null.
  int programmeCountFor(int? levelId) => levelId == null
      ? totalProgrammes
      : programmesPerLevel[levelId] ?? totalProgrammes;

  @override
  List<Object?> get props => [
    universities,
    levels,
    fields,
    totalProgrammes,
    programmesPerLevel,
  ];
}
