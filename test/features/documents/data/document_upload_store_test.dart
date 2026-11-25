import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/document_upload_store.dart';
import 'package:apply_uni_app/features/documents/data/models/uploaded_document_model.dart';
import 'package:apply_uni_app/features/documents/data/picked_file_discarder.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

class _MockRemote extends Mock implements DocumentsRemoteDataSource {}

class _MockRepository extends Mock implements DocumentsRepository {}

class _MockDiscarder extends Mock implements PickedFileDiscarder {}

const _secretName = 'secret-passport-name.jpg';

PickedFile _file(String path, {String name = _secretName}) =>
    PickedFile(name: name, lengthInBytes: 10, kind: FileKind.jpg, path: path);

/// One call of `upload`, held open until a test answers it.
class _Call {
  _Call(this.type, this.file, this.onProgress, this.token) {
    // A cancel ends the call the way the real client does.
    unawaited(
      token.whenCancel.then((_) {
        if (!reply.isCompleted) {
          reply.completeError(const RequestCancelledException());
        }
      }),
    );
  }

  final DocumentType type;
  final PickedFile file;
  final void Function(UploadProgress)? onProgress;
  final CancelToken token;
  final Completer<UploadedDocumentModel> reply =
      Completer<UploadedDocumentModel>();

  void progress(int sent, int total) =>
      onProgress!(UploadProgress(sent: sent, total: total));

  void succeed() => reply.complete(UploadedDocumentModel(type: type.wireValue));

  void fail(Object error) => reply.completeError(error);
}

void main() {
  late _MockRemote remote;
  late _MockRepository repository;
  late _MockDiscarder discarder;
  late MockConnectivityService connectivity;
  late MockAppLogger logger;
  late DocumentUploadStore store;
  late List<_Call> calls;
  late Completer<void>? reloadGate;
  late List<String> order;

  setUpAll(() {
    registerFallbackValue(DocumentType.passport);
    registerFallbackValue(_file('/fallback'));
  });

  setUp(() {
    remote = _MockRemote();
    repository = _MockRepository();
    discarder = _MockDiscarder();
    connectivity = MockConnectivityService();
    logger = MockAppLogger();
    calls = [];
    reloadGate = null;
    order = [];
    when(
      () => remote.upload(
        type: any(named: 'type'),
        file: any(named: 'file'),
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((invocation) {
      final call = _Call(
        invocation.namedArguments[#type]! as DocumentType,
        invocation.namedArguments[#file]! as PickedFile,
        invocation.namedArguments[#onProgress]
            as void Function(UploadProgress)?,
        invocation.namedArguments[#cancelToken]! as CancelToken,
      );
      calls.add(call);
      return call.reply.future;
    });
    when(() => repository.getStatus(refresh: true)).thenAnswer((_) async {
      order.add('reload');
      await reloadGate?.future;
      return const Right(DocumentsStatus(complete: false));
    });
    when(() => discarder.discard(any())).thenAnswer((_) async {
      order.add('discard');
    });
    when(() => discarder.clearPickerCache()).thenAnswer((_) async {
      order.add('clearCache');
    });
    when(
      connectivity.currentStatus,
    ).thenAnswer((_) async => ConnectivityStatus.online);
    store = DocumentUploadStore(
      remote: remote,
      repository: repository,
      discarder: discarder,
      connectivity: connectivity,
      logger: logger,
    );
  });

  Future<void> settle() => pumpEventQueue();

  /// Listens to the jobs stream; the first entry is the value on listen.
  List<Map<DocumentType, UploadJob>> watch() {
    final seen = <Map<DocumentType, UploadJob>>[];
    final subscription = store.jobs.listen(seen.add);
    addTearDown(subscription.cancel);
    return seen;
  }

  Future<UploadStartResult> startPassport([String path = '/p.jpg']) async {
    final result = await store.start(DocumentType.passport, _file(path));
    await settle();
    return result;
  }

  UploadJob? jobOf(
    DocumentType type,
    List<Map<DocumentType, UploadJob>> seen,
  ) => seen.last[type];

  group('start', () {
    test('a listener gets the current map first, then each change', () async {
      final early = watch();
      await settle();
      expect(early, [<DocumentType, UploadJob>{}]);

      await startPassport();
      final late = watch();
      await settle();

      expect(late.single.keys, [DocumentType.passport]);
      expect(early.length, 2);
      expect(
        jobOf(DocumentType.passport, early),
        const UploadJob(
          type: DocumentType.passport,
          fileName: _secretName,
          state: UploadJobUploading(),
        ),
      );
    });

    test('makes an uploading job with no progress and returns started '
        'without waiting for the send', () async {
      final seen = watch();

      final result = await startPassport();

      expect(result, UploadStartResult.started);
      expect(calls, hasLength(1));
      expect(calls.single.type, DocumentType.passport);
      expect(calls.single.file.path, '/p.jpg');
      final job = jobOf(DocumentType.passport, seen)!;
      expect(job.state, const UploadJobUploading());
      expect(job.progress, isNull);
      expect(job.fileName, _secretName);
    });

    test('keeps one job per type, and two types run at once', () async {
      final seen = watch();

      await startPassport();
      final result = await store.start(
        DocumentType.attachment,
        _file('/a.pdf'),
      );
      await settle();

      expect(result, UploadStartResult.started);
      expect(calls.map((c) => c.type), [
        DocumentType.passport,
        DocumentType.attachment,
      ]);
      expect(calls[0].token, isNot(same(calls[1].token)));
      expect(seen.last.keys, [DocumentType.passport, DocumentType.attachment]);
    });

    test('a double start sends once: busy, and the second file is '
        'discarded', () async {
      await startPassport();

      final result = await store.start(
        DocumentType.passport,
        _file('/second.jpg'),
      );

      expect(result, UploadStartResult.busy);
      expect(calls, hasLength(1));
      verify(() => discarder.discard(_file('/second.jpg'))).called(1);
      verifyNever(() => discarder.discard(_file('/p.jpg')));
    });

    test('busy with the very file the job holds does not delete it', () async {
      await startPassport();

      final result = await store.start(DocumentType.passport, _file('/p.jpg'));

      expect(result, UploadStartResult.busy);
      verifyNever(() => discarder.discard(any()));
    });

    test('a failed job does not block: the new file replaces it and the old '
        'file is discarded', () async {
      final seen = watch();
      await startPassport();
      calls.single.fail(const NetworkException());
      await settle();
      expect(jobOf(DocumentType.passport, seen)?.state, isA<UploadJobFailed>());

      final result = await store.start(
        DocumentType.passport,
        _file('/other.jpg', name: 'other.jpg'),
      );
      await settle();

      expect(result, UploadStartResult.started);
      expect(calls, hasLength(2));
      expect(calls.last.file.path, '/other.jpg');
      final job = jobOf(DocumentType.passport, seen)!;
      expect(job.state, const UploadJobUploading());
      expect(job.fileName, 'other.jpg');
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
      verifyNever(
        () => discarder.discard(_file('/other.jpg', name: 'other.jpg')),
      );
      verifyNever(() => discarder.clearPickerCache());
    });

    test('a failed job given its own file again keeps that file', () async {
      final seen = watch();
      await startPassport();
      calls.single.fail(const NetworkException());
      await settle();

      final result = await store.start(DocumentType.passport, _file('/p.jpg'));
      await settle();

      expect(result, UploadStartResult.started);
      expect(calls, hasLength(2));
      expect(
        jobOf(DocumentType.passport, seen)?.state,
        isA<UploadJobUploading>(),
      );
      verifyNever(() => discarder.discard(any()));
    });

    test('offline with a failed job: the failed job and its file stay, the '
        'new file goes', () async {
      final seen = watch();
      await startPassport();
      calls.single.fail(const NetworkException());
      await settle();
      when(
        connectivity.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.offline);

      final result = await store.start(
        DocumentType.passport,
        _file('/other.jpg'),
      );

      expect(result, UploadStartResult.offline);
      expect(jobOf(DocumentType.passport, seen)?.state, isA<UploadJobFailed>());
      verify(() => discarder.discard(_file('/other.jpg'))).called(1);
      verifyNever(() => discarder.discard(_file('/p.jpg')));
    });

    test('a done job (the reload still running) makes a start busy', () async {
      reloadGate = Completer<void>();
      final seen = watch();
      await startPassport();
      calls.single.succeed();
      await settle();
      expect(jobOf(DocumentType.passport, seen)?.state, isA<UploadJobDone>());

      final result = await store.start(
        DocumentType.passport,
        _file('/other.jpg'),
      );

      expect(result, UploadStartResult.busy);
      verify(() => discarder.discard(_file('/other.jpg'))).called(1);
      reloadGate!.complete();
    });

    test('offline refuses: no job, no send, the file is discarded', () async {
      when(
        connectivity.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.offline);
      final seen = watch();

      final result = await startPassport();

      expect(result, UploadStartResult.offline);
      expect(calls, isEmpty);
      expect(seen.last, isEmpty);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });

    test('two starts of one type racing on the connection check send '
        'once', () async {
      final first = store.start(DocumentType.passport, _file('/1.jpg'));
      final second = store.start(DocumentType.passport, _file('/2.jpg'));

      expect(
        await Future.wait([first, second]),
        [UploadStartResult.started, UploadStartResult.busy],
      );
      expect(calls, hasLength(1));
    });
  });

  group('progress', () {
    test('emits only when the whole percent changes', () async {
      final seen = watch();
      await startPassport();
      final before = seen.length;

      calls.single.progress(1, 1000); // 0.1 % -> 0
      await settle();
      calls.single.progress(5, 1000); // 0.5 % -> still 0
      calls.single.progress(9, 1000); // 0.9 % -> still 0
      await settle();
      expect(seen.length, before + 1);
      expect(
        jobOf(DocumentType.passport, seen)!.progress,
        closeTo(0.001, 1e-9),
      );

      calls.single.progress(500, 1000);
      calls.single.progress(504, 1000); // same 50 %
      calls.single.progress(510, 1000);
      await settle();

      expect(seen.length, before + 3);
      expect(jobOf(DocumentType.passport, seen)!.progress, 0.51);
    });

    test('from 100 % until the reply the progress is null', () async {
      final seen = watch();
      await startPassport();
      calls.single.progress(50, 100);
      await settle();

      calls.single.progress(100, 100);
      await settle();

      final job = jobOf(DocumentType.passport, seen)!;
      expect(job.progress, isNull);
      expect(job.state, const UploadJobUploading());
    });

    test(
      'an unknown total keeps the progress null and emits nothing',
      () async {
        final seen = watch();
        await startPassport();
        final before = seen.length;

        calls.single.progress(10, -1);
        await settle();

        expect(seen.length, before);
      },
    );

    test('progress after the job is gone is ignored', () async {
      final seen = watch();
      await startPassport();
      await store.cancel(DocumentType.passport);
      await settle();
      final before = seen.length;

      calls.single.progress(50, 100);
      await settle();

      expect(seen.length, before);
    });
  });

  group('a 200', () {
    test('done, then the list reloads, then the job is dropped and its file '
        'discarded', () async {
      final seen = watch();
      final gate = reloadGate = Completer<void>();
      await startPassport();
      calls.single.progress(50, 100);

      calls.single.succeed();
      await settle();

      // While the reload runs the job is done.
      expect(jobOf(DocumentType.passport, seen)!.state, const UploadJobDone());
      expect(jobOf(DocumentType.passport, seen)!.progress, isNull);
      verifyNever(() => discarder.discard(any()));

      gate.complete();
      await settle();

      expect(seen.last, isEmpty);
      expect(order, ['reload', 'discard', 'clearCache']);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });

    test('a reload that fails still drops the job and discards the '
        'file', () async {
      when(
        () => repository.getStatus(refresh: true),
      ).thenAnswer((_) async => const Left(Failure.network()));
      final seen = watch();
      await startPassport();

      calls.single.succeed();
      await settle();

      expect(seen.last, isEmpty);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });
  });

  group('failures', () {
    test('a network error: failed, with the file and the last progress '
        'kept', () async {
      final seen = watch();
      await startPassport();
      calls.single.progress(40, 100);
      await settle();

      calls.single.fail(const NetworkException());
      await settle();

      final job = jobOf(DocumentType.passport, seen)!;
      expect(job.state, const UploadJobFailed(UploadFailure.network));
      expect(job.progress, 0.4);
      verifyNever(() => discarder.discard(any()));
      verifyNever(() => repository.getStatus(refresh: true));
    });

    test('too large, timeout and server map to their failure', () async {
      final seen = watch();
      final cases = <(Object, UploadFailure)>[
        (
          const ServerException(400, 'File is too large'),
          UploadFailure.tooLarge,
        ),
        (const TimeoutException(), UploadFailure.timeout),
        (const ServerException(500, null), UploadFailure.server),
      ];
      for (final (error, failure) in cases) {
        await store.start(DocumentType.passport, _file('/p.jpg'));
        await settle();
        calls.last.fail(error);
        await settle();
        expect(
          jobOf(DocumentType.passport, seen)!.state,
          UploadJobFailed(failure),
        );
        await store.dismiss(DocumentType.passport);
      }
    });

    test('a 401 drops the job and discards the file', () async {
      final seen = watch();
      await startPassport();

      calls.single.fail(const UnauthorizedException());
      await settle();

      expect(seen.last, isEmpty);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });

    test('logs the type and the reason, never the name or the path', () async {
      await startPassport();
      calls.single.fail(const NetworkException());
      await settle();

      final logged = verify(() => logger.warning(captureAny())).captured;
      expect(logged, ['passport upload failed: network']);
      expect(logged.join(), isNot(contains(_secretName)));
      expect(logged.join(), isNot(contains('/p.jpg')));
    });
  });

  group('retry', () {
    test('reuses the same file with a fresh token and no progress', () async {
      final seen = watch();
      await startPassport();
      calls.single.progress(40, 100);
      calls.single.fail(const NetworkException());
      await settle();

      await store.retry(DocumentType.passport);
      await settle();

      expect(calls, hasLength(2));
      expect(calls[1].file, calls[0].file);
      expect(calls[1].token, isNot(same(calls[0].token)));
      final job = jobOf(DocumentType.passport, seen)!;
      expect(job.state, const UploadJobUploading());
      expect(job.progress, isNull);
      verifyNever(() => discarder.discard(any()));
    });

    test('a retry that succeeds finishes like a first send', () async {
      final seen = watch();
      await startPassport();
      calls.single.fail(const NetworkException());
      await settle();
      await store.retry(DocumentType.passport);
      await settle();

      calls[1].succeed();
      await settle();

      expect(seen.last, isEmpty);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });

    test(
      'only from failed: a running job and an empty slot do nothing',
      () async {
        await store.retry(DocumentType.attachment);
        await startPassport();
        await store.retry(DocumentType.passport);
        await settle();

        expect(calls, hasLength(1));
      },
    );

    test('the failed run cannot touch the retried job', () async {
      final seen = watch();
      await startPassport();
      final old = calls.single..fail(const NetworkException());
      await settle();
      await store.retry(DocumentType.passport);
      await settle();

      old.progress(90, 100);
      await settle();

      expect(jobOf(DocumentType.passport, seen)!.progress, isNull);
    });
  });

  group('cancel and dismiss', () {
    test(
      'cancel stops the call; the job goes and its file is deleted',
      () async {
        final seen = watch();
        await startPassport();

        await store.cancel(DocumentType.passport);
        await settle();

        expect(calls.single.token.isCancelled, isTrue);
        expect(seen.last, isEmpty);
        verify(() => discarder.discard(_file('/p.jpg'))).called(1);
        verifyNever(() => repository.getStatus(refresh: true));
      },
    );

    test('cancelling a failed job acts as dismiss', () async {
      final seen = watch();
      await startPassport();
      calls.single.fail(const NetworkException());
      await settle();

      await store.cancel(DocumentType.passport);

      expect(seen.last, isEmpty);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });

    test('dismiss removes a failed job and deletes its file', () async {
      final seen = watch();
      await startPassport();
      calls.single.fail(const NetworkException());
      await settle();

      await store.dismiss(DocumentType.passport);

      expect(seen.last, isEmpty);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });

    test('dismiss does nothing for a running job or an empty slot', () async {
      final seen = watch();
      await startPassport();

      await store.dismiss(DocumentType.passport);
      await store.dismiss(DocumentType.attachment);
      await store.cancel(DocumentType.attachment);

      expect(seen.last.keys, [DocumentType.passport]);
      verifyNever(() => discarder.discard(any()));
    });

    test('a reply after the cancel is ignored', () async {
      await startPassport();
      final call = calls.single;
      await store.cancel(DocumentType.passport);
      await settle();

      // A 200 that crossed the cancel on the wire: nothing to reload for.
      expect(call.reply.isCompleted, isTrue);
      verifyNever(() => repository.getStatus(refresh: true));
    });

    test('the picker cache is wiped only when no job is left', () async {
      await startPassport();
      await store.start(DocumentType.attachment, _file('/a.pdf'));
      await settle();
      calls[0].fail(const NetworkException());
      calls[1].fail(const NetworkException());
      await settle();

      await store.dismiss(DocumentType.passport);
      verifyNever(() => discarder.clearPickerCache());

      await store.dismiss(DocumentType.attachment);
      verify(() => discarder.clearPickerCache()).called(1);
    });
  });

  group('sign-out and expiry', () {
    for (final (name, end) in <(String, Future<void> Function())>[
      ('sign-out', () => store.onSignedOut()),
      ('session expiry', () => store.onSessionExpired()),
    ]) {
      test('$name cancels every token, discards every file and empties the '
          'map', () async {
        final seen = watch();
        await startPassport();
        await store.start(DocumentType.attachment, _file('/a.pdf'));
        await settle();

        await end();
        await settle();

        expect(calls.every((c) => c.token.isCancelled), isTrue);
        expect(seen.last, isEmpty);
        verify(() => discarder.discard(_file('/p.jpg'))).called(1);
        verify(() => discarder.discard(_file('/a.pdf'))).called(1);
        verify(() => discarder.clearPickerCache()).called(1);
      });

      test('$name: a late reply, even a 200, does not bring a job back or '
          'reload', () async {
        final seen = watch();
        await startPassport();
        final call = calls.single;
        await end();
        await settle();
        final before = seen.length;

        // The real client throws on a cancel, but a reply that was already
        // on its way must be ignored too.
        call.progress(50, 100);
        if (!call.reply.isCompleted) call.succeed();
        await settle();

        expect(seen.length, before);
        expect(seen.last, isEmpty);
        verifyNever(() => repository.getStatus(refresh: true));
      });
    }

    test('a reply that lands during the reload of a cleared job leaves '
        'nothing behind', () async {
      final seen = watch();
      final gate = reloadGate = Completer<void>();
      await startPassport();
      calls.single.succeed();
      await settle();

      await store.onSignedOut();
      gate.complete();
      await settle();

      expect(seen.last, isEmpty);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });

    test('with nothing running it just wipes the picker cache', () async {
      await store.onSignedOut();

      verify(() => discarder.clearPickerCache()).called(1);
      verifyNever(() => discarder.discard(any()));
    });
  });

  test('the emitted maps cannot be changed', () async {
    final seen = watch();
    await startPassport();

    expect(
      () => seen.last[DocumentType.attachment] = seen.last.values.first,
      throwsUnsupportedError,
    );
  });
}
