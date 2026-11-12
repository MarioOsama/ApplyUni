import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/repositories/saved_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [SaveProgrammeUseCase] saves, and where.
class SaveProgrammeParams extends Equatable {
  /// Creates the params; [at] 0 is the top of the list.
  const SaveProgrammeParams(this.programme, {this.at = 0});

  /// The programme to save.
  final SavedProgramme programme;

  /// The position in the list; Undo of a removal passes the old index.
  final int at;

  @override
  List<Object?> get props => [programme, at];
}

/// Saves a programme to the student's list, after checking the connection
/// (spec 006 FR-023; research R15).
///
/// Offline, it answers `NetworkFailure` and nothing changes: no row appears
/// and the repository is not called. A connection it can't read is not
/// "offline": the request decides.
class SaveProgrammeUseCase
    implements UseCase<SaveOutcome, SaveProgrammeParams> {
  /// Creates the use case.
  const SaveProgrammeUseCase(this._repository, this._getConnectivity);

  final SavedRepository _repository;
  final GetConnectivityStatusUseCase _getConnectivity;

  @override
  Future<Either<Failure, SaveOutcome>> call(SaveProgrammeParams params) async {
    final connectivity = await _getConnectivity(const NoParams());
    if (connectivity case Right(value: ConnectivityStatus.offline)) {
      return const Left(NetworkFailure());
    }
    return _repository.save(params.programme, at: params.at);
  }
}
