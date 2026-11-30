import 'dart:convert';
import 'dart:typed_data';

import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Logs requests and responses for debugging, with personal data redacted
/// (FR-016).
///
/// Only attached when [shouldAttach] says so: debug builds with
/// `ENABLE_LOGGING` on. Everything goes through [AppLogger.debug] after this
/// interceptor's own redaction:
///
/// - the URL with every query value replaced ([Redactor.redactUri]);
/// - headers and JSON bodies through [Redactor.redact], so the token and
///   sensitive fields are `[REDACTED]`;
/// - [FormData] only as `<multipart: N fields, M files>`, never its field
///   values, file names or contents;
/// - downloaded files only as `<bytes: N>`, never their content, and their
///   reply's headers without `content-disposition`, which carries the file's
///   name (spec 007 FR-030);
/// - errors as their type and status only, never the message or body.
class LoggingInterceptor extends Interceptor {
  /// Creates a [LoggingInterceptor].
  LoggingInterceptor({required AppLogger logger, required Redactor redactor})
    : _logger = logger,
      _redactor = redactor;

  /// Whether the interceptor should be added: only when logging is enabled
  /// for the flavor **and** this is a debug build.
  static bool shouldAttach({
    required bool enableLogging,
    bool isDebug = kDebugMode,
  }) => enableLogging && isDebug;

  /// Longest body kept in a log line; long lists are noise, not signal.
  static const int maxBodyLength = 2000;

  static const String _startKey = 'logging_interceptor_start';

  final AppLogger _logger;
  final Redactor _redactor;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    final lines = [
      '--> ${options.method} ${_url(options)}',
      'headers: ${_encode(_redactor.redact(options.headers))}',
      if (options.data != null) 'body: ${_body(options.data)}',
    ];
    _logger.debug(lines.join('\n'));
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    final status = response.statusCode;
    final lines = [
      '<-- $status ${options.method} ${_url(options)} (${_elapsed(options)})',
      if (_isDownload(response)) 'headers: ${_downloadHeaders(response)}',
      if (response.data != null) 'body: ${_responseBody(response)}',
    ];
    _logger.debug(lines.join('\n'));
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    // Never err.message or the body: both can embed personal data.
    _logger.debug(
      '<-- ERROR ${err.type.name} ${err.response?.statusCode ?? '-'} '
      '${options.method} ${_url(options)} (${_elapsed(options)})',
    );
    handler.next(err);
  }

  bool _isDownload(Response<dynamic> response) =>
      response.requestOptions.responseType == ResponseType.bytes;

  /// A download's reply headers, with the one that names the file dropped
  /// (the name is the student's personal data); the rest are redacted like
  /// any header.
  String _downloadHeaders(Response<dynamic> response) {
    final kept = {
      for (final MapEntry(:key, :value) in response.headers.map.entries)
        if (key.toLowerCase() != 'content-disposition') key: value,
    };
    return _encode(_redactor.redact(kept));
  }

  /// A downloaded file is only ever counted: its bytes can be a passport.
  String _responseBody(Response<dynamic> response) {
    final data = response.data;
    if (response.requestOptions.responseType == ResponseType.bytes &&
        data is List<int>) {
      return '<bytes: ${data.length}>';
    }
    return _body(data);
  }

  String _url(RequestOptions options) =>
      _redactor.redactUri(options.uri).toString();

  String _elapsed(RequestOptions options) {
    final start = options.extra[_startKey];
    if (start is! DateTime) return '? ms';
    return '${DateTime.now().difference(start).inMilliseconds} ms';
  }

  /// A redacted, truncated rendering of a request or response body.
  ///
  /// Redaction runs before truncation, so a cut can't split a token or an
  /// email out of reach of the text patterns.
  String _body(Object? data) {
    final rendered = switch (data) {
      FormData() => '${_redactor.redact(data)}',
      TypedData() => '<bytes: ${data.lengthInBytes}>',
      Stream<Object?>() => '<stream>',
      Map<Object?, Object?>() || List<Object?>() => _encode(
        _redactor.redact(data),
      ),
      final String text => _text(text),
      _ => '<${data.runtimeType}>',
    };
    if (rendered.length <= maxBodyLength) return rendered;
    return '${rendered.substring(0, maxBodyLength)}… '
        '(truncated, ${rendered.length} chars)';
  }

  /// A JSON text is decoded so key-based redaction applies; anything else
  /// only gets the free-text patterns.
  String _text(String text) {
    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      return _redactor.redactText(text);
    }
    return _encode(_redactor.redact(decoded));
  }

  String _encode(Object? value) => jsonEncode(
    value,
    toEncodable: (Object? nonJson) => _redactor.redactText('$nonJson'),
  );
}
