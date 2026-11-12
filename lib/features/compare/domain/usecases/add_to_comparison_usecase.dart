import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/compare/domain/entities/add_to_comparison_result.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/domain/repositories/comparison_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Adds a programme (P.1's compare button) to the comparison.
///
/// The logo is left null: P.1 holds no university list entry, and the
/// Compare page fills it when it looks the programme up again.
class AddToComparisonUseCase
    implements UseCase<AddToComparisonResult, Programme> {
  /// Creates the use case.
  const AddToComparisonUseCase(this._repository);

  final ComparisonRepository _repository;

  @override
  Future<Either<Failure, AddToComparisonResult>> call(Programme params) async =>
      Right(_repository.add(ComparedProgramme(programme: params)));
}
