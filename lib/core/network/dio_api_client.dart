import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/interceptors/error_interceptor.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:dio/dio.dart';

/// The [ApiClient] backed by a [Dio] built with `createApiDio`.
///
/// Successful responses go through [ApiResponseParser.parseSuccess]. Every
/// call ends with a final mapping step so that only [AppException]s escape,
/// even when an interceptor rejected in `onRequest` (which skips the error
/// interceptor) or something outside dio failed. There are no retries.
class DioApiClient implements ApiClient {
  /// Creates a [DioApiClient] over [_dio].
  DioApiClient(this._dio, this._parser);

  /// Uploads can take far longer to send than a JSON body.
  static const Duration uploadSendTimeout = Duration(seconds: 120);

  final Dio _dio;
  final ApiResponseParser _parser;

  @override
  Future<T> get<T>(
    String path, {
    required T Function(Object? json) parse,
    Map<String, Object?>? query,
    bool unwrap = true,
  }) => _send(
    'GET',
    path,
    query: query,
    parse: parse,
    unwrap: unwrap,
  );

  @override
  Future<T> post<T>(
    String path, {
    required T Function(Object? json) parse,
    Object? body,
    Map<String, Object?>? query,
    bool unwrap = true,
  }) => _send(
    'POST',
    path,
    body: body,
    query: query,
    parse: parse,
    unwrap: unwrap,
  );

  @override
  Future<T> put<T>(
    String path, {
    required T Function(Object? json) parse,
    Object? body,
    Map<String, Object?>? query,
    bool unwrap = true,
  }) => _send(
    'PUT',
    path,
    body: body,
    query: query,
    parse: parse,
    unwrap: unwrap,
  );

  @override
  Future<T> delete<T>(
    String path, {
    required T Function(Object? json) parse,
    Object? body,
    Map<String, Object?>? query,
    bool unwrap = true,
  }) => _send(
    'DELETE',
    path,
    body: body,
    query: query,
    parse: parse,
    unwrap: unwrap,
  );

  @override
  Future<T> upload<T>(
    String path, {
    required FormData data,
    required T Function(Object? json) parse,
    void Function(UploadProgress progress)? onProgress,
    CancelToken? cancelToken,
    bool unwrap = true,
  }) => _send(
    'POST',
    path,
    body: data,
    parse: parse,
    unwrap: unwrap,
    sendTimeout: uploadSendTimeout,
    cancelToken: cancelToken,
    onSendProgress: onProgress == null
        ? null
        : (sent, total) {
            // SC-006: once the user cancels, the progress bar must stop,
            // even if a chunk already in flight is still reported.
            if (cancelToken?.isCancelled ?? false) return;
            onProgress(UploadProgress(sent: sent, total: total));
          },
  );

  Future<T> _send<T>(
    String method,
    String path, {
    required T Function(Object? json) parse,
    required bool unwrap,
    Object? body,
    Map<String, Object?>? query,
    Duration? sendTimeout,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      // <String>, not <Object?>: dio forces ResponseType.json for any other
      // type argument, which would bypass the parser's own JSON decoding.
      final response = await _dio.request<String>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method, sendTimeout: sendTimeout),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
      return _parser.parseSuccess(response, parse, unwrap: unwrap);
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      // Failed-request reporting (US3)
      throw mapDioException(e, _parser);
    } on Object catch (e) {
      throw UnknownException(cause: e);
    }
  }
}
