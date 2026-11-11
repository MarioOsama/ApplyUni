import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/apply_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Sends one application, after checking the connection (spec 006 FR-014,
/// FR-016; research R7).
///
/// Offline, it sends nothing and answers [NotSentOffline] (AP.12), which
/// says for sure that nothing left the phone; a `NetworkFailure` from the
/// send itself doesn't (FR-018). A connection it can't read is not
/// "offline": the request decides, as on Create account.
class SubmitApplicationUseCase implements UseCase<ApplyOutcome, ApplyParams> {
  /// Creates the use case.
  const SubmitApplicationUseCase(this._repository, this._getConnectivity);

  final ApplyRepository _repository;
  final GetConnectivityStatusUseCase _getConnectivity;

  @override
  Future<Either<Failure, ApplyOutcome>> call(ApplyParams params) async {
    final connectivity = await _getConnectivity(const NoParams());
    if (connectivity case Right(value: ConnectivityStatus.offline)) {
      return const Right(NotSentOffline());
    }
    return _repository.submit(params);
  }
}
