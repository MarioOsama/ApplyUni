import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/interceptors/auth_interceptor.dart';
import 'package:apply_uni_app/core/network/interceptors/connectivity_interceptor.dart';
import 'package:apply_uni_app/core/network/interceptors/error_interceptor.dart';
import 'package:apply_uni_app/core/network/interceptors/logging_interceptor.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// The [BaseOptions] of the API [Dio] for [env] (contracts/api-layer.md).
///
/// `ResponseType.plain` hands bodies over as text, so [ApiResponseParser]
/// owns JSON decoding and an unparseable body becomes a `ParseException`
/// instead of a dio error.
BaseOptions apiBaseOptions(Env env) => BaseOptions(
  baseUrl: env.apiBaseUrl.toString(),
  connectTimeout: const Duration(seconds: 15),
  receiveTimeout: const Duration(seconds: 30),
  sendTimeout: const Duration(seconds: 30),
  contentType: Headers.jsonContentType,
  responseType: ResponseType.plain,
);

/// Builds the [Dio] the app talks to the API with.
///
/// Interceptors run in this order: connectivity → auth → logging (only when
/// [LoggingInterceptor.shouldAttach], with [isDebug] injectable for tests)
/// → error. The same function is used by DI and by tests, so tests exercise
/// the real wiring.
Dio createApiDio({
  required Env env,
  required ConnectivityService connectivity,
  required SecureStorageService secureStorage,
  required SessionExpiredNotifier sessionExpired,
  required ApiResponseParser parser,
  required AppLogger logger,
  required Redactor redactor,
  bool isDebug = kDebugMode,
}) {
  return Dio(apiBaseOptions(env))
    ..interceptors.addAll([
      ConnectivityInterceptor(connectivity),
      AuthInterceptor(secureStorage),
      if (LoggingInterceptor.shouldAttach(
        enableLogging: env.enableLogging,
        isDebug: isDebug,
      ))
        LoggingInterceptor(logger: logger, redactor: redactor),
      ErrorInterceptor(
        parser: parser,
        sessionExpired: sessionExpired,
        secureStorage: secureStorage,
      ),
    ]);
}
