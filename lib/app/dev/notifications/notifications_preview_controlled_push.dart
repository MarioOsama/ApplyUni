import 'dart:async';

import 'package:apply_uni_app/app/dev/notifications/notifications_preview_push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';

/// A push service the Notifications previews steer (spec 008, T052): the
/// permission it reports, and the pushes it "receives" while the preview is
/// open. It touches nothing on the phone.
///
/// "Turn on" (N.7) is answered as the system question would be, with a yes,
/// so the banner can be seen going away; [send] stands in for a push that
/// arrives while the app is open (N.8).
class NotificationsPreviewControlledPush
    extends NotificationsPreviewPushRepository {
  /// Creates the service reporting [permission].
  NotificationsPreviewControlledPush({
    NotificationPermission permission = NotificationPermission.granted,
  }) : _permission = permission;

  NotificationPermission _permission;
  final StreamController<PushMessage> _messages =
      StreamController<PushMessage>.broadcast();

  @override
  Future<NotificationPermission> status() async => _permission;

  @override
  Future<NotificationPermission> request() async =>
      _permission = NotificationPermission.granted;

  @override
  Stream<PushMessage> get foregroundMessages => _messages.stream;

  /// Delivers [message] as a push that arrived while the app is open.
  void send(PushMessage message) => _messages.add(message);

  /// Closes the stream; call it when the preview is left.
  Future<void> dispose() => _messages.close();
}
