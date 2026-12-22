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
import '../../specimen_files.dart';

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

    test(
      'mine_passport_only_200: the passport is listed with its id',
      () async {
        api.adapter.enqueue(documentsResponse('mine_passport_only_200'));
        final mine = await remote.getMine();
        expect(mine.toEntity().passport?.fileName, 'passport-specimen.jpg');
        expect(mine.toEntity().passport?.id, 13);
        expect(mine.toEntity().attachments, isEmpty);
      },
    );

    test('prod_mine_empty_200 and prod_mine_complete_200 (prod, '
        '2026-12-22)', () async {
      api.adapter
        ..enqueue(documentsResponse('prod_mine_empty_200'))
        ..enqueue(documentsResponse('prod_mine_complete_200'));
      final empty = await remote.getMine();
      expect(empty.complete, isFalse);
      expect(empty.toEntity().missing, DocumentType.values.toSet());
      final complete = await remote.getMine();
      expect(complete.complete, isTrue);
      expect(complete.toEntity().passport?.id, 1);
      expect(complete.toEntity().attachments.single.id, 2);
    });

    test('mine_complete_200: complete with both types', () async {
      api.adapter.enqueue(documentsResponse('mine_complete_200'));
      final mine = await remote.getMine();
      expect(mine.complete, isTrue);
      expect(mine.toEntity().missing, isEmpty);
    });

    test('mine_ten_attachments_200: ten files and the maximum', () async {
      api.adapter.enqueue(documentsResponse('mine_ten_attachments_200'));
      final status = (await remote.getMine()).toEntity();
      expect(status.attachments, hasLength(10));
      expect(status.maxAttachments, 10);
      expect(status.attachmentsFull, isTrue);
    });

    test('mine_attachment_only_200 and mine_ten_attachments_no_passport_200 '
        'parse', () async {
      api.adapter
        ..enqueue(documentsResponse('mine_attachment_only_200'))
        ..enqueue(documentsResponse('mine_ten_attachments_no_passport_200'));
      expect((await remote.getMine()).toEntity().attachments, hasLength(1));
      expect((await remote.getMine()).toEntity().passport, isNull);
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

    test('prod_mine_no_token_401 → UnauthorizedException (prod serves it)', () {
      api.adapter.enqueue(documentsResponse('prod_mine_no_token_401'));
      return expectLater(
        remote.getMine(),
        throwsA(isA<UnauthorizedException>()),
      );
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

  group('getContent (GET Documents/file/{id})', () {
    test('file_pdf_200: the raw bytes, the token, and nothing sent but the '
        'id', () async {
      final bytes = specimenPdf();
      api.adapter.enqueue(documentsFileResponse('file_pdf_200', bytes));

      final got = await remote.getContent(16);

      expect(got, bytes);
      final sent = api.adapter.requests.single;
      expect(sent.method, 'GET');
      expect(sent.path, ApiEndpoints.documentsFile(16));
      expect(sent.path, '/api/Documents/file/16');
      expect(sent.queryParameters, isEmpty);
      expect(sent.responseType, ResponseType.bytes);
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test('file_png_200 and file_jpg_200: bytes with a non-ASCII head arrive '
        'unchanged', () async {
      api.adapter
        ..enqueue(documentsFileResponse('file_png_200', specimenPng()))
        ..enqueue(documentsFileResponse('file_jpg_200', specimenJpg()));
      expect(await remote.getContent(18), specimenPng());
      expect(await remote.getContent(21), specimenJpg());
    });

    test('prod_file_pdf_200 and prod_file_jpg_200 (prod, 2026-12-22): bytes '
        'arrive unchanged', () async {
      api.adapter
        ..enqueue(documentsFileResponse('prod_file_jpg_200', specimenJpg()))
        ..enqueue(documentsFileResponse('prod_file_pdf_200', specimenPdf()));
      expect(await remote.getContent(1), specimenJpg());
      expect(await remote.getContent(2), specimenPdf());
      expect(api.adapter.requests.last.path, '/api/Documents/file/2');
    });

    test('no file name and no header is logged for a download', () async {
      // A second stack with request logging on, over a recording logger.
      final logger = MockAppLogger();
      final logged = AuthApiHarness(logger: logger);
      addTearDown(logged.dispose);
      when(logged.secureStorage.readToken).thenAnswer((_) async => 'token');
      logged.adapter.enqueue(
        documentsFileResponse('file_pdf_200', specimenPdf()),
      );

      await DocumentsRemoteDataSource(logged.client).getContent(16);

      final text = verify(
        () => logger.debug(captureAny()),
      ).captured.cast<String>().join('\n').toLowerCase();
      expect(text, contains('/api/documents/file/16'));
      expect(text, isNot(contains('specimen')));
      expect(text, isNot(contains('disposition')));
      expect(text, isNot(contains('filename')));
    });

    test('file_not_found_404 → ServerException(404)', () async {
      api.adapter.enqueue(documentsResponse('file_not_found_404'));
      await expectLater(
        remote.getContent(17),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 404),
        ),
      );
    });

    test('file_no_token_401 → UnauthorizedException, and the session '
        'ends', () async {
      api.adapter.enqueue(documentsResponse('file_no_token_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));
      await expectLater(
        remote.getContent(16),
        throwsA(isA<UnauthorizedException>()),
      );
      await expired;
    });

    test('a connection error → NetworkException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(
        remote.getContent(16),
        throwsA(isA<NetworkException>()),
      );
    });

    test('a receive timeout → TimeoutException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );
      await expectLater(
        remote.getContent(16),
        throwsA(isA<TimeoutException>()),
      );
    });
  });

  group('delete (DELETE Documents/{id})', () {
    test(
      'delete_200: DELETE with the token and the id, nothing returned',
      () async {
        api.adapter.enqueue(documentsResponse('delete_200'));

        await remote.delete(14);

        final sent = api.adapter.requests.single;
        expect(sent.method, 'DELETE');
        expect(sent.path, ApiEndpoints.documentsDelete(14));
        expect(sent.path, '/api/Documents/14');
        expect(sent.headers['Authorization'], 'Bearer token');
      },
    );

    test(
      'prod_delete_200 (prod, 2026-12-22): DELETE Documents/3 succeeds',
      () async {
        api.adapter.enqueue(documentsResponse('prod_delete_200'));
        await remote.delete(3);
        expect(api.adapter.requests.single.path, '/api/Documents/3');
      },
    );

    test('delete_passport_200 succeeds too', () async {
      api.adapter.enqueue(documentsResponse('delete_passport_200'));
      await remote.delete(18);
      expect(api.adapter.requests.single.path, '/api/Documents/18');
    });

    test('delete_not_found_404 → ServerException(404)', () async {
      api.adapter.enqueue(documentsResponse('delete_not_found_404'));
      await expectLater(
        remote.delete(14),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 404),
        ),
      );
    });

    test('delete_no_token_401 → UnauthorizedException, and the session '
        'ends', () async {
      api.adapter.enqueue(documentsResponse('delete_no_token_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));
      await expectLater(
        remote.delete(14),
        throwsA(isA<UnauthorizedException>()),
      );
      await expired;
    });

    test('a connection error → NetworkException; a timeout → '
        'TimeoutException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(remote.delete(14), throwsA(isA<NetworkException>()));
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );
      await expectLater(remote.delete(14), throwsA(isA<TimeoutException>()));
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
      expect(model.toEntity()?.id, 18);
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

    test('prod_upload_passport_200 and prod_upload_attachment_200 (prod, '
        '2026-12-22): the stored files parse', () async {
      api.adapter
        ..enqueue(documentsResponse('prod_upload_passport_200'))
        ..enqueue(documentsResponse('prod_upload_attachment_200'));
      final passport = await remote.upload(
        type: DocumentType.passport,
        file: await fileOf(FileKind.jpg, 'passport.jpg'),
      );
      expect(passport.toEntity()?.id, 1);
      expect(passport.toEntity()?.kind, FileKind.jpg);
      final attachment = await remote.upload(
        type: DocumentType.attachment,
        file: await fileOf(FileKind.pdf, 'certificate.pdf'),
      );
      expect(attachment.toEntity()?.id, 2);
      expect(attachment.toEntity()?.kind, FileKind.pdf);
    });

    test('upload_attachment_200: Type is Attachment', () async {
      api.adapter.enqueue(documentsResponse('upload_attachment_200'));
      final file = await fileOf(FileKind.pdf, 'transcript.pdf');

      final model = await remote.upload(
        type: DocumentType.attachment,
        file: file,
      );

      expect(model.type, 'Attachment');
      expect(model.toEntity()?.id, 16);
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

    test('upload_passport_replace_200: the same id comes back', () async {
      api.adapter
        ..enqueue(documentsResponse('upload_passport_200'))
        ..enqueue(documentsResponse('upload_passport_replace_200'));
      final file = await fileOf(FileKind.jpg, 'a.jpg');
      final first = await remote.upload(
        type: DocumentType.passport,
        file: file,
      );
      final second = await remote.upload(
        type: DocumentType.passport,
        file: file,
      );
      expect(second.toEntity()?.id, first.toEntity()?.id);
    });

    test(
      'a 200 whose files are empty is a ParseException (a failure)',
      () async {
        api.adapter.enqueue(
          FakeResponse.json({
            'success': true,
            'message': 'Attachment uploaded successfully',
            'data': {
              'type': 'Attachment',
              'files': <Object?>[],
              'failed': <Object?>[],
            },
          }),
        );
        final file = await fileOf(FileKind.pdf, 'a.pdf');
        await expectLater(
          remote.upload(type: DocumentType.attachment, file: file),
          throwsA(isA<ParseException>()),
        );
      },
    );

    test('upload_attachment_limit_400 → ServerException(400, message); the '
        'message is not read here', () async {
      api.adapter.enqueue(documentsResponse('upload_attachment_limit_400'));
      final file = await fileOf(FileKind.pdf, 'a.pdf');
      await expectLater(
        remote.upload(type: DocumentType.attachment, file: file),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 400),
        ),
      );
    });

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
