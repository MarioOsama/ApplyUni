import 'dart:typed_data';

import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/interceptors/error_interceptor.dart';
import 'package:apply_uni_app/core/network/request_report_hint.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:dio/dio.dart';

/// The [ApiClient] backed by a [Dio] built with `createApiDio`.
///
/// Successful responses go through [ApiResponseParser.parseSuccess]. Every
/// call ends with a final mapping step so that only [AppException]s escape,
/// even when an interceptor rejected in `onRequest` (which skips the error
/// interceptor) or something outside dio failed. There are no retries.
///
/// That same step reports every failed request to the [ErrorReporter], with
/// a hint from [buildRequestReportHint] (research R9). Cancellations are not
/// failures and are not reported.
class DioApiClient implements ApiClient {
  /// Creates a [DioApiClient] over [_dio].
  ///
  /// [redactor] scrubs the reported request path.
  DioApiClient(
    this._dio,
    this._parser, {
    required ErrorReporter reporter,
    Redactor redactor = const Redactor(),
  }) : _reporter = reporter,
       _redactor = redactor;

  /// Uploads can take far longer to send than a JSON body.
  static const Duration uploadSendTimeout = Duration(seconds: 120);

  final Dio _dio;
  final ApiResponseParser _parser;
  final ErrorReporter _reporter;
  final Redactor _redactor;

  @override
  Future<T> get<T>(
    String path, {
    required T Function(Object? json) parse,
    Map<String, Object?>? query,
    Map<String, Object?>? extra,
    bool unwrap = true,
  }) => _send(
    'GET',
    path,
    query: query,
    extra: extra,
    parse: parse,
    unwrap: unwrap,
  );

  @override
  Future<T> post<T>(
    String path, {
    required T Function(Object? json) parse,
    Object? body,
    Map<String, Object?>? query,
    Map<String, String>? headers,
    Map<String, Object?>? extra,
    Duration? receiveTimeout,
    bool unwrap = true,
  }) => _send(
    'POST',
    path,
    body: body,
    query: query,
    headers: headers,
    extra: extra,
    parse: parse,
    unwrap: unwrap,
    receiveTimeout: receiveTimeout,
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
  Future<Uint8List> getBytes(
    String path, {
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  }) => _guarded('GET', path, query, () async {
    final response = await _dio.request<List<int>>(
      path,
      queryParameters: query,
      // Bytes for this request only: the default is plain text for the
      // parser, which would corrupt a binary body.
      options: Options(method: 'GET', responseType: ResponseType.bytes),
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data == null) return Uint8List(0);
    return data is Uint8List ? data : Uint8List.fromList(data);
  });

  @override
  Future<T> upload<T>(
    String path, {
    required FormData data,
    required T Function(Object? json) parse,
    void Function(UploadProgress progress)? onProgress,
    CancelToken? cancelToken,
    Duration? sendTimeout,
    Duration? receiveTimeout,
    bool unwrap = true,
  }) => _send(
    'POST',
    path,
    body: data,
    parse: parse,
    unwrap: unwrap,
    sendTimeout: sendTimeout ?? uploadSendTimeout,
    receiveTimeout: receiveTimeout,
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
    Map<String, String>? headers,
    Map<String, Object?>? extra,
    Duration? sendTimeout,
    Duration? receiveTimeout,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    return _guarded(method, path, query, () async {
      // <String>, not <Object?>: dio forces ResponseType.json for any other
      // type argument, which would bypass the parser's own JSON decoding.
      final response = await _dio.request<String>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          sendTimeout: sendTimeout,
          receiveTimeout: receiveTimeout,
          headers: headers,
          extra: extra,
        ),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
      return _parser.parseSuccess(response, parse, unwrap: unwrap);
    });
  }

  /// Runs [call], mapping and reporting every failure so that only an
  /// [AppException] escapes. Shared by [_send] and [getBytes], so a download
  /// fails exactly as a JSON call does.
  Future<T> _guarded<T>(
    String method,
    String path,
    Map<String, Object?>? query,
    Future<T> Function() call,
  ) async {
    try {
      return await call();
    } on AppException catch (e, st) {
      _report(e, st, method, path, query);
      Error.throwWithStackTrace(e, st);
    } on DioException catch (e, st) {
      final mapped = mapDioException(e, _parser);
      _report(mapped, st, method, path, query);
      throw mapped;
    } on Object catch (e, st) {
      final mapped = UnknownException(cause: e);
      _report(mapped, st, method, path, query);
      throw mapped;
    }
  }

  /// Sends [exception] to crash reporting, fire-and-forget.
  ///
  /// The hint is built from the caller's own method, path and query, so the
  /// [RequestOptions] dio filled in (headers with the token, the body) are
  /// never in reach. Reporting must not change or delay what the caller
  /// gets, so it is not awaited and any failure, sync or async, is dropped.
  void _report(
    AppException exception,
    StackTrace stackTrace,
    String method,
    String path,
    Map<String, Object?>? query,
  ) {
    if (exception is RequestCancelledException) return;
    try {
      _reporter
          .report(
            exception,
            stackTrace,
            level: _levelFor(exception),
            hint: buildRequestReportHint(
              method: method,
              path: path,
              query: query,
              exception: exception,
              redactor: _redactor,
            ),
          )
          .ignore();
    } on Object {
      // A broken reporter must never replace the request's own failure.
    }
  }

  /// Server faults and bugs on our side are errors; everything else
  /// (offline, timeout, 401, validation, other 4xx) is an expected outcome.
  static ReportLevel _levelFor(AppException exception) => switch (exception) {
    ServerException(statusCode: >= 500) ||
    ParseException() ||
    UnknownException() => ReportLevel.error,
    _ => ReportLevel.warning,
  };
}
