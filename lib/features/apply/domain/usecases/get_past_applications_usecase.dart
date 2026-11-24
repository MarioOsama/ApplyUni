import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/apply_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Reads the applications the student already sent (spec 006, research
/// R8, R16). No application at all is an empty list, not a failure.
class GetPastApplicationsUseCase
    implements UseCase<List<PastApplication>, NoParams> {
  /// Creates the use case.
  const GetPastApplicationsUseCase(this._repository);

  final ApplyRepository _repository;

  @override
  Future<Either<Failure, List<PastApplication>>> call(NoParams params) =>
      _repository.getPastApplications();
}
