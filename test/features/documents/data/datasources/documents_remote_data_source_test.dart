import 'dart:convert';
import 'dart:io';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// The real API stack over a scripted adapter (no real network, rule 9).
import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../auth/auth_api_harness.dart';
import '../../documents_fixtures.dart';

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
  });
}
