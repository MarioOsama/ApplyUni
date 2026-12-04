import 'dart:async';

import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_permission_status.dart';

/// A controllable [PushMessagingDataSource] for tests (spec 008, T020).
///
/// Set [address], [permission] and the delays and errors before the call
/// under test; push messages and address refreshes with the `emit…` methods;
/// read the `…Calls` counters afterwards. Delays use `Future.delayed`, so
/// inside `testWidgets` they follow `tester.pump`'s fake clock (R7's 3 s cap).
class FakePushMessagingDataSource implements PushMessagingDataSource {
  /// The address [getAddress] returns; null means "none yet".
  String? address;

  /// What [getAddress] waits before answering; null answers at once.
  Duration? getAddressDelay;

  /// Thrown by [getAddress] when set.
  Exception? getAddressError;

  /// What [deleteAddress] waits before answering; null answers at once.
  Duration? deleteAddressDelay;

  /// Thrown by [deleteAddress] when set. The address is kept in that case.
  Exception? deleteAddressError;

  /// The address [getAddress] returns after a successful [deleteAddress]
  /// (the push service issues a new one); null means none.
  String? addressAfterDelete;

  /// What [permissionStatus] returns.
  PushPermissionStatus permission = PushPermissionStatus.notDetermined;

  /// What [requestPermission] sets [permission] to and returns.
  PushPermissionStatus permissionAfterRequest = PushPermissionStatus.authorized;

  /// Thrown by [permissionStatus] and [requestPermission] when set.
  Exception? permissionError;

  /// What [initialMessage] returns; it is returned once, then cleared.
  Map<String, Object?>? launchMessage;

  /// Thrown by [cancelAllDelivered] when set.
  Exception? cancelAllDeliveredError;

  /// Thrown by [createChannel] when set.
  Exception? createChannelError;

  /// Calls of [getAddress].
  int getAddressCalls = 0;

  /// Called when [deleteAddress] starts, before it waits or fails.
  void Function()? onDelete;

  /// Calls of [deleteAddress], failed ones included.
  int deleteAddressCalls = 0;

  /// Calls of [permissionStatus].
  int permissionStatusCalls = 0;

  /// Calls of [requestPermission].
  int requestPermissionCalls = 0;

  /// Calls of [initialMessage].
  int initialMessageCalls = 0;

  /// Calls of [cancelAllDelivered].
  int cancelAllDeliveredCalls = 0;

  /// Calls of [setForegroundPresentationNone].
  int foregroundPresentationNoneCalls = 0;

  /// The `(id, name)` of every [createChannel] call, in order.
  final List<({String id, String name})> channelsCreated = [];

  final _refresh = StreamController<String>.broadcast();
  final _foreground = StreamController<Map<String, Object?>>.broadcast();
  final _opened = StreamController<Map<String, Object?>>.broadcast();

  /// Sends a refreshed [address] to [onAddressRefresh] listeners.
  void emitAddressRefresh(String address) => _refresh.add(address);

  /// Sends [message] to [onForegroundMessage] listeners.
  void emitForegroundMessage(Map<String, Object?> message) =>
      _foreground.add(message);

  /// Sends [message] to [onMessageOpened] listeners.
  void emitMessageOpened(Map<String, Object?> message) => _opened.add(message);

  /// Closes the streams.
  Future<void> dispose() async {
    await _refresh.close();
    await _foreground.close();
    await _opened.close();
  }

  Future<void> _wait(Duration? delay) async {
    if (delay != null) await Future<void>.delayed(delay);
  }

  @override
  Future<String?> getAddress() async {
    getAddressCalls++;
    await _wait(getAddressDelay);
    final error = getAddressError;
    if (error != null) throw error;
    return address;
  }

  @override
  Future<void> deleteAddress() async {
    deleteAddressCalls++;
    onDelete?.call();
    await _wait(deleteAddressDelay);
    final error = deleteAddressError;
    if (error != null) throw error;
    address = addressAfterDelete;
  }

  @override
  Stream<String> get onAddressRefresh => _refresh.stream;

  @override
  Future<PushPermissionStatus> permissionStatus() async {
    permissionStatusCalls++;
    final error = permissionError;
    if (error != null) throw error;
    return permission;
  }

  @override
  Future<PushPermissionStatus> requestPermission() async {
    requestPermissionCalls++;
    final error = permissionError;
    if (error != null) throw error;
    return permission = permissionAfterRequest;
  }

  @override
  Stream<Map<String, Object?>> get onForegroundMessage => _foreground.stream;

  @override
  Stream<Map<String, Object?>> get onMessageOpened => _opened.stream;

  @override
  Future<Map<String, Object?>?> initialMessage() async {
    initialMessageCalls++;
    final message = launchMessage;
    launchMessage = null;
    return message;
  }

  @override
  Future<void> cancelAllDelivered() async {
    cancelAllDeliveredCalls++;
    final error = cancelAllDeliveredError;
    if (error != null) throw error;
  }

  @override
  Future<void> createChannel(String id, String name) async {
    channelsCreated.add((id: id, name: name));
    final error = createChannelError;
    if (error != null) throw error;
  }

  @override
  Future<void> setForegroundPresentationNone() async {
    foregroundPresentationNoneCalls++;
  }
}
