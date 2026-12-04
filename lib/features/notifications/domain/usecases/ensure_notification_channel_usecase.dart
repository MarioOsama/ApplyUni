import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Creates the Android notification channel with a name in the app's
/// language (spec 008, R16). Called with the channel's name; creating the
/// channel again with the same id only renames it, so it runs at start and
/// on every language change. A no-op on iOS; it never fails.
class EnsureNotificationChannelUseCase implements UseCase<Unit, String> {
  /// Creates the use case.
  const EnsureNotificationChannelUseCase(this._push);

  final PushRepository _push;

  @override
  Future<Either<Failure, Unit>> call(String name) async {
    await _push.ensureChannel(name);
    return const Right(unit);
  }
}
