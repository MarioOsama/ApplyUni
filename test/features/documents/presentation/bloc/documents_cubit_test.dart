import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/cancel_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/dismiss_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/retry_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/upload_job_params.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_uploads_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetStatus extends Mock implements GetDocumentsStatusUseCase {}

class _MockWatchStatus extends Mock implements WatchDocumentsStatusUseCase {}

class _MockWatchUploads extends Mock implements WatchUploadsUseCase {}

class _MockRetry extends Mock implements RetryUploadUseCase {}

class _MockCancel extends Mock implements CancelUploadUseCase {}

class _MockDismiss extends Mock implements DismissUploadUseCase {}

class _MockDelete extends Mock implements DeleteDocumentUseCase {}

class _MockWatchConnectivity extends Mock implements WatchConnectivityUseCase {}

class _MockGetConnectivity extends Mock
    implements GetConnectivityStatusUseCase {}

const _secretPassport = 'secret-passport.jpg';
const _secretAttachment = 'secret-attachment.pdf';

const _passportId = 1;
const _attachmentId = 2;
const _passport = StoredDocument(
  id: _passportId,
  type: DocumentType.passport,
  fileName: _secretPassport,
  kind: FileKind.jpg,
);
const _attachment = StoredDocument(
  id: _attachmentId,
  type: DocumentType.attachment,
  fileName: _secretAttachment,
  kind: FileKind.pdf,
);
const _none = DocumentsStatus(complete: false);
const _onlyPassport = DocumentsStatus(passport: _passport, complete: false);
const _both = DocumentsStatus(
  passport: _passport,
  attachments: [_attachment],
  complete: true,
);

const _job = UploadJob(
  id: 1,
  type: DocumentType.passport,
  fileName: 'new-passport.png',
  state: UploadJobUploading(),
  progress: 0.4,
);

StoredDocument _attachmentNo(int id) => StoredDocument(
  id: id,
  type: DocumentType.attachment,
  fileName: 'attachment-$id.pdf',
  kind: FileKind.pdf,
);

UploadJob _attachmentJob(
  int id, {
  UploadJobState state = const UploadJobUploading(),
}) => UploadJob(
  id: id,
  type: DocumentType.attachment,
  fileName: 'new-$id.pdf',
  state: state,
);

void main() {
  late _MockGetStatus getStatus;
  late _MockWatchStatus watchStatus;
  late _MockWatchUploads watchUploads;
  late _MockRetry retry;
  late _MockCancel cancel;
  late _MockDismiss dismiss;
  late _MockDelete delete;
  late _MockWatchConnectivity watchConnectivity;
  late _MockGetConnectivity getConnectivity;
  late StreamController<DocumentsStatus> statusChanges;
  late StreamController<List<UploadJob>> uploads;
  late StreamController<ConnectivityStatus> connection;
  late DocumentsCubit cubit;

  void answer(Either<Failure, DocumentsStatus> result) =>
      when(() => getStatus(any())).thenAnswer((_) async => result);

  void online({bool value = true}) =>
      when(() => getConnectivity(any())).thenAnswer(
        (_) async => Right(
          value ? ConnectivityStatus.online : ConnectivityStatus.offline,
        ),
      );

  DocumentsCubit build() => DocumentsCubit(
    getStatus: getStatus,
    watchStatus: watchStatus,
    watchUploads: watchUploads,
    retryUpload: retry,
    cancelUpload: cancel,
    dismissUpload: dismiss,
    deleteDocument: delete,
    watchConnectivity: watchConnectivity,
    getConnectivity: getConnectivity,
  );

  List<DocumentsState> record() {
    final states = <DocumentsState>[];
    cubit.stream.listen(states.add);
    return states;
  }

  DocumentsLoaded loaded(DocumentsState state) =>
      state is DocumentsLoaded ? state : fail('expected loaded: $state');

  setUpAll(() {
    registerFallbackValue(const GetDocumentsStatusParams());
    registerFallbackValue(const NoParams());
    registerFallbackValue(const UploadJobParams(1));
    registerFallbackValue(DocumentType.passport);
  });

  setUp(() {
    getStatus = _MockGetStatus();
    watchStatus = _MockWatchStatus();
    watchUploads = _MockWatchUploads();
    retry = _MockRetry();
    cancel = _MockCancel();
    dismiss = _MockDismiss();
    delete = _MockDelete();
    when(() => delete(any())).thenAnswer((_) async => const Right(unit));
    when(() => retry(any())).thenAnswer((_) async => const Right(unit));
    when(() => cancel(any())).thenAnswer((_) async => const Right(unit));
    when(() => dismiss(any())).thenAnswer((_) async => const Right(unit));
    watchConnectivity = _MockWatchConnectivity();
    getConnectivity = _MockGetConnectivity();
    statusChanges = StreamController<DocumentsStatus>.broadcast();
    uploads = StreamController<List<UploadJob>>.broadcast();
    connection = StreamController<ConnectivityStatus>.broadcast();
    when(() => watchStatus(any())).thenAnswer((_) => statusChanges.stream);
    when(() => watchUploads(any())).thenAnswer((_) => uploads.stream);
    when(() => watchConnectivity(any())).thenAnswer((_) => connection.stream);
    online();
    cubit = build();
  });

  tearDown(() async {
    await cubit.close();
    await statusChanges.close();
    await uploads.close();
    await connection.close();
  });

  group('load', () {
    test('starts in loading and asks for nothing', () {
      expect(cubit.state, const DocumentsState.loading());
      verifyNever(() => getStatus(any()));
    });

    test('loading → loaded with both documents', () async {
      answer(const Right(_both));
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      expect(states, [
        const DocumentsState.loading(),
        const DocumentsState.loaded(status: _both),
      ]);
      expect(loaded(cubit.state).isEmpty, isFalse);
      verify(() => getStatus(const GetDocumentsStatusParams())).called(1);
    });

    test('both slots empty → loaded, and D.10 (isEmpty)', () async {
      answer(const Right(_none));

      await cubit.load();

      expect(loaded(cubit.state).isEmpty, isTrue);
    });

    test('one slot filled → not empty', () async {
      answer(const Right(_onlyPassport));

      await cubit.load();

      expect(loaded(cubit.state).isEmpty, isFalse);
    });

    test('empty slots with an upload in progress → not empty', () async {
      answer(const Right(_none));
      await cubit.load();

      uploads.add([_job]);
      await pumpEventQueue();

      expect(loaded(cubit.state).isEmpty, isFalse);
    });

    test('a server error → failure', () async {
      answer(const Left(Failure.server(statusCode: 500)));
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      expect(states, [
        const DocumentsState.loading(),
        const DocumentsState.failure(Failure.server(statusCode: 500)),
      ]);
    });

    test('a 404 (prod has no documents service) → failure', () async {
      answer(const Left(Failure.server(statusCode: 404)));
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      expect(
        states.last,
        const DocumentsState.failure(Failure.server(statusCode: 404)),
      );
    });

    test('a timeout is an error with Try again, not offline', () async {
      answer(const Left(Failure.timeout()));

      await cubit.load();

      expect(cubit.state, const DocumentsState.failure(Failure.timeout()));
    });

    test('a NetworkFailure → offline', () async {
      answer(const Left(Failure.network()));
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      expect(states, [
        const DocumentsState.loading(),
        const DocumentsState.offline(),
      ]);
    });

    test(
      'offline by the connectivity check → offline, with no request',
      () async {
        online(value: false);
        answer(const Right(_both));
        final states = record();

        await cubit.load();
        await pumpEventQueue();

        expect(states, [
          const DocumentsState.loading(),
          const DocumentsState.offline(),
        ]);
        verifyNever(() => getStatus(any()));
      },
    );

    test('a connectivity check that fails is read as online', () async {
      when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      answer(const Right(_both));

      await cubit.load();

      expect(cubit.state, isA<DocumentsLoaded>());
    });

    test('a 401 shows no error state: the session flow signs out', () async {
      answer(const Left(Failure.unauthorized()));
      final states = record();

      await cubit.load();
      await pumpEventQueue();

      expect(states, [const DocumentsState.loading()]);
      expect(cubit.state, const DocumentsState.loading());
    });

    test('always passes through loading, so a list from before is never '
        'shown again', () async {
      answer(const Right(_both));
      await cubit.load();

      final reply = Completer<Either<Failure, DocumentsStatus>>();
      when(() => getStatus(any())).thenAnswer((_) => reply.future);
      final states = record();
      unawaited(cubit.load());
      await pumpEventQueue();

      expect(states, [const DocumentsState.loading()]);
      reply.complete(const Right(_none));
      await pumpEventQueue();
      expect(loaded(cubit.state).status, _none);
    });

    test('Try again after a failure loads again', () async {
      answer(const Left(Failure.server(statusCode: 500)));
      await cubit.load();
      answer(const Right(_both));

      await cubit.load();

      expect(loaded(cubit.state).status, _both);
    });

    test('a late answer of an older load is dropped', () async {
      final first = Completer<Either<Failure, DocumentsStatus>>();
      when(() => getStatus(any())).thenAnswer((_) => first.future);
      unawaited(cubit.load());
      await pumpEventQueue();

      answer(const Right(_onlyPassport));
      await cubit.load();
      first.complete(const Right(_both));
      await pumpEventQueue();

      expect(loaded(cubit.state).status, _onlyPassport);
    });
  });

  group('refresh', () {
    Future<void> showList() async {
      answer(const Right(_onlyPassport));
      await cubit.load();
    }

    test('keeps the list during the request, then replaces it', () async {
      await showList();
      final reply = Completer<Either<Failure, DocumentsStatus>>();
      when(() => getStatus(any())).thenAnswer((_) => reply.future);
      final states = record();

      final done = cubit.refresh();
      await pumpEventQueue();

      expect(states, isEmpty);
      expect(loaded(cubit.state).status, _onlyPassport);
      verify(
        () => getStatus(const GetDocumentsStatusParams(refresh: true)),
      ).called(1);

      reply.complete(const Right(_both));
      await done;
      await pumpEventQueue();

      expect(loaded(cubit.state).status, _both);
      expect(states, hasLength(1));
    });

    test('a failed refresh keeps the list as it was', () async {
      await showList();
      answer(const Left(Failure.server(statusCode: 500)));
      final states = record();

      await cubit.refresh();
      await pumpEventQueue();

      expect(states, isEmpty);
      expect(loaded(cubit.state).status, _onlyPassport);
    });

    test(
      'a refresh with no connection keeps the list and asks nothing',
      () async {
        await showList();
        clearInteractions(getStatus);
        online(value: false);

        await cubit.refresh();

        expect(loaded(cubit.state).status, _onlyPassport);
        verifyNever(() => getStatus(any()));
      },
    );

    test('a refresh answered 401 keeps the list', () async {
      await showList();
      answer(const Left(Failure.unauthorized()));

      await cubit.refresh();

      expect(loaded(cubit.state).status, _onlyPassport);
    });

    test('an empty list is a list: refresh keeps it too', () async {
      answer(const Right(_none));
      await cubit.load();
      answer(const Right(_both));
      final states = record();

      await cubit.refresh();
      await pumpEventQueue();

      expect(states, [const DocumentsState.loaded(status: _both)]);
    });

    test(
      'with no list yet it loads, and asks the server (refresh: true)',
      () async {
        answer(const Left(Failure.server(statusCode: 500)));
        await cubit.load();
        clearInteractions(getStatus);
        answer(const Right(_both));
        final states = record();

        await cubit.refresh();
        await pumpEventQueue();

        expect(states, [
          const DocumentsState.loading(),
          const DocumentsState.loaded(status: _both),
        ]);
        verify(
          () => getStatus(const GetDocumentsStatusParams(refresh: true)),
        ).called(1);
      },
    );

    test('with no list and no connection it shows offline', () async {
      answer(const Left(Failure.network()));
      await cubit.load();
      online(value: false);

      await cubit.refresh();

      expect(cubit.state, const DocumentsState.offline());
    });

    test('a late answer of a refresh is dropped by a newer load', () async {
      await showList();
      final slow = Completer<Either<Failure, DocumentsStatus>>();
      when(() => getStatus(any())).thenAnswer((_) => slow.future);
      final done = cubit.refresh();
      await pumpEventQueue();

      answer(const Right(_none));
      await cubit.load();
      slow.complete(const Right(_both));
      await done;

      expect(loaded(cubit.state).status, _none);
    });
  });

  group('statusChanges', () {
    test('a new status replaces the list of a loaded state', () async {
      answer(const Right(_onlyPassport));
      await cubit.load();

      statusChanges.add(_both);
      await pumpEventQueue();

      expect(loaded(cubit.state).status, _both);
    });

    test('is ignored while loading', () async {
      final reply = Completer<Either<Failure, DocumentsStatus>>();
      when(() => getStatus(any())).thenAnswer((_) => reply.future);
      unawaited(cubit.load());
      await pumpEventQueue();

      statusChanges.add(_both);
      await pumpEventQueue();

      expect(cubit.state, const DocumentsState.loading());
    });

    test('is ignored before the first load', () async {
      statusChanges.add(_both);
      await pumpEventQueue();

      expect(cubit.state, const DocumentsState.loading());
    });

    test('shows the list instead of an error', () async {
      answer(const Left(Failure.server(statusCode: 500)));
      await cubit.load();

      statusChanges.add(_both);
      await pumpEventQueue();

      expect(loaded(cubit.state).status, _both);
    });

    test('shows the list instead of the offline state', () async {
      answer(const Left(Failure.network()));
      await cubit.load();

      statusChanges.add(_both);
      await pumpEventQueue();

      expect(loaded(cubit.state).status, _both);
    });

    test('keeps the uploads and the connection of the list', () async {
      answer(const Right(_none));
      await cubit.load();
      uploads.add([_job]);
      connection.add(ConnectivityStatus.offline);
      await pumpEventQueue();

      statusChanges.add(_onlyPassport);
      await pumpEventQueue();

      expect(loaded(cubit.state).uploads, [_job]);
      expect(loaded(cubit.state).offline, isTrue);
    });
  });

  group('connectivity', () {
    test('flips the offline flag of a loaded list, with no reload', () async {
      answer(const Right(_both));
      await cubit.load();
      clearInteractions(getStatus);
      expect(loaded(cubit.state).offline, isFalse);

      connection.add(ConnectivityStatus.offline);
      await pumpEventQueue();
      expect(loaded(cubit.state).offline, isTrue);
      expect(loaded(cubit.state).status, _both);

      connection.add(ConnectivityStatus.online);
      await pumpEventQueue();
      expect(loaded(cubit.state).offline, isFalse);
      verifyNever(() => getStatus(any()));
    });

    test('a change before the list shows is applied when it does', () async {
      connection.add(ConnectivityStatus.offline);
      await pumpEventQueue();
      answer(const Right(_both));

      await cubit.load();

      expect(loaded(cubit.state).offline, isTrue);
    });

    test('does not move offline, failure or loading to anything', () async {
      answer(const Left(Failure.network()));
      await cubit.load();

      connection.add(ConnectivityStatus.online);
      await pumpEventQueue();

      expect(cubit.state, const DocumentsState.offline());
    });
  });

  group('uploads', () {
    test('the stream feeds the uploads of a loaded list', () async {
      answer(const Right(_both));
      await cubit.load();
      expect(loaded(cubit.state).uploads, isEmpty);

      uploads.add([_job]);
      await pumpEventQueue();
      expect(loaded(cubit.state).uploads, [_job]);

      uploads.add(const []);
      await pumpEventQueue();
      expect(loaded(cubit.state).uploads, isEmpty);
    });

    test('uploads seen before the list shows are in it when it does', () async {
      uploads.add([_job]);
      await pumpEventQueue();
      answer(const Right(_none));

      await cubit.load();

      expect(loaded(cubit.state).uploads, [_job]);
    });
  });

  group('D.1 groups from the status and the uploads', () {
    test('the passport, the attachments in the server order and the counter '
        'read the listed files only', () async {
      answer(
        Right(
          DocumentsStatus(
            passport: _passport,
            attachments: [_attachmentNo(5), _attachmentNo(3), _attachmentNo(9)],
            complete: true,
          ),
        ),
      );
      await cubit.load();
      uploads.add([_attachmentJob(11), _attachmentJob(12)]);
      await pumpEventQueue();

      final state = loaded(cubit.state);
      expect(state.passport, _passport);
      expect(state.attachments.map((d) => d.id), [5, 3, 9]);
      expect(state.attachmentCount, 3);
      expect(state.attachmentJobs.map((job) => job.id), [11, 12]);
      expect(state.passportJob, isNull);
    });

    test('a passport job, and a cancelled job that draws nothing', () async {
      answer(const Right(_both));
      await cubit.load();
      uploads.add([
        _job,
        _attachmentJob(2, state: const UploadJobCancelled()),
        _attachmentJob(3),
      ]);
      await pumpEventQueue();

      final state = loaded(cubit.state);
      expect(state.passportJob, _job);
      expect(state.attachmentJobs.map((job) => job.id), [3]);
      expect(state.shownUploads.map((job) => job.id), [1, 3]);
    });

    test('empty with only cancelled jobs is still empty (D.10)', () async {
      answer(const Right(_none));
      await cubit.load();
      uploads.add([_attachmentJob(2, state: const UploadJobCancelled())]);
      await pumpEventQueue();

      expect(loaded(cubit.state).isEmpty, isTrue);
    });

    test("the passport upload disables D.2's Passport; a failed one does "
        'not', () async {
      answer(const Right(_both));
      await cubit.load();

      uploads.add([_job]);
      await pumpEventQueue();
      expect(loaded(cubit.state).passportUploading, isTrue);
      expect(loaded(cubit.state).disabledTypes, {DocumentType.passport});
      expect(cubit.state.isIdleFor(DocumentType.passport), isFalse);
      expect(cubit.state.isIdleFor(DocumentType.attachment), isTrue);

      uploads.add([
        const UploadJob(
          id: 1,
          type: DocumentType.passport,
          fileName: 'p.jpg',
          state: UploadJobFailed(UploadFailure.network),
        ),
      ]);
      await pumpEventQueue();
      expect(loaded(cubit.state).passportUploading, isFalse);
      expect(loaded(cubit.state).disabledTypes, isEmpty);
    });

    test('the limit counts the listed attachments and the jobs: Attachment '
        'is disabled at the maximum, whatever the order', () async {
      answer(
        Right(
          DocumentsStatus(
            attachments: [for (var i = 1; i <= 8; i++) _attachmentNo(i)],
            complete: false,
          ),
        ),
      );
      await cubit.load();
      expect(loaded(cubit.state).attachmentsAtLimit, isFalse);

      uploads.add([_attachmentJob(20), _attachmentJob(21)]);
      await pumpEventQueue();

      expect(loaded(cubit.state).attachmentsAtLimit, isTrue);
      expect(loaded(cubit.state).disabledTypes, {DocumentType.attachment});
      // Passport and attachments never block each other's trash or D.2.
      expect(cubit.state.isIdleFor(DocumentType.attachment), isTrue);
    });

    test('a job the limit stopped holds no place', () async {
      answer(
        Right(
          DocumentsStatus(
            attachments: [for (var i = 1; i <= 9; i++) _attachmentNo(i)],
            complete: false,
          ),
        ),
      );
      await cubit.load();

      uploads.add([
        _attachmentJob(
          20,
          state: const UploadJobFailed(UploadFailure.attachmentLimit),
        ),
      ]);
      await pumpEventQueue();

      expect(loaded(cubit.state).attachmentsAtLimit, isFalse);
    });

    test("the server's maximum is used", () async {
      answer(
        Right(
          DocumentsStatus(
            attachments: [_attachmentNo(1), _attachmentNo(2)],
            maxAttachments: 2,
            complete: false,
          ),
        ),
      );
      await cubit.load();

      expect(loaded(cubit.state).attachmentsAtLimit, isTrue);
    });

    test('an upload that ended as uploaded leaves one row: the job goes and '
        'the file is on the list once', () async {
      answer(const Right(_none));
      await cubit.load();
      uploads.add([_attachmentJob(4)]);
      await pumpEventQueue();

      // The store's check before Retry found the file: the list brings it,
      // the job ends.
      statusChanges.add(
        DocumentsStatus(attachments: [_attachmentNo(40)], complete: false),
      );
      uploads.add(const []);
      await pumpEventQueue();

      final state = loaded(cubit.state);
      expect(state.attachments.map((d) => d.id), [40]);
      expect(state.shownUploads, isEmpty);
      expect(state.isEmpty, isFalse);
    });
  });

  group('retry, cancel and dismiss', () {
    test('retryUpload sends the job id to the use case and says so', () async {
      answer(const Right(_both));
      await cubit.load();

      final sent = await cubit.retryUpload(1);

      expect(sent, isTrue);
      verify(
        () => retry(const UploadJobParams(1)),
      ).called(1);
    });

    test('retryUpload of a job the attachment limit stopped does nothing: its '
        'row has no Retry', () async {
      answer(const Right(_both));
      await cubit.load();
      uploads.add([
        _attachmentJob(
          7,
          state: const UploadJobFailed(UploadFailure.attachmentLimit),
        ),
      ]);
      await pumpEventQueue();

      final sent = await cubit.retryUpload(7);

      expect(sent, isTrue);
      verifyNever(() => retry(any()));
    });

    test(
      'retryUpload of another failed job still goes through, by its id',
      () async {
        answer(const Right(_both));
        await cubit.load();
        uploads.add([
          _attachmentJob(
            7,
            state: const UploadJobFailed(UploadFailure.network),
          ),
          _attachmentJob(
            8,
            state: const UploadJobFailed(UploadFailure.attachmentLimit),
          ),
        ]);
        await pumpEventQueue();

        await cubit.retryUpload(7);

        verify(() => retry(const UploadJobParams(7))).called(1);
      },
    );

    test('retryUpload sends nothing once the cubit knows it is offline, '
        'and says so', () async {
      answer(const Right(_both));
      await cubit.load();
      connection.add(ConnectivityStatus.offline);
      await pumpEventQueue();

      final sent = await cubit.retryUpload(1);

      expect(sent, isFalse);
      verifyNever(() => retry(any()));
    });

    test('retryUpload sends nothing when the connection check says offline '
        'before any change was seen', () async {
      answer(const Right(_both));
      await cubit.load();
      online(value: false);

      final sent = await cubit.retryUpload(2);

      expect(sent, isFalse);
      verifyNever(() => retry(any()));
    });

    test('coming back online lets retryUpload through again', () async {
      answer(const Right(_both));
      await cubit.load();
      connection.add(ConnectivityStatus.offline);
      await pumpEventQueue();
      connection.add(ConnectivityStatus.online);
      await pumpEventQueue();

      expect(await cubit.retryUpload(1), isTrue);
    });

    test('cancelUpload and dismissUpload go to their use cases, even '
        'offline', () async {
      answer(const Right(_both));
      await cubit.load();
      connection.add(ConnectivityStatus.offline);
      await pumpEventQueue();

      await cubit.cancelUpload(2);
      await cubit.dismissUpload(1);

      verify(
        () => cancel(const UploadJobParams(2)),
      ).called(1);
      verify(
        () => dismiss(const UploadJobParams(1)),
      ).called(1);
    });

    test('none of them changes the state: the uploads stream does', () async {
      answer(const Right(_both));
      await cubit.load();
      final states = record();

      await cubit.retryUpload(1);
      await cubit.cancelUpload(1);
      await cubit.dismissUpload(1);
      await pumpEventQueue();

      expect(states, isEmpty);
    });
  });

  group('delete', () {
    Future<void> loadBoth() async {
      answer(const Right(_both));
      await cubit.load();
    }

    test('success: deleting is set, then cleared, and nothing is read again; '
        'the list follows the status stream', () async {
      await loadBoth();
      final reply = Completer<Either<Failure, Unit>>();
      when(() => delete(any())).thenAnswer((_) => reply.future);
      final states = record();

      final outcome = cubit.delete(_attachmentId);
      await pumpEventQueue();
      expect(loaded(cubit.state).deleting, {_attachmentId});

      reply.complete(const Right(unit));
      expect(await outcome, DeleteOutcome.deleted);
      statusChanges.add(_onlyPassport);
      await pumpEventQueue();

      expect(states, [
        const DocumentsState.loaded(
          status: _both,
          deleting: {_attachmentId},
        ),
        const DocumentsState.loaded(status: _both),
        const DocumentsState.loaded(status: _onlyPassport),
      ]);
      verify(() => delete(_attachmentId)).called(1);
      // Only the load asked for the status: a delete reads nothing itself.
      verify(() => getStatus(any())).called(1);
    });

    test('a failure: failed, the row stays and deleting clears', () async {
      await loadBoth();
      when(
        () => delete(any()),
      ).thenAnswer((_) async => const Left(Failure.server(statusCode: 500)));
      final states = record();

      expect(await cubit.delete(_passportId), DeleteOutcome.failed);
      await pumpEventQueue();

      final now = loaded(cubit.state);
      expect(now.status, _both);
      expect(now.deleting, isEmpty);
      expect(states.map((s) => loaded(s).deleting), [
        {_passportId},
        <int>{},
      ]);
    });

    test('any failure but a 401 is failed, a timeout and a network one '
        'included', () async {
      await loadBoth();
      for (final failure in const [
        Failure.network(),
        Failure.timeout(),
        Failure.unknown(),
      ]) {
        when(() => delete(any())).thenAnswer((_) async => Left(failure));
        expect(await cubit.delete(_passportId), DeleteOutcome.failed);
      }
    });

    test('a 401: signedOut, with deleting cleared', () async {
      await loadBoth();
      when(
        () => delete(any()),
      ).thenAnswer((_) async => const Left(Failure.unauthorized()));

      expect(
        await cubit.delete(_passportId),
        DeleteOutcome.signedOut,
      );

      expect(loaded(cubit.state).deleting, isEmpty);
    });

    test('offline (the cubit knows): offline, no call', () async {
      await loadBoth();
      connection.add(ConnectivityStatus.offline);
      await pumpEventQueue();

      expect(await cubit.delete(_passportId), DeleteOutcome.offline);

      verifyNever(() => delete(any()));
    });

    test('offline (the check says so): offline, no call', () async {
      await loadBoth();
      online(value: false);

      expect(await cubit.delete(_passportId), DeleteOutcome.offline);

      verifyNever(() => delete(any()));
      expect(loaded(cubit.state).deleting, isEmpty);
    });

    test('a second delete of the same file while one runs is ignored; '
        'another file goes through', () async {
      await loadBoth();
      final reply = Completer<Either<Failure, Unit>>();
      when(
        () => delete(_passportId),
      ).thenAnswer((_) => reply.future);
      final first = cubit.delete(_passportId);
      await pumpEventQueue();

      expect(await cubit.delete(_passportId), DeleteOutcome.ignored);
      expect(
        await cubit.delete(_attachmentId),
        DeleteOutcome.deleted,
      );
      reply.complete(const Right(unit));
      expect(await first, DeleteOutcome.deleted);

      verify(() => delete(_passportId)).called(1);
      verify(() => delete(_attachmentId)).called(1);
      expect(loaded(cubit.state).deleting, isEmpty);
    });

    test('two taps in the same instant send one request', () async {
      await loadBoth();

      final outcomes = await Future.wait([
        cubit.delete(_passportId),
        cubit.delete(_passportId),
      ]);

      expect(outcomes, [DeleteOutcome.deleted, DeleteOutcome.ignored]);
      verify(() => delete(_passportId)).called(1);
    });

    test('not loaded (loading, failure, offline): ignored, no call', () async {
      expect(await cubit.delete(_passportId), DeleteOutcome.ignored);

      answer(const Left(Failure.server(statusCode: 500)));
      await cubit.load();
      expect(await cubit.delete(_passportId), DeleteOutcome.ignored);

      verifyNever(() => delete(any()));
    });

    test('a status or a refresh arriving mid-request keeps the trash '
        'disabled', () async {
      await loadBoth();
      final reply = Completer<Either<Failure, Unit>>();
      when(() => delete(any())).thenAnswer((_) => reply.future);
      final outcome = cubit.delete(_passportId);
      await pumpEventQueue();

      statusChanges.add(_both);
      await pumpEventQueue();
      expect(loaded(cubit.state).deleting, {_passportId});

      await cubit.refresh();
      expect(loaded(cubit.state).deleting, {_passportId});

      reply.complete(const Left(Failure.server(statusCode: 500)));
      expect(await outcome, DeleteOutcome.failed);
      expect(loaded(cubit.state).deleting, isEmpty);
    });

    test('several attachments: deleting holds each id, and one finishing '
        'leaves the others disabled', () async {
      const second = StoredDocument(
        id: 3,
        type: DocumentType.attachment,
        fileName: 'another.pdf',
        kind: FileKind.pdf,
      );
      answer(
        const Right(
          DocumentsStatus(
            passport: _passport,
            attachments: [_attachment, second],
            complete: true,
          ),
        ),
      );
      await cubit.load();
      final first = Completer<Either<Failure, Unit>>();
      final other = Completer<Either<Failure, Unit>>();
      when(() => delete(_attachmentId)).thenAnswer((_) => first.future);
      when(() => delete(3)).thenAnswer((_) => other.future);

      final one = cubit.delete(_attachmentId);
      final two = cubit.delete(3);
      await pumpEventQueue();
      expect(loaded(cubit.state).deleting, {_attachmentId, 3});

      first.complete(const Right(unit));
      expect(await one, DeleteOutcome.deleted);
      expect(loaded(cubit.state).deleting, {3});

      other.complete(const Right(unit));
      expect(await two, DeleteOutcome.deleted);
      expect(loaded(cubit.state).deleting, isEmpty);
    });

    test('a file that is already gone (the repository answers success after '
        'a 404) is deleted, with no error', () async {
      await loadBoth();
      when(
        () => delete(_attachmentId),
      ).thenAnswer((_) async => const Right(unit));

      expect(await cubit.delete(_attachmentId), DeleteOutcome.deleted);
    });

    test('closed mid-request: answers, and emits nothing', () async {
      await loadBoth();
      final reply = Completer<Either<Failure, Unit>>();
      when(() => delete(any())).thenAnswer((_) => reply.future);
      final states = record();
      final outcome = cubit.delete(_passportId);
      await pumpEventQueue();
      expect(states, hasLength(1));

      await cubit.close();
      reply.complete(const Right(unit));

      expect(await outcome, DeleteOutcome.deleted);
      expect(states, hasLength(1));
    });
  });

  group('close', () {
    test('cancels the three streams', () async {
      await cubit.close();

      expect(statusChanges.hasListener, isFalse);
      expect(uploads.hasListener, isFalse);
      expect(connection.hasListener, isFalse);
    });

    test('emits nothing after close, even when an answer is late', () async {
      final reply = Completer<Either<Failure, DocumentsStatus>>();
      when(() => getStatus(any())).thenAnswer((_) => reply.future);
      final states = record();
      unawaited(cubit.load());
      await pumpEventQueue();

      await cubit.close();
      reply.complete(const Right(_both));
      await pumpEventQueue();

      expect(states, [const DocumentsState.loading()]);
    });

    test('a refresh answered after close emits nothing', () async {
      answer(const Right(_onlyPassport));
      await cubit.load();
      final reply = Completer<Either<Failure, DocumentsStatus>>();
      when(() => getStatus(any())).thenAnswer((_) => reply.future);
      final done = cubit.refresh();
      await pumpEventQueue();

      await cubit.close();
      reply.complete(const Right(_both));
      await done;

      expect(cubit.isClosed, isTrue);
    });
  });

  group('privacy', () {
    test('a state prints no file name', () async {
      answer(const Right(_both));
      await cubit.load();
      uploads.add([_job]);
      await pumpEventQueue();

      final text = cubit.state.toString();

      expect(text, isNot(contains(_secretPassport)));
      expect(text, isNot(contains(_secretAttachment)));
      expect(text, isNot(contains('new-passport.png')));
    });
  });
}
