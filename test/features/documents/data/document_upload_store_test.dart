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
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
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

StoredDocument _stored(int id, String name) => StoredDocument(
  id: id,
  type: DocumentType.attachment,
  fileName: name,
  kind: FileKind.pdf,
);

DocumentsStatus _status(
  List<StoredDocument> attachments, {
  int maxAttachments = 10,
}) => DocumentsStatus(
  complete: false,
  attachments: attachments,
  maxAttachments: maxAttachments,
);

// [count] listed attachments with ids 100 up and other names.
DocumentsStatus _filled(int count, {int maxAttachments = 10}) => _status([
  for (var i = 0; i < count; i++) _stored(100 + i, 'listed-$i.pdf'),
], maxAttachments: maxAttachments);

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
  // What the session's copy of the list says (`getStatus()`), and what a
  // reload (`getStatus(refresh: true)`) brings; null makes it fail.
  late DocumentsStatus? listed;
  late DocumentsStatus? reloaded;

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
    listed = const DocumentsStatus(complete: false);
    reloaded = const DocumentsStatus(complete: false);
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
    when(() => repository.getStatus()).thenAnswer((_) async {
      final status = listed;
      return status == null ? const Left(Failure.network()) : Right(status);
    });
    when(() => repository.getStatus(refresh: true)).thenAnswer((_) async {
      order.add('reload');
      await reloadGate?.future;
      final status = reloaded;
      return status == null ? const Left(Failure.network()) : Right(status);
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
  List<List<UploadJob>> watch() {
    final seen = <List<UploadJob>>[];
    final subscription = store.jobs.listen(seen.add);
    addTearDown(subscription.cancel);
    return seen;
  }

  Future<UploadStartResult> startPassport([String path = '/p.jpg']) async {
    final result = await store.start(DocumentType.passport, _file(path));
    await settle();
    return result;
  }

  UploadJob? jobOf(DocumentType type, List<List<UploadJob>> seen) =>
      seen.last.where((job) => job.type == type).firstOrNull;

  List<UploadJob> jobsOf(DocumentType type, List<List<UploadJob>> seen) => [
    for (final job in seen.last)
      if (job.type == type) job,
  ];

  Future<UploadStartResult> startAttachment(
    String path, {
    String? name,
  }) async {
    final result = await store.start(
      DocumentType.attachment,
      _file(path, name: name ?? path.substring(1)),
    );
    await settle();
    return result;
  }

  group('start', () {
    test('a listener gets the current list first, then each change', () async {
      final early = watch();
      await settle();
      expect(early, [<UploadJob>[]]);

      await startPassport();
      final late = watch();
      await settle();

      expect(late.single.map((job) => job.type), [DocumentType.passport]);
      expect(early.length, 2);
      expect(
        jobOf(DocumentType.passport, early),
        const UploadJob(
          id: 1,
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

    test('keeps one passport job, and a passport and an attachment run at '
        'once', () async {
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
      expect(seen.last.map((job) => job.type), [
        DocumentType.passport,
        DocumentType.attachment,
      ]);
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
      await store.cancel(1);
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
        await store.dismiss(jobOf(DocumentType.passport, seen)!.id);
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

      await store.retry(1);
      await settle();

      expect(calls, hasLength(2));
      expect(calls[1].file, calls[0].file);
      expect(calls[1].token, isNot(same(calls[0].token)));
      final job = jobOf(DocumentType.passport, seen)!;
      expect(job.state, const UploadJobUploading());
      expect(job.progress, isNull);
      verifyNever(() => discarder.discard(any()));
    });

    test(
      'a retry keeps the job id, and each new job takes the next one',
      () async {
        final seen = watch();
        await startPassport();
        final first = jobOf(DocumentType.passport, seen)!.id;
        calls.single.fail(const NetworkException());
        await settle();
        await store.retry(first);
        await settle();
        expect(jobOf(DocumentType.passport, seen)!.id, first);

        await store.start(DocumentType.attachment, _file('/a.pdf'));
        await settle();
        final second = jobOf(DocumentType.attachment, seen)!.id;
        expect(second, isNot(first));
        expect(second, greaterThan(first));
      },
    );

    test('a retry that succeeds finishes like a first send', () async {
      final seen = watch();
      await startPassport();
      calls.single.fail(const NetworkException());
      await settle();
      await store.retry(1);
      await settle();

      calls[1].succeed();
      await settle();

      expect(seen.last, isEmpty);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });

    test(
      'only from failed: a running job and an empty slot do nothing',
      () async {
        await store.retry(99);
        await startPassport();
        await store.retry(1);
        await settle();

        expect(calls, hasLength(1));
      },
    );

    test('the failed run cannot touch the retried job', () async {
      final seen = watch();
      await startPassport();
      final old = calls.single..fail(const NetworkException());
      await settle();
      await store.retry(1);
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

        await store.cancel(1);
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

      await store.cancel(1);

      expect(seen.last, isEmpty);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });

    test('dismiss removes a failed job and deletes its file', () async {
      final seen = watch();
      await startPassport();
      calls.single.fail(const NetworkException());
      await settle();

      await store.dismiss(1);

      expect(seen.last, isEmpty);
      verify(() => discarder.discard(_file('/p.jpg'))).called(1);
    });

    test('dismiss does nothing for a running job or an empty slot', () async {
      final seen = watch();
      await startPassport();

      await store.dismiss(1);
      await store.dismiss(99);
      await store.cancel(99);

      expect(seen.last.map((job) => job.type), [DocumentType.passport]);
      verifyNever(() => discarder.discard(any()));
    });

    test('a reply after the cancel is ignored', () async {
      await startPassport();
      final call = calls.single;
      await store.cancel(1);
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

      await store.dismiss(1);
      verifyNever(() => discarder.clearPickerCache());

      await store.dismiss(2);
      verify(() => discarder.clearPickerCache()).called(1);
    });
  });

  group('sign-out and expiry', () {
    for (final (name, end) in <(String, Future<void> Function())>[
      ('sign-out', () => store.onSignedOut()),
      ('session expiry', () => store.onSessionExpired()),
    ]) {
      test('$name cancels every token, discards every file and empties the '
          'list', () async {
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

  group('several attachments', () {
    test('any number run at once, each with its own id, token and file, in '
        'the order they started', () async {
      final seen = watch();

      for (final path in ['/a.pdf', '/b.pdf', '/c.pdf']) {
        expect(await startAttachment(path), UploadStartResult.started);
      }

      expect(calls, hasLength(3));
      expect(calls.map((c) => c.file.path), ['/a.pdf', '/b.pdf', '/c.pdf']);
      expect(calls.map((c) => c.token).toSet(), hasLength(3));
      expect(seen.last.map((job) => job.id), [1, 2, 3]);
      expect(
        seen.last.every((job) => job.state is UploadJobUploading),
        isTrue,
      );
    });

    test(
      'an attachment is never busy, even with the same file twice',
      () async {
        await startAttachment('/a.pdf');

        final result = await startAttachment('/a.pdf');

        expect(result, UploadStartResult.started);
        expect(calls, hasLength(2));
      },
    );

    test('a passport and attachments run together', () async {
      final seen = watch();
      await startPassport();
      await startAttachment('/a.pdf');
      await startAttachment('/b.pdf');

      expect(seen.last.map((job) => job.type), [
        DocumentType.passport,
        DocumentType.attachment,
        DocumentType.attachment,
      ]);
      expect(calls, hasLength(3));
    });

    test('progress, failure and a 200 belong to their own job', () async {
      final seen = watch();
      await startAttachment('/a.pdf');
      await startAttachment('/b.pdf');

      calls[0].progress(50, 100);
      calls[1].fail(const NetworkException());
      await settle();

      final jobs = jobsOf(DocumentType.attachment, seen);
      expect(jobs[0].progress, 0.5);
      expect(jobs[0].state, const UploadJobUploading());
      expect(jobs[1].state, const UploadJobFailed(UploadFailure.network));

      calls[0].succeed();
      await settle();

      expect(seen.last.map((job) => job.id), [2]);
      verify(() => discarder.discard(_file('/a.pdf', name: 'a.pdf'))).called(1);
      verifyNever(() => discarder.discard(_file('/b.pdf', name: 'b.pdf')));
    });

    test('cancel and dismiss of one job leave the others and delete only its '
        'file', () async {
      final seen = watch();
      await startAttachment('/a.pdf');
      await startAttachment('/b.pdf');
      await startAttachment('/c.pdf');
      calls[2].fail(const NetworkException());
      await settle();

      await store.cancel(1);
      await settle();
      await store.dismiss(3);
      await settle();

      expect(seen.last.map((job) => job.id), [2]);
      expect(calls[0].token.isCancelled, isTrue);
      expect(calls[1].token.isCancelled, isFalse);
      verify(() => discarder.discard(_file('/a.pdf', name: 'a.pdf'))).called(1);
      verify(() => discarder.discard(_file('/c.pdf', name: 'c.pdf'))).called(1);
      verifyNever(() => discarder.discard(_file('/b.pdf', name: 'b.pdf')));
      // Job 2 still holds its file, so the picker's cache stays.
      verifyNever(() => discarder.clearPickerCache());
    });

    test('sign-out stops all of them', () async {
      final seen = watch();
      await startAttachment('/a.pdf');
      await startAttachment('/b.pdf');
      await startAttachment('/c.pdf');

      await store.onSignedOut();
      await settle();

      expect(calls.every((c) => c.token.isCancelled), isTrue);
      expect(seen.last, isEmpty);
      verify(() => discarder.discard(any())).called(3);
    });
  });

  group('the limit', () {
    test('listed attachments plus running ones at the maximum: limitReached, '
        'nothing sent, the file discarded', () async {
      listed = _filled(8);
      await startAttachment('/a.pdf');
      await startAttachment('/b.pdf');

      final result = await startAttachment('/c.pdf');

      expect(result, UploadStartResult.limitReached);
      expect(calls, hasLength(2));
      verify(() => discarder.discard(_file('/c.pdf', name: 'c.pdf'))).called(1);
    });

    test("the maximum is the server's, not a constant", () async {
      listed = _filled(2, maxAttachments: 3);
      expect(await startAttachment('/a.pdf'), UploadStartResult.started);

      expect(await startAttachment('/b.pdf'), UploadStartResult.limitReached);
    });

    test('a failed job still holds its place', () async {
      listed = _filled(9);
      await startAttachment('/a.pdf');
      calls.single.fail(const NetworkException());
      await settle();

      final result = await startAttachment('/b.pdf');

      expect(result, UploadStartResult.limitReached);
    });

    test('a done job holds its place until the list brings its file', () async {
      listed = _filled(9);
      reloadGate = Completer<void>();
      await startAttachment('/a.pdf');
      calls.single.succeed();
      await settle();

      expect(await startAttachment('/b.pdf'), UploadStartResult.limitReached);
      reloadGate!.complete();
    });

    test('a job the limit stopped holds no place: it has no Retry', () async {
      listed = _filled(9);
      reloaded = _filled(10);
      final seen = watch();
      await startAttachment('/a.pdf');
      calls.single.fail(const ServerException(400, 'any text'));
      await settle();
      expect(
        jobOf(DocumentType.attachment, seen)?.state,
        const UploadJobFailed(UploadFailure.attachmentLimit),
      );

      // A delete elsewhere freed a place: the copy of the list says 9 again.
      listed = _filled(9);
      final result = await startAttachment('/b.pdf');

      expect(result, UploadStartResult.started);
    });

    test('a cancelled job holds nothing', () async {
      listed = _filled(9);
      await startAttachment('/a.pdf');
      await store.cancel(1);
      await settle();

      expect(await startAttachment('/b.pdf'), UploadStartResult.started);
    });

    test('two attachment starts racing for the last place: one wins', () async {
      listed = _filled(9);

      final results = await Future.wait([
        store.start(DocumentType.attachment, _file('/a.pdf', name: 'a.pdf')),
        store.start(DocumentType.attachment, _file('/b.pdf', name: 'b.pdf')),
      ]);

      expect(results, [
        UploadStartResult.started,
        UploadStartResult.limitReached,
      ]);
      expect(calls, hasLength(1));
    });

    test('the passport is never limited', () async {
      listed = _filled(10);

      expect(await startPassport(), UploadStartResult.started);
    });

    test(
      'limitReached with the very file a job holds does not delete it',
      () async {
        listed = _filled(9);
        await startAttachment('/a.pdf');

        await store.start(
          DocumentType.attachment,
          _file('/a.pdf', name: 'a.pdf'),
        );

        verifyNever(() => discarder.discard(any()));
      },
    );

    test('the limit is checked before the connection', () async {
      listed = _filled(10);
      when(
        connectivity.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.offline);

      expect(await startAttachment('/a.pdf'), UploadStartResult.limitReached);
    });

    test('a list that cannot be read lets the upload go ahead', () async {
      listed = null;

      expect(await startAttachment('/a.pdf'), UploadStartResult.started);
      expect(calls, hasLength(1));
    });
  });

  group('a 400 on an attachment', () {
    const refusal = ServerException(400, 'You can keep up to 10 attachments');

    test('a full list after the refresh: attachmentLimit, and the reload '
        'ran once', () async {
      reloaded = _filled(10);
      final seen = watch();
      await startAttachment('/a.pdf');

      calls.single.fail(refusal);
      await settle();

      expect(
        jobOf(DocumentType.attachment, seen)?.state,
        const UploadJobFailed(UploadFailure.attachmentLimit),
      );
      verify(() => repository.getStatus(refresh: true)).called(1);
      verifyNever(() => discarder.discard(any()));
    });

    test(
      'a list that is not full: the usual reason, whatever the text says',
      () async {
        reloaded = _filled(3);
        final seen = watch();
        await startAttachment('/a.pdf');

        calls.single.fail(refusal);
        await settle();

        expect(
          jobOf(DocumentType.attachment, seen)?.state,
          const UploadJobFailed(UploadFailure.server),
        );
      },
    );

    test('a refresh that fails: the usual reason', () async {
      reloaded = null;
      final seen = watch();
      await startAttachment('/a.pdf');

      calls.single.fail(refusal);
      await settle();

      expect(
        jobOf(DocumentType.attachment, seen)?.state,
        const UploadJobFailed(UploadFailure.server),
      );
    });

    test('the limit comes from the list, not from the server text', () async {
      reloaded = _filled(10);
      final seen = watch();
      await startAttachment('/a.pdf');

      calls.single.fail(const ServerException(400, 'something else'));
      await settle();

      expect(
        jobOf(DocumentType.attachment, seen)?.state,
        const UploadJobFailed(UploadFailure.attachmentLimit),
      );
    });

    test('too large and "Type must be" keep their reasons and do not '
        'refresh', () async {
      final seen = watch();
      await startAttachment('/a.pdf');
      await startAttachment('/b.pdf');

      calls[0].fail(const ServerException(400, 'File is too large'));
      calls[1].fail(const ServerException(400, 'Type must be Passport'));
      await settle();

      final jobs = jobsOf(DocumentType.attachment, seen);
      expect(jobs[0].state, const UploadJobFailed(UploadFailure.tooLarge));
      expect(jobs[1].state, const UploadJobFailed(UploadFailure.server));
      verifyNever(() => repository.getStatus(refresh: true));
    });

    test('a passport 400 is plain server and reads no list', () async {
      final seen = watch();
      await startPassport();

      calls.single.fail(refusal);
      await settle();

      expect(
        jobOf(DocumentType.passport, seen)?.state,
        const UploadJobFailed(UploadFailure.server),
      );
      verifyNever(() => repository.getStatus(refresh: true));
    });

    test('a sign-out during the refresh: the job stays gone', () async {
      reloadGate = Completer<void>();
      reloaded = _filled(10);
      final seen = watch();
      await startAttachment('/a.pdf');
      calls.single.fail(refusal);
      await settle();
      // The failed state isn't shown yet: the refresh decides the reason.
      expect(
        jobOf(DocumentType.attachment, seen)?.state,
        const UploadJobUploading(),
      );

      await store.onSignedOut();
      reloadGate!.complete();
      await settle();

      expect(seen.last, isEmpty);
    });

    test('logs only the type and the reason', () async {
      reloaded = _filled(10);
      await startAttachment('/a.pdf', name: _secretName);
      calls.single.fail(refusal);
      await settle();

      final logged = verify(() => logger.warning(captureAny())).captured;
      expect(logged, ['attachment upload failed: attachmentLimit']);
      expect(logged.join(), isNot(contains(_secretName)));
    });
  });

  group('the check before an attachment Retry', () {
    Future<List<List<UploadJob>>> failedAttachment({
      DocumentsStatus? atStart,
      String name = 'scan.pdf',
      Object error = const NetworkException(),
    }) async {
      if (atStart != null) listed = atStart;
      final seen = watch();
      await startAttachment('/scan.pdf', name: name);
      calls.single.fail(error);
      await settle();
      return seen;
    }

    test('lost reply: the file is listed under a new id, so the job ends as '
        'uploaded, nothing is sent and the file goes', () async {
      final seen = await failedAttachment();
      reloaded = _status([_stored(500, 'scan.pdf')]);

      await store.retry(1);
      await settle();

      expect(calls, hasLength(1));
      expect(seen.last, isEmpty);
      expect(
        seen.any(
          (jobs) => jobs.any((job) => job.state is UploadJobDone),
        ),
        isTrue,
      );
      verify(() => repository.getStatus(refresh: true)).called(1);
      verify(
        () => discarder.discard(_file('/scan.pdf', name: 'scan.pdf')),
      ).called(1);
    });

    test(
      'the file is not listed: Retry sends, under the same job id',
      () async {
        final seen = await failedAttachment();
        reloaded = _status([_stored(500, 'other.pdf')]);

        await store.retry(1);
        await settle();

        expect(calls, hasLength(2));
        expect(calls[1].file, calls[0].file);
        expect(seen.last.single.id, 1);
        expect(seen.last.single.state, const UploadJobUploading());
      },
    );

    test('a file of the same name that was already listed at the start: '
        'Retry sends', () async {
      final seen = await failedAttachment(
        atStart: _status([_stored(7, 'scan.pdf')]),
      );
      reloaded = _status([_stored(7, 'scan.pdf')]);

      await store.retry(1);
      await settle();

      expect(calls, hasLength(2));
      expect(seen.last.single.state, const UploadJobUploading());
    });

    test(
      'names are compared exactly: a different case is another file',
      () async {
        await failedAttachment();
        reloaded = _status([_stored(500, 'SCAN.pdf')]);

        await store.retry(1);
        await settle();

        expect(calls, hasLength(2));
      },
    );

    test('the reload fails: the job stays failed with its reason and '
        'nothing is sent', () async {
      final seen = await failedAttachment(error: const TimeoutException());
      reloaded = null;

      await store.retry(1);
      await settle();

      expect(calls, hasLength(1));
      expect(
        seen.last.single.state,
        const UploadJobFailed(UploadFailure.timeout),
      );
      verifyNever(() => discarder.discard(any()));

      // Retry is still there, and works once the list does.
      reloaded = _status([]);
      await store.retry(1);
      await settle();
      expect(calls, hasLength(2));
    });

    test('two retries at once act once', () async {
      await failedAttachment();
      reloadGate = Completer<void>();

      final first = store.retry(1);
      final second = store.retry(1);
      reloadGate!.complete();
      await Future.wait([first, second]);
      await settle();

      verify(() => repository.getStatus(refresh: true)).called(1);
      expect(calls, hasLength(2));
    });

    test('a dismiss during the check: nothing is sent', () async {
      final seen = await failedAttachment();
      reloadGate = Completer<void>();

      final retry = store.retry(1);
      await store.dismiss(1);
      reloadGate!.complete();
      await retry;
      await settle();

      expect(calls, hasLength(1));
      expect(seen.last, isEmpty);
    });

    test('a sign-out during the check: nothing is sent', () async {
      await failedAttachment();
      reloadGate = Completer<void>();

      final retry = store.retry(1);
      await store.onSignedOut();
      reloadGate!.complete();
      await retry;
      await settle();

      expect(calls, hasLength(1));
    });

    test('a passport retry sends at once, with no check', () async {
      await startPassport();
      calls.single.fail(const NetworkException());
      await settle();

      await store.retry(1);
      await settle();

      expect(calls, hasLength(2));
      verifyNever(() => repository.getStatus(refresh: true));
    });

    test('a job that failed with the limit is not retried', () async {
      reloaded = _filled(10);
      await failedAttachment(error: const ServerException(400, 'x'));

      await store.retry(1);
      await settle();

      expect(calls, hasLength(1));
      // The one refresh was the 400's own.
      verify(() => repository.getStatus(refresh: true)).called(1);
    });

    test('when the list could not be read at the start, Retry cannot tell a '
        'file that was there already: it sends', () async {
      listed = null;
      await failedAttachment();
      listed = const DocumentsStatus(complete: false);
      reloaded = _status([_stored(7, 'scan.pdf')]);

      await store.retry(1);
      await settle();

      expect(calls, hasLength(2));
      verifyNever(() => repository.getStatus(refresh: true));
    });

    test('a retry that finds the file logs nothing', () async {
      await failedAttachment(name: _secretName);
      reloaded = _status([_stored(500, _secretName)]);
      clearInteractions(logger);

      await store.retry(1);
      await settle();

      verify(() => repository.getStatus(refresh: true)).called(1);
      verifyNever(() => logger.warning(any()));
      verifyNever(() => logger.error(any()));
    });
  });

  test('the emitted lists cannot be changed', () async {
    final seen = watch();
    await startPassport();

    expect(() => seen.last.add(seen.last.first), throwsUnsupportedError);
  });
}
