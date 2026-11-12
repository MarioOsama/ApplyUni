import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison_pick.dart';
import 'package:apply_uni_app/features/compare/domain/entities/replace_outcome.dart';
import 'package:apply_uni_app/features/compare/domain/repositories/comparison_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// The Saved list's picks, in pick order (F.2).
class ReplaceComparisonParams extends Equatable {
  /// Creates a [ReplaceComparisonParams].
  const ReplaceComparisonParams(this.picks);

  /// The ticked programmes, in the order the student ticked them.
  final List<ComparisonPick> picks;

  @override
  List<Object?> get props => [picks];
}

/// Replaces the comparison with the programmes picked in the Saved list
/// (F.2), looking each one up in the catalogue (cache first, then the
/// network) for its full details and its university's logo.
///
/// - Any lookup that fails (network, timeout, server...): the answer is that
///   failure and the comparison is **unchanged**, so a bad connection never
///   leaves the student with half a comparison.
/// - A programme the catalogue confirms gone is skipped, and its name is
///   returned for the "left the catalogue" notice (FR-034).
/// - Otherwise the comparison becomes the found programmes, in pick order,
///   the first three.
class ReplaceComparisonUseCase
    implements UseCase<ReplaceOutcome, ReplaceComparisonParams> {
  /// Creates the use case.
  const ReplaceComparisonUseCase(this._repository, this._getProgramme);

  final ComparisonRepository _repository;
  final GetProgrammeUseCase _getProgramme;

  @override
  Future<Either<Failure, ReplaceOutcome>> call(
    ReplaceComparisonParams params,
  ) async {
    final lookups = await Future.wait([
      for (final pick in params.picks)
        _getProgramme(ProgrammeParams(programmeId: pick.programmeId)),
    ]);

    final found = <ComparedProgramme>[];
    final goneNames = <String>[];
    for (var i = 0; i < lookups.length; i++) {
      switch (lookups[i]) {
        case Left(value: final failure):
          return Left(failure);
        case Right(value: ProgrammeFound(:final programme, :final university)):
          found.add(
            ComparedProgramme(
              programme: programme,
              logoUrl: university?.logoUrl,
            ),
          );
        case Right(value: ProgrammeNotFound()):
          goneNames.add(params.picks[i].name);
      }
    }

    _repository.replace(found);
    return Right(
      ReplaceOutcome(
        count: _repository.current.length,
        goneNames: goneNames,
      ),
    );
  }
}
