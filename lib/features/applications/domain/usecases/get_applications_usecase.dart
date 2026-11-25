import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/repositories/applications_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [GetApplicationsUseCase] is asked.
class GetApplicationsParams extends Equatable {
  /// Creates the params; [refresh] asks the server again.
  const GetApplicationsParams({this.refresh = false});

  /// Whether to ask the server even when the list is in memory (pull to
  /// refresh, and a reload after a send).
  final bool refresh;

  @override
  List<Object?> get props => [refresh];
}

/// Reads the student's applications (MA.1; spec 007 US1).
class GetApplicationsUseCase
    implements UseCase<List<ApplicationSummary>, GetApplicationsParams> {
  /// Creates the use case.
  const GetApplicationsUseCase(this._repository);

  final ApplicationsRepository _repository;

  @override
  Future<Either<Failure, List<ApplicationSummary>>> call(
    GetApplicationsParams params,
  ) => _repository.getApplications(refresh: params.refresh);
}
