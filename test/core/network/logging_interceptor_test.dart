import 'dart:convert';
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
import 'package:apply_uni_app/core/network/interceptors/logging_interceptor.dart';
import 'package:apply_uni_app/core/network/request_extras.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/mocks.dart';

const _jwt =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.'
    'eyJzdWIiOiI0MiIsImVtYWlsIjoic3R1ZGVudEBleGFtcGxlLmNvbSJ9.'
    'c2lnbmF0dXJlLXNpZ25hdHVyZQ';
const _email = 'student@example.com';
const _password = 'Hunter2-Secret!';
const _otp = '482913';
const _disposition =
    "attachment; filename=Jane Roe passport; filename*=UTF-8''Jane%20Roe";

Object? identity(Object? json) => json;

void main() {
  late MockAppLogger logger;
  late MockConnectivityService connectivity;
  late MockSecureStorageService storage;
  late SessionExpiredNotifier sessionExpired;
  late FakeHttpClientAdapter adapter;

  setUp(() {
    logger = MockAppLogger();
    connectivity = MockConnectivityService();
    storage = MockSecureStorageService();
    sessionExpired = SessionExpiredNotifier();
    adapter = FakeHttpClientAdapter();
    when(
      connectivity.currentStatus,
    ).thenAnswer((_) async => ConnectivityStatus.online);
    when(storage.readToken).thenAnswer((_) async => _jwt);
  });

  tearDown(() => sessionExpired.dispose());

  DioApiClient client({bool enableLogging = true, bool isDebug = true}) {
    final dio = createApiDio(
      env: Env.fromMap({
        'FLAVOR': 'dev',
        'API_BASE_URL': 'https://api.example.com',
        'ENABLE_LOGGING': enableLogging,
      }, expected: Flavor.dev),
      connectivity: connectivity,
      secureStorage: storage,
      sessionExpired: sessionExpired,
      parser: const ApiResponseParser(),
      logger: logger,
      redactor: const Redactor(),
      isDebug: isDebug,
    )..httpClientAdapter = adapter;
    return DioApiClient(
      dio,
      const ApiResponseParser(),
      reporter: const NoopErrorReporter(),
    );
  }

  /// Everything the interceptor passed to `AppLogger.debug`, joined.
  ///
  /// `AppLogger` is mocked, so this is the interceptor's own output, before
  /// `AppLogger` applies its text redaction.
  String logged() => verify(
    () => logger.debug(captureAny()),
  ).captured.cast<String>().join('\n');

  test('the token, and email, password and otp in a JSON body, are logged '
      'only as [REDACTED]', () async {
    adapter.enqueue(
      FakeResponse.json(const {
        'success': true,
        'message': '',
        'data': {'token': _jwt, 'email': _email, 'status': 3},
      }),
    );

    await client().post(
      ApiEndpoints.authChangePassword,
      body: const {
        'email': _email,
        'password': _password,
        'otp': _otp,
        'deviceType': 'android',
      },
      parse: identity,
    );

    final text = logged();
    expect(text, isNot(contains(_jwt)));
    expect(text, isNot(contains(_email)));
    expect(text, isNot(contains(_password)));
    expect(text, isNot(contains(_otp)));
    expect(text, contains('[REDACTED]'));
    // Still useful for debugging: method, path, status, duration and the
    // non-sensitive fields.
    expect(text, contains('POST'));
    expect(text, contains(ApiEndpoints.authChangePassword));
    expect(text, contains('200'));
    expect(text, contains('ms'));
    expect(text, contains('android'));
    expect(text, contains('"status":3'));
  });

  test('a JSON body sent as a string is decoded and redacted', () async {
    adapter.enqueue(FakeResponse.json(const {'success': true, 'data': null}));

    await client().post(
      ApiEndpoints.contactUs,
      body: jsonEncode({'email': _email, 'message': 'hello'}),
      parse: identity,
    );

    final text = logged();
    expect(text, isNot(contains(_email)));
    // `message` is masked as a key since spec 009 (R19): it carries a
    // contact message.
    expect(text, isNot(contains('hello')));
  });

  test('a non-JSON text body is redacted as free text', () async {
    adapter.enqueue(const FakeResponse(body: 'contact $_email or $_jwt'));

    await expectLater(
      client().post(
        ApiEndpoints.contactUs,
        body: 'write to $_email',
        parse: identity,
      ),
      throwsA(isA<ParseException>()),
    );

    final text = logged();
    expect(text, isNot(contains(_email)));
    expect(text, isNot(contains(_jwt)));
    expect(text, contains('write to [REDACTED]'));
  });

  test('a query value is redacted', () async {
    adapter.enqueue(
      FakeResponse.json(const {'success': true, 'data': <Object?>[]}),
    );

    await client().get(
      ApiEndpoints.applicationMine,
      query: const {'sheetId': 123},
      parse: identity,
    );

    final text = logged();
    expect(text, isNot(contains('sheetId=123')));
    expect(
      text,
      anyOf(contains('sheetId=%5BREDACTED%5D'), contains('sheetId=[REDACTED]')),
    );
  });

  test('a FormData upload is logged only as a summary', () async {
    adapter.enqueue(FakeResponse.json(const {'success': true, 'data': null}));

    await client().upload(
      ApiEndpoints.documentsUpload,
      data: FormData.fromMap({
        'Name': 'Passport of Jane Roe',
        'CreatedDate': '2026-10-23',
        'SheetId': '77',
        'File': MultipartFile.fromBytes(
          Uint8List.fromList(utf8.encode('%PDF-1.7 secret contents')),
          filename: 'jane_roe_passport.pdf',
        ),
      }),
      parse: identity,
    );

    final text = logged();
    expect(text, contains('<multipart: 3 fields, 1 files>'));
    expect(text, isNot(contains('Jane Roe')));
    expect(text, isNot(contains('2026-10-23')));
    expect(text, isNot(contains('jane_roe_passport')));
    expect(text, isNot(contains('secret contents')));
    expect(text, isNot(contains(_jwt)));
  });

  test(
    'a document upload is logged without its type, name or content',
    () async {
      adapter.enqueue(
        FakeResponse.json(const {
          'success': true,
          'data': {'fileName': 'jane_roe_passport.pdf', 'driveId': 'drv-9981'},
        }),
      );

      await client().upload(
        ApiEndpoints.documentsUpload,
        data: FormData.fromMap({
          'Type': 'Passport',
          'File': MultipartFile.fromBytes(
            Uint8List.fromList(utf8.encode('%PDF-1.7 passport contents')),
            filename: 'jane_roe_passport.pdf',
          ),
        }),
        parse: identity,
      );

      final text = logged();
      expect(text, contains('<multipart: 1 fields, 1 files>'));
      expect(text, isNot(contains('passport contents')));
      expect(text, isNot(contains('jane_roe')));
      expect(text, isNot(contains('drv-9981')));
    },
  );

  test('a downloaded file is logged only as <bytes: N>', () async {
    const content = '%PDF-1.7 secret passport of Jane Roe';
    adapter.enqueue(const FakeResponse(body: content));

    final bytes = await client().getBytes(
      ApiEndpoints.documentsFile(21),
      query: const {'type': 'Passport'},
    );

    expect(bytes, hasLength(content.length));
    final text = logged();
    expect(text, contains('<bytes: ${content.length}>'));
    expect(text, isNot(contains('secret')));
    expect(text, isNot(contains('Jane Roe')));
    expect(text, isNot(contains('%PDF')));
    // The query value is still redacted.
    expect(text, isNot(contains('type=Passport')));
  });

  test('a download reply logs its headers without content-disposition, '
      'the file name and the bytes', () async {
    adapter.enqueue(
      FakeResponse(
        headers: const {
          Headers.contentTypeHeader: ['application/pdf'],
          'content-disposition': [_disposition],
        },
        bodyBytes: Uint8List.fromList(utf8.encode('%PDF-1.7 secret')),
      ),
    );

    await client().getBytes(ApiEndpoints.documentsFile(21));

    final text = logged();
    expect(text, contains('application/pdf'));
    expect(text.toLowerCase(), isNot(contains('content-disposition')));
    expect(text, isNot(contains('Jane')));
    expect(text, isNot(contains('Roe')));
    expect(text, isNot(contains('filename')));
    expect(text, contains('<bytes: 15>'));
    expect(text, isNot(contains('secret')));
  });

  test('a document delete is logged with its path and no body', () async {
    adapter.enqueue(
      FakeResponse.json({
        'success': true,
        'message': 'Document deleted',
        'data': {'id': 14},
      }),
    );

    await client().delete(
      ApiEndpoints.documentsDelete(14),
      parse: identity,
    );

    final text = logged();
    expect(text, contains('--> DELETE'));
    expect(text, contains('/api/Documents/14'));
  });

  test('a long response body is truncated after redaction', () async {
    adapter.enqueue(
      FakeResponse.json({
        'success': true,
        'data': [for (var i = 0; i < 500; i++) 'item number $i'],
      }),
    );

    await client().get(ApiEndpoints.universities, parse: identity);

    final responseLine = verify(
      () => logger.debug(captureAny()),
    ).captured.cast<String>().last;
    expect(responseLine.length, lessThan(2300));
    expect(responseLine, contains('truncated'));
  });

  test('an error is logged with its type and status only', () async {
    adapter.enqueue(
      FakeResponse.json(const {
        'success': false,
        'message': 'No user with email $_email',
        'data': null,
      }, statusCode: 400),
    );

    await expectLater(
      client().get(ApiEndpoints.applicationMine, parse: identity),
      throwsA(isA<ServerException>()),
    );

    final lines = verify(
      () => logger.debug(captureAny()),
    ).captured.cast<String>();
    final errorLine = lines.last;
    expect(errorLine, contains('badResponse'));
    expect(errorLine, contains('400'));
    expect(lines.join('\n'), isNot(contains(_email)));
    expect(lines.join('\n'), isNot(contains('No user')));
  });

  group('spec 008 summaries (R8)', () {
    const address = 'fcm-address-AAAA:BBBB-secret-CCCC';
    const title = 'Your application was received';

    Dio loggingDio() => Dio(BaseOptions(baseUrl: 'https://api.example.com'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        LoggingInterceptor(logger: logger, redactor: const Redactor()),
      );

    test('a request marked logBody false logs its body as <hidden>', () async {
      adapter.enqueue(const FakeResponse(statusCode: 302));

      await loggingDio().post<Object?>(
        ApiEndpoints.authLogout,
        data: jsonEncode(address),
        options: Options(
          extra: {RequestExtras.logBody: false},
          validateStatus: (_) => true,
        ),
      );

      final text = logged();
      expect(text, contains('body: <hidden>'));
      expect(text, isNot(contains(address)));
      expect(text, contains(ApiEndpoints.authLogout));
    });

    test('a request without the flag still logs its redacted body', () async {
      adapter.enqueue(FakeResponse.json(const {'ok': true}));

      await loggingDio().post<Object?>(
        ApiEndpoints.authChangePassword,
        data: const {'deviceType': 'android'},
      );

      final text = logged();
      expect(text, isNot(contains('<hidden>')));
      expect(text, contains('android'));
    });

    test('a list reply marked count logs <n items> and no content', () async {
      adapter.enqueue(
        FakeResponse.json(const {
          'success': true,
          'message': '',
          'data': [
            {'id': 1, 'title': title},
            {'id': 2, 'title': title},
            {'id': 3, 'title': title},
          ],
        }),
      );

      await loggingDio().get<Object?>(
        ApiEndpoints.notificationsList,
        options: Options(
          extra: {RequestExtras.logResponse: RequestExtras.logResponseCount},
        ),
      );

      final text = logged();
      expect(text, contains('<3 items>'));
      expect(text, contains('200'));
      expect(text, isNot(contains(title)));
    });

    test('a plain-text reply, as the real client asks for, is counted too, '
        'and text that is not a list prints nothing', () async {
      adapter.enqueue(
        FakeResponse.json(const {
          'success': true,
          'data': [
            {'id': 1, 'title': title},
            {'id': 2, 'title': title},
          ],
        }),
      );
      const extra = {
        RequestExtras.logResponse: RequestExtras.logResponseCount,
      };

      await loggingDio().get<Object?>(
        ApiEndpoints.notificationsList,
        options: Options(responseType: ResponseType.plain, extra: extra),
      );
      final counted = logged();
      expect(counted, contains('<2 items>'));
      expect(counted, isNot(contains(title)));

      clearInteractions(logger);
      adapter.enqueue(const FakeResponse(body: 'not json: $title'));
      await loggingDio().get<Object?>(
        ApiEndpoints.notificationsList,
        options: Options(responseType: ResponseType.plain, extra: extra),
      );
      final plain = logged();
      expect(plain, isNot(contains('items')));
      expect(plain, isNot(contains(title)));
    });

    test('a bare list reply is counted too', () async {
      adapter.enqueue(FakeResponse.json(const [1, 2]));

      await loggingDio().get<Object?>(
        ApiEndpoints.notificationsList,
        options: Options(
          extra: {RequestExtras.logResponse: RequestExtras.logResponseCount},
        ),
      );

      expect(logged(), contains('<2 items>'));
    });

    test('a non-list reply marked count logs only the status', () async {
      adapter.enqueue(
        FakeResponse.json(const {
          'success': true,
          'message': title,
          'data': {'id': 1},
        }),
      );

      await loggingDio().post<Object?>(
        ApiEndpoints.notificationsRead,
        options: Options(
          extra: {RequestExtras.logResponse: RequestExtras.logResponseCount},
        ),
      );

      final text = logged();
      expect(text, contains('<-- 200'));
      expect(text, isNot(contains('body:')));
      expect(text, isNot(contains(title)));
    });

    test('a reply without the flag still logs its redacted body', () async {
      adapter.enqueue(FakeResponse.json(const {'status': 3}));

      await loggingDio().get<Object?>(ApiEndpoints.universities);

      expect(logged(), contains('"status":3'));
    });

    test('deviceToken in a login body is redacted by key', () async {
      adapter.enqueue(FakeResponse.json(const {'success': true}));

      await loggingDio().post<Object?>(
        ApiEndpoints.authLogin,
        data: {'deviceToken': address, 'deviceType': 'android'},
      );

      final text = logged();
      expect(text, isNot(contains(address)));
      expect(text, contains('[REDACTED]'));
    });
  });

  group('the interceptor is only attached in debug with logging enabled', () {
    for (final (enableLogging, isDebug, expected) in [
      (true, true, true),
      (false, true, false),
      (true, false, false),
      (false, false, false),
    ]) {
      test('shouldAttach(enableLogging: $enableLogging, isDebug: $isDebug) '
          'is $expected', () {
        expect(
          LoggingInterceptor.shouldAttach(
            enableLogging: enableLogging,
            isDebug: isDebug,
          ),
          expected,
        );
      });
    }

    for (final (enableLogging, isDebug) in [(false, true), (true, false)]) {
      test('enableLogging: $enableLogging, isDebug: $isDebug → nothing is '
          'logged', () async {
        adapter.enqueue(FakeResponse.json(const {'success': true, 'data': 1}));

        await client(
          enableLogging: enableLogging,
          isDebug: isDebug,
        ).get(ApiEndpoints.applicationMine, parse: identity);

        verifyZeroInteractions(logger);
      });
    }
  });
}
