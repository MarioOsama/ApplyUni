import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Reads whether the phone lets the app show notifications, without asking
/// (spec 008 US4, FR-020).
///
/// N.7's banner and the pre-prompt both read it. It never fails: a status
/// that can't be read counts as granted, so nothing nags about a state that
/// nobody could confirm.
class GetNotificationPermissionUseCase
    implements UseCase<NotificationPermission, NoParams> {
  /// Creates the use case.
  const GetNotificationPermissionUseCase(this._push);

  final PushRepository _push;

  @override
  Future<Either<Failure, NotificationPermission>> call(NoParams params) async =>
      Right(await _push.status());
}
