/// Typed exceptions thrown by datasources and the API client.
///
/// Repositories catch them and turn them into `Failure`s with
/// `mapExceptionToFailure`; they never reach the presentation layer.
///
/// `toString()` never includes server messages or field-error values: they
/// may contain personal data or raw server text and must not end up in logs.
library;

/// Base type of every exception the data layer throws on purpose.
sealed class AppException implements Exception {
  const AppException({this.cause});

  /// The original error (e.g. a `DioException`), kept for diagnostics.
  final Object? cause;
}

/// The device is offline or the connection dropped.
final class NetworkException extends AppException {
  /// Creates a [NetworkException].
  const NetworkException({super.cause});

  @override
  String toString() => 'NetworkException';
}

/// A connect, receive or send timeout expired.
///
/// Shares its name with `dart:async`'s `TimeoutException`; files that import
/// both must hide the `dart:async` one.
final class TimeoutException extends AppException {
  /// Creates a [TimeoutException].
  const TimeoutException({super.cause});

  @override
  String toString() => 'TimeoutException';
}

/// The server answered 401: the session is no longer valid.
final class UnauthorizedException extends AppException {
  /// Creates an [UnauthorizedException].
  const UnauthorizedException({super.cause});

  @override
  String toString() => 'UnauthorizedException';
}

/// The server rejected the request with an error status.
final class ServerException extends AppException {
  /// Creates a [ServerException].
  const ServerException(this.statusCode, this.message, {super.cause});

  /// The HTTP status code.
  final int statusCode;

  /// The server's message, if any. Never shown to users or logged.
  final String? message;

  @override
  String toString() => 'ServerException(statusCode: $statusCode)';
}

/// The server rejected the request because some fields are invalid.
final class ValidationException extends AppException {
  /// Creates a [ValidationException].
  const ValidationException(this.fieldErrors, this.traceId, {super.cause});

  /// Server messages keyed by field name, as the server spells it.
  final Map<String, List<String>> fieldErrors;

  /// Server trace id, for diagnostics only.
  final String? traceId;

  @override
  String toString() =>
      'ValidationException(fields: ${fieldErrors.keys.toList()})';
}

/// Reading or writing local storage failed.
final class CacheException extends AppException {
  /// Creates a [CacheException].
  const CacheException({super.cause});

  @override
  String toString() => 'CacheException';
}

/// A response body could not be parsed into the expected shape.
final class ParseException extends AppException {
  /// Creates a [ParseException].
  const ParseException({super.cause});

  @override
  String toString() => 'ParseException';
}

/// An error that fits no other category.
final class UnknownException extends AppException {
  /// Creates an [UnknownException].
  const UnknownException({super.cause});

  @override
  String toString() => 'UnknownException';
}

/// The caller cancelled the request (e.g. an upload).
///
/// A cancellation is a normal outcome, not an error, so it is never mapped
/// to a `Failure`.
final class RequestCancelledException extends AppException {
  /// Creates a [RequestCancelledException].
  const RequestCancelledException({super.cause});

  @override
  String toString() => 'RequestCancelledException';
}
