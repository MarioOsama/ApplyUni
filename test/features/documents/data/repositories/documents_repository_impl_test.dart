import 'dart:async' show Completer;
import 'dart:typed_data';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/models/document_file_model.dart';
import 'package:apply_uni_app/features/documents/data/models/document_slot_model.dart';
import 'package:apply_uni_app/features/documents/data/models/documents_mine_model.dart';
import 'package:apply_uni_app/features/documents/data/repositories/documents_repository_impl.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/mocks.dart';
import '../../../auth/auth_api_harness.dart';
import '../../documents_fixtures.dart';
import '../../specimen_files.dart';

class _MockRemote extends Mock implements DocumentsRemoteDataSource {}

const _secret = 'ali-secret-passport.jpg';

DocumentFileModel _file(int id, [String name = 'file.pdf']) =>
    DocumentFileModel(
      id: id,
      fileName: name,
      createdDate: '2026-11-25T13:09:08',
    );

DocumentSlotModel _slot(
  String type, [
  List<DocumentFileModel> files = const [],
]) => DocumentSlotModel(type: type, uploaded: files.isNotEmpty, files: files);

DocumentsMineModel _model({
  bool complete = false,
  List<DocumentSlotModel>? documents,
}) => DocumentsMineModel(
  complete: complete,
  documents:
      documents ??
      [
        _slot('Passport', [_file(13, _secret)]),
        _slot('Attachment'),
      ],
);

// A passport (id 13) and attachments 14, 15 and 16.
DocumentsMineModel _full({bool complete = true}) => _model(
  complete: complete,
  documents: [
    _slot('Passport', [_file(13, _secret)]),
    _slot('Attachment', [_file(14), _file(15), _file(16)]),
  ],
);

DocumentsStatus _status(Either<Failure, DocumentsStatus> result) =>
    result.getOrElse((_) => throw StateError('expected a status'));

void main() {
  late _MockRemote remote;
  late MockAppLogger logger;
  late DocumentsRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    logger = MockAppLogger();
    repository = DocumentsRepositoryImpl(remote: remote, logger: logger);
  });

  group('getStatus', () {
    test('maps the reply to a status', () async {
      when(remote.getMine).thenAnswer((_) async => _model());

      final status = _status(await repository.getStatus());

      expect(status.passport?.fileName, _secret);
      expect(status.passport?.id, 13);
      expect(status.attachments, isEmpty);
      expect(status.complete, isFalse);
      verify(remote.getMine).called(1);
    });

    test('a second plain read comes from memory', () async {
      when(remote.getMine).thenAnswer((_) async => _model());

      await repository.getStatus();
      final again = await repository.getStatus();

      expect(_status(again).passport, isNotNull);
      verify(remote.getMine).called(1);
    });

    test('refresh asks the server again and keeps the new copy', () async {
      var calls = 0;
      when(remote.getMine).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? _model()
            : _model(
                complete: true,
                documents: [
                  _slot('Passport', [_file(1, 'a.jpg')]),
                  _slot('Attachment', [_file(2, 'b.pdf')]),
                ],
              );
      });

      await repository.getStatus();
      final refreshed = await repository.getStatus(refresh: true);
      final cached = await repository.getStatus();

      expect(_status(refreshed).complete, isTrue);
      expect(_status(cached).complete, isTrue);
      verify(remote.getMine).called(2);
    });

    test('plain reads at the same time share one request', () async {
      final reply = Completer<DocumentsMineModel>();
      when(remote.getMine).thenAnswer((_) => reply.future);

      final first = repository.getStatus();
      final second = repository.getStatus();
      reply.complete(_model());

      expect(_status(await first), _status(await second));
      verify(remote.getMine).called(1);
    });

    test('a failed load is not kept: the next read asks again', () async {
      when(remote.getMine).thenThrow(const NetworkException());
      expect(await repository.getStatus(), isA<Left<Failure, Object>>());

      when(remote.getMine).thenAnswer((_) async => _model());
      expect(_status(await repository.getStatus()).passport, isNotNull);
      verify(remote.getMine).called(2);
    });

    test('a failed refresh keeps the copy in memory', () async {
      when(remote.getMine).thenAnswer((_) async => _model());
      await repository.getStatus();

      when(remote.getMine).thenThrow(const NetworkException());
      final refreshed = await repository.getStatus(refresh: true);
      expect(
        refreshed,
        const Left<Failure, DocumentsStatus>(Failure.network()),
      );

      final cached = await repository.getStatus();
      expect(_status(cached).passport, isNotNull);
    });
  });

  group('failure mapping', () {
    Future<Failure> failureOf(Object error) async {
      when(remote.getMine).thenThrow(error);
      final result = await repository.getStatus();
      return result.match((failure) => failure, (_) => fail('expected Left'));
    }

    test('401 → UnauthorizedFailure', () async {
      expect(
        await failureOf(const UnauthorizedException()),
        isA<UnauthorizedFailure>(),
      );
    });

    test('404 → ServerFailure(404): prod has no Documents service', () async {
      final failure = await failureOf(const ServerException(404, null));
      expect(failure, isA<ServerFailure>());
      expect((failure as ServerFailure).statusCode, 404);
    });

    test('offline → NetworkFailure', () async {
      expect(await failureOf(const NetworkException()), isA<NetworkFailure>());
    });

    test('timeout → TimeoutFailure', () async {
      expect(await failureOf(const TimeoutException()), isA<TimeoutFailure>());
    });

    test('a parse error → UnknownFailure', () async {
      expect(await failureOf(const ParseException()), isA<UnknownFailure>());
    });

    test(
      'a cancel or any other error → UnknownFailure, never a throw',
      () async {
        expect(
          await failureOf(const RequestCancelledException()),
          isA<UnknownFailure>(),
        );
        expect(await failureOf(StateError('boom')), isA<UnknownFailure>());
      },
    );

    test('the log line names the exception type and no file name', () async {
      when(remote.getMine).thenThrow(const NetworkException());
      await repository.getStatus();
      final lines = verify(() => logger.warning(captureAny())).captured;
      expect(lines, ['Documents status failed: NetworkException']);
    });
  });

  group('over the captured replies', () {
    late AuthApiHarness api;
    late DocumentsRepositoryImpl real;

    setUp(() {
      api = AuthApiHarness();
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      real = DocumentsRepositoryImpl(
        remote: DocumentsRemoteDataSource(api.client),
        logger: logger,
      );
    });

    tearDown(() => api.dispose());

    test('mine_complete_200 → a complete status', () async {
      api.adapter.enqueue(documentsResponse('mine_complete_200'));
      final status = _status(await real.getStatus());
      expect(status.complete, isTrue);
      expect(status.missing, isEmpty);
    });

    test('mine_ten_attachments_200 → ten attachments, full', () async {
      api.adapter.enqueue(documentsResponse('mine_ten_attachments_200'));
      final status = _status(await real.getStatus());
      expect(status.attachments, hasLength(10));
      expect(status.attachmentsFull, isTrue);
      expect(status.passport?.id, 18);
    });

    test('mine_no_token_401 → UnauthorizedFailure', () async {
      api.adapter.enqueue(documentsResponse('mine_no_token_401'));
      expect(
        await real.getStatus(),
        const Left<Failure, DocumentsStatus>(Failure.unauthorized()),
      );
    });

    test('prod_mine_no_token_401 → UnauthorizedFailure', () async {
      api.adapter.enqueue(documentsResponse('prod_mine_no_token_401'));
      expect(
        await real.getStatus(),
        const Left<Failure, DocumentsStatus>(Failure.unauthorized()),
      );
    });

    test('mine_prod_404 → ServerFailure(404)', () async {
      api.adapter.enqueue(documentsResponse('mine_prod_404'));
      final result = await real.getStatus();
      expect(
        result.match((f) => f, (_) => null),
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 404),
      );
    });

    test('a connection error → NetworkFailure', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      expect(
        await real.getStatus(),
        const Left<Failure, DocumentsStatus>(Failure.network()),
      );
    });
  });

  group('statusChanges', () {
    test('emits after each successful load, and not after a failure', () async {
      when(remote.getMine).thenAnswer((_) async => _model());
      final emitted = <DocumentsStatus>[];
      final sub = repository.statusChanges.listen(emitted.add);

      await repository.getStatus();
      await repository.getStatus(); // memory: no new emission
      await repository.getStatus(refresh: true);
      when(remote.getMine).thenThrow(const NetworkException());
      await repository.getStatus(refresh: true);
      await Future<void>.delayed(Duration.zero);

      expect(emitted, hasLength(2));
      await sub.cancel();
    });

    test('is a broadcast stream', () {
      expect(repository.statusChanges.isBroadcast, isTrue);
    });
  });

  group('UserDataScope', () {
    Future<void> loadOnce() async {
      when(remote.getMine).thenAnswer((_) async => _model());
      await repository.getStatus();
    }

    test('sign-out clears the copy', () async {
      await loadOnce();
      await repository.onSignedOut();
      await repository.getStatus();
      verify(remote.getMine).called(2);
    });

    test('session expiry clears the copy', () async {
      await loadOnce();
      await repository.onSessionExpired();
      await repository.getStatus();
      verify(remote.getMine).called(2);
    });

    test('an answer to a request made before sign-out is not kept', () async {
      final reply = Completer<DocumentsMineModel>();
      when(remote.getMine).thenAnswer((_) => reply.future);
      final pending = repository.getStatus();

      await repository.onSignedOut();
      reply.complete(_model());
      await pending;

      when(remote.getMine).thenAnswer((_) async => _model(complete: true));
      final next = _status(await repository.getStatus());
      expect(next.complete, isTrue, reason: 'asked again, not served stale');
      verify(remote.getMine).called(2);
    });
  });

  group('complete disagreement', () {
    test('is logged at warning, with counts and no file names', () async {
      when(remote.getMine).thenAnswer((_) async => _model(complete: true));

      final status = _status(await repository.getStatus());

      expect(status.complete, isTrue, reason: 'the server wins');
      final lines = verify(() => logger.warning(captureAny())).captured;
      expect(lines, [
        'Documents/mine: complete=true disagrees with 1 filled slots',
      ]);
      expect(lines.single, isNot(contains(_secret)));
    });

    test('agreement logs nothing', () async {
      when(remote.getMine).thenAnswer((_) async => _model());
      await repository.getStatus();
      verifyNever(() => logger.warning(any()));
    });
  });

  group('fetchContent', () {
    Uint8List bytes(List<int> head) =>
        Uint8List.fromList([...head, ...List.filled(100, 7)]);

    Future<DocumentContent> contentOf(Uint8List reply) async {
      when(() => remote.getContent(18)).thenAnswer((_) async => reply);
      final result = await repository.fetchContent(18);
      return result.getOrElse((_) => throw StateError('expected content'));
    }

    test('a PDF: kind pdf, the same bytes', () async {
      final reply = bytes('%PDF-1.7'.codeUnits);
      final content = await contentOf(reply);
      expect(content.kind, FileKind.pdf);
      expect(content.bytes, same(reply));
    });

    test('a JPEG: kind jpg', () async {
      expect(
        (await contentOf(bytes(const [0xFF, 0xD8, 0xFF, 0xE0]))).kind,
        FileKind.jpg,
      );
    });

    test('a PNG: kind png', () async {
      expect(
        (await contentOf(
          bytes(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
        )).kind,
        FileKind.png,
      );
    });

    test('text: kind unknown, even from a short reply', () async {
      expect(
        (await contentOf(Uint8List.fromList('just notes'.codeUnits))).kind,
        FileKind.unknown,
      );
    });

    test('a HEIC photo can not be shown: kind unknown', () async {
      final heic = bytes([
        0, 0, 0, 24, ...'ftypheic'.codeUnits, //
        0, 0, 0, 0, ...'mif1'.codeUnits,
      ]);
      expect((await contentOf(heic)).kind, FileKind.unknown);
    });

    test('a name never decides: the kind is read from the bytes', () async {
      // A passport slot whose file is named .pdf but holds a PNG.
      final png = bytes(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
      expect((await contentOf(png)).kind, FileKind.png);
    });

    test('empty bytes: Right with kind unknown, not a failure', () async {
      final content = await contentOf(Uint8List(0));
      expect(content.kind, FileKind.unknown);
      expect(content.bytes, isEmpty);
    });

    test('asks for the file asked for, and every time', () async {
      when(
        () => remote.getContent(any()),
      ).thenAnswer((_) async => Uint8List(1));

      await repository.fetchContent(21);
      await repository.fetchContent(21);

      verify(() => remote.getContent(21)).called(2);
    });

    Future<Failure> failureOf(Object error) async {
      when(() => remote.getContent(any())).thenThrow(error);
      when(() => remote.getMine()).thenAnswer((_) async => _model());
      final result = await repository.fetchContent(18);
      return result.match((f) => f, (_) => fail('expected Left'));
    }

    test(
      '404 → ServerFailure(404), and the status copy is refreshed',
      () async {
        when(remote.getMine).thenAnswer((_) async => _full());
        await repository.getStatus();

        final failure = await failureOf(const ServerException(404, null));

        expect(failure, isA<ServerFailure>());
        expect((failure as ServerFailure).statusCode, 404);
        // The first read, plus the refresh after the 404.
        verify(remote.getMine).called(2);
      },
    );

    test(
      'a 404 whose refresh fails still answers ServerFailure(404)',
      () async {
        when(() => remote.getContent(any())).thenThrow(
          const ServerException(404, null),
        );
        when(remote.getMine).thenThrow(const NetworkException());

        final result = await repository.fetchContent(18);

        expect(
          result,
          isA<Left<Failure, DocumentContent>>().having(
            (left) => left.value,
            'failure',
            isA<ServerFailure>().having((f) => f.statusCode, 'status', 404),
          ),
        );
      },
    );

    test('the refresh after a 404 tells statusChanges', () async {
      when(remote.getMine).thenAnswer((_) async => _full());
      final emitted = <DocumentsStatus>[];
      final sub = repository.statusChanges.listen(emitted.add);
      await repository.getStatus();

      await failureOf(const ServerException(404, null));
      await Future<void>.delayed(Duration.zero);

      expect(emitted, hasLength(2));
      await sub.cancel();
    });

    test('another failure does not refresh the copy', () async {
      when(remote.getMine).thenAnswer((_) async => _full());
      await repository.getStatus();

      await failureOf(const NetworkException());
      await failureOf(const UnauthorizedException());

      verify(remote.getMine).called(1);
    });

    test('offline → NetworkFailure', () async {
      expect(await failureOf(const NetworkException()), isA<NetworkFailure>());
    });

    test('401 → UnauthorizedFailure', () async {
      expect(
        await failureOf(const UnauthorizedException()),
        isA<UnauthorizedFailure>(),
      );
    });

    test('a timeout → TimeoutFailure; anything else → UnknownFailure, '
        'never a throw', () async {
      expect(await failureOf(const TimeoutException()), isA<TimeoutFailure>());
      expect(
        await failureOf(const RequestCancelledException()),
        isA<UnknownFailure>(),
      );
      expect(await failureOf(StateError('boom')), isA<UnknownFailure>());
    });

    test('the log names the exception type only', () async {
      await failureOf(const NetworkException());
      final lines = verify(() => logger.warning(captureAny())).captured;
      expect(lines, ['Document content failed: NetworkException']);
    });

    test('over the captured replies: file_pdf_200 → a pdf; '
        'file_not_found_404 → ServerFailure(404); file_no_token_401 → '
        'UnauthorizedFailure', () async {
      final api = AuthApiHarness();
      addTearDown(api.dispose);
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      final real = DocumentsRepositoryImpl(
        remote: DocumentsRemoteDataSource(api.client),
        logger: logger,
      );
      api.adapter
        ..enqueue(documentsFileResponse('file_pdf_200', specimenPdf()))
        ..enqueue(documentsResponse('file_not_found_404'))
        // The refresh after the 404.
        ..enqueue(documentsResponse('mine_complete_200'))
        ..enqueue(documentsResponse('file_no_token_401'));

      final pdf = await real.fetchContent(16);
      expect(
        pdf.getOrElse((_) => throw StateError('expected content')).kind,
        FileKind.pdf,
      );
      final gone = await real.fetchContent(17);
      expect(
        gone.match((f) => f, (_) => null),
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 404),
      );
      final unauthorized = await real.fetchContent(16);
      expect(
        unauthorized,
        const Left<Failure, DocumentContent>(Failure.unauthorized()),
      );
    });
  });

  group('deleteDocument', () {
    Future<DocumentsStatus> loaded() async {
      when(remote.getMine).thenAnswer((_) async => _full());
      return _status(await repository.getStatus());
    }

    test('success: the attachment leaves the copy and statusChanges '
        'emits without it, with no new request', () async {
      await loaded();
      when(() => remote.delete(15)).thenAnswer((_) async {});
      final emitted = <DocumentsStatus>[];
      final sub = repository.statusChanges.listen(emitted.add);

      final result = await repository.deleteDocument(15);
      await Future<void>.delayed(Duration.zero);

      expect(result, const Right<Failure, Unit>(unit));
      expect(emitted, hasLength(1));
      expect(emitted.single.attachments.map((file) => file.id), [14, 16]);
      expect(emitted.single.passport?.id, 13);
      expect(emitted.single.complete, isTrue);
      expect(
        _status(await repository.getStatus()).attachments.map((f) => f.id),
        [14, 16],
      );
      verify(remote.getMine).called(1);
      await sub.cancel();
    });

    test('success: deleting the passport leaves the attachments and the '
        'status incomplete', () async {
      await loaded();
      when(() => remote.delete(13)).thenAnswer((_) async {});

      await repository.deleteDocument(13);

      final status = _status(await repository.getStatus());
      expect(status.passport, isNull);
      expect(status.attachments, hasLength(3));
      expect(status.complete, isFalse);
      expect(status.missing, isNotEmpty);
    });

    test('success: deleting the last attachment makes the status '
        'incomplete', () async {
      when(remote.getMine).thenAnswer(
        (_) async => _model(
          complete: true,
          documents: [
            _slot('Passport', [_file(13, _secret)]),
            _slot('Attachment', [_file(14)]),
          ],
        ),
      );
      await repository.getStatus();
      when(() => remote.delete(14)).thenAnswer((_) async {});

      await repository.deleteDocument(14);

      final status = _status(await repository.getStatus());
      expect(status.attachments, isEmpty);
      expect(status.complete, isFalse);
    });

    test('success with no copy in memory: nothing is emitted, the call still '
        'succeeds', () async {
      when(() => remote.delete(15)).thenAnswer((_) async {});
      final emitted = <DocumentsStatus>[];
      final sub = repository.statusChanges.listen(emitted.add);

      expect(
        await repository.deleteDocument(15),
        const Right<Failure, Unit>(unit),
      );
      await Future<void>.delayed(Duration.zero);

      expect(emitted, isEmpty);
      await sub.cancel();
    });

    test('success drops the answer of a load that began before it', () async {
      await loaded();
      final late = Completer<DocumentsMineModel>();
      when(remote.getMine).thenAnswer((_) => late.future);
      final refresh = repository.getStatus(refresh: true);
      when(() => remote.delete(15)).thenAnswer((_) async {});

      await repository.deleteDocument(15);
      // The older load still lists the file.
      late.complete(_full());
      await refresh;

      final status = _status(await repository.getStatus());
      expect(status.attachments.map((file) => file.id), [14, 16]);
    });

    test('404: the file is already gone → the copy is refreshed and the '
        'call succeeds, with no failure', () async {
      await loaded();
      when(
        () => remote.delete(15),
      ).thenThrow(const ServerException(404, 'Document not found.'));
      when(remote.getMine).thenAnswer(
        (_) async => _model(
          complete: true,
          documents: [
            _slot('Passport', [_file(13, _secret)]),
            _slot('Attachment', [_file(14), _file(16)]),
          ],
        ),
      );

      final result = await repository.deleteDocument(15);

      expect(result, const Right<Failure, Unit>(unit));
      verify(remote.getMine).called(2);
      expect(
        _status(await repository.getStatus()).attachments.map((f) => f.id),
        [14, 16],
      );
    });

    test('404 whose refresh fails: the file still leaves the copy', () async {
      await loaded();
      when(() => remote.delete(15)).thenThrow(const ServerException(404, null));
      when(remote.getMine).thenThrow(const NetworkException());
      final emitted = <DocumentsStatus>[];
      final sub = repository.statusChanges.listen(emitted.add);

      final result = await repository.deleteDocument(15);
      await Future<void>.delayed(Duration.zero);

      expect(result, const Right<Failure, Unit>(unit));
      expect(emitted.single.attachments.map((file) => file.id), [14, 16]);
      await sub.cancel();
    });

    Future<Failure> failureOf(Object error) async {
      await loaded();
      when(() => remote.delete(any())).thenThrow(error);
      final result = await repository.deleteDocument(15);
      return result.match((f) => f, (_) => fail('expected Left'));
    }

    test('401 → UnauthorizedFailure', () async {
      expect(
        await failureOf(const UnauthorizedException()),
        isA<UnauthorizedFailure>(),
      );
    });

    test('offline → NetworkFailure', () async {
      expect(await failureOf(const NetworkException()), isA<NetworkFailure>());
    });

    test('a timeout → TimeoutFailure', () async {
      expect(await failureOf(const TimeoutException()), isA<TimeoutFailure>());
    });

    test('a 500 → ServerFailure(500)', () async {
      final failure = await failureOf(const ServerException(500, null));
      expect(failure, isA<ServerFailure>());
      expect((failure as ServerFailure).statusCode, 500);
    });

    test(
      'a cancel or any other error → UnknownFailure, never a throw',
      () async {
        expect(
          await failureOf(const RequestCancelledException()),
          isA<UnknownFailure>(),
        );
        expect(await failureOf(StateError('boom')), isA<UnknownFailure>());
      },
    );

    test('a failure leaves the copy and emits nothing', () async {
      await loaded();
      final emitted = <DocumentsStatus>[];
      final sub = repository.statusChanges.listen(emitted.add);
      when(() => remote.delete(15)).thenThrow(const NetworkException());

      await repository.deleteDocument(15);
      await Future<void>.delayed(Duration.zero);

      expect(emitted, isEmpty);
      expect(_status(await repository.getStatus()).attachments, hasLength(3));
      await sub.cancel();
    });

    test('the log names the exception type only', () async {
      await failureOf(const NetworkException());
      final lines = verify(() => logger.warning(captureAny())).captured;
      expect(lines, ['Document delete failed: NetworkException']);
    });

    test('a student who left meanwhile gets nothing in the new copy', () async {
      await loaded();
      final reply = Completer<void>();
      when(() => remote.delete(15)).thenAnswer((_) => reply.future);
      final pending = repository.deleteDocument(15);

      await repository.onSignedOut();
      reply.complete();
      await pending;

      final emitted = <DocumentsStatus>[];
      final sub = repository.statusChanges.listen(emitted.add);
      await Future<void>.delayed(Duration.zero);
      expect(emitted, isEmpty);
      // The copy was cleared by the sign-out: the next read asks again.
      when(remote.getMine).thenAnswer((_) async => _model(complete: true));
      await repository.getStatus();
      verify(remote.getMine).called(2);
      await sub.cancel();
    });

    test('over the captured replies: delete_200 succeeds, '
        'delete_not_found_404 succeeds after a refresh, '
        'delete_no_token_401 → UnauthorizedFailure', () async {
      final api = AuthApiHarness();
      addTearDown(api.dispose);
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      final real = DocumentsRepositoryImpl(
        remote: DocumentsRemoteDataSource(api.client),
        logger: logger,
      );
      api.adapter
        ..enqueue(documentsResponse('delete_200'))
        ..enqueue(documentsResponse('delete_not_found_404'))
        ..enqueue(documentsResponse('mine_passport_only_200'))
        ..enqueue(documentsResponse('delete_no_token_401'));

      expect(await real.deleteDocument(14), const Right<Failure, Unit>(unit));
      expect(await real.deleteDocument(14), const Right<Failure, Unit>(unit));
      expect(
        api.adapter.requests.map((r) => '${r.method} ${r.path}'),
        [
          'DELETE /api/Documents/14',
          'DELETE /api/Documents/14',
          'GET /api/Documents/mine',
        ],
      );
      expect(
        await real.deleteDocument(14),
        const Left<Failure, Unit>(Failure.unauthorized()),
      );
    });
  });
}
