import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';

/// Tells the in-app banner about every push that arrives while the app is
/// open (spec 008 US5, FR-023).
///
/// The stream never fails: a message the phone could not read is dropped
/// before it gets here. Whether to show it is the listener's decision (only
/// a signed-in student sees a banner, FR-032).
class WatchForegroundPushUseCase
    implements StreamUseCase<PushMessage, NoParams> {
  /// Creates the use case.
  const WatchForegroundPushUseCase(this._push);

  final PushRepository _push;

  @override
  Stream<PushMessage> call(NoParams params) => _push.foregroundMessages;
}
