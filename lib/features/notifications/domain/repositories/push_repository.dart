import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';

/// The phone's push service as the app sees it (spec 008, PR §1 and §5).
///
/// No method throws. The push address (the device token) never leaves this
/// contract except through the auth domain's `PushAddressSource`.
abstract interface class PushRepository {
  /// The current notification permission, without asking.
  Future<NotificationPermission> status();

  /// Shows the system question and returns the answer.
  Future<NotificationPermission> request();

  /// Push messages that arrive while the app is open.
  Stream<PushMessage> get foregroundMessages;

  /// Taps on a push while the app runs in the background.
  Stream<PushTapIntent> get taps;

  /// The tap that started the app, if it was launched from a push. It is
  /// returned once.
  Future<PushTapIntent?> launchTap();

  /// Clears the app's notifications from the notification area.
  Future<void> clearDelivered();

  /// Creates the Android notification channel named [name]; a no-op on iOS.
  Future<void> ensureChannel(String name);

  /// Fetches the push address into memory without sending it anywhere, so a
  /// sign-in finds it ready (R7, "Early fetch").
  Future<void> prefetchAddress();

  /// Cancels the push address still registered with an earlier session; it is
  /// retried while [hasPendingCancel] is true (R7).
  Future<void> cancelPendingAddress();

  /// Whether an address was sent with a session and not cancelled since.
  bool get hasPendingCancel;
}
