import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:fpdart/fpdart.dart';

/// "Turn on" (N.7) and "Turn on notifications" (N.6): asks the system when
/// it will still ask, and otherwise opens the app's page in Settings
/// (spec 008 US4, FR-019, FR-020, R15).
///
/// Which case it is comes from the permission the repository reports (iOS:
/// never asked asks, refused opens Settings; Android: never asked or still
/// askable asks, else Settings). The answer is the permission after the
/// asking, or the one read when Settings opened: the student changes it
/// there, so the screen reads it again on return. Already granted does
/// nothing. It never fails.
class TurnOnNotificationsUseCase
    implements UseCase<NotificationPermission, NoParams> {
  /// Creates the use case.
  const TurnOnNotificationsUseCase(this._push);

  final PushRepository _push;

  @override
  Future<Either<Failure, NotificationPermission>> call(
    NoParams params,
  ) async {
    final status = await _push.status();
    switch (status) {
      case NotificationPermission.granted:
        return Right(status);
      case NotificationPermission.notDetermined:
      case NotificationPermission.deniedCanAsk:
        return Right(await _push.request());
      case NotificationPermission.deniedSettingsOnly:
        await _push.openSettings();
        return Right(status);
    }
  }
}
