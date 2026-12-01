import 'dart:async' hide TimeoutException;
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
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/mocks.dart';

const int _fileSize = 1024 * 1024;
const int _chunkSize = 64 * 1024;

/// A fresh 1 MB upload: a FormData can only be finalized once.
///
/// The file is streamed in 64 KB chunks, as `MultipartFile.fromFile` reads
/// a file, so dio reports progress once per chunk.
FormData oneMegabyteForm() => FormData.fromMap({
  'Name': 'passport',
  'SheetId': '123',
  'File': MultipartFile.fromStream(
    () => Stream.fromIterable([
      for (var offset = 0; offset < _fileSize; offset += _chunkSize)
        Uint8List(_chunkSize),
    ]),
    _fileSize,
    filename: 'passport.pdf',
  ),
});

Object? identity(Object? json) => json;

void main() {
  late MockConnectivityService connectivity;
  late MockSecureStorageService storage;
  late SessionExpiredNotifier sessionExpired;

  setUp(() {
    connectivity = MockConnectivityService();
    storage = MockSecureStorageService();
    sessionExpired = SessionExpiredNotifier();
    when(
      connectivity.currentStatus,
    ).thenAnswer((_) async => ConnectivityStatus.online);
    when(storage.readToken).thenAnswer((_) async => 'token');
  });

  tearDown(() => sessionExpired.dispose());

  DioApiClient clientWith(FakeHttpClientAdapter adapter) {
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
    return DioApiClient(
      dio,
      const ApiResponseParser(),
      reporter: const NoopErrorReporter(),
    );
  }

  test('reports progress at least 5 times, monotonically, ending at '
      'sent == total, and parses the response', () async {
    final adapter = FakeHttpClientAdapter()
      ..enqueue(FakeResponse.json(const {'success': true, 'data': 'ok'}));
    final progress = <UploadProgress>[];

    final result = await clientWith(adapter).upload(
      ApiEndpoints.documentsUpload,
      data: oneMegabyteForm(),
      parse: identity,
      onProgress: progress.add,
    );

    expect(result, 'ok');
    expect(progress.length, greaterThanOrEqualTo(5));
    for (var i = 1; i < progress.length; i++) {
      expect(progress[i].sent, greaterThan(progress[i - 1].sent));
    }
    expect(progress.last.sent, progress.last.total);
    expect(progress.last.total, greaterThan(_fileSize));
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.bytesReceived, progress.last.total);
  });

  test('uploads use a 120 s send timeout', () async {
    final adapter = FakeHttpClientAdapter()
      ..enqueue(FakeResponse.json(const {'success': true, 'data': null}));

    await clientWith(
      adapter,
    ).upload(
      ApiEndpoints.documentsUpload,
      data: oneMegabyteForm(),
      parse: identity,
    );

    expect(adapter.requests.single.sendTimeout, const Duration(seconds: 120));
    // The other timeouts keep their defaults.
    expect(
      adapter.requests.single.receiveTimeout,
      const Duration(seconds: 30),
    );
  });

  test('given timeouts replace the upload defaults', () async {
    final adapter = FakeHttpClientAdapter()
      ..enqueue(FakeResponse.json(const {'success': true, 'data': null}));

    await clientWith(adapter).upload(
      ApiEndpoints.documentsUpload,
      data: oneMegabyteForm(),
      parse: identity,
      sendTimeout: const Duration(seconds: 200),
      receiveTimeout: const Duration(seconds: 90),
    );

    expect(adapter.requests.single.sendTimeout, const Duration(seconds: 200));
    expect(
      adapter.requests.single.receiveTimeout,
      const Duration(seconds: 90),
    );
  });

  test('cancel mid-way → RequestCancelledException within 1 s, and no '
      'progress after the cancel (SC-006)', () async {
    final adapter = FakeHttpClientAdapter(
      chunkDelay: const Duration(milliseconds: 20),
    )..enqueue(FakeResponse.json(const {'success': true, 'data': null}));
    final cancelToken = CancelToken();
    var cancelled = false;
    var progressAfterCancel = 0;
    var progressBeforeCancel = 0;

    final upload = clientWith(adapter).upload(
      ApiEndpoints.documentsUpload,
      data: oneMegabyteForm(),
      parse: identity,
      cancelToken: cancelToken,
      onProgress: (_) {
        if (cancelled) {
          progressAfterCancel++;
          return;
        }
        progressBeforeCancel++;
        if (progressBeforeCancel == 3) {
          cancelled = true;
          cancelToken.cancel();
        }
      },
    );

    await expectLater(
      upload.timeout(const Duration(seconds: 1)),
      throwsA(isA<RequestCancelledException>()),
    );
    // Let any chunk still in flight finish before checking.
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(progressBeforeCancel, 3);
    expect(progressAfterCancel, 0);
    expect(adapter.bytesReceived, lessThan(_fileSize));
  });

  test('an already cancelled token → RequestCancelledException', () async {
    final adapter = FakeHttpClientAdapter();
    final cancelToken = CancelToken()..cancel();

    await expectLater(
      clientWith(adapter).upload(
        ApiEndpoints.documentsUpload,
        data: oneMegabyteForm(),
        parse: identity,
        cancelToken: cancelToken,
      ),
      throwsA(isA<RequestCancelledException>()),
    );
    expect(adapter.requests, isEmpty);
  });

  test('a connection drop mid-upload → NetworkException, not a hang', () async {
    final adapter = FakeHttpClientAdapter()
      ..enqueue(const FakeResponse(dropMidUpload: true));
    final progress = <UploadProgress>[];

    await expectLater(
      clientWith(adapter)
          .upload(
            ApiEndpoints.documentsUpload,
            data: oneMegabyteForm(),
            parse: identity,
            onProgress: progress.add,
          )
          .timeout(const Duration(seconds: 2)),
      throwsA(isA<NetworkException>()),
    );
    expect(progress, isNotEmpty);
    expect(progress.last.sent, lessThan(progress.last.total));
  });

  test('a send timeout during an upload → TimeoutException', () async {
    final adapter = FakeHttpClientAdapter()
      ..enqueue(const FakeResponse(throwType: DioExceptionType.sendTimeout));

    await expectLater(
      clientWith(
        adapter,
      ).upload(
        ApiEndpoints.documentsUpload,
        data: oneMegabyteForm(),
        parse: identity,
      ),
      throwsA(isA<TimeoutException>()),
    );
  });
}
