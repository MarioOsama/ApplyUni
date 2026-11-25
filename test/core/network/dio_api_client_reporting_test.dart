import 'dart:async' hide TimeoutException;
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/dio_api_client.dart';
import 'package:apply_uni_app/core/network/dio_factory.dart';
import 'package:apply_uni_app/core/network/request_report_hint.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';
import '../../helpers/mocks.dart';

// A distinctive, JWT-shaped token so a leak is unmistakable.
const _token =
    'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJzdHVkZW50In0.c2lnbmF0dXJlLXZhbHVl';
const _secretBody = 'secret body for student@example.com';

/// A scripted response replaying a captured fixture byte-for-byte.
FakeResponse _fromFixture(String name) {
  final data = fixture('core/$name.json');
  return FakeResponse(
    statusCode: data['status']! as int,
    headers: FakeResponse.jsonHeaders,
    body: jsonEncode(data['body']),
  );
}

Object? _identity(Object? json) => json;

/// A [FakeHttpClientAdapter] that can fail like dio's IO adapter does when
/// the socket drops mid-request: with the raw `dart:io` error, which dio
/// wraps as `DioExceptionType.unknown`.
class _DroppingAdapter extends FakeHttpClientAdapter {
  /// Thrown by the next `fetch`, when set.
  Object? dropWith;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    final error = dropWith;
    if (error == null) return super.fetch(options, requestStream, cancelFuture);
    requests.add(options);
    return Future.error(error);
  }
}

void main() {
  late MockConnectivityService connectivity;
  late MockSecureStorageService storage;
  late MockErrorReporter reporter;
  late SessionExpiredNotifier sessionExpired;
  late _DroppingAdapter adapter;
  late DioApiClient client;

  setUpAll(() => registerFallbackValue(ReportLevel.warning));

  When<Future<void>> stubReporter() => when(
    () => reporter.report(
      any(),
      any(),
      level: any(named: 'level'),
      hint: any(named: 'hint'),
    ),
  );

  setUp(() {
    connectivity = MockConnectivityService();
    storage = MockSecureStorageService();
    reporter = MockErrorReporter();
    sessionExpired = SessionExpiredNotifier();
    adapter = _DroppingAdapter();
    when(
      connectivity.currentStatus,
    ).thenAnswer((_) async => ConnectivityStatus.online);
    when(storage.readToken).thenAnswer((_) async => _token);
    stubReporter().thenAnswer((_) async {});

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
    client = DioApiClient(dio, const ApiResponseParser(), reporter: reporter);
  });

  tearDown(() => sessionExpired.dispose());

  Future<Object?> getFiles() => client.get(
    ApiEndpoints.applicationMine,
    query: const {'sheetId': 123},
    parse: _identity,
  );

  /// Runs [call], expecting it to fail, and returns what it threw.
  Future<Object> failureOf(Future<Object?> Function() call) async {
    try {
      await call();
    } on Object catch (e) {
      return e;
    }
    fail('expected the call to throw');
  }

  /// The single report made so far, as `(error, level, hint)`.
  (Object, ReportLevel, Map<String, Object?>) singleReport() {
    final captured = verify(
      () => reporter.report(
        captureAny(),
        any(),
        level: captureAny(named: 'level'),
        hint: captureAny(named: 'hint'),
      ),
    ).captured;
    expect(captured, hasLength(3), reason: 'exactly one report');
    return (
      captured[0] as Object,
      captured[1] as ReportLevel,
      captured[2] as Map<String, Object?>,
    );
  }

  void expectNoLeak(Object error, Map<String, Object?> hint) {
    final texts = [jsonEncode(hint), error.toString()];
    for (final text in texts) {
      for (final secret in [
        _token,
        'Bearer',
        '123',
        'secret body',
        'student@example.com',
        'No application yet.',
        'The sheetId field is required.',
      ]) {
        expect(text, isNot(contains(secret)));
      }
    }
  }

  test('a 500 on GET /api/Application/mine?sheetId=123 → exactly one error '
      'report with a scrubbed hint', () async {
    adapter.enqueue(const FakeResponse(statusCode: 500, body: _secretBody));

    final thrown = await failureOf(getFiles);

    expect(
      thrown,
      isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500),
    );
    final (error, level, hint) = singleReport();
    expect(error, same(thrown));
    expect(level, ReportLevel.error);
    expect(hint, {
      'method': 'GET',
      'path': '/api/Application/mine?sheetId=[REDACTED]',
      'status': 500,
      'exception': 'ServerException',
    });
    expectNoLeak(error, hint);
  });

  test('a 500 on a POST with a body and no query → the bare path, and the '
      'body stays out', () async {
    adapter.enqueue(const FakeResponse(statusCode: 500, body: _secretBody));

    final thrown = await failureOf(
      () => client.post(
        ApiEndpoints.contactUs,
        body: const {'email': 'student@example.com', 'message': _secretBody},
        parse: _identity,
      ),
    );

    final (error, level, hint) = singleReport();
    expect(error, same(thrown));
    expect(level, ReportLevel.error);
    expect(hint, {
      'method': 'POST',
      'path': '/api/ContactUs/PostContactUs',
      'status': 500,
      'exception': 'ServerException',
    });
    expectNoLeak(error, hint);
  });

  group('error level', () {
    test('ParseException (unparseable 200)', () async {
      adapter.enqueue(const FakeResponse(body: '<html>proxy</html>'));

      final thrown = await failureOf(getFiles);

      expect(thrown, isA<ParseException>());
      final (error, level, hint) = singleReport();
      expect(error, same(thrown));
      expect(level, ReportLevel.error);
      expect(hint, {
        'method': 'GET',
        'path': '/api/Application/mine?sheetId=[REDACTED]',
        'exception': 'ParseException',
      });
      expectNoLeak(error, hint);
    });

    test('UnknownException (bad certificate)', () async {
      adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.badCertificate),
      );

      final thrown = await failureOf(getFiles);

      expect(thrown, isA<UnknownException>());
      final (error, level, hint) = singleReport();
      expect(error, same(thrown));
      expect(level, ReportLevel.error);
      expect(hint['exception'], 'UnknownException');
      expect(hint.containsKey('status'), isFalse);
      expectNoLeak(error, hint);
    });
  });

  group('warning level', () {
    final cases = <String, (void Function(), String)>{
      'offline': (
        () => when(
          connectivity.currentStatus,
        ).thenAnswer((_) async => ConnectivityStatus.offline),
        'NetworkException',
      ),
      'timeout': (
        () => adapter.enqueue(
          const FakeResponse(throwType: DioExceptionType.receiveTimeout),
        ),
        'TimeoutException',
      ),
      '401': (
        () => adapter.enqueue(_fromFixture('unauthorized_401_invalid_token')),
        'UnauthorizedException',
      ),
      'validation (fixture)': (
        () => adapter.enqueue(_fromFixture('validation_problem_missing_query')),
        'ValidationException',
      ),
      '400 rejection (fixture)': (
        () => adapter.enqueue(_fromFixture('rejected_400_no_application')),
        'ServerException',
      ),
    };

    for (final MapEntry(key: name, value: (script, type)) in cases.entries) {
      test(name, () async {
        script();

        final thrown = await failureOf(getFiles);

        expect(thrown.runtimeType.toString(), type);
        final (error, level, hint) = singleReport();
        expect(error, same(thrown));
        expect(level, ReportLevel.warning);
        expect(hint['method'], 'GET');
        expect(hint['path'], '/api/Application/mine?sheetId=[REDACTED]');
        expect(hint['exception'], type);
        expectNoLeak(error, hint);
      });
    }

    test('a 400 rejection carries its status', () async {
      adapter.enqueue(_fromFixture('rejected_400_no_application'));

      await failureOf(getFiles);

      expect(singleReport().$3['status'], 400);
    });
  });

  test(
    'a socket dropped mid-request → a NetworkException, reported at '
    'warning level like offline and timeouts (expected, not an error)',
    () async {
      adapter.dropWith = const SocketException('Broken pipe');

      final thrown = await failureOf(getFiles);

      expect(
        thrown,
        isA<NetworkException>().having(
          (e) => e.cause,
          'cause',
          DioExceptionType.unknown,
        ),
      );
      final (error, level, hint) = singleReport();
      expect(error, same(thrown));
      expect(level, ReportLevel.warning);
      expect(hint['exception'], 'NetworkException');
      expectNoLeak(error, hint);
    },
  );

  test('an HttpException mid-reply → the same, a warning', () async {
    adapter.dropWith = const HttpException(
      'Connection closed while receiving data',
    );

    final thrown = await failureOf(getFiles);

    expect(thrown, isA<NetworkException>());
    expect(singleReport().$2, ReportLevel.warning);
  });

  test('another error under unknown (a FormatException) stays an '
      'UnknownException, reported as an error', () async {
    adapter.dropWith = const FormatException('bad');

    final thrown = await failureOf(getFiles);

    expect(thrown, isA<UnknownException>());
    expect(singleReport().$2, ReportLevel.error);
  });

  test('a cancelled upload → no report', () async {
    final form = FormData()
      ..files.add(
        MapEntry(
          'File',
          MultipartFile.fromBytes(Uint8List(16), filename: 'passport.pdf'),
        ),
      );

    final thrown = await failureOf(
      () => client.upload(
        ApiEndpoints.documentsUpload,
        data: form,
        parse: _identity,
        cancelToken: CancelToken()..cancel(),
      ),
    );

    expect(thrown, isA<RequestCancelledException>());
    verifyNever(
      () => reporter.report(
        any(),
        any(),
        level: any(named: 'level'),
        hint: any(named: 'hint'),
      ),
    );
  });

  test('a success → no report', () async {
    adapter.enqueue(FakeResponse.json(const {'success': true, 'data': 1}));

    expect(await getFiles(), 1);
    verifyNever(
      () => reporter.report(
        any(),
        any(),
        level: any(named: 'level'),
        hint: any(named: 'hint'),
      ),
    );
  });

  group('reporting never changes what the caller gets', () {
    final reporters = <String, void Function()>{
      'a reporter that throws synchronously': () =>
          stubReporter().thenThrow(StateError('reporter broke')),
      'a reporter whose future fails': () => stubReporter().thenAnswer(
        (_) => Future<void>.error(StateError('reporter broke')),
      ),
      'a reporter that never completes': () =>
          stubReporter().thenAnswer((_) => Completer<void>().future),
    };

    for (final MapEntry(key: name, value: arrange) in reporters.entries) {
      test(name, () async {
        arrange();
        adapter.enqueue(const FakeResponse(statusCode: 503));

        final thrown = await failureOf(getFiles);
        // Lets a failed report future surface, if it were left unhandled.
        await pumpEventQueue();

        expect(
          thrown,
          isA<ServerException>().having((e) => e.statusCode, 'statusCode', 503),
        );
        expect(singleReport().$1, same(thrown));
      });
    }
  });

  group('buildRequestReportHint', () {
    const redactor = Redactor();

    test('no query → the bare path, and no status for non-server '
        'exceptions', () {
      expect(
        buildRequestReportHint(
          method: 'GET',
          path: ApiEndpoints.applicationMine,
          exception: const NetworkException(),
          redactor: redactor,
        ),
        {
          'method': 'GET',
          'path': '/api/Application/mine',
          'exception': 'NetworkException',
        },
      );
    });

    test('the method is upper-cased', () {
      expect(
        buildRequestReportHint(
          method: 'post',
          path: '/x',
          exception: const TimeoutException(),
          redactor: redactor,
        )['method'],
        'POST',
      );
    });

    test('a query written into the path is redacted too, merged in order '
        'with the query map', () {
      final hint = buildRequestReportHint(
        method: 'GET',
        path: '/api/Application/mine?sheetId=123&email=a@b.com',
        query: {'page': 2, 'sheetId': 123},
        exception: const ServerException(404, 'student@example.com not found'),
        redactor: redactor,
      );

      expect(hint, {
        'method': 'GET',
        'path':
            '/api/Application/mine?sheetId=[REDACTED]&email=[REDACTED]'
            '&page=[REDACTED]',
        'status': 404,
        'exception': 'ServerException',
      });
      expectNoLeak(const ServerException(404, null), hint);
      expect(jsonEncode(hint), isNot(contains('a@b.com')));
    });

    test('an absolute URL keeps only its path', () {
      expect(
        buildRequestReportHint(
          method: 'GET',
          path: 'https://api.example.com/api/x?token=abc',
          exception: const UnknownException(),
          redactor: redactor,
        )['path'],
        '/api/x?token=[REDACTED]',
      );
    });

    test('never includes messages, field errors, trace ids or causes', () {
      // Headers and bodies can't reach the hint at all: it takes only the
      // method, path and query.
      final hint = buildRequestReportHint(
        method: 'POST',
        path: ApiEndpoints.applicationMine,
        exception: const ValidationException(
          {
            'email': ['student@example.com is taken'],
          },
          'trace-1',
          cause: _secretBody,
        ),
        redactor: redactor,
      );

      expect(hint.keys, unorderedEquals(['method', 'path', 'exception']));
      final text = jsonEncode(hint);
      for (final secret in [_token, 'Bearer', 'secret', 'student', 'trace']) {
        expect(text, isNot(contains(secret)));
      }
    });

    test('names every exception type', () {
      const all = <AppException>[
        NetworkException(),
        TimeoutException(),
        UnauthorizedException(),
        ServerException(500, null),
        ValidationException({}, null),
        CacheException(),
        ParseException(),
        UnknownException(),
        RequestCancelledException(),
      ];
      expect(
        [
          for (final e in all)
            buildRequestReportHint(
              method: 'GET',
              path: '/',
              exception: e,
              redactor: redactor,
            )['exception'],
        ],
        [
          'NetworkException',
          'TimeoutException',
          'UnauthorizedException',
          'ServerException',
          'ValidationException',
          'CacheException',
          'ParseException',
          'UnknownException',
          'RequestCancelledException',
        ],
      );
    });
  });
}
