import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Reads the device's connectivity once, so a form can refuse to submit
/// while offline (FR-034) without depending on [ConnectivityService].
///
/// Unlike `WatchConnectivityUseCase` there is no debounce: a submit needs
/// the status now.
class GetConnectivityStatusUseCase
    implements UseCase<ConnectivityStatus, NoParams> {
  /// Creates the use case over [service].
  GetConnectivityStatusUseCase(ConnectivityService service)
    : _service = service;

  final ConnectivityService _service;

  /// The current status, or an unknown failure when the platform can't
  /// tell (connectivity_plus may throw a `PlatformException`).
  @override
  Future<Either<Failure, ConnectivityStatus>> call(NoParams params) async {
    try {
      return Right(await _service.currentStatus());
    } on Object {
      return const Left(Failure.unknown());
    }
  }
}
