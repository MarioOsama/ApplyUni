import 'dart:async';

import 'package:apply_uni_app/features/notifications/data/datasources/push_permission_status.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/unavailable_push_messaging_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_push_messaging_data_source.dart';

void main() {
  group('UnavailablePushMessagingDataSource', () {
    const source = UnavailablePushMessagingDataSource();

    test('every call completes with nothing and never throws', () async {
      expect(await source.getAddress(), isNull);
      await source.deleteAddress();
      expect(await source.initialMessage(), isNull);
      await source.cancelAllDelivered();
      await source.createChannel('notifications', 'Notifications');
      await source.setForegroundPresentationNone();
    });

    test('its streams are empty and end at once', () async {
      expect(await source.onAddressRefresh.toList(), isEmpty);
      expect(await source.onForegroundMessage.toList(), isEmpty);
      expect(await source.onMessageOpened.toList(), isEmpty);
    });

    test('permission reads authorized, so nothing asks for it', () async {
      expect(await source.permissionStatus(), PushPermissionStatus.authorized);
      expect(await source.requestPermission(), PushPermissionStatus.authorized);
    });
  });

  group('FakePushMessagingDataSource', () {
    late FakePushMessagingDataSource fake;

    setUp(() => fake = FakePushMessagingDataSource());
    tearDown(() => fake.dispose());

    test('returns the address and counts the calls', () async {
      fake.address = 'addr-1';

      expect(await fake.getAddress(), 'addr-1');
      expect(await fake.getAddress(), 'addr-1');
      expect(fake.getAddressCalls, 2);
    });

    test('a configured error is thrown, and the call still counts', () async {
      fake
        ..getAddressError = Exception('no')
        ..deleteAddressError = Exception('no');

      await expectLater(fake.getAddress(), throwsException);
      await expectLater(fake.deleteAddress(), throwsException);
      expect(fake.getAddressCalls, 1);
      expect(fake.deleteAddressCalls, 1);
    });

    test('a failed delete keeps the address, a good one swaps it', () async {
      fake
        ..address = 'old'
        ..addressAfterDelete = 'new'
        ..deleteAddressError = Exception('no');
      await expectLater(fake.deleteAddress(), throwsException);
      expect(fake.address, 'old');

      fake.deleteAddressError = null;
      await fake.deleteAddress();
      expect(fake.address, 'new');
    });

    testWidgets("a delay waits on the test binding's fake clock", (
      tester,
    ) async {
      fake
        ..address = 'a'
        ..getAddressDelay = const Duration(seconds: 5);
      String? result;
      var done = false;
      unawaited(
        fake.getAddress().then((value) {
          result = value;
          done = true;
        }),
      );

      await tester.pump(const Duration(seconds: 4));
      expect(done, isFalse);
      await tester.pump(const Duration(seconds: 1));
      expect(done, isTrue);
      expect(result, 'a');
    });

    test('permission: request changes the status', () async {
      expect(await fake.permissionStatus(), PushPermissionStatus.notDetermined);
      expect(await fake.requestPermission(), PushPermissionStatus.authorized);
      expect(await fake.permissionStatus(), PushPermissionStatus.authorized);
      expect(fake.requestPermissionCalls, 1);
    });

    test('streams deliver what is emitted', () async {
      final refreshed = <String>[];
      final foreground = <Map<String, Object?>>[];
      final opened = <Map<String, Object?>>[];
      fake.onAddressRefresh.listen(refreshed.add);
      fake.onForegroundMessage.listen(foreground.add);
      fake.onMessageOpened.listen(opened.add);

      fake
        ..emitAddressRefresh('x')
        ..emitForegroundMessage({'data': <String, Object?>{}})
        ..emitMessageOpened({'data': <String, Object?>{}});
      await Future<void>.delayed(Duration.zero);

      expect(refreshed, ['x']);
      expect(foreground, hasLength(1));
      expect(opened, hasLength(1));
    });

    test('the launch message is handed over once', () async {
      fake.launchMessage = {'data': <String, Object?>{}};

      expect(await fake.initialMessage(), isNotNull);
      expect(await fake.initialMessage(), isNull);
      expect(fake.initialMessageCalls, 2);
    });

    test('records channels, clears and the presentation call', () async {
      await fake.createChannel('notifications', 'Notifications');
      await fake.cancelAllDelivered();
      await fake.setForegroundPresentationNone();

      expect(fake.channelsCreated, [
        (id: 'notifications', name: 'Notifications'),
      ]);
      expect(fake.cancelAllDeliveredCalls, 1);
      expect(fake.foregroundPresentationNoneCalls, 1);
    });
  });
}
