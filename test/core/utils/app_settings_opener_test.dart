import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../helpers/fake_url_launcher.dart';
import '../../helpers/mocks.dart';

void main() {
  late FakeUrlLauncher launcher;
  late MockAppLogger logger;
  late AppSettingsOpener opener;

  setUp(() {
    launcher = installFakeUrlLauncher();
    logger = MockAppLogger();
    opener = AppSettingsOpener(logger: logger);
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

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
}
