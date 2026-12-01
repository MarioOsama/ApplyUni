import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(MethodChannelScreenPrivacy.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late MockAppLogger logger;
  late MethodChannelScreenPrivacy privacy;
  late List<String> calls;

  setUp(() {
    logger = MockAppLogger();
    privacy = MethodChannelScreenPrivacy(logger: logger);
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  // What the iOS side sends.
  Future<void> nativeSends({required bool captured}) async {
    await messenger.handlePlatformMessage(
      MethodChannelScreenPrivacy.channelName,
      const StandardMethodCodec().encodeMethodCall(
        MethodCall('captureChanged', captured),
      ),
      (_) {},
    );
  }

  test('the channel is apply_uni/screen_privacy', () {
    expect(MethodChannelScreenPrivacy.channelName, 'apply_uni/screen_privacy');
  });

  group('enable and disable', () {
    test('call the native side once each', () async {
      await privacy.enable();
      await privacy.disable();

      expect(calls, ['enable', 'disable']);
    });

    test('nested: only the first enable and the last disable reach '
        'native', () async {
      await privacy.enable();
      await privacy.enable();
      await privacy.disable();
      // One holder is left: still protected.
      expect(calls, ['enable']);

      await privacy.disable();
      expect(calls, ['enable', 'disable']);
    });

    test('a disable with no enable does nothing', () async {
      await privacy.disable();
      expect(calls, isEmpty);

      // And does not leave the count below zero.
      await privacy.enable();
      await privacy.disable();
      expect(calls, ['enable', 'disable']);
    });

    test('calls made without awaiting keep their order', () async {
      final done = Future.wait([
        privacy.enable(),
        privacy.enable(),
        privacy.disable(),
        privacy.disable(),
        privacy.enable(),
      ]);
      await done;

      expect(calls, ['enable', 'disable', 'enable']);
    });

    test('after a full cycle it works again', () async {
      await privacy.enable();
      await privacy.disable();
      await privacy.enable();

      expect(calls, ['enable', 'disable', 'enable']);
    });
  });

  group('captured', () {
    test('captureChanged true and false reach the stream', () async {
      final seen = <bool>[];
      final subscription = privacy.captured.listen(seen.add);
      addTearDown(subscription.cancel);
      await privacy.enable();

      await nativeSends(captured: true);
      await nativeSends(captured: false);
      await pumpEventQueue();

      expect(seen, [true, false]);
    });

    test('is a broadcast stream: two listeners both hear it', () async {
      final first = <bool>[];
      final second = <bool>[];
      final a = privacy.captured.listen(first.add);
      final b = privacy.captured.listen(second.add);
      addTearDown(a.cancel);
      addTearDown(b.cancel);
      await privacy.enable();

      await nativeSends(captured: true);
      await pumpEventQueue();

      expect(first, [true]);
      expect(second, [true]);
    });

    test('a value that is not a bool is ignored', () async {
      final seen = <bool>[];
      final subscription = privacy.captured.listen(seen.add);
      addTearDown(subscription.cancel);
      await privacy.enable();

      await messenger.handlePlatformMessage(
        MethodChannelScreenPrivacy.channelName,
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('captureChanged', 'yes'),
        ),
        (_) {},
      );
      await pumpEventQueue();

      expect(seen, isEmpty);
    });
  });

  group('no native side', () {
    setUp(() => messenger.setMockMethodCallHandler(channel, null));

    test('a missing plugin never throws; a warning names the type '
        'only', () async {
      await expectLater(privacy.enable(), completes);
      await expectLater(privacy.disable(), completes);

      verify(
        () => logger.warning(
          'Screen privacy enable failed: '
          'MissingPluginException',
        ),
      ).called(1);
      verify(
        () => logger.warning(
          'Screen privacy disable failed: '
          'MissingPluginException',
        ),
      ).called(1);
    });

    test('captured stays silent', () async {
      final seen = <bool>[];
      final subscription = privacy.captured.listen(seen.add);
      addTearDown(subscription.cancel);

      await privacy.enable();
      await pumpEventQueue();

      expect(seen, isEmpty);
    });

    test('the count stays balanced after a failed call', () async {
      await privacy.enable();
      await privacy.enable();
      await privacy.disable();
      await privacy.disable();

      // Both pairs counted although every call failed: a later pair with a
      // working native side reaches it.
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return null;
      });
      await privacy.enable();
      await privacy.disable();

      expect(calls, ['enable', 'disable']);
    });
  });

  test('a PlatformException never throws; a warning names the type '
      'only', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'boom', message: 'secret detail');
    });

    await expectLater(privacy.enable(), completes);

    verify(
      () => logger.warning('Screen privacy enable failed: PlatformException'),
    ).called(1);
  });
}
