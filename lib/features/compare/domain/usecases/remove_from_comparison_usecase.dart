import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/compare/domain/repositories/comparison_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Removes a programme (the param is its id) from the comparison.
class RemoveFromComparisonUseCase implements UseCase<Unit, int> {
  /// Creates the use case.
  const RemoveFromComparisonUseCase(this._repository);

  final ComparisonRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int params) async {
    _repository.remove(params);
    return const Right(unit);
  }
}
