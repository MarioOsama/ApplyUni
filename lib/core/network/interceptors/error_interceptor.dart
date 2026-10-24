import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:dio/dio.dart';

/// Maps a [DioException] to the matching [AppException] (research R3).
///
/// - An [AppException] already set as `error` (e.g. by the connectivity
///   interceptor) is returned as is.
/// - `badResponse` goes through [ApiResponseParser.exceptionFromResponse].
/// - Timeouts (connect, send, receive, transform) → [TimeoutException].
/// - `connectionError` → [NetworkException].
/// - `cancel` → [RequestCancelledException].
/// - `badCertificate` and `unknown` → [UnknownException].
///
/// Only the [DioExceptionType] is kept as `cause`. The exception itself, its
/// response and its request options hold the token and the bodies, which
/// must never reach logs or crash reports (CLAUDE.md §7).
AppException mapDioException(DioException e, ApiResponseParser parser) {
  final error = e.error;
  if (error is AppException) return error;

  return switch (e.type) {
    DioExceptionType.badResponse => parser.exceptionFromResponse(e.response),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => TimeoutException(cause: e.type),
    DioExceptionType.connectionError => NetworkException(cause: e.type),
    DioExceptionType.cancel => RequestCancelledException(cause: e.type),
    DioExceptionType.badCertificate ||
    DioExceptionType.unknown => UnknownException(cause: e.type),
  };
}

/// Turns every failed request into a [DioException] whose `error` is an
/// [AppException], and signals an expired session.
///
/// The last interceptor, so earlier ones (logging) still see the raw error.
/// A 401 from a non-public path calls [SessionExpiredNotifier.notifyExpired];
/// a 401 from a public path is a wrong credential, not an expiry.
class ErrorInterceptor extends Interceptor {
  /// Creates an [ErrorInterceptor].
  ErrorInterceptor({
    required ApiResponseParser parser,
    required SessionExpiredNotifier sessionExpired,
  }) : _parser = parser,
       _sessionExpired = sessionExpired;

  final ApiResponseParser _parser;
  final SessionExpiredNotifier _sessionExpired;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final mapped = mapDioException(err, _parser);
    if (mapped is UnauthorizedException &&
        !ApiEndpoints.isPublic(err.requestOptions.path)) {
      _sessionExpired.notifyExpired();
    }
    handler.reject(err.copyWith(error: mapped));
  }
}
