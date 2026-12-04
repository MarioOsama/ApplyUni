import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Removes the app's pushes from the phone's notification area when the
/// student opens the list (spec 008 US5, FR-007a).
///
/// The notifications stay unread in the list; only their alerts go. It never
/// fails: a phone that can't clear them just leaves them there.
class ClearDeliveredNotificationsUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const ClearDeliveredNotificationsUseCase(this._push);

  final PushRepository _push;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    await _push.clearDelivered();
    return const Right(unit);
  }
}
