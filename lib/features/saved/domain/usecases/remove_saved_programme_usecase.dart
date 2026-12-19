import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/repositories/saved_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Removes a programme (the param is its id) from the student's list, after
/// checking the connection (spec 006 FR-023; research R15).
///
/// Offline, it answers `NetworkFailure`; the row stays and the repository
/// is not called. A connection it can't read is not "offline": the request
/// decides.
class RemoveSavedProgrammeUseCase implements UseCase<RemoveOutcome, int> {
  /// Creates the use case.
  const RemoveSavedProgrammeUseCase(this._repository, this._getConnectivity);

  final SavedRepository _repository;
  final GetConnectivityStatusUseCase _getConnectivity;

  @override
  Future<Either<Failure, RemoveOutcome>> call(int programmeId) async {
    final connectivity = await _getConnectivity(const NoParams());
    if (connectivity case Right(value: ConnectivityStatus.offline)) {
      return const Left(NetworkFailure());
    }
    return _repository.remove(programmeId);
  }
}
