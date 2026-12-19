import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/repositories/applications_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [GetApplicationUseCase] is asked.
class GetApplicationParams extends Equatable {
  /// Creates the params.
  const GetApplicationParams(this.id);

  /// The application's id.
  final int id;

  @override
  List<Object?> get props => [id];
}

/// Opens one application of the student (MA.2; spec 007 US2).
///
/// A missing id and another student's id both give an [ApplicationNotFound]
/// on the right (research R3).
class GetApplicationUseCase
    implements UseCase<ApplicationLookup, GetApplicationParams> {
  /// Creates the use case.
  const GetApplicationUseCase(this._repository);

  final ApplicationsRepository _repository;

  @override
  Future<Either<Failure, ApplicationLookup>> call(
    GetApplicationParams params,
  ) => _repository.getApplication(params.id);
}
