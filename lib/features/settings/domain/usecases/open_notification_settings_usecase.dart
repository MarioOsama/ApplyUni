import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Opens the phone's notification settings for the app, from the
/// Notifications row (spec 009 US10, FR-046, research R13).
///
/// It wraps 008's push contract, which already opens the Android notification
/// page or this app's page in iOS Settings, so the row and 008's banner go
/// the same way. It never fails: where the phone has no such page, or
/// refuses to open it, nothing happens.
class OpenNotificationSettingsUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case over [push].
  const OpenNotificationSettingsUseCase(PushRepository push) : _push = push;

  final PushRepository _push;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    try {
      await _push.openSettings();
    } on Object {
      // Nothing to show for a phone that won't open it; the row stays.
    }
    return const Right(unit);
  }
}
