import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';

/// Builds the crash-report hint for a failed request (research R9).
///
/// The hint holds exactly:
/// - `method`: the HTTP [method], upper-cased.
/// - `path`: [path] relative to the base URL, followed by every query key
///   with its value replaced by [Redactor.placeholder], unencoded
///   (`/api/Data/files?sheetId=[REDACTED]`). Keys written into [path] come
///   first, then those of [query]. Query values are never needed to
///   diagnose a failure, so none is kept.
/// - `status`: the HTTP status, **only** for a [ServerException]; the key is
///   absent for every other exception.
/// - `exception`: the name of [exception]'s class, e.g. `ServerException`.
///   Not `type`: Sentry reserves that key inside a context and overwrites it.
///
/// It never holds headers, bodies, the server's message, field errors or the
/// exception's cause: they carry the token and personal data (CLAUDE.md §7).
/// The inputs are plain values rather than dio's `RequestOptions`, so the
/// hint can't read headers or bodies at all, and callers outside the data
/// layer (the prod-debug "Send test error" button) don't depend on dio.
Map<String, Object?> buildRequestReportHint({
  required String method,
  required String path,
  required AppException exception,
  required Redactor redactor,
  Map<String, Object?>? query,
}) {
  return {
    'method': method.toUpperCase(),
    'path': redactor.redactText(_redactedPath(path, query ?? const {})),
    if (exception case ServerException(:final statusCode)) 'status': statusCode,
    'exception': _typeName(exception),
  };
}

String _redactedPath(String requestPath, Map<String, Object?> queryParameters) {
  var raw = requestPath;
  final fragment = raw.indexOf('#');
  if (fragment >= 0) raw = raw.substring(0, fragment);

  final queryStart = raw.indexOf('?');
  var path = queryStart >= 0 ? raw.substring(0, queryStart) : raw;
  final query = queryStart >= 0 ? raw.substring(queryStart + 1) : '';

  // A caller may pass a full URL; the host is not useful, only the endpoint.
  final uri = Uri.tryParse(path);
  if (uri != null && uri.hasScheme) path = uri.path;

  // Keys are kept as written (not decoded), so a malformed escape in a key
  // cannot make building the hint throw.
  final keys = <String>{
    for (final pair in query.split('&'))
      if (pair.isNotEmpty) pair.split('=').first,
    ...queryParameters.keys,
  };
  if (keys.isEmpty) return path;
  return '$path?${keys.map((k) => '$k=${Redactor.placeholder}').join('&')}';
}

// An exhaustive switch rather than `runtimeType.toString()`, which an
// obfuscated release build would mangle.
String _typeName(AppException exception) => switch (exception) {
  NetworkException() => 'NetworkException',
  TimeoutException() => 'TimeoutException',
  UnauthorizedException() => 'UnauthorizedException',
  ServerException() => 'ServerException',
  ValidationException() => 'ValidationException',
  CacheException() => 'CacheException',
  ParseException() => 'ParseException',
  UnknownException() => 'UnknownException',
  RequestCancelledException() => 'RequestCancelledException',
};
