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
