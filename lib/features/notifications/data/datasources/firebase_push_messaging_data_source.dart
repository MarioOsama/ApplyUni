import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_permission_status.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// [PushMessagingDataSource] on `firebase_messaging` and
/// `flutter_local_notifications` (spec 008, R10).
///
/// The only file besides `app/bootstrap.dart` that imports either plugin, so
/// it stays thin and is checked on a device, not in unit tests (the plugins
/// never load in tests). It needs `Firebase.initializeApp` to have succeeded;
/// otherwise the app uses `UnavailablePushMessagingDataSource`.
///
/// No background handler is registered (R10): the backend's pushes carry a
/// `notification` block, so the system draws them while the app is closed.
/// Methods let platform errors through for the repository to catch; stream
/// errors are logged by type and dropped so one failure doesn't end a
/// subscription. The address and message content are never logged (FR-033).
class FirebasePushMessagingDataSource implements PushMessagingDataSource {
  /// Creates a [FirebasePushMessagingDataSource].
  ///
  /// [messaging] and [localNotifications] default to the plugins' instances.
  FirebasePushMessagingDataSource({
    required AppLogger logger,
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? localNotifications,
  }) : _logger = logger,
       _messaging = messaging ?? FirebaseMessaging.instance,
       _local = localNotifications ?? FlutterLocalNotificationsPlugin();

  final AppLogger _logger;
  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _local;

  // The backend sends to the FCM registration token (login's `deviceToken`),
  // so the token calls stay on `getToken`/`deleteToken`/`onTokenRefresh`.
  // firebase_messaging 17 deprecates them for the Firebase Installation ID
  // calls (`register`), which name a different direct-send target; switching
  // needs the backend's say.
  @override
  // ignore: deprecated_member_use, the token calls are kept on purpose; see above.
  Future<String?> getAddress() => _messaging.getToken();

  @override
  // ignore: deprecated_member_use, the token calls are kept on purpose; see above.
  Future<void> deleteAddress() => _messaging.deleteToken();

  @override
  // ignore: deprecated_member_use, the token calls are kept on purpose; see above.
  Stream<String> get onAddressRefresh => _guard(_messaging.onTokenRefresh);

  @override
  Future<PushPermissionStatus> permissionStatus() async => _toStatus(
    (await _messaging.getNotificationSettings()).authorizationStatus,
  );

  @override
  Future<PushPermissionStatus> requestPermission() async =>
      _toStatus((await _messaging.requestPermission()).authorizationStatus);

  @override
  Stream<Map<String, Object?>> get onForegroundMessage =>
      _guard(FirebaseMessaging.onMessage.map(_toRaw));

  @override
  Stream<Map<String, Object?>> get onMessageOpened =>
      _guard(FirebaseMessaging.onMessageOpenedApp.map(_toRaw));

  @override
  Future<Map<String, Object?>?> initialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _toRaw(message);
  }

  // `cancelAll` removes the app's delivered notifications on Android and iOS
  // and needs no `initialize` (which would also take over iOS's notification
  // delegate from firebase_messaging).
  @override
  Future<void> cancelAllDelivered() => _local.cancelAll();

  @override
  Future<void> createChannel(String id, String name) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          AndroidNotificationChannel(id, name, importance: Importance.high),
        );
  }

  // All three options false: the push arrives as an event only, and the
  // in-app banner (N.8) is the one thing the student sees (FR-023).
  @override
  Future<void> setForegroundPresentationNone() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    await _messaging.setForegroundNotificationPresentationOptions();
  }

  Stream<T> _guard<T>(Stream<T> source) => source.handleError(
    (Object error) =>
        // Type only: the error text can carry the address or the payload.
        _logger.warning('Push stream error: ${error.runtimeType}'),
  );

  static PushPermissionStatus _toStatus(AuthorizationStatus status) =>
      switch (status) {
        AuthorizationStatus.authorized => PushPermissionStatus.authorized,
        AuthorizationStatus.provisional => PushPermissionStatus.provisional,
        AuthorizationStatus.notDetermined => PushPermissionStatus.notDetermined,
        AuthorizationStatus.denied => PushPermissionStatus.denied,
        AuthorizationStatus.deniedPermanently =>
          PushPermissionStatus.deniedPermanently,
      };

  // Only the fields the app reads leave this file (R11).
  static Map<String, Object?> _toRaw(RemoteMessage message) {
    final notification = message.notification;
    return <String, Object?>{
      if (notification != null)
        'notification': <String, Object?>{
          'title': notification.title,
          'body': notification.body,
        },
      'data': Map<String, Object?>.from(message.data),
    };
  }
}
