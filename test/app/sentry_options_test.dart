import 'package:apply_uni_app/app/bootstrap.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  group('configureSentryOptions (spec 010 FR-016)', () {
    late SentryFlutterOptions options;

    setUp(() {
      final env = Env.fromMap(const {
        'FLAVOR': 'prod',
        'API_BASE_URL': 'https://system.abeereducation.com',
        'SENTRY_DSN': 'https://key@sentry.io/1',
      }, expected: Flavor.prod);
      options = SentryFlutterOptions();
      configureSentryOptions(options, env);
    });

    test('turns automatic session tracking off', () {
      // On by default in the SDK.
      expect(SentryFlutterOptions().enableAutoSessionTracking, isTrue);
      expect(options.enableAutoSessionTracking, isFalse);
    });

    test('keeps default PII off and the scrubber attached', () {
      expect(options.sendDefaultPii, isFalse);
      expect(options.beforeSend, isNotNull);
      expect(options.beforeBreadcrumb, isNotNull);
    });

    test('uses the DSN and the flavor as the environment', () {
      expect(options.dsn, 'https://key@sentry.io/1');
      expect(options.environment, 'prod');
    });
  });
}
