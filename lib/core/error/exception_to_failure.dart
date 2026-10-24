import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';

/// Converts a data-layer [AppException] into the [Failure] a repository
/// returns.
///
/// This is the single mapping every repository uses, so error handling stays
/// consistent across features.
///
/// Throws an [ArgumentError] for a [RequestCancelledException]: a
/// cancellation is a normal outcome (`UploadCancelled`), and the caller must
/// handle it before mapping.
Failure mapExceptionToFailure(AppException e) {
  return switch (e) {
    NetworkException() => const Failure.network(),
    TimeoutException() => const Failure.timeout(),
    UnauthorizedException() => const Failure.unauthorized(),
    ServerException(:final statusCode, :final message) => Failure.server(
      statusCode: statusCode,
      message: message,
    ),
    ValidationException(:final fieldErrors, :final traceId) =>
      Failure.validation(fieldErrors: fieldErrors, traceId: traceId),
    CacheException() => const Failure.cache(),
    ParseException() || UnknownException() => const Failure.unknown(),
    RequestCancelledException() => throw ArgumentError.value(
      e,
      'e',
      'A cancelled request is not a failure; handle it before mapping',
    ),
  };
}
