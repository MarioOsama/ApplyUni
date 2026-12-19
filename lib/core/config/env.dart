import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// Build-time configuration, read from `--dart-define-from-file`.
///
/// Built once in the entry point, before `runApp`. Every rule is checked in
/// [Env.fromMap] so that a wrong or missing define stops the app at launch
/// instead of failing later in a request.
class Env extends Equatable {
  const Env._({
    required this.flavor,
    required this.apiBaseUrl,
    required this.sentryDsn,
    required this.enableLogging,
  });

  /// Validates [values] and builds an [Env] for the [expected] flavor.
  ///
  /// [values] uses the keys of `env/<flavor>.json`: `FLAVOR`,
  /// `API_BASE_URL`, `SENTRY_DSN` and `ENABLE_LOGGING`. An empty string
  /// counts as missing, because `String.fromEnvironment` returns `''` for
  /// an undefined key.
  ///
  /// A prod **release** build ([isRelease], default [kReleaseMode]) also
  /// refuses an empty or missing `SENTRY_DSN`, so a store build can never ship
  /// without crash reporting (spec 010 FR-013). Dev, and prod debug or
  /// profile builds, may leave it empty.
  ///
  /// Throws a [StateError] that names the offending key and says how to run
  /// the app correctly.
  factory Env.fromMap(
    Map<String, Object?> values, {
    required Flavor expected,
    bool isRelease = kReleaseMode,
  }) {
    Never fail(String key, String problem) {
      throw StateError(
        'Invalid environment: $key $problem. '
        'run with `--dart-define-from-file=env/${expected.name}.json`; '
        'see README',
      );
    }

    String? readString(String key) {
      final value = values[key];
      if (value == null) return null;
      if (value is! String) fail(key, 'must be a string');
      return value.isEmpty ? null : value;
    }

    final flavorValue = readString(_flavorKey);
    if (flavorValue == null) fail(_flavorKey, 'is missing');
    final flavor = Flavor.tryParse(flavorValue);
    if (flavor == null) {
      fail(_flavorKey, 'must be one of ${Flavor.values.map((f) => f.name)}');
    }
    if (flavor != expected) {
      fail(
        _flavorKey,
        'is "${flavor.name}" but this entry point needs '
        '"${expected.name}"',
      );
    }

    final urlValue = readString(_apiBaseUrlKey);
    if (urlValue == null) fail(_apiBaseUrlKey, 'is missing');
    final url = Uri.tryParse(urlValue);
    if (url == null || !url.isAbsolute || url.host.isEmpty) {
      fail(_apiBaseUrlKey, 'must be an absolute URL');
    }
    // The dev server only serves plain http (Maro, 2026-11-05). Prod must
    // never send credentials or tokens unencrypted, so it stays https only.
    final allowedSchemes = flavor == Flavor.dev
        ? const {'https', 'http'}
        : const {'https'};
    if (!allowedSchemes.contains(url.scheme)) {
      fail(
        _apiBaseUrlKey,
        flavor == Flavor.dev ? 'must use https or http' : 'must use https',
      );
    }
    // Rejected rather than trimmed: endpoint paths start with '/', and a
    // silently fixed value would hide a broken env file.
    if (urlValue.endsWith('/')) {
      fail(_apiBaseUrlKey, 'must not end with a slash');
    }

    // Checked here because Sentry.init throws on a malformed DSN before any
    // error hook is installed, which would crash every prod launch with no
    // clear message. Shape: `https://<public key>@<host>[/<path>]/<project>`.
    final dsnValue = readString(_sentryDsnKey);
    if (dsnValue == null && flavor == Flavor.prod && isRelease) {
      fail(
        _sentryDsnKey,
        'is missing; a prod release build needs crash reporting',
      );
    }
    if (dsnValue != null) {
      final dsn = Uri.tryParse(dsnValue);
      final isValid =
          dsn != null &&
          (dsn.scheme == 'https' || dsn.scheme == 'http') &&
          dsn.userInfo.isNotEmpty &&
          dsn.host.isNotEmpty &&
          dsn.pathSegments.any((segment) => segment.isNotEmpty);
      if (!isValid) {
        fail(_sentryDsnKey, 'must be a Sentry DSN (https://<key>@<host>/<id>)');
      }
    }

    final enableLogging = values[_enableLoggingKey];
    if (enableLogging != null && enableLogging is! bool) {
      fail(_enableLoggingKey, 'must be true or false');
    }

    return Env._(
      flavor: flavor,
      apiBaseUrl: url,
      sentryDsn: dsnValue,
      enableLogging: enableLogging as bool? ?? false,
    );
  }

  /// Builds an [Env] from the compile-time defines.
  ///
  /// The `fromEnvironment` constructors only work in a const context, so
  /// this shell reads them and leaves all validation to [Env.fromMap].
  factory Env.fromEnvironment({required Flavor expected}) {
    return Env.fromMap(
      const {
        _flavorKey: String.fromEnvironment(_flavorKey),
        _apiBaseUrlKey: String.fromEnvironment(_apiBaseUrlKey),
        _sentryDsnKey: String.fromEnvironment(_sentryDsnKey),
        _enableLoggingKey: bool.fromEnvironment(_enableLoggingKey),
      },
      expected: expected,
    );
  }

  static const _flavorKey = 'FLAVOR';
  static const _apiBaseUrlKey = 'API_BASE_URL';
  static const _sentryDsnKey = 'SENTRY_DSN';
  static const _enableLoggingKey = 'ENABLE_LOGGING';

  /// The flavor of the running build; always matches the entry point.
  final Flavor flavor;

  /// Base URL of the API: absolute, with no trailing slash. Always `https`
  /// in prod; dev also accepts `http`, because the dev server has no TLS.
  final Uri apiBaseUrl;

  /// Sentry DSN, or `null` when none was given. Ignored in dev.
  final String? sentryDsn;

  /// Whether network request logging is on. Effective only in debug builds.
  final bool enableLogging;

  /// Whether this is a production build.
  bool get isProd => flavor == Flavor.prod;

  /// Whether crash reports are sent: only in prod, and only with a DSN.
  bool get crashReportingEnabled => isProd && (sentryDsn?.isNotEmpty ?? false);

  @override
  List<Object?> get props => [flavor, apiBaseUrl, sentryDsn, enableLogging];
}
