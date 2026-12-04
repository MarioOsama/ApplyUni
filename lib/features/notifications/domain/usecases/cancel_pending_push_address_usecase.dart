import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Retries the cancel of the push address that an earlier sign-out could not
/// finish, for example because the phone was offline (spec 008, FR-028,
/// research R7).
///
/// It does nothing when no cancel is pending, so callers may run it on every
/// trigger: once a cancel succeeds, the next runs are no-ops. It only makes
/// sense while nobody is signed in; the caller owns that check. It never
/// fails: a cancel that fails again leaves the cancel pending for the next
/// trigger.
class CancelPendingPushAddressUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const CancelPendingPushAddressUseCase(this._push);

  final PushRepository _push;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    if (_push.hasPendingCancel) await _push.cancelPendingAddress();
    return const Right(unit);
  }
}
