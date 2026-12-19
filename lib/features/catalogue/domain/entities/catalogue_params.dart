import 'package:equatable/equatable.dart';

/// Whether a load bypasses the session cache: pull to refresh passes true
/// (spec 005, research R3).
class RefreshParams extends Equatable {
  /// Creates a [RefreshParams].
  const RefreshParams({this.refresh = false});

  /// Replace the cached value instead of reading it.
  final bool refresh;

  @override
  List<Object?> get props => [refresh];
}

/// Which university U.7 opens, and the level its section starts on.
class UniversityDetailsParams extends Equatable {
  /// Creates a [UniversityDetailsParams].
  const UniversityDetailsParams({required this.universityId, this.levelId});

  /// The university's catalogue id.
  final int universityId;

  /// The level passed along from Explore or U.2; null = every level.
  final int? levelId;

  @override
  List<Object?> get props => [universityId, levelId];
}

/// Which field U.2 shows, at which level.
class FieldResultsParams extends Equatable {
  /// Creates a [FieldResultsParams].
  const FieldResultsParams({
    required this.fieldId,
    this.levelId,
    this.refresh = false,
  });

  /// The field's id (its smallest department id).
  final int fieldId;

  /// The chosen level; null = every level.
  final int? levelId;

  /// Replace the cached results instead of reading them.
  final bool refresh;

  @override
  List<Object?> get props => [fieldId, levelId, refresh];
}

/// One page of a university's programmes (P.2).
class UniversityProgrammesParams extends Equatable {
  /// Creates a [UniversityProgrammesParams].
  const UniversityProgrammesParams({
    required this.universityId,
    this.levelId,
    this.page = 1,
  });

  /// The university's catalogue id.
  final int universityId;

  /// The chosen level; null = every level.
  final int? levelId;

  /// The page, from 1.
  final int page;

  @override
  List<Object?> get props => [universityId, levelId, page];
}

/// Which programme P.1 shows.
class ProgrammeParams extends Equatable {
  /// Creates a [ProgrammeParams].
  const ProgrammeParams({required this.programmeId, this.refresh = false});

  /// The programme's catalogue id.
  final int programmeId;

  /// Replace the cached programme instead of reading it.
  final bool refresh;

  @override
  List<Object?> get props => [programmeId, refresh];
}

/// The programmes named like [name] at one level (spec 006, research R6):
/// apply's search for the universities that offer the subject.
class SearchProgrammesParams extends Equatable {
  /// Creates a [SearchProgrammesParams].
  const SearchProgrammesParams({required this.name, required this.levelId});

  /// The programme's name as the catalogue spells it.
  final String name;

  /// The programme's level.
  final int levelId;

  @override
  List<Object?> get props => [name, levelId];
}
