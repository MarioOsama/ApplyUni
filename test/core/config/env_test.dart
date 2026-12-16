import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:flutter_test/flutter_test.dart';

const _baseUrl = 'https://system.abeereducation.com';

Map<String, Object?> _map({
  Object? flavor = 'dev',
  Object? apiBaseUrl = _baseUrl,
  Object? sentryDsn = '',
  Object? enableLogging = true,
  Set<String> omit = const {},
}) {
  final values = <String, Object?>{
    'FLAVOR': flavor,
    'API_BASE_URL': apiBaseUrl,
    'SENTRY_DSN': sentryDsn,
    'ENABLE_LOGGING': enableLogging,
  };
  omit.forEach(values.remove);
  return values;
}

Matcher _stateErrorFor(String key, Flavor flavor) {
  final hint =
      'run with `--dart-define-from-file=env/${flavor.name}.json`; '
      'see README';
  return isA<StateError>().having(
    (e) => e.message,
    'message',
    allOf(contains(key), contains(hint)),
  );
}

void main() {
  group('Flavor.tryParse', () {
    test('parses known names', () {
      expect(Flavor.tryParse('dev'), Flavor.dev);
      expect(Flavor.tryParse('prod'), Flavor.prod);
    });

    test('returns null for unknown or differently cased names', () {
      expect(Flavor.tryParse(''), isNull);
      expect(Flavor.tryParse('staging'), isNull);
      expect(Flavor.tryParse('Dev'), isNull);
    });
  });

  group('Env.fromMap', () {
    test('accepts a valid dev map', () {
      final env = Env.fromMap(_map(), expected: Flavor.dev);

      expect(env.flavor, Flavor.dev);
      expect(env.apiBaseUrl, Uri.parse(_baseUrl));
      expect(env.enableLogging, isTrue);
      expect(env.isProd, isFalse);
      expect(env.crashReportingEnabled, isFalse);
    });

    test('accepts a valid prod map', () {
      final env = Env.fromMap(
        _map(flavor: 'prod', sentryDsn: 'https://key@sentry.io/1'),
        expected: Flavor.prod,
      );

      expect(env.flavor, Flavor.prod);
      expect(env.apiBaseUrl, Uri.parse(_baseUrl));
      expect(env.sentryDsn, 'https://key@sentry.io/1');
      expect(env.isProd, isTrue);
    });

    test('is value-equal for equal input', () {
      expect(
        Env.fromMap(_map(), expected: Flavor.dev),
        Env.fromMap(_map(), expected: Flavor.dev),
      );
    });

    group('FLAVOR', () {
      test('missing throws', () {
        expect(
          () => Env.fromMap(_map(omit: {'FLAVOR'}), expected: Flavor.dev),
          throwsA(_stateErrorFor('FLAVOR', Flavor.dev)),
        );
      });

      test('empty throws', () {
        expect(
          () => Env.fromMap(_map(flavor: ''), expected: Flavor.dev),
          throwsA(_stateErrorFor('FLAVOR', Flavor.dev)),
        );
      });

      test('unknown value throws', () {
        expect(
          () => Env.fromMap(_map(flavor: 'staging'), expected: Flavor.dev),
          throwsA(_stateErrorFor('FLAVOR', Flavor.dev)),
        );
      });

      test('not matching the entry point throws', () {
        expect(
          () => Env.fromMap(_map(flavor: 'prod'), expected: Flavor.dev),
          throwsA(_stateErrorFor('FLAVOR', Flavor.dev)),
        );
        expect(
          () => Env.fromMap(_map(), expected: Flavor.prod),
          throwsA(_stateErrorFor('FLAVOR', Flavor.prod)),
        );
      });
    });

    group('API_BASE_URL', () {
      test('missing throws', () {
        expect(
          () => Env.fromMap(
            _map(omit: {'API_BASE_URL'}),
            expected: Flavor.dev,
          ),
          throwsA(_stateErrorFor('API_BASE_URL', Flavor.dev)),
        );
      });

      test('empty throws', () {
        expect(
          () => Env.fromMap(_map(apiBaseUrl: ''), expected: Flavor.dev),
          throwsA(_stateErrorFor('API_BASE_URL', Flavor.dev)),
        );
      });

      test('http URL is accepted for dev', () {
        final env = Env.fromMap(
          _map(apiBaseUrl: 'http://93.127.138.18:2222'),
          expected: Flavor.dev,
        );
        expect(env.apiBaseUrl, Uri.parse('http://93.127.138.18:2222'));
      });

      test('http URL throws for prod', () {
        expect(
          () => Env.fromMap(
            _map(
              flavor: 'prod',
              apiBaseUrl: 'http://system.abeereducation.com',
            ),
            expected: Flavor.prod,
          ),
          throwsA(
            allOf(
              _stateErrorFor('API_BASE_URL', Flavor.prod),
              isA<StateError>().having(
                (e) => e.message,
                'message',
                contains('must use https.'),
              ),
            ),
          ),
        );
      });

      test('a scheme other than http or https throws for dev', () {
        expect(
          () => Env.fromMap(
            _map(apiBaseUrl: 'ftp://93.127.138.18:2222'),
            expected: Flavor.dev,
          ),
          throwsA(_stateErrorFor('API_BASE_URL', Flavor.dev)),
        );
      });

      test('relative URL throws', () {
        expect(
          () => Env.fromMap(_map(apiBaseUrl: '/api'), expected: Flavor.dev),
          throwsA(_stateErrorFor('API_BASE_URL', Flavor.dev)),
        );
        expect(
          () => Env.fromMap(
            _map(apiBaseUrl: 'system.abeereducation.com'),
            expected: Flavor.dev,
          ),
          throwsA(_stateErrorFor('API_BASE_URL', Flavor.dev)),
        );
      });

      test('trailing slash throws instead of being trimmed', () {
        expect(
          () => Env.fromMap(
            _map(apiBaseUrl: '$_baseUrl/'),
            expected: Flavor.prod,
          ),
          throwsA(isA<StateError>()),
        );
        expect(
          () =>
              Env.fromMap(_map(apiBaseUrl: '$_baseUrl/'), expected: Flavor.dev),
          throwsA(_stateErrorFor('API_BASE_URL', Flavor.dev)),
        );
      });
    });

    group('SENTRY_DSN', () {
      test('empty in prod disables crash reporting', () {
        final env = Env.fromMap(
          _map(flavor: 'prod'),
          expected: Flavor.prod,
        );

        expect(env.sentryDsn, isNull);
        expect(env.crashReportingEnabled, isFalse);
      });

      test('missing in prod disables crash reporting', () {
        final env = Env.fromMap(
          _map(flavor: 'prod', omit: {'SENTRY_DSN'}),
          expected: Flavor.prod,
        );

        expect(env.crashReportingEnabled, isFalse);
      });

      test('non-empty in prod enables crash reporting', () {
        final env = Env.fromMap(
          _map(flavor: 'prod', sentryDsn: 'https://key@sentry.io/1'),
          expected: Flavor.prod,
        );

        expect(env.crashReportingEnabled, isTrue);
      });

      // Sentry.init throws on a malformed DSN before any error hook exists,
      // so a typo would crash every prod launch with no clear message.
      for (final dsn in [
        'not a dsn',
        'https://sentry.io/1',
        'https://key@sentry.io',
        'ftp://key@sentry.io/1',
        'https://key@/1',
      ]) {
        test('malformed "$dsn" is rejected', () {
          expect(
            () => Env.fromMap(
              _map(flavor: 'prod', sentryDsn: dsn),
              expected: Flavor.prod,
            ),
            throwsA(_stateErrorFor('SENTRY_DSN', Flavor.prod)),
          );
        });
      }

      test('a DSN with a path prefix is accepted', () {
        final env = Env.fromMap(
          _map(flavor: 'prod', sentryDsn: 'https://key@example.com/sentry/7'),
          expected: Flavor.prod,
        );

        expect(env.sentryDsn, 'https://key@example.com/sentry/7');
      });

      group('in a prod release build (spec 010 FR-013)', () {
        test('empty is refused, naming SENTRY_DSN', () {
          expect(
            () => Env.fromMap(
              _map(flavor: 'prod'),
              expected: Flavor.prod,
              isRelease: true,
            ),
            throwsA(_stateErrorFor('SENTRY_DSN', Flavor.prod)),
          );
        });

        test('missing is refused, naming SENTRY_DSN', () {
          expect(
            () => Env.fromMap(
              _map(flavor: 'prod', omit: {'SENTRY_DSN'}),
              expected: Flavor.prod,
              isRelease: true,
            ),
            throwsA(_stateErrorFor('SENTRY_DSN', Flavor.prod)),
          );
        });

        test('a valid DSN is accepted', () {
          final env = Env.fromMap(
            _map(flavor: 'prod', sentryDsn: 'https://key@sentry.io/1'),
            expected: Flavor.prod,
            isRelease: true,
          );

          expect(env.crashReportingEnabled, isTrue);
        });

        test('an empty DSN is fine in dev', () {
          final env = Env.fromMap(
            _map(),
            expected: Flavor.dev,
            isRelease: true,
          );

          expect(env.crashReportingEnabled, isFalse);
        });
      });

      // `flutter test` runs in debug, so the default is a non-release build.
      test('empty in a prod non-release build is accepted, as before', () {
        final env = Env.fromMap(_map(flavor: 'prod'), expected: Flavor.prod);

        expect(env.sentryDsn, isNull);
      });

      test('non-empty in dev keeps crash reporting off', () {
        final env = Env.fromMap(
          _map(sentryDsn: 'https://key@sentry.io/1'),
          expected: Flavor.dev,
        );

        expect(env.crashReportingEnabled, isFalse);
      });
    });

    group('ENABLE_LOGGING', () {
      test('missing defaults to false', () {
        final env = Env.fromMap(
          _map(omit: {'ENABLE_LOGGING'}),
          expected: Flavor.dev,
        );

        expect(env.enableLogging, isFalse);
      });

      test('false is kept', () {
        final env = Env.fromMap(
          _map(enableLogging: false),
          expected: Flavor.dev,
        );

        expect(env.enableLogging, isFalse);
      });

      test('non-bool value throws', () {
        expect(
          () => Env.fromMap(
            _map(enableLogging: 'yes'),
            expected: Flavor.dev,
          ),
          throwsA(_stateErrorFor('ENABLE_LOGGING', Flavor.dev)),
        );
      });
    });
  });
}
