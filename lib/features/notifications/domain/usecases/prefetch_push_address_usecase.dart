import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Fetches the phone's push address into memory, so a sign-in finds it ready
/// (spec 008, R7 "Early fetch", FR-027).
///
/// Nothing is sent anywhere, so it is safe for a guest or a signed-out
/// student. It never fails: when the push service has no address yet, the
/// next trigger tries again.
class PrefetchPushAddressUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const PrefetchPushAddressUseCase(this._push);

  final PushRepository _push;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    await _push.prefetchAddress();
    return const Right(unit);
  }
}
