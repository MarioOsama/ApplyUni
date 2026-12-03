/// Keys of `RequestOptions.extra` that a datasource sets to change how
/// `LoggingInterceptor` prints a call (spec 008, research R8).
///
/// They exist for personal content that key-based redaction can't catch: a
/// bare JSON string with no key, or a list of notification texts.
abstract final class RequestExtras {
  /// Set to `false` on a request whose body must never be logged, not even
  /// redacted; the log line shows `<hidden>` instead.
  ///
  /// Used by `Auth/logout`, whose body is the phone's push address as a bare
  /// JSON string, so no key tells the redactor to mask it.
  static const String logBody = 'logBody';

  /// Set to [logResponseCount] on a request whose reply must be logged only
  /// as a summary: `<n items>` for a list, the status alone otherwise.
  static const String logResponse = 'logResponse';

  /// The [logResponse] value that summarises a reply as its item count.
  static const String logResponseCount = 'count';
}
