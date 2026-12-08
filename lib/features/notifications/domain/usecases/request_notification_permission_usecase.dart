import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Shows the system's notification question and returns the answer (spec 008
/// US4, FR-019).
///
/// The repository records that the app has asked before the question shows
/// (R15): the phone may refuse to show it a second time. It never fails.
/// Callers that may meet a refusal the system won't ask about again use
/// `TurnOnNotificationsUseCase`, which opens Settings instead.
class RequestNotificationPermissionUseCase
    implements UseCase<NotificationPermission, NoParams> {
  /// Creates the use case.
  const RequestNotificationPermissionUseCase(this._push);

  final PushRepository _push;

  @override
  Future<Either<Failure, NotificationPermission>> call(NoParams params) async =>
      Right(await _push.request());
}
