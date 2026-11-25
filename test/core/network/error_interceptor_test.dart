import 'dart:io';

import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/dio_api_client.dart';
import 'package:apply_uni_app/core/network/dio_factory.dart';
import 'package:apply_uni_app/core/network/interceptors/error_interceptor.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_fixtures.dart';
import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/mocks.dart';

const _stored = 'stored.token.sig';

Object? _identity(Object? json) => json;

/// The ErrorInterceptor's expiry signal, through the real interceptor chain
/// (contracts/network-changes.md §1, one test per row).
void main() {
  late MockSecureStorageService storage;
  late SessionExpiredNotifier sessionExpired;
  late FakeHttpClientAdapter adapter;
  late ApiClient client;
  late List<void> emissions;

  /// What secure storage answers, in turn: the first read is the auth
  /// interceptor's (the token sent), the later ones the error interceptor's.
  void tokenReads(List<String?> answers) {
    var call = 0;
    when(storage.readToken).thenAnswer(
      (_) async => answers[call < answers.length ? call++ : answers.length - 1],
    );
  }

  setUp(() {
    final connectivity = MockConnectivityService();
    storage = MockSecureStorageService();
    sessionExpired = SessionExpiredNotifier();
    adapter = FakeHttpClientAdapter();
    emissions = [];
    sessionExpired.stream.listen(emissions.add);
    when(
      connectivity.currentStatus,
    ).thenAnswer((_) async => ConnectivityStatus.online);
    tokenReads([_stored]);

    final dio = createApiDio(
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
    client = DioApiClient(
      dio,
      const ApiResponseParser(),
      reporter: const NoopErrorReporter(),
    );
  });

  tearDown(() => sessionExpired.dispose());

  Future<Object?> getMine() =>
      client.get(ApiEndpoints.applicationMine, parse: _identity);

  Future<void> expect401(Future<Object?> request) async {
    await expectLater(request, throwsA(isA<UnauthorizedException>()));
    await pumpEventQueue();
  }

  test('a 401 for the stored token signals the expiry', () async {
    adapter.enqueue(const FakeResponse(statusCode: 401));
    await expect401(getMine());
    expect(emissions, hasLength(1));
  });

  test('✎ a 401 with no token sent (a guest) signals nothing', () async {
    tokenReads([null]);
    adapter.enqueue(const FakeResponse(statusCode: 401));
    await expect401(getMine());
    expect(adapter.requests.single.headers, isNot(contains('Authorization')));
    expect(emissions, isEmpty);
  });

  test('✎ a 401 for an older token (a late reply after signing in again) '
      'signals nothing', () async {
    tokenReads(['old.token.sig', _stored]);
    adapter.enqueue(const FakeResponse(statusCode: 401));
    await expect401(getMine());
    expect(emissions, isEmpty);
  });

  test('✎ a 401 that arrives after sign-out (storage empty) signals '
      'nothing', () async {
    tokenReads([_stored, null]);
    adapter.enqueue(const FakeResponse(statusCode: 401));
    await expect401(getMine());
    expect(emissions, isEmpty);
  });

  test('a storage error while comparing means no signal', () async {
    var call = 0;
    when(storage.readToken).thenAnswer((_) async {
      if (call++ == 0) return _stored;
      throw PlatformException(code: 'unreadable');
    });
    adapter.enqueue(const FakeResponse(statusCode: 401));
    await expect401(getMine());
    expect(emissions, isEmpty);
  });

  test('a 401 from a public path signals nothing', () async {
    adapter.enqueue(const FakeResponse(statusCode: 401));
    await expect401(
      client.post(ApiEndpoints.authLogin, body: const {}, parse: _identity),
    );
    expect(emissions, isEmpty);
  });

  test('a 400 for wrong credentials on login signals nothing', () async {
    adapter.enqueue(
      FakeResponse.json(const {
        'success': false,
        'message': 'Invalid email or password.',
        'data': null,
      }, statusCode: 400),
    );
    await expectLater(
      client.post(ApiEndpoints.authLogin, body: const {}, parse: _identity),
      throwsA(isA<ServerException>()),
    );
    await pumpEventQueue();
    expect(emissions, isEmpty);
  });

  test('5 parallel 401s → one expiry event (SC-003)', () async {
    adapter.onPath(
      ApiEndpoints.applicationMine,
      const FakeResponse(statusCode: 401),
    );
    final results = await Future.wait([
      for (var i = 0; i < 5; i++)
        getMine().then<Object?>((_) => null, onError: (Object e) => e),
    ]);
    await pumpEventQueue();

    expect(results, everyElement(isA<UnauthorizedException>()));
    expect(emissions, hasLength(1));
  });

  test('a 401 is not resent (FR-021), and the token stays out of the '
      'exception', () async {
    adapter.enqueue(const FakeResponse(statusCode: 401));
    final error = await getMine().then<Object?>(
      (_) => null,
      onError: (Object e) => e,
    );
    await pumpEventQueue();

    expect(adapter.requests, hasLength(1));
    expect(error, isA<UnauthorizedException>());
    expect('$error', isNot(contains(_stored)));
  });

  group('spec 004 replies, pinned with the fixtures (network-changes §2)', () {
    Future<Object?> changePassword() => client.post(
      ApiEndpoints.authChangePassword,
      body: const {
        'currentPassword': 'x',
        'newPassword': 'y',
        'confirmPassword': 'y',
      },
      parse: _identity,
    );

    test('a wrong current password (400) is a ServerException and never an '
        'expiry (FR-031)', () async {
      adapter.enqueue(authFakeResponse('change_wrong_current_400'));

      await expectLater(
        changePassword(),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 400),
        ),
      );
      await pumpEventQueue();

      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer $_stored',
      );
      expect(emissions, isEmpty);
      expect(sessionExpired.isExpired, isFalse);
    });

    test(
      'a 401 for the stored token signals the expiry once (FR-026)',
      () async {
        adapter.enqueue(authFakeResponse('change_no_token_401'));

        await expect401(changePassword());

        expect(
          adapter.requests.single.headers['Authorization'],
          'Bearer $_stored',
        );
        expect(emissions, hasLength(1));
      },
    );

    for (final path in [
      ApiEndpoints.authForgotPassword,
      ApiEndpoints.authVerifyOtp,
      ApiEndpoints.authResetPassword,
    ]) {
      group(path, () {
        test('a 400 signals nothing', () async {
          adapter.enqueue(authFakeResponse('verify_invalid_code_400'));

          await expectLater(
            client.post(path, body: const {}, parse: _identity),
            throwsA(isA<ServerException>()),
          );
          await pumpEventQueue();

          expect(emissions, isEmpty);
        });

        test('a 401 signals nothing (public endpoint)', () async {
          adapter.enqueue(const FakeResponse(statusCode: 401));

          await expect401(client.post(path, body: const {}, parse: _identity));

          expect(adapter.requests.single.headers['Authorization'], isNull);
          expect(emissions, isEmpty);
        });
      });
    }
  });

  group('catalogue endpoints (spec 005, catalogue-api §1)', () {
    for (final path in [
      ApiEndpoints.departments,
      ApiEndpoints.programs,
      ApiEndpoints.program(1),
    ]) {
      group(path, () {
        test('a guest (no stored token): a 401 never signals expiry', () async {
          tokenReads([null]);
          adapter.enqueue(const FakeResponse(statusCode: 401));
          await expect401(client.get(path, parse: _identity));
          expect(
            adapter.requests.single.headers,
            isNot(contains('Authorization')),
          );
          expect(emissions, isEmpty);
        });

        test(
          'a signed-in student (token sent): a 401 signals expiry',
          () async {
            adapter.enqueue(const FakeResponse(statusCode: 401));
            await expect401(client.get(path, parse: _identity));
            expect(
              adapter.requests.single.headers['Authorization'],
              'Bearer $_stored',
            );
            expect(emissions, hasLength(1));
          },
        );
      });
    }
  });

  group('mapDioException, a dropped connection (spec 007 device finding)', () {
    const parser = ApiResponseParser();
    final options = RequestOptions(path: '/x');

    AppException mapUnknown(Object error) => mapDioException(
      DioException(
        requestOptions: options,
        error: error,
        message: 'secret message with student@example.com',
      ),
      parser,
    );

    test('unknown + SocketException (broken pipe, reset) → '
        'NetworkException, keeping only the type as cause', () {
      final mapped = mapUnknown(const SocketException('Broken pipe'));

      expect(
        mapped,
        isA<NetworkException>().having(
          (e) => e.cause,
          'cause',
          DioExceptionType.unknown,
        ),
      );
    });

    test('unknown + HttpException (connection closed while receiving) → '
        'NetworkException', () {
      final mapped = mapUnknown(
        const HttpException('Connection closed while receiving data'),
      );

      expect(
        mapped,
        isA<NetworkException>().having(
          (e) => e.cause,
          'cause',
          DioExceptionType.unknown,
        ),
      );
    });

    test('unknown + a non-network error → UnknownException', () {
      for (final error in <Object>[
        const FormatException('bad'),
        const FileSystemException('cannot read', '/tmp/a.pdf'),
        StateError('x'),
      ]) {
        expect(mapUnknown(error), isA<UnknownException>(), reason: '$error');
      }
    });

    test('a SocketException under badCertificate stays UnknownException', () {
      expect(
        mapDioException(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badCertificate,
            error: const SocketException('x'),
          ),
          parser,
        ),
        isA<UnknownException>(),
      );
    });
  });
}
