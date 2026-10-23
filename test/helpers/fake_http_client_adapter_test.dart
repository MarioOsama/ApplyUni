import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_http_client_adapter.dart';

/// [count] chunks of [size] bytes, like `MultipartFile.fromFile` reads.
Stream<List<int>> _chunks(int count, int size) =>
    Stream.fromIterable(List.generate(count, (_) => List.filled(size, 7)));

Matcher _dioError(DioExceptionType type) =>
    throwsA(isA<DioException>().having((e) => e.type, 'type', type));

void main() {
  late FakeHttpClientAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = FakeHttpClientAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
  });

  group('FakeHttpClientAdapter', () {
    test('returns a queued response with its headers', () async {
      adapter.enqueue(
        const FakeResponse(
          headers: {
            'x-trace': ['abc'],
          },
          body: 'hello',
        ),
      );

      final response = await dio.get<String>('/api/ping');

      expect(response.statusCode, 200);
      expect(response.data, 'hello');
      expect(response.headers.value('x-trace'), 'abc');
      expect(adapter.pendingResponses, 0);
    });

    test('decodes a JSON response', () async {
      adapter.enqueue(FakeResponse.json({'success': true}, statusCode: 201));

      final response = await dio.get<Object?>('/api/ping');

      expect(response.statusCode, 201);
      expect(response.data, {'success': true});
    });

    test('sends a null body as an empty string', () async {
      adapter.enqueue(const FakeResponse(statusCode: 204));

      final response = await dio.get<String>('/api/ping');

      expect(response.statusCode, 204);
      expect(response.data, '');
    });

    test('answers in FIFO order', () async {
      adapter.enqueueAll(const [
        FakeResponse(body: 'first'),
        FakeResponse(body: 'second'),
      ]);

      expect((await dio.get<String>('/a')).data, 'first');
      expect((await dio.get<String>('/b')).data, 'second');
    });

    test(
      'a path override wins over the queue and answers every time',
      () async {
        adapter
          ..enqueue(const FakeResponse(body: 'queued'))
          ..onPath('/api/Data/files', const FakeResponse(body: 'path'));

        final first = await dio.get<String>(
          '/api/Data/files',
          queryParameters: {'sheetId': 1},
        );
        final second = await dio.get<String>('/api/Data/files');
        final other = await dio.get<String>('/api/other');

        expect(first.data, 'path');
        expect(second.data, 'path');
        expect(other.data, 'queued');
      },
    );

    test('records every request', () async {
      adapter.enqueueAll(const [FakeResponse(), FakeResponse()]);

      await dio.get<String>(
        '/api/Application/mine',
        options: Options(headers: {'Authorization': 'Bearer t'}),
      );
      await dio.post<String>(
        '/api/Auth/login',
        options: Options(sendTimeout: const Duration(seconds: 120)),
      );

      expect(adapter.requests, hasLength(2));
      expect(adapter.requests[0].path, '/api/Application/mine');
      expect(adapter.requests[0].headers['Authorization'], 'Bearer t');
      expect(adapter.requests[1].method, 'POST');
      expect(adapter.requests[1].sendTimeout, const Duration(seconds: 120));
    });

    test('throws a DioException of the scripted type', () async {
      adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );

      await expectLater(
        dio.get<String>('/api/ping'),
        _dioError(DioExceptionType.receiveTimeout),
      );
    });

    test('fails loudly when nothing is scripted', () async {
      await expectLater(
        dio.get<String>('/api/ping'),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.unknown)
              .having((e) => e.error, 'error', isA<StateError>()),
        ),
      );
    });

    test('a cancel ends a delayed response within 1 s', () async {
      adapter.enqueue(const FakeResponse(delay: Duration(seconds: 30)));
      final cancelToken = CancelToken();
      final stopwatch = Stopwatch()..start();

      final request = dio.get<String>('/api/ping', cancelToken: cancelToken);
      Timer(const Duration(milliseconds: 50), cancelToken.cancel);

      await expectLater(request, _dioError(DioExceptionType.cancel));
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
    });

    test('consumes a chunked upload fully, reporting progress', () async {
      adapter.enqueue(const FakeResponse());
      const chunk = 64 * 1024;
      const total = 16 * chunk;
      final progress = <int>[];

      await dio.post<String>(
        '/api/Data/upload',
        data: FormData.fromMap({
          'File': MultipartFile.fromStream(
            () => _chunks(16, chunk),
            total,
            filename: 'a.pdf',
          ),
        }),
        onSendProgress: (sent, _) => progress.add(sent),
      );

      final length = int.parse(
        '${adapter.requests.single.headers[Headers.contentLengthHeader]}',
      );
      expect(adapter.bytesReceived, length);
      expect(adapter.requestBodies.single, hasLength(length));
      expect(length, greaterThan(total));
      expect(progress.length, greaterThanOrEqualTo(16));
      expect(progress.last, length);
    });

    test('drops the connection mid-upload', () async {
      adapter.enqueue(const FakeResponse(dropMidUpload: true));
      const chunk = 64 * 1024;

      await expectLater(
        dio.post<String>(
          '/api/Data/upload',
          data: FormData.fromMap({
            'File': MultipartFile.fromStream(
              () => _chunks(16, chunk),
              16 * chunk,
              filename: 'a.pdf',
            ),
          }),
        ),
        _dioError(DioExceptionType.connectionError),
      );
      expect(adapter.bytesReceived, greaterThan(0));
      expect(adapter.bytesReceived, lessThan(16 * chunk));
    });

    test('a cancel stops consuming an upload', () async {
      final slow = FakeHttpClientAdapter(
        chunkDelay: const Duration(milliseconds: 20),
      )..enqueue(const FakeResponse());
      dio.httpClientAdapter = slow;
      const chunk = 64 * 1024;
      final cancelToken = CancelToken();
      final stopwatch = Stopwatch()..start();

      final request = dio.post<String>(
        '/api/Data/upload',
        data: FormData.fromMap({
          'File': MultipartFile.fromStream(
            () => _chunks(100, chunk),
            100 * chunk,
            filename: 'a.pdf',
          ),
        }),
        cancelToken: cancelToken,
      );
      Timer(const Duration(milliseconds: 100), cancelToken.cancel);

      await expectLater(request, _dioError(DioExceptionType.cancel));
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
      // Let the reader notice the cancel, then check it stopped early.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(slow.bytesReceived, lessThan(100 * chunk));
    });

    test('close marks the adapter closed', () {
      dio.close();

      expect(adapter.isClosed, isTrue);
    });
  });
}
