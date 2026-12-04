import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';

/// The phone's push service as the app sees it (spec 008, PR §1 and §5).
///
/// No method throws. The push address (the device token) never leaves this
/// contract except through the auth domain's `PushAddressSource`.
abstract interface class PushRepository {
  /// Start-up work, run once before the first frame: it reads the "address
  /// in use" flag (so [hasPendingCancel] is right from then on), keeps the
  /// in-memory address current when the push service issues a new one (the
  /// flag stays as it is, R7), and stops iOS from drawing a push while the
  /// app is open (FR-023).
  Future<void> prepare();

  /// The current notification permission, without asking.
  Future<NotificationPermission> status();

  /// Shows the system question and returns the answer.
  ///
  /// It records that the app has asked (the phone may refuse to ask again),
  /// before the question shows.
  Future<NotificationPermission> request();

  /// Opens the app's notification settings in the phone's Settings, for a
  /// refusal the system question can no longer change (R15). Does nothing
  /// where the phone has no such page, or when it refuses to open.
  Future<void> openSettings();

  /// Whether the pre-prompt (N.6) has been shown on this installation. A
  /// flag that can't be read counts as shown, so a broken store never makes
  /// the sheet come back.
  Future<bool> isPrePromptShown();

  /// Records that the pre-prompt has been shown on this installation.
  Future<void> markPrePromptShown();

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

  /// Cancels the push address that a sign-out could not finish cancelling; it
  /// is retried while [hasPendingCancel] is true (R7). A successful cancel
  /// clears the debt.
  Future<void> cancelPendingAddress();

  /// Whether a sign-out still owes a cancel of the push address ("cancel
  /// owed", R7). A session that merely expired owes nothing (FR-031).
  ///
  /// Right only after [prepare] has finished; the answer is held in memory
  /// and follows every change the repository makes to the flag.
  bool get hasPendingCancel;
}
