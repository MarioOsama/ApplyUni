import 'dart:convert';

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
import 'package:apply_uni_app/core/network/interceptors/auth_interceptor.dart';
import 'package:apply_uni_app/core/network/interceptors/connectivity_interceptor.dart';
import 'package:apply_uni_app/core/network/interceptors/error_interceptor.dart';
import 'package:apply_uni_app/core/network/interceptors/logging_interceptor.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';
import '../../helpers/mocks.dart';

/// A scripted response replaying a captured fixture byte-for-byte.
FakeResponse fakeFromFixture(String name, {int? statusCode}) {
  final data = fixture('core/$name.json');
  final body = data['body'];
  final headers = data['headers']! as Map<String, Object?>;
  return FakeResponse(
    statusCode: statusCode ?? data['status']! as int,
    headers: {
      for (final MapEntry(:key, :value) in headers.entries) key: ['$value'],
      ...FakeResponse.jsonHeaders,
    },
    body: body == null ? null : jsonEncode(body),
  );
}

Env testEnv({bool enableLogging = false}) => Env.fromMap({
  'FLAVOR': 'dev',
  'API_BASE_URL': 'https://api.example.com',
  'ENABLE_LOGGING': enableLogging,
}, expected: Flavor.dev);

Object? identity(Object? json) => json;

void main() {
  late MockConnectivityService connectivity;
  late MockSecureStorageService storage;
  late SessionExpiredNotifier sessionExpired;
  late FakeHttpClientAdapter adapter;
  late Dio dio;
  late ApiClient client;
  late List<void> emissions;

  setUp(() {
    connectivity = MockConnectivityService();
    storage = MockSecureStorageService();
    sessionExpired = SessionExpiredNotifier();
    adapter = FakeHttpClientAdapter();
    emissions = [];
    sessionExpired.stream.listen(emissions.add);
    when(
      connectivity.currentStatus,
    ).thenAnswer((_) async => ConnectivityStatus.online);
    when(storage.readToken).thenAnswer((_) async => 'token');

    dio = createApiDio(
      env: testEnv(),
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
      client.get(ApiEndpoints.applicationMine, parse: identity);

  test(
    '1. offline → NetworkException and nothing reaches the adapter',
    () async {
      when(
        connectivity.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.offline);
      adapter.enqueue(FakeResponse.json(const {'success': true, 'data': 1}));

      await expectLater(getMine(), throwsA(isA<NetworkException>()));
      expect(adapter.requests, isEmpty);
    },
  );

  group('2. timeouts → TimeoutException', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.sendTimeout,
    ]) {
      test(type.name, () async {
        adapter.enqueue(FakeResponse(throwType: type));

        await expectLater(
          getMine(),
          throwsA(
            isA<TimeoutException>().having((e) => e.cause, 'cause', type),
          ),
        );
      });
    }
  });

  test(
    '3. 401 on a private path → UnauthorizedException and one emission',
    () async {
      adapter.enqueue(fakeFromFixture('unauthorized_401_invalid_token'));

      await expectLater(getMine(), throwsA(isA<UnauthorizedException>()));
      await pumpEventQueue();

      expect(emissions, hasLength(1));
      expect(sessionExpired.isExpired, isTrue);
    },
  );

  test(
    '3b. prod 401 for an invalid token (with error_description) → '
    'UnauthorizedException and one emission',
    () async {
      adapter.enqueue(fakeFromFixture('prod_unauthorized_401_invalid_token'));

      await expectLater(getMine(), throwsA(isA<UnauthorizedException>()));
      await pumpEventQueue();

      expect(emissions, hasLength(1));
    },
  );

  test('4. three concurrent 401s → exactly one emission', () async {
    adapter.onPath(
      ApiEndpoints.applicationMine,
      const FakeResponse(statusCode: 401),
    );

    final results = await Future.wait([
      for (var i = 0; i < 3; i++)
        getMine().then<Object?>((_) => null, onError: (Object e) => e),
    ]);
    await pumpEventQueue();

    expect(results, everyElement(isA<UnauthorizedException>()));
    expect(adapter.requests, hasLength(3));
    expect(emissions, hasLength(1));
  });

  test(
    '5. 401 on /api/Auth/login → UnauthorizedException and no emission',
    () async {
      adapter.enqueue(fakeFromFixture('unauthorized_401_no_token'));

      await expectLater(
        client.post(
          ApiEndpoints.authLogin,
          body: const {'email': 'a@b.com', 'password': 'x'},
          parse: identity,
        ),
        throwsA(isA<UnauthorizedException>()),
      );
      await pumpEventQueue();

      expect(emissions, isEmpty);
      expect(sessionExpired.isExpired, isFalse);
    },
  );

  test('post headers reach the adapter next to the defaults', () async {
    adapter.enqueue(FakeResponse.json(const {'success': true, 'data': null}));

    await client.post(
      ApiEndpoints.applicationMine,
      body: const {'any': 'body'},
      headers: const {'X-Spec': '003'},
      parse: identity,
    );

    final sent = adapter.requests.single.headers;
    expect(sent['X-Spec'], '003');
    expect(sent['Authorization'], 'Bearer token');
  });

  group('post receiveTimeout (spec 004, network-changes §1)', () {
    test('a given value reaches the request options', () async {
      adapter.enqueue(FakeResponse.json(const {'success': true, 'data': true}));

      await client.post(
        ApiEndpoints.authForgotPassword,
        body: const {'email': 'student@example.com'},
        receiveTimeout: const Duration(seconds: 90),
        parse: identity,
      );

      final sent = adapter.requests.single;
      expect(sent.receiveTimeout, const Duration(seconds: 90));
      // Only the reply wait changes.
      expect(sent.connectTimeout, const Duration(seconds: 15));
      expect(sent.sendTimeout, const Duration(seconds: 30));
    });

    test('without one, the 30 s default is kept', () async {
      adapter.enqueue(FakeResponse.json(const {'success': true, 'data': true}));

      await client.post(
        ApiEndpoints.authVerifyOtp,
        body: const {'any': 'body'},
        parse: identity,
      );

      expect(
        adapter.requests.single.receiveTimeout,
        const Duration(seconds: 30),
      );
    });

    test('a timeout still throws TimeoutException', () async {
      adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );

      await expectLater(
        client.post(
          ApiEndpoints.authForgotPassword,
          body: const {'any': 'body'},
          receiveTimeout: const Duration(seconds: 90),
          parse: identity,
        ),
        throwsA(isA<TimeoutException>()),
      );
    });
  });

  test('6. 400 validation fixture → ValidationException', () async {
    adapter.enqueue(fakeFromFixture('validation_problem_missing_query'));

    await expectLater(
      client.get(ApiEndpoints.applicationMine, parse: identity),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.fieldErrors.keys,
          'fields',
          contains('sheetId'),
        ),
      ),
    );
  });

  test('7. 400 rejected fixture → ServerException(400, message)', () async {
    adapter.enqueue(fakeFromFixture('rejected_400_no_application'));

    await expectLater(
      getMine(),
      throwsA(
        isA<ServerException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having((e) => e.message, 'message', 'No application yet.'),
      ),
    );
  });

  test('8. 500 with an empty body → ServerException(500)', () async {
    adapter.enqueue(const FakeResponse(statusCode: 500));

    await expectLater(
      getMine(),
      throwsA(
        isA<ServerException>()
            .having((e) => e.statusCode, 'statusCode', 500)
            .having((e) => e.message, 'message', isNull),
      ),
    );
  });

  test('9. unparseable 200 → ParseException', () async {
    adapter.enqueue(const FakeResponse(body: '<html>proxy</html>'));

    await expectLater(getMine(), throwsA(isA<ParseException>()));
  });

  test('9b. a JSON content-type with a broken body → ParseException, so the '
      'parser, not dio, decodes JSON', () async {
    adapter.enqueue(
      const FakeResponse(
        body: '{"success": tr',
        headers: FakeResponse.jsonHeaders,
      ),
    );

    await expectLater(getMine(), throwsA(isA<ParseException>()));
    expect(adapter.requests.single.responseType, ResponseType.plain);
  });

  test('10. connectionError → NetworkException', () async {
    adapter.enqueue(
      const FakeResponse(throwType: DioExceptionType.connectionError),
    );

    await expectLater(
      getMine(),
      throwsA(
        isA<NetworkException>().having(
          (e) => e.cause,
          'cause',
          DioExceptionType.connectionError,
        ),
      ),
    );
  });

  group('11. success', () {
    test('the envelope is unwrapped and data reaches parse', () async {
      adapter.enqueue(fakeFromFixture('envelope_success_list'));

      final names = await client.get(
        ApiEndpoints.universities,
        query: const {'category': 'Government'},
        parse: (json) => [
          for (final item in json! as List<Object?>)
            (item! as Map<String, Object?>)['name'],
        ],
      );

      expect(names, ['IMU UNIVERSITY']);
      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.uri.queryParameters, {'category': 'Government'});
    });

    test('unwrap: false passes the raw JSON', () async {
      adapter.enqueue(FakeResponse.json(const {'raw': true}));

      final json = await client.get(
        ApiEndpoints.universities,
        parse: identity,
        unwrap: false,
      );

      expect(json, {'raw': true});
    });

    for (final (method, call)
        in <(String, Future<Object?> Function(ApiClient))>[
          (
            'POST',
            (c) => c.post(
              ApiEndpoints.contactUs,
              body: const {'message': 'hi'},
              parse: identity,
            ),
          ),
          (
            'PUT',
            (c) => c.put(
              ApiEndpoints.contactUs,
              body: const {'message': 'hi'},
              parse: identity,
            ),
          ),
          (
            'DELETE',
            (c) => c.delete(
              ApiEndpoints.wishlistProgram(1),
              query: const {'id': 7},
              parse: identity,
            ),
          ),
        ]) {
      test('$method sends the method, body and query', () async {
        adapter.enqueue(FakeResponse.json(const {'success': true, 'data': 1}));

        expect(await call(client), 1);
        final request = adapter.requests.single;
        expect(request.method, method);
        expect(request.headers['Authorization'], 'Bearer token');
      });
    }
  });

  group('getBytes', () {
    const fileText = '%PDF-1.7 not json {"success": true}';

    test('returns the raw bytes, with no envelope or JSON decoding', () async {
      adapter.enqueue(const FakeResponse(body: fileText));

      final bytes = await client.getBytes(
        ApiEndpoints.documentsFile(21),
        query: const {'type': 'Passport'},
      );

      expect(utf8.decode(bytes), fileText);
      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.responseType, ResponseType.bytes);
      expect(request.queryParameters, {'type': 'Passport'});
      expect(request.headers['Authorization'], 'Bearer token');
    });

    test('only the bytes request changes the response type', () async {
      adapter
        ..enqueue(const FakeResponse(body: fileText))
        ..enqueue(FakeResponse.json(const {'success': true, 'data': 1}));

      await client.getBytes(ApiEndpoints.documentsFile(21));
      await getMine();

      expect(adapter.requests[0].responseType, ResponseType.bytes);
      expect(adapter.requests[1].responseType, ResponseType.plain);
    });

    test('401 → UnauthorizedException and the session expires', () async {
      adapter.enqueue(const FakeResponse(statusCode: 401));

      await expectLater(
        client.getBytes(ApiEndpoints.documentsFile(21)),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(emissions, hasLength(1));
    });

    test('404 → ServerException(404)', () async {
      adapter.enqueue(const FakeResponse(statusCode: 404));

      await expectLater(
        client.getBytes(ApiEndpoints.documentsFile(21)),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 404),
        ),
      );
    });

    test('a byte error body is read like any error body', () async {
      adapter.enqueue(
        FakeResponse.json(
          const {'success': false, 'message': 'No file.'},
          statusCode: 400,
        ),
      );

      await expectLater(
        client.getBytes(ApiEndpoints.documentsFile(21)),
        throwsA(
          isA<ServerException>()
              .having((e) => e.statusCode, 'status', 400)
              .having((e) => e.message, 'message', 'No file.'),
        ),
      );
    });

    test('a connection error → NetworkException', () async {
      adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );

      await expectLater(
        client.getBytes(ApiEndpoints.documentsFile(21)),
        throwsA(isA<NetworkException>()),
      );
    });

    test('an already cancelled token → RequestCancelledException', () async {
      await expectLater(
        client.getBytes(
          ApiEndpoints.documentsFile(21),
          cancelToken: CancelToken()..cancel(),
        ),
        throwsA(isA<RequestCancelledException>()),
      );
      expect(adapter.requests, isEmpty);
    });
  });

  group('12. only AppException ever escapes', () {
    final cases = <String, FakeResponse? Function()>{
      'offline': () => null,
      'timeout': () =>
          const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      'bad certificate': () =>
          const FakeResponse(throwType: DioExceptionType.badCertificate),
      'unknown dio error': () =>
          const FakeResponse(throwType: DioExceptionType.unknown),
      '302': () => const FakeResponse(statusCode: 302),
      '403': () => const FakeResponse(statusCode: 403, body: 'Forbidden'),
      '503': () => const FakeResponse(statusCode: 503),
      'not JSON': () => const FakeResponse(body: '{'),
      'no wrapper': () => FakeResponse.json(const [1, 2]),
    };

    for (final MapEntry(key: name, value: script) in cases.entries) {
      test(name, () async {
        final response = script();
        if (response == null) {
          when(
            connectivity.currentStatus,
          ).thenAnswer((_) async => ConnectivityStatus.offline);
        } else {
          adapter.enqueue(response);
        }

        await expectLater(getMine(), throwsA(isA<AppException>()));
      });
    }

    test(
      'no scripted response (adapter StateError) → UnknownException',
      () async {
        await expectLater(
          getMine(),
          throwsA(
            isA<UnknownException>().having(
              (e) => e.cause,
              'cause',
              DioExceptionType.unknown,
            ),
          ),
        );
      },
    );

    test('a throwing parse → ParseException', () async {
      adapter.enqueue(FakeResponse.json(const {'success': true, 'data': 1}));

      await expectLater(
        client.get<int>(
          ApiEndpoints.universities,
          parse: (_) => throw const FormatException('bad DTO'),
        ),
        throwsA(isA<ParseException>()),
      );
    });
  });

  test('a connectivity check that throws lets the request through', () async {
    // The platform check is a hint, not a gate: if it breaks, the request
    // itself decides whether the network is reachable.
    when(connectivity.currentStatus).thenThrow(StateError('plugin'));
    adapter.enqueue(FakeResponse.json(const {'success': true, 'data': 1}));

    expect(await getMine(), 1);
    expect(adapter.requests, hasLength(1));
  });

  test('mapped exceptions never carry the DioException as cause', () async {
    adapter.enqueue(const FakeResponse(statusCode: 500, body: 'secret body'));

    final error = await getMine().then<Object?>(
      (_) => null,
      onError: (Object e) => e,
    );

    expect(error, isA<ServerException>());
    expect((error! as AppException).cause, isNot(isA<DioException>()));
  });

  group('13. BaseOptions and interceptors', () {
    test('apiBaseOptions applies the base URL and the timeouts', () {
      final options = apiBaseOptions(testEnv());

      expect(options.baseUrl, 'https://api.example.com');
      expect(options.connectTimeout, const Duration(seconds: 15));
      expect(options.receiveTimeout, const Duration(seconds: 30));
      expect(options.sendTimeout, const Duration(seconds: 30));
      expect(options.contentType, Headers.jsonContentType);
      expect(options.responseType, ResponseType.plain);
    });

    test('createApiDio uses them', () async {
      adapter.enqueue(FakeResponse.json(const {'success': true, 'data': 1}));
      await getMine();

      final request = adapter.requests.single;
      expect(
        request.uri.toString(),
        'https://api.example.com/api/Application/mine',
      );
      expect(request.connectTimeout, const Duration(seconds: 15));
      expect(request.receiveTimeout, const Duration(seconds: 30));
      expect(request.sendTimeout, const Duration(seconds: 30));
      expect(request.responseType, ResponseType.plain);
    });

    // dio always keeps its own ImplyContentTypeInterceptor first (it isn't
    // exported, so it can't be named here); everything after it is ours.
    List<Type> ownInterceptors(Dio dio) {
      final all = [for (final i in dio.interceptors) i.runtimeType];
      expect(all.first.toString(), 'ImplyContentTypeInterceptor');
      return all.sublist(1);
    }

    Dio build({required bool enableLogging, required bool isDebug}) =>
        createApiDio(
          env: testEnv(enableLogging: enableLogging),
          connectivity: connectivity,
          secureStorage: storage,
          sessionExpired: sessionExpired,
          parser: const ApiResponseParser(),
          logger: MockAppLogger(),
          redactor: const Redactor(),
          isDebug: isDebug,
        );

    test('with logging on: Connectivity → Auth → Logging → Error', () {
      expect(ownInterceptors(build(enableLogging: true, isDebug: true)), [
        ConnectivityInterceptor,
        AuthInterceptor,
        LoggingInterceptor,
        ErrorInterceptor,
      ]);
    });

    test('with logging off, or outside debug: no LoggingInterceptor', () {
      const withoutLogging = [
        ConnectivityInterceptor,
        AuthInterceptor,
        ErrorInterceptor,
      ];
      expect(
        ownInterceptors(build(enableLogging: false, isDebug: true)),
        withoutLogging,
      );
      expect(
        ownInterceptors(build(enableLogging: true, isDebug: false)),
        withoutLogging,
      );
    });
  });

  test('14. no automatic retry: a 500 hits the adapter once', () async {
    adapter.onPath(
      ApiEndpoints.applicationMine,
      const FakeResponse(statusCode: 500),
    );

    await expectLater(getMine(), throwsA(isA<ServerException>()));
    await pumpEventQueue();

    expect(adapter.requests, hasLength(1));
  });

  group('mapDioException', () {
    const parser = ApiResponseParser();
    final options = RequestOptions(path: '/x');

    test('keeps an AppException already set as the error', () {
      const network = NetworkException();
      expect(
        mapDioException(
          DioException(requestOptions: options, error: network),
          parser,
        ),
        same(network),
      );
    });

    test('maps cancel to RequestCancelledException', () {
      expect(
        mapDioException(
          DioException(requestOptions: options, type: DioExceptionType.cancel),
          parser,
        ),
        isA<RequestCancelledException>(),
      );
    });

    test('maps a badResponse through the parser', () {
      expect(
        mapDioException(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response<Object?>(
              requestOptions: options,
              statusCode: 404,
              data: '',
            ),
          ),
          parser,
        ),
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 404),
      );
    });
  });
}
