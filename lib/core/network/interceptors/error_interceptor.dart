import 'dart:convert';
import 'dart:io';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:dio/dio.dart';

/// Maps a [DioException] to the matching [AppException] (research R3).
///
/// - An [AppException] already set as `error` (e.g. by the connectivity
///   interceptor) is returned as is.
/// - `badResponse` goes through [ApiResponseParser.exceptionFromResponse].
/// - Timeouts (connect, send, receive, transform) → [TimeoutException].
/// - `connectionError` → [NetworkException].
/// - `cancel` → [RequestCancelledException].
/// - `unknown` whose `error` is a [SocketException] or an [HttpException]
///   → [NetworkException]. dio's IO adapter reports a connection that drops
///   while it writes the body or reads the reply (broken pipe, reset,
///   "Connection closed while receiving data") as `unknown`, not as
///   `connectionError`; to the student it is a lost connection all the same.
///   Other `error`s (a [FileSystemException] reading an upload, a
///   [FormatException]) are not network problems and stay below.
/// - `badCertificate` and any other `unknown` → [UnknownException].
///
/// Only the [DioExceptionType] is kept as `cause`. The exception itself, its
/// response and its request options hold the token and the bodies, which
/// must never reach logs or crash reports (CLAUDE.md §7).
AppException mapDioException(DioException e, ApiResponseParser parser) {
  final error = e.error;
  if (error is AppException) return error;

  return switch (e.type) {
    DioExceptionType.badResponse => parser.exceptionFromResponse(_asText(e)),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => TimeoutException(cause: e.type),
    DioExceptionType.connectionError => NetworkException(cause: e.type),
    DioExceptionType.cancel => RequestCancelledException(cause: e.type),
    DioExceptionType.unknown
        when error is SocketException || error is HttpException =>
      NetworkException(cause: e.type),
    DioExceptionType.badCertificate ||
    DioExceptionType.unknown => UnknownException(cause: e.type),
  };
}

/// The error response of [e] with a byte body decoded to text.
///
/// A download asks dio for bytes, so its error body arrives as bytes too;
/// decoding it here lets the parser map it exactly as it maps any other
/// error. Malformed UTF-8 is tolerated: the body is only read for a message.
Response<Object?>? _asText(DioException e) {
  final response = e.response;
  final data = response?.data;
  if (response == null ||
      e.requestOptions.responseType != ResponseType.bytes ||
      data is! List<int>) {
    return response;
  }
  return Response<Object?>(
    requestOptions: response.requestOptions,
    statusCode: response.statusCode,
    statusMessage: response.statusMessage,
    headers: response.headers,
    data: utf8.decode(data, allowMalformed: true),
  );
}

/// Turns every failed request into a [DioException] whose `error` is an
/// [AppException], and signals an expired session.
///
/// The last interceptor, so earlier ones (logging) still see the raw error.
/// A 401 from a non-public path calls [SessionExpiredNotifier.notifyExpired]
/// only when the request carried the session that is stored now
/// (contracts/network-changes.md §1). A request sent with no token (a
/// guest), with an older token (a late reply after signing in again) or
/// after sign-out is not this session's expiry. A 401 from a public path is
/// a wrong credential, not an expiry.
///
/// The sent token is compared in memory only: it is never logged and never
/// kept in the exception.
class ErrorInterceptor extends Interceptor {
  /// Creates an [ErrorInterceptor].
  ErrorInterceptor({
    required ApiResponseParser parser,
    required SessionExpiredNotifier sessionExpired,
    required SecureStorageService secureStorage,
  }) : _parser = parser,
       _sessionExpired = sessionExpired,
       _secureStorage = secureStorage;

  final ApiResponseParser _parser;
  final SessionExpiredNotifier _sessionExpired;
  final SecureStorageService _secureStorage;

  static const String _bearerPrefix = 'Bearer ';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final mapped = mapDioException(err, _parser);
    if (mapped is UnauthorizedException &&
        !ApiEndpoints.isPublic(err.requestOptions.path) &&
        await _carriedStoredToken(err.requestOptions)) {
      _sessionExpired.notifyExpired();
    }
    handler.reject(err.copyWith(error: mapped));
  }

  /// Whether [options] sent the token stored now. A storage error counts
  /// as no: a doubtful 401 must not sign the student out.
  Future<bool> _carriedStoredToken(RequestOptions options) async {
    final sent = _sentToken(options);
    if (sent == null) return false;
    try {
      return sent == await _secureStorage.readToken();
    } on Object {
      return false;
    }
  }

  /// The bearer token [options] sent, read in any header casing.
  static String? _sentToken(RequestOptions options) {
    for (final MapEntry(:key, :value) in options.headers.entries) {
      if (key.toLowerCase() == 'authorization' &&
          value is String &&
          value.startsWith(_bearerPrefix)) {
        final token = value.substring(_bearerPrefix.length);
        return token.isEmpty ? null : token;
      }
    }
    return null;
  }
}
