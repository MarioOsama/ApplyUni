import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/dio_api_client.dart';
import 'package:apply_uni_app/core/network/dio_factory.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/mocks.dart';

/// The real API stack (interceptors, parser, client) over a scripted
/// [FakeHttpClientAdapter]: no real network.
///
/// Storage holds no token, as before a sign-in or after a sign-out. Call
/// [dispose] in `tearDown`.
class AuthApiHarness {
  /// Builds the stack.
  AuthApiHarness() {
    when(
      connectivity.currentStatus,
    ).thenAnswer((_) async => ConnectivityStatus.online);
    when(secureStorage.readToken).thenAnswer((_) async => null);
    final dio = createApiDio(
      env: Env.fromMap(const {
        'FLAVOR': 'dev',
        'API_BASE_URL': 'https://api.example.com',
        'ENABLE_LOGGING': false,
      }, expected: Flavor.dev),
      connectivity: connectivity,
      secureStorage: secureStorage,
      sessionExpired: sessionExpired,
      parser: const ApiResponseParser(),
      logger: MockAppLogger(),
      redactor: const Redactor(),
    )..httpClientAdapter = adapter;
    client = DioApiClient(
      dio,
      const ApiResponseParser(),
      reporter: const NoopErrorReporter(),
    );
  }

  /// The scripted server.
  final FakeHttpClientAdapter adapter = FakeHttpClientAdapter();

  /// The connectivity the stack checks; online.
  final MockConnectivityService connectivity = MockConnectivityService();

  /// The storage the auth interceptor reads the token from; empty.
  final MockSecureStorageService secureStorage = MockSecureStorageService();

  /// The session-expired latch of the stack.
  final SessionExpiredNotifier sessionExpired = SessionExpiredNotifier();

  /// The client to build data sources on.
  late final ApiClient client;

  /// Closes the latch's stream.
  Future<void> dispose() => sessionExpired.dispose();
}
