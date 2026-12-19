import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../helpers/fake_url_launcher.dart';
import '../../helpers/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(AppSettingsOpener.notificationsChannelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late FakeUrlLauncher launcher;
  late MockAppLogger logger;
  late AppSettingsOpener opener;

  setUp(() {
    launcher = installFakeUrlLauncher();
    logger = MockAppLogger();
    opener = AppSettingsOpener(logger: logger);
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  group('iOS', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);

    test('can open when the link can be launched; open launches '
        'app-settings:', () async {
      expect(await opener.canOpen(), isTrue);
      expect(launcher.checks, ['app-settings:']);

      await opener.open();
      final (url, options) = launcher.launches.single;
      expect(url, 'app-settings:');
      expect(options.mode, PreferredLaunchMode.externalApplication);
    });

    test('cannot open when the link cannot be launched; open does '
        'nothing', () async {
      launcher.canLaunchResult = false;

      expect(await opener.canOpen(), isFalse);
      await opener.open();

      expect(launcher.launches, isEmpty);
    });

    test('a launcher that throws is a no, and open does not throw', () async {
      launcher.checkError = Exception('plugin missing');

      expect(await opener.canOpen(), isFalse);
      await opener.open();

      expect(launcher.launches, isEmpty);
      verify(() => logger.warning(any())).called(greaterThanOrEqualTo(1));
    });

    test('a launch that throws after a good check does not throw', () async {
      // The check passes, then the launch fails.
      launcher.launchError = Exception('launch failed');

      await opener.open();

      verify(() => logger.warning(any())).called(1);
      expect(launcher.launches, hasLength(1));
    });
  });

  group('Android and others', () {
    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.fuchsia,
      TargetPlatform.linux,
    ]) {
      test('$platform: cannot open and never touches the launcher', () async {
        debugDefaultTargetPlatformOverride = platform;

        expect(await opener.canOpen(), isFalse);
        await opener.open();

        expect(launcher.checks, isEmpty);
        expect(launcher.launches, isEmpty);
      });
    }
  });

  group('notifications (spec 008)', () {
    late List<String> calls;
    Object? Function(String method) answer = (_) => null;

    setUp(() {
      calls = [];
      answer = (_) => null;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        final value = answer(call.method);
        if (value is Exception) throw value;
        return value;
      });
    });

    test('the channel is applyuni/notifications', () {
      expect(
        AppSettingsOpener.notificationsChannelName,
        'applyuni/notifications',
      );
    });

    group('Android', () {
      setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);

      test(
        'canAskNotificationsAgain returns what the native side says',
        () async {
          answer = (_) => true;
          expect(await opener.canAskNotificationsAgain(), isTrue);

          answer = (_) => false;
          expect(await opener.canAskNotificationsAgain(), isFalse);
          expect(calls, ['canAskAgain', 'canAskAgain']);
        },
      );

      test('a null answer is a no', () async {
        expect(await opener.canAskNotificationsAgain(), isFalse);
      });

      test('a native failure is a no, logged by type only', () async {
        answer = (_) => PlatformException(code: 'x', message: 'private text');

        expect(await opener.canAskNotificationsAgain(), isFalse);

        final message =
            verify(() => logger.warning(captureAny())).captured.single
                as String;
        expect(message, contains('PlatformException'));
        expect(message, isNot(contains('private text')));
      });

      test('a missing native side is a no', () async {
        messenger.setMockMethodCallHandler(channel, null);

        expect(await opener.canAskNotificationsAgain(), isFalse);
        verify(() => logger.warning(any())).called(1);
      });

      test('openNotificationSettings calls openSettings', () async {
        await opener.openNotificationSettings();

        expect(calls, ['openSettings']);
        expect(launcher.launches, isEmpty);
      });

      test('openNotificationSettings does not throw when the native side '
          'fails', () async {
        answer = (_) => PlatformException(code: 'x');

        await opener.openNotificationSettings();

        verify(() => logger.warning(any())).called(1);
      });
    });

    group('iOS', () {
      setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);

      test(
        'canAskNotificationsAgain is false without asking the channel',
        () async {
          expect(await opener.canAskNotificationsAgain(), isFalse);
          expect(calls, isEmpty);
        },
      );

      test('openNotificationSettings launches app-settings:', () async {
        await opener.openNotificationSettings();

        expect(calls, isEmpty);
        expect(launcher.launches.single.$1, 'app-settings:');
      });
    });

    test('elsewhere both do nothing', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;

      expect(await opener.canAskNotificationsAgain(), isFalse);
      await opener.openNotificationSettings();

      expect(calls, isEmpty);
      expect(launcher.launches, isEmpty);
    });
  });
}
