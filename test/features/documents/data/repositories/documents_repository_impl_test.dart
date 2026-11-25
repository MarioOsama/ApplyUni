import 'dart:async' show Completer;

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/models/document_slot_model.dart';
import 'package:apply_uni_app/features/documents/data/models/documents_mine_model.dart';
import 'package:apply_uni_app/features/documents/data/repositories/documents_repository_impl.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/mocks.dart';
import '../../../auth/auth_api_harness.dart';
import '../../documents_fixtures.dart';

class _MockRemote extends Mock implements DocumentsRemoteDataSource {}

const _secret = 'ali-secret-passport.jpg';

DocumentsMineModel _model({
  bool complete = false,
  List<DocumentSlotModel>? documents,
}) => DocumentsMineModel(
  complete: complete,
  documents:
      documents ??
      const [
        DocumentSlotModel(
          type: 'Passport',
          uploaded: true,
          fileName: _secret,
          createdDate: '2026-11-25T13:09:08',
        ),
        DocumentSlotModel(type: 'Attachment'),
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
      expect(status.attachment, isNull);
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
                documents: const [
                  DocumentSlotModel(
                    type: 'Passport',
                    uploaded: true,
                    fileName: 'a.jpg',
                  ),
                  DocumentSlotModel(
                    type: 'Attachment',
                    uploaded: true,
                    fileName: 'b.pdf',
                  ),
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

    test('mine_no_token_401 → UnauthorizedFailure', () async {
      api.adapter.enqueue(documentsResponse('mine_no_token_401'));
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

  group('later stories', () {
    test('fetchContent returns an UnknownFailure until T055', () async {
      expect(
        await repository.fetchContent(DocumentType.passport),
        const Left<Failure, Object>(Failure.unknown()),
      );
    });

    test('deleteDocument returns an UnknownFailure until T062', () async {
      expect(
        await repository.deleteDocument(DocumentType.attachment),
        const Left<Failure, Unit>(Failure.unknown()),
      );
    });
  });
}
