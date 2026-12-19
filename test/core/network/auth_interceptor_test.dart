import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/dio_factory.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/mocks.dart';

const _token = 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.c2lnbmF0dXJl';

/// The values of every `Authorization` header, whatever its casing.
List<Object?> authorizationValues(RequestOptions options) => [
  for (final MapEntry(:key, :value) in options.headers.entries)
    if (key.toLowerCase() == 'authorization') value,
];

void main() {
  late MockSecureStorageService storage;
  late MockConnectivityService connectivity;
  late SessionExpiredNotifier sessionExpired;
  late FakeHttpClientAdapter adapter;
  late Dio dio;

  setUp(() {
    storage = MockSecureStorageService();
    connectivity = MockConnectivityService();
    sessionExpired = SessionExpiredNotifier();
    adapter = FakeHttpClientAdapter();
    when(
      connectivity.currentStatus,
    ).thenAnswer((_) async => ConnectivityStatus.online);
    when(storage.readToken).thenAnswer((_) async => _token);

    dio = createApiDio(
      env: Env.fromMap(const {
        'FLAVOR': 'dev',
        'API_BASE_URL': 'https://api.example.com',
      }, expected: Flavor.dev),
      connectivity: connectivity,
      secureStorage: storage,
      sessionExpired: sessionExpired,
      parser: const ApiResponseParser(),
      logger: MockAppLogger(),
      redactor: const Redactor(),
    )..httpClientAdapter = adapter;
    adapter.enqueue(FakeResponse.json(const {'success': true, 'data': null}));
  });

  tearDown(() => sessionExpired.dispose());

  test('a stored token on a private path is sent as a Bearer header', () async {
    await dio.get<Object?>(ApiEndpoints.applicationMine);

    expect(authorizationValues(adapter.requests.single), ['Bearer $_token']);
  });

  test('a Bearer header replaces a caller header in another casing', () async {
    await dio.get<Object?>(
      ApiEndpoints.applicationMine,
      options: Options(headers: {'authorization': 'Bearer stale'}),
    );

    expect(authorizationValues(adapter.requests.single), ['Bearer $_token']);
  });

  group('public paths never carry the token', () {
    final paths = [
      ...ApiEndpoints.publicEndpoints,
      '/api/auth/LOGIN',
      '/API/AUTH/CREATE',
      '/api/Auth/Verify-Otp',
    ];

    for (final path in paths) {
      test(path, () async {
        await dio.post<Object?>(
          path,
          data: const {'any': 'body'},
          options: Options(
            headers: {
              'Authorization': 'Bearer caller',
              'authorization': 'Bearer lower',
            },
          ),
        );

        expect(authorizationValues(adapter.requests.single), isEmpty);
        verifyNever(storage.readToken);
      });
    }
  });

  test('no stored token means no header and no crash', () async {
    when(storage.readToken).thenAnswer((_) async => null);

    await dio.get<Object?>(ApiEndpoints.applicationMine);

    expect(authorizationValues(adapter.requests.single), isEmpty);
  });

  test('with no stored token, a caller Authorization header is kept', () async {
    // Sign-out (spec 003) clears storage first, then sends the old token
    // itself on Auth/logout, which is not a public path.
    when(storage.readToken).thenAnswer((_) async => null);

    await dio.post<Object?>(
      ApiEndpoints.authLogout,
      data: '',
      options: Options(headers: {'Authorization': 'Bearer old'}),
    );

    expect(authorizationValues(adapter.requests.single), ['Bearer old']);
  });

  test(
    'with a stored token, it replaces a caller Authorization header',
    () async {
      await dio.post<Object?>(
        ApiEndpoints.authLogout,
        data: '',
        options: Options(headers: {'Authorization': 'Bearer old'}),
      );

      expect(authorizationValues(adapter.requests.single), ['Bearer $_token']);
    },
  );

  test('an empty stored token means no header', () async {
    when(storage.readToken).thenAnswer((_) async => '');

    await dio.get<Object?>(ApiEndpoints.applicationMine);

    expect(authorizationValues(adapter.requests.single), isEmpty);
  });

  test('a token read that throws means no header, and the request is still '
      'sent', () async {
    when(storage.readToken).thenThrow(StateError('keystore broken'));

    await dio.get<Object?>(ApiEndpoints.applicationMine);

    expect(adapter.requests, hasLength(1));
    expect(authorizationValues(adapter.requests.single), isEmpty);
  });

  test('a token read that fails asynchronously means no header', () async {
    when(
      storage.readToken,
    ).thenAnswer((_) => Future<String?>.error(StateError('keystore broken')));

    await dio.get<Object?>(ApiEndpoints.applicationMine);

    expect(authorizationValues(adapter.requests.single), isEmpty);
  });
}
