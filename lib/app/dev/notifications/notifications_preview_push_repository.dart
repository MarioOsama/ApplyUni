import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';

/// A push service that does nothing, for the Notifications previews (spec
/// 008, T029, T046): opening the list in a preview must not touch the real
/// phone's notification area, and no preview receives a push.
class NotificationsPreviewPushRepository implements PushRepository {
  /// Creates the do-nothing push service.
  const NotificationsPreviewPushRepository();

  @override
  Future<void> prepare() async {}

  @override
  Future<NotificationPermission> status() async =>
      NotificationPermission.granted;

  @override
  Future<NotificationPermission> request() async =>
      NotificationPermission.granted;

  @override
  Future<void> openSettings() async {}

  @override
  Future<bool> isPrePromptShown() async => true;

  @override
  Future<void> markPrePromptShown() async {}

  @override
  Stream<PushMessage> get foregroundMessages => const Stream.empty();

  @override
  Stream<PushTapIntent> get taps => const Stream.empty();

  @override
  Future<PushTapIntent?> launchTap() async => null;

  @override
  Future<void> clearDelivered() async {}

  @override
  Future<void> ensureChannel(String name) async {}

  @override
  Future<void> prefetchAddress() async {}

  @override
  Future<void> cancelPendingAddress() async {}

  @override
  bool get hasPendingCancel => false;
}
