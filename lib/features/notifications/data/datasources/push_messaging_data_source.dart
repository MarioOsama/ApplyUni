import 'package:apply_uni_app/features/notifications/data/datasources/push_permission_status.dart';

/// The phone's push service behind a plain interface (spec 008, R10).
///
/// Only `firebase_push_messaging_data_source.dart` touches Firebase and
/// `flutter_local_notifications`; everything else, tests included, uses this
/// contract. Messages are raw maps shaped like the push payload
/// (`{notification: {title, body}, data: {...}}`, PROVISIONAL, R11), so no
/// Firebase type crosses it.
///
/// Methods may throw (the platform can fail); the repository catches. The
/// push address and the message maps are personal data: never log them.
abstract interface class PushMessagingDataSource {
  /// The current push address (the device token), or null when the service
  /// has none yet. The first call after an install needs a network round
  /// trip.
  Future<String?> getAddress();

  /// Cancels the current address with the push service: pushes sent to it
  /// stop arriving. A later [getAddress] returns a new one.
  Future<void> deleteAddress();

  /// New addresses issued by the push service while the app runs.
  Stream<String> get onAddressRefresh;

  /// The current notification permission, without asking.
  Future<PushPermissionStatus> permissionStatus();

  /// Shows the system question (Android 13+ and iOS) and returns the answer.
  Future<PushPermissionStatus> requestPermission();

  /// Pushes that arrive while the app is open.
  Stream<Map<String, Object?>> get onForegroundMessage;

  /// Taps on a push while the app runs in the background.
  Stream<Map<String, Object?>> get onMessageOpened;

  /// The push whose tap started the app, or null when it was not started by
  /// one. The platform hands it over once.
  Future<Map<String, Object?>?> initialMessage();

  /// Removes the app's notifications from the notification area.
  Future<void> cancelAllDelivered();

  /// Creates the Android notification channel [id] named [name]; a no-op on
  /// iOS.
  Future<void> createChannel(String id, String name);

  /// Stops iOS from drawing a push while the app is open, so only the in-app
  /// banner shows (FR-023). A no-op on Android.
  Future<void> setForegroundPresentationNone();
}
