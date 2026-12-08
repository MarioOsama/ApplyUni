import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_permission_status.dart';

/// Stands in for the push service when `Firebase.initializeApp` failed
/// (spec 008, R6): the app runs without push, and the badge and the list
/// still work.
///
/// Nothing here touches a plugin and nothing throws. There is no address, no
/// message and nothing to clear.
class UnavailablePushMessagingDataSource implements PushMessagingDataSource {
  /// Creates an [UnavailablePushMessagingDataSource].
  const UnavailablePushMessagingDataSource();

  @override
  Future<String?> getAddress() async => null;

  @override
  Future<void> deleteAddress() async {}

  @override
  Stream<String> get onAddressRefresh => const Stream<String>.empty();

  // Reports "authorized" because a permission is useless without a push
  // service: this keeps the pre-prompt (N.6) and the "notifications are off"
  // banner (N.7) from asking for something that could not work.
  @override
  Future<PushPermissionStatus> permissionStatus() async =>
      PushPermissionStatus.authorized;

  @override
  Future<PushPermissionStatus> requestPermission() async =>
      PushPermissionStatus.authorized;

  @override
  Stream<Map<String, Object?>> get onForegroundMessage =>
      const Stream<Map<String, Object?>>.empty();

  @override
  Stream<Map<String, Object?>> get onMessageOpened =>
      const Stream<Map<String, Object?>>.empty();

  @override
  Future<Map<String, Object?>?> initialMessage() async => null;

  @override
  Future<void> cancelAllDelivered() async {}

  @override
  Future<void> createChannel(String id, String name) async {}

  @override
  Future<void> setForegroundPresentationNone() async {}
}
