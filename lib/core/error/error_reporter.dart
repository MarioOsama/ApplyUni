import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// How serious a reported error is.
enum ReportLevel {
  /// Unexpected but recovered from.
  warning,

  /// Unexpected and not recovered from.
  error,
}

/// Sends unexpected errors to crash reporting.
///
/// Callers depend on this contract rather than on Sentry, so code and tests
/// work the same whether crash reporting is on or off.
// A class, not a function, so the Sentry implementation can be swapped in
// through get_it and mocked in tests.
// ignore: one_member_abstracts
abstract interface class ErrorReporter {
  /// Reports [error] with its [stackTrace].
  ///
  /// [hint] holds extra, non-personal context; implementations must scrub it
  /// before sending.
  Future<void> report(
    Object error,
    StackTrace? stackTrace, {
    ReportLevel level = ReportLevel.error,
    Map<String, Object?>? hint,
  });
}

/// An [ErrorReporter] that drops every report.
///
/// Used in dev and whenever crash reporting is disabled.
class NoopErrorReporter implements ErrorReporter {
  /// Creates a [NoopErrorReporter].
  const NoopErrorReporter();

  @override
  Future<void> report(
    Object error,
    StackTrace? stackTrace, {
    ReportLevel level = ReportLevel.error,
    Map<String, Object?>? hint,
  }) async {}
}

/// An [ErrorReporter] that sends reports to Sentry.
///
/// Used in prod when crash reporting is enabled. Events are scrubbed again
/// by `SentryScrubber` in `beforeSend`; this class only redacts the [report]
/// hint it adds itself.
class SentryErrorReporter implements ErrorReporter {
  /// Creates a [SentryErrorReporter].
  ///
  /// [hub] defaults to the global Sentry hub; tests pass a mock.
  SentryErrorReporter({Hub? hub, Redactor redactor = const Redactor()})
    : _hub = hub ?? HubAdapter(),
      _redactor = redactor;

  /// The event context under which the redacted hint is sent.
  ///
  /// The SDK [Hint] is only visible to `beforeSend` and event processors and
  /// is never uploaded, so the hint is also set as this context.
  static const String contextKey = 'report';

  final Hub _hub;
  final Redactor _redactor;

  @override
  Future<void> report(
    Object error,
    StackTrace? stackTrace, {
    ReportLevel level = ReportLevel.error,
    Map<String, Object?>? hint,
  }) async {
    // Crash reporting must never crash the app, so every failure here is
    // swallowed. `error.cause` is never read or stringified: a
    // ParseException's FormatException can hold a whole response body.
    try {
      final redactedHint = hint == null ? null : _redactHint(hint);
      await _hub.captureException(
        error,
        stackTrace: stackTrace,
        hint: redactedHint == null ? null : Hint.withMap(redactedHint),
        withScope: (scope) async {
          scope.level = _sentryLevel(level);
          if (redactedHint != null) {
            await scope.setContexts(contextKey, redactedHint);
          }
        },
      );
    } on Object {
      // Nothing safe to do: logging the failure could recurse into here.
    }
  }

  Map<String, dynamic> _redactHint(Map<String, Object?> hint) =>
      // `!` is safe: Redactor maps a non-null map to a non-null map.
      Map<String, dynamic>.from(_redactor.redact(hint)! as Map);

  static SentryLevel _sentryLevel(ReportLevel level) => switch (level) {
    ReportLevel.warning => SentryLevel.warning,
    ReportLevel.error => SentryLevel.error,
  };
}
