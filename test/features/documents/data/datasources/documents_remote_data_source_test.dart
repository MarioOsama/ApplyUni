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
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/upload_error_mapper.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// The real API stack over a scripted adapter (no real network, rule 9).
import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/mocks.dart';
import '../../../auth/auth_api_harness.dart';
import '../../documents_fixtures.dart';

/// Fails every request with a raw `dart:io` [error], as dio's IO adapter
/// does when the socket drops while it writes the body or reads the reply.
class _DroppedSocketAdapter extends FakeHttpClientAdapter {
  _DroppedSocketAdapter(this.error);

  final Object error;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => Future.error(error);
}

void main() {
  late AuthApiHarness api;
  late DocumentsRemoteDataSource remote;

  setUp(() {
    api = AuthApiHarness();
    // A signed-in student: every call carries the session's token.
    when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
    remote = DocumentsRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  group('getMine', () {
    test('mine_empty_200: GET Documents/mine with the token; two empty '
        'slots', () async {
      api.adapter.enqueue(documentsResponse('mine_empty_200'));

      final mine = await remote.getMine();

      expect(mine.complete, isFalse);
      expect(mine.documents, hasLength(2));
      expect(mine.toEntity().missing, DocumentType.values.toSet());
      final sent = api.adapter.requests.single;
      expect(sent.method, 'GET');
      expect(sent.path, ApiEndpoints.documentsMine);
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test('mine_passport_only_200: the passport slot is filled', () async {
      api.adapter.enqueue(documentsResponse('mine_passport_only_200'));
      final mine = await remote.getMine();
      expect(mine.toEntity().passport?.fileName, 'passport-specimen.jpg');
      expect(mine.toEntity().attachment, isNull);
    });

    test('mine_complete_200: complete with both slots', () async {
      api.adapter.enqueue(documentsResponse('mine_complete_200'));
      final mine = await remote.getMine();
      expect(mine.complete, isTrue);
      expect(mine.toEntity().missing, isEmpty);
    });

    test('mine_unknown_kind_200: notes.txt parses', () async {
      api.adapter.enqueue(documentsResponse('mine_unknown_kind_200'));
      final mine = await remote.getMine();
      expect(mine.toEntity().attachment?.fileName, 'notes.txt');
    });

    test('mine_no_token_401 → UnauthorizedException, and the session '
        'ends', () async {
      api.adapter.enqueue(documentsResponse('mine_no_token_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));
      await expectLater(
        remote.getMine(),
        throwsA(isA<UnauthorizedException>()),
      );
      await expired;
    });

    test('mine_prod_404 (PROVISIONAL) → ServerException(404)', () async {
      api.adapter.enqueue(documentsResponse('mine_prod_404'));
      await expectLater(
        remote.getMine(),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 404),
        ),
      );
    });

    test('a connection error → NetworkException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(remote.getMine(), throwsA(isA<NetworkException>()));
    });

    test('a receive timeout → TimeoutException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );
      await expectLater(remote.getMine(), throwsA(isA<TimeoutException>()));
    });

    test('a body that is not the documents object → ParseException', () async {
      api.adapter.enqueue(
        FakeResponse.json({'success': true, 'message': '', 'data': 'nope'}),
      );
      await expectLater(remote.getMine(), throwsA(isA<ParseException>()));
    });
  });

  // PROVISIONAL(R9): the download does not exist yet. The replies are
  // hand-made (ASCII, so the scripted adapter's text body is the bytes);
  // recapture when the backend ships it.
  group('getContent (PROVISIONAL)', () {
    const fileText = '%PDF-1.7 hand-made, not json';

    test('GET Documents/file?type=Passport with the token; the raw '
        'bytes', () async {
      api.adapter.enqueue(const FakeResponse(body: fileText));

      final bytes = await remote.getContent(DocumentType.passport);

      expect(utf8.decode(bytes), fileText);
      final sent = api.adapter.requests.single;
      expect(sent.method, 'GET');
      expect(sent.path, ApiEndpoints.documentsFile);
      expect(sent.queryParameters, {'type': 'Passport'});
      expect(sent.responseType, ResponseType.bytes);
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test('the attachment slot asks for type=Attachment', () async {
      api.adapter.enqueue(const FakeResponse(body: fileText));
      await remote.getContent(DocumentType.attachment);
      expect(api.adapter.requests.single.queryParameters, {
        'type': 'Attachment',
      });
    });

    test('404 → ServerException(404)', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 404));
      await expectLater(
        remote.getContent(DocumentType.passport),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 404),
        ),
      );
    });

    test('401 → UnauthorizedException, and the session ends', () async {
      api.adapter.enqueue(documentsResponse('mine_no_token_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));
      await expectLater(
        remote.getContent(DocumentType.passport),
        throwsA(isA<UnauthorizedException>()),
      );
      await expired;
    });

    test('a connection error → NetworkException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(
        remote.getContent(DocumentType.passport),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('upload', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('documents_upload_test');
    });

    tearDown(() => dir.delete(recursive: true));

    // A file bigger than one 64 KB chunk, so progress is reported more than
    // once.
    Future<PickedFile> fileOf(FileKind kind, String name) async {
      final bytes = List<int>.generate(200 * 1024, (i) => i % 251);
      final file = File('${dir.path}/stored.bin');
      await file.writeAsBytes(bytes);
      return PickedFile(
        name: name,
        lengthInBytes: bytes.length,
        kind: kind,
        path: file.path,
      );
    }

    // The multipart text as latin1: enough to read the headers and the
    // field names, which are ASCII.
    String sentBody() => latin1.decode(api.adapter.requestBodies.single);

    test('upload_passport_200: sends Type and one File with its name and '
        'content type, and parses the reply', () async {
      api.adapter.enqueue(documentsResponse('upload_passport_200'));
      final file = await fileOf(FileKind.jpg, 'my-passport.jpg');

      final model = await remote.upload(
        type: DocumentType.passport,
        file: file,
      );

      expect(model.type, 'Passport');
      expect(model.toEntity()?.fileName, 'passport-specimen.jpg');
      final sent = api.adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, ApiEndpoints.documentsUpload);
      expect(sent.headers['Authorization'], 'Bearer token');
      expect(
        sent.headers[Headers.contentTypeHeader],
        startsWith('multipart/form-data'),
      );
      final body = sentBody();
      expect(
        body,
        contains('name="Type"\r\n\r\nPassport\r\n'),
      );
      expect(
        RegExp('name="File"').allMatches(body),
        hasLength(1),
      );
      expect(body, contains('filename="my-passport.jpg"'));
      expect(body, contains('content-type: image/jpeg'));
    });

    test('upload_attachment_200: Type is Attachment', () async {
      api.adapter.enqueue(documentsResponse('upload_attachment_200'));
      final file = await fileOf(FileKind.pdf, 'transcript.pdf');

      final model = await remote.upload(
        type: DocumentType.attachment,
        file: file,
      );

      expect(model.type, 'Attachment');
      final body = sentBody();
      expect(
        body,
        contains('name="Type"\r\n\r\nAttachment\r\n'),
      );
      expect(body, contains('filename="transcript.pdf"'));
      expect(body, contains('content-type: application/pdf'));
    });

    test('a PNG goes as image/png', () async {
      api.adapter.enqueue(documentsResponse('upload_passport_200'));
      final file = await fileOf(FileKind.png, 'scan.png');
      await remote.upload(type: DocumentType.passport, file: file);
      expect(sentBody(), contains('content-type: image/png'));
    });

    test('an unknown kind is not given a type it does not have', () async {
      api.adapter.enqueue(documentsResponse('upload_passport_200'));
      final file = await fileOf(FileKind.unknown, 'notes');
      await remote.upload(type: DocumentType.passport, file: file);
      expect(sentBody(), contains('content-type: application/octet-stream'));
    });

    test('the timeouts are 300 s to send and 90 s to wait for the reply '
        '(R8)', () async {
      api.adapter.enqueue(documentsResponse('upload_passport_200'));
      final file = await fileOf(FileKind.jpg, 'a.jpg');
      await remote.upload(type: DocumentType.passport, file: file);

      final sent = api.adapter.requests.single;
      expect(sent.sendTimeout, const Duration(seconds: 300));
      expect(sent.receiveTimeout, const Duration(seconds: 90));
      expect(DocumentsRemoteDataSource.uploadSendTimeout.inSeconds, 300);
      expect(DocumentsRemoteDataSource.uploadReceiveTimeout.inSeconds, 90);
    });

    test('onProgress hears the bytes sent', () async {
      api.adapter.enqueue(documentsResponse('upload_passport_200'));
      final file = await fileOf(FileKind.jpg, 'a.jpg');
      final heard = <UploadProgress>[];

      await remote.upload(
        type: DocumentType.passport,
        file: file,
        onProgress: heard.add,
      );

      expect(heard.length, greaterThan(1));
      expect(heard.last.sent, heard.last.total);
    });

    test(
      'the cancel token stops the call: RequestCancelledException',
      () async {
        api.adapter.enqueue(
          documentsResponse(
            'upload_passport_200',
            delay: const Duration(seconds: 30),
          ),
        );
        final file = await fileOf(FileKind.jpg, 'a.jpg');
        final token = CancelToken();

        final call = remote.upload(
          type: DocumentType.passport,
          file: file,
          cancelToken: token,
        );
        final outcome = expectLater(
          call,
          throwsA(isA<RequestCancelledException>()),
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));
        token.cancel();

        await outcome;
      },
    );

    test('upload_too_large_400 → ServerException(400, message)', () async {
      api.adapter.enqueue(documentsResponse('upload_too_large_400'));
      final file = await fileOf(FileKind.jpg, 'a.jpg');
      await expectLater(
        remote.upload(type: DocumentType.passport, file: file),
        throwsA(
          isA<ServerException>()
              .having((e) => e.statusCode, 'status', 400)
              .having((e) => e.message, 'message', contains('too large')),
        ),
      );
    });

    test('upload_bad_type_400 → ServerException(400, message)', () async {
      api.adapter.enqueue(documentsResponse('upload_bad_type_400'));
      final file = await fileOf(FileKind.jpg, 'a.jpg');
      await expectLater(
        remote.upload(type: DocumentType.passport, file: file),
        throwsA(
          isA<ServerException>().having(
            (e) => e.message,
            'message',
            contains('Type must be'),
          ),
        ),
      );
    });

    test('upload_no_token_401 → UnauthorizedException', () async {
      api.adapter.enqueue(documentsResponse('upload_no_token_401'));
      final file = await fileOf(FileKind.jpg, 'a.jpg');
      final expired = expectLater(api.sessionExpired.stream, emits(anything));
      await expectLater(
        remote.upload(type: DocumentType.passport, file: file),
        throwsA(isA<UnauthorizedException>()),
      );
      await expired;
    });

    test('a connection error → NetworkException; a send timeout → '
        'TimeoutException', () async {
      final file = await fileOf(FileKind.jpg, 'a.jpg');
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(
        remote.upload(type: DocumentType.passport, file: file),
        throwsA(isA<NetworkException>()),
      );
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.sendTimeout),
      );
      await expectLater(
        remote.upload(type: DocumentType.passport, file: file),
        throwsA(isA<TimeoutException>()),
      );
    });

    group('the connection drops mid-upload (a SocketException or an '
        'HttpException from dart:io)', () {
      // The real stack over an adapter that fails like dio's IO adapter.
      DocumentsRemoteDataSource droppedWith(Object error) {
        final connectivity = MockConnectivityService();
        final storage = MockSecureStorageService();
        when(
          connectivity.currentStatus,
        ).thenAnswer((_) async => ConnectivityStatus.online);
        when(storage.readToken).thenAnswer((_) async => 'token');
        final notifier = api.sessionExpired;
        final dio = createApiDio(
          env: Env.fromMap(const {
            'FLAVOR': 'dev',
            'API_BASE_URL': 'https://api.example.com',
          }, expected: Flavor.dev),
          connectivity: connectivity,
          secureStorage: storage,
          sessionExpired: notifier,
          parser: const ApiResponseParser(),
          logger: MockAppLogger(),
          redactor: const Redactor(),
        )..httpClientAdapter = _DroppedSocketAdapter(error);
        return DocumentsRemoteDataSource(
          DioApiClient(
            dio,
            const ApiResponseParser(),
            reporter: const NoopErrorReporter(),
          ),
        );
      }

      for (final (name, error) in <(String, Object)>[
        ('SocketException', const SocketException('Broken pipe')),
        (
          'HttpException',
          const HttpException('Connection closed while receiving data'),
        ),
      ]) {
        test(
          '$name → NetworkException → the Network failure, not Server',
          () async {
            final file = await fileOf(FileKind.jpg, 'a.jpg');
            final remoteDropped = droppedWith(error);

            Object? thrown;
            try {
              await remoteDropped.upload(
                type: DocumentType.passport,
                file: file,
              );
            } on Object catch (e) {
              thrown = e;
            }

            expect(thrown, isA<NetworkException>());
            final attempt = uploadAttemptOf(thrown!, MockAppLogger());
            expect(
              attempt,
              isA<UploadAttemptFailed>().having(
                (a) => a.failure,
                'failure',
                UploadFailure.network,
              ),
            );
          },
        );
      }
    });
  });
}
