import 'dart:typed_data';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:dio/dio.dart';

/// The one way features talk to the Abeer System API
/// (contracts/api-layer.md).
///
/// `path` is relative to `Env.apiBaseUrl`; use the `ApiEndpoints` constants.
/// `parse` receives the unwrapped `data` of the `{success, message, data}`
/// envelope, or the raw JSON when `unwrap` is `false` (FR-015a).
///
/// Every method returns the parsed `T` or throws an [AppException]; nothing
/// else is ever thrown. [FormData] and [CancelToken] are dio types, used only
/// by datasources: the domain never sees them.
abstract interface class ApiClient {
  /// Sends a `GET` to [path] with an optional [query].
  ///
  /// [extra] becomes the request's `RequestOptions.extra`: flags that
  /// interceptors read, such as the `RequestExtras` that limit what is
  /// logged (spec 008, research R8).
  Future<T> get<T>(
    String path, {
    required T Function(Object? json) parse,
    Map<String, Object?>? query,
    Map<String, Object?>? extra,
    bool unwrap = true,
  });

  /// Sends a `POST` to [path] with a JSON [body].
  ///
  /// [headers] are added to the request. The auth interceptor still owns
  /// `Authorization`: a stored token replaces a caller's value, and only
  /// with no stored token is the caller's value sent (sign-out relies on
  /// this, spec 003).
  ///
  /// [receiveTimeout] replaces the default 30 s wait for the reply. Only a
  /// call whose spec records why may pass one (CLAUDE.md §5); `null` keeps
  /// the default.
  ///
  /// [extra] is as for [get].
  Future<T> post<T>(
    String path, {
    required T Function(Object? json) parse,
    Object? body,
    Map<String, Object?>? query,
    Map<String, String>? headers,
    Map<String, Object?>? extra,
    Duration? receiveTimeout,
    bool unwrap = true,
  });

  /// Sends a `PUT` to [path] with a JSON [body].
  Future<T> put<T>(
    String path, {
    required T Function(Object? json) parse,
    Object? body,
    Map<String, Object?>? query,
    bool unwrap = true,
  });

  /// Sends a `DELETE` to [path].
  Future<T> delete<T>(
    String path, {
    required T Function(Object? json) parse,
    Object? body,
    Map<String, Object?>? query,
    bool unwrap = true,
  });

  /// Sends a `GET` to [path] and returns the raw response bytes.
  ///
  /// For file downloads: there is no `{success, message, data}` envelope and
  /// no JSON decoding, and only this request asks dio for bytes. Errors,
  /// including a 401, are mapped exactly as [get] maps them. The bytes are
  /// never logged, only their count.
  Future<Uint8List> getBytes(
    String path, {
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  });

  /// Sends [data] as a multipart `POST` to [path].
  ///
  /// [sendTimeout] replaces the default 120 s wait for the body to be sent,
  /// and [receiveTimeout] the default 30 s wait for the reply; `null` keeps
  /// each default. Only a call whose spec records why may pass one
  /// (CLAUDE.md §5).
  ///
  /// [onProgress] is called as bytes are sent, and never after [cancelToken]
  /// is cancelled. A cancel throws [RequestCancelledException], which
  /// repositories turn into `UploadCancelled` rather than a failure.
  Future<T> upload<T>(
    String path, {
    required FormData data,
    required T Function(Object? json) parse,
    void Function(UploadProgress progress)? onProgress,
    CancelToken? cancelToken,
    Duration? sendTimeout,
    Duration? receiveTimeout,
    bool unwrap = true,
  });
}
