import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/domain/repositories/comparison_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Stores a refreshed programme and logo in place of the one in the
/// comparison, so the Compare page's refresh needs no repository.
///
/// A programme removed meanwhile stays removed.
class UpdateComparedProgrammeUseCase
    implements UseCase<Unit, ComparedProgramme> {
  /// Creates the use case.
  const UpdateComparedProgrammeUseCase(this._repository);

  final ComparisonRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ComparedProgramme params) async {
    _repository.update(params);
    return const Right(unit);
  }
}
