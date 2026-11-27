import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/document_upload_store.dart';
import 'package:apply_uni_app/features/documents/data/models/document_slot_model.dart';
import 'package:apply_uni_app/features/documents/data/models/documents_mine_model.dart';
import 'package:apply_uni_app/features/documents/data/models/uploaded_document_model.dart';
import 'package:apply_uni_app/features/documents/data/picked_file_discarder.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/delete_outcome.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_state.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_state.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_state.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';
import '../../helpers/mocks.dart';
import '../auth/auth_api_harness.dart';
import 'documents_fixtures.dart';

/// Spec 007 FR-030 / SC-008, research R16: a student's documents never reach
/// a log line or Sentry. The file name, the storage id (`driveId`), the
/// content and the path stay out of the request log, out of the upload
/// failure log and out of every `toString`.
///
/// What each piece already proves on its own (the interceptor's multipart
/// summary in `logging_interceptor_test.dart`, one entity per file in
/// `documents_entities_privacy_test.dart`) is gathered here, run over the
/// real captured replies.
class _Recorder extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);

  String get text => lines.join('\n');
}

class _MockRepository extends Mock implements DocumentsRepository {}

class _MockDiscarder extends Mock implements PickedFileDiscarder {}

// Made-up values, none of them in a fixture.
const _secretName = 'amal-secret-passport.jpg';
const _secretPath = '/data/user/0/app/cache/amal-secret-dir/photo.jpg';
const _secretMarker = 'AMAL-CONTENT-MARKER';
const _secretDrive = 'drive-id-amal-9981';

const _mineFixtures = [
  'mine_empty_200',
  'mine_passport_only_200',
  'mine_complete_200',
  'mine_unknown_kind_200',
];

/// Every `fileName` and `driveId` a `mine` or `upload` fixture holds.
Set<String> _secretsOf(String name) {
  final body = fixture('documents/$name.json')['body'];
  if (body is! Map<String, Object?>) return {};
  final data = body['data'];
  final slots = switch (data) {
    {'documents': final List<Object?> documents} =>
      documents.cast<Map<String, Object?>>(),
    final Map<String, Object?> single => [single],
    _ => const <Map<String, Object?>>[],
  };
  return {
    for (final slot in slots)
      for (final key in ['fileName', 'driveId'])
        if (slot[key] case final String value) value,
  };
}

void main() {
  const redactor = Redactor();

  void expectNoSecret(String text, Iterable<String> secrets) {
    for (final secret in secrets) {
      expect(text, isNot(contains(secret)), reason: 'leaked "$secret"');
    }
  }

  group('the request log, through the real interceptor and AppLogger', () {
    late _Recorder recorder;
    late AuthApiHarness api;
    late DocumentsRemoteDataSource remote;
    late Directory dir;

    setUp(() async {
      recorder = _Recorder();
      api = AuthApiHarness(
        logger: AppLogger(
          redactor: const Redactor(),
          // Every level, as in a debug build.
          output: recorder,
        ),
      );
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      remote = DocumentsRemoteDataSource(api.client);
      dir = await Directory.systemTemp.createTemp('no_pii_documents');
    });

    tearDown(() async {
      await api.dispose();
      await dir.delete(recursive: true);
    });

    for (final name in _mineFixtures) {
      test('$name: no file name and no driveId is logged', () async {
        final secrets = _secretsOf(name);
        api.adapter.enqueue(documentsResponse(name));

        final model = await remote.getMine();

        if (name != 'mine_empty_200') expect(secrets, isNotEmpty);
        // The call really went through the logger.
        expect(recorder.text, contains(ApiEndpoints.documentsMine));
        expectNoSecret(recorder.text, secrets);
        // The parsed model is safe to print too.
        expectNoSecret(model.toString(), secrets);
        expectNoSecret(model.toEntity().toString(), secrets);
      });
    }

    for (final name in ['upload_passport_200', 'upload_attachment_200']) {
      test('$name: the multipart body and the reply are not logged', () async {
        final secrets = _secretsOf(name);
        expect(secrets, isNotEmpty);
        api.adapter.enqueue(documentsResponse(name));
        final file = File('${dir.path}/stored.bin')
          ..writeAsBytesSync(utf8.encode('%PDF-1.7 $_secretMarker'));

        await remote.upload(
          type: name.contains('passport')
              ? DocumentType.passport
              : DocumentType.attachment,
          file: PickedFile(
            name: _secretName,
            lengthInBytes: file.lengthSync(),
            kind: FileKind.pdf,
            path: file.path,
          ),
        );

        expect(recorder.text, contains('<multipart: 1 fields, 1 files>'));
        expectNoSecret(recorder.text, [
          ...secrets,
          _secretName,
          'amal-secret',
          _secretMarker,
          '%PDF',
          file.path,
        ]);
      });
    }

    for (final name in [
      'upload_too_large_400',
      'upload_bad_type_400',
      'upload_no_token_401',
    ]) {
      test('$name: a refused upload logs no name and no server text', () async {
        api.adapter.enqueue(documentsResponse(name));
        final file = File('${dir.path}/stored.bin')
          ..writeAsBytesSync(utf8.encode(_secretMarker));

        await expectLater(
          remote.upload(
            type: DocumentType.passport,
            file: PickedFile(
              name: _secretName,
              lengthInBytes: file.lengthSync(),
              kind: FileKind.jpg,
              path: file.path,
            ),
          ),
          throwsA(isA<Object>()),
        );

        expect(recorder.text, contains(ApiEndpoints.documentsUpload));
        expectNoSecret(recorder.text, [
          _secretName,
          'amal-secret',
          _secretMarker,
          file.path,
        ]);
      });
    }

    test('a preview download is logged as <bytes: N> (PROVISIONAL)', () async {
      // PROVISIONAL(R9): hand-made bytes, the download is not on the server.
      const content = '%PDF-1.7 $_secretMarker';
      api.adapter.enqueue(const FakeResponse(body: content));

      await remote.getContent(DocumentType.passport);

      expect(recorder.text, contains('<bytes: ${content.length}>'));
      expectNoSecret(recorder.text, [_secretMarker, '%PDF']);
    });
  });

  group('Redactor on every captured reply', () {
    for (final name in [
      ..._mineFixtures,
      'upload_passport_200',
      'upload_attachment_200',
    ]) {
      test('$name: the decoded body keeps no file name and no driveId', () {
        final secrets = _secretsOf(name);
        final body = fixture('documents/$name.json')['body'];

        // The interceptor decodes a JSON text and redacts by key.
        final logged = jsonEncode(
          redactor.redact(jsonDecode(jsonEncode(body))),
        );

        expectNoSecret(logged, secrets);
        // What is not personal stays readable for debugging.
        expect(logged, contains('"success":true'));
      });

      test('$name: the raw JSON text keeps no file name and no driveId', () {
        final secrets = _secretsOf(name);
        final text = jsonEncode(fixture('documents/$name.json')['body']);

        expectNoSecret(redactor.redactText(text), secrets);
      });
    }

    test('a driveId is masked on its own, whatever its shape', () {
      final logged =
          redactor.redact({
                'driveId': _secretDrive,
                'type': 'Passport',
              })!
              as Map<Object?, Object?>;

      expect(logged['driveId'], Redactor.placeholder);
      expect(logged['type'], 'Passport');
    });

    test('a multipart body is summarised, never serialised', () {
      final form = FormData.fromMap({
        'Type': 'Passport',
        'File': MultipartFile.fromBytes(
          utf8.encode(_secretMarker),
          filename: _secretName,
        ),
      });

      final logged = redactor.redact(form)! as String;

      expect(logged, '<multipart: 1 fields, 1 files>');
      expectNoSecret(logged, [_secretName, _secretMarker]);
    });

    test('a file name in free text is masked', () {
      // The directory around it stays readable by design; only the name is
      // the student's, and no log line holds a path anyway.
      final logged = redactor.redactText(
        'could not read $_secretName from $_secretPath',
      );

      expectNoSecret(logged, [_secretName, 'photo.jpg']);
    });
  });

  group('an upload failure is logged as "<type> upload failed: <reason>"', () {
    late _Recorder recorder;
    late AuthApiHarness api;
    late _MockRepository repository;
    late _MockDiscarder discarder;
    late MockConnectivityService connectivity;
    late DocumentUploadStore store;
    late Directory dir;

    setUpAll(
      () => registerFallbackValue(
        const PickedFile(
          name: 'a',
          lengthInBytes: 0,
          kind: FileKind.jpg,
          path: 'a',
        ),
      ),
    );

    setUp(() async {
      recorder = _Recorder();
      // The whole stack logs: the interceptor, the mapper and the store.
      final logger = AppLogger(redactor: const Redactor(), output: recorder);
      api = AuthApiHarness(logger: logger);
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      repository = _MockRepository();
      discarder = _MockDiscarder();
      connectivity = MockConnectivityService();
      when(
        connectivity.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.online);
      when(() => discarder.discard(any())).thenAnswer((_) async {});
      when(() => discarder.clearPickerCache()).thenAnswer((_) async {});
      when(() => repository.getStatus(refresh: true)).thenAnswer(
        (_) async => const Right(DocumentsStatus(complete: false)),
      );
      store = DocumentUploadStore(
        remote: DocumentsRemoteDataSource(api.client),
        repository: repository,
        discarder: discarder,
        connectivity: connectivity,
        logger: logger,
      );
      dir = await Directory.systemTemp.createTemp('no_pii_documents_store');
    });

    tearDown(() async {
      await api.dispose();
      await dir.delete(recursive: true);
    });

    /// Starts an upload that the scripted server answers with [reply] and
    /// waits until its job has failed.
    Future<void> failWith(FakeResponse reply, DocumentType type) async {
      api.adapter.enqueue(reply);
      final file = File('${dir.path}/stored.bin')
        ..writeAsBytesSync(utf8.encode(_secretMarker));
      final failed = store.jobs
          .map((jobs) => jobs[type])
          .firstWhere((job) => job?.state is UploadJobFailed)
          .timeout(const Duration(seconds: 10));

      final result = await store.start(
        type,
        PickedFile(
          name: _secretName,
          lengthInBytes: file.lengthSync(),
          kind: FileKind.jpg,
          path: file.path,
        ),
      );

      expect(result, UploadStartResult.started);
      await failed;
    }

    void expectOnlyTypeAndReason(String reason, {required String type}) {
      expect(recorder.text, contains('$type upload failed: $reason'));
      expectNoSecret(recorder.text, [
        _secretName,
        'amal-secret',
        _secretMarker,
        dir.path,
        // The server's own words.
        'too large',
        'Type must be',
      ]);
    }

    test(
      'too large (the server says "File is too large (max 15 MB).")',
      () async {
        await failWith(
          documentsResponse('upload_too_large_400'),
          DocumentType.passport,
        );

        expectOnlyTypeAndReason('tooLarge', type: 'passport');
      },
    );

    test(
      'a refused Type is an app bug, logged without the server text',
      () async {
        await failWith(
          documentsResponse('upload_bad_type_400'),
          DocumentType.attachment,
        );

        expectOnlyTypeAndReason('server', type: 'attachment');
        expect(recorder.text, contains('attachment upload refused'));
      },
    );

    test('a dropped connection', () async {
      await failWith(
        const FakeResponse(throwType: DioExceptionType.connectionError),
        DocumentType.passport,
      );

      expectOnlyTypeAndReason('network', type: 'passport');
    });

    test('a timeout', () async {
      await failWith(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
        DocumentType.attachment,
      );

      expectOnlyTypeAndReason('timeout', type: 'attachment');
    });
  });

  group('toString holds no file name, path, size, driveId or bytes', () {
    final bytes = Uint8List.fromList(utf8.encode(_secretMarker));
    const secretSize = 15728641;
    const sizeText = '15728641';

    const stored = StoredDocument(
      type: DocumentType.passport,
      fileName: _secretName,
      kind: FileKind.jpg,
    );
    const status = DocumentsStatus(
      complete: true,
      passport: stored,
      attachment: StoredDocument(
        type: DocumentType.attachment,
        fileName: _secretName,
        kind: FileKind.pdf,
      ),
    );
    const picked = PickedFile(
      name: _secretName,
      lengthInBytes: secretSize,
      kind: FileKind.jpg,
      path: _secretPath,
    );
    const job = UploadJob(
      type: DocumentType.passport,
      fileName: _secretName,
      progress: 0.5,
      state: UploadJobUploading(),
    );
    const failedJob = UploadJob(
      type: DocumentType.attachment,
      fileName: _secretName,
      state: UploadJobFailed(UploadFailure.network),
    );

    void hides(Object value) {
      final text = value.toString();
      expectNoSecret(text, [
        _secretName,
        'amal',
        'secret',
        _secretPath,
        '/data/user',
        _secretMarker,
        _secretDrive,
        sizeText,
      ]);
      // A printed byte list shows as `[77, 65, …]`.
      expect(text, isNot(contains('[')), reason: 'prints a list: $text');
    }

    test('the entities', () {
      <Object>[
        stored,
        status,
        picked,
        DocumentContent(kind: FileKind.pdf, bytes: bytes),
        job,
        failedJob,
        const UploadJobUploading(),
        const UploadJobDone(),
        const UploadJobFailed(UploadFailure.tooLarge),
        const UploadJobCancelled(),
        const UploadJobPreparing(),
      ].forEach(hides);
    });

    test('the pick results and the rejections (a rejected size too)', () {
      <Object>[
        const Picked(picked),
        const Rejected(TooBig(secretSize), _secretName),
        const Rejected(UnsupportedType(), _secretName),
        const Rejected(Unusable(), _secretName),
        const TooBig(secretSize),
        const AccessDenied(PickSource.camera),
        const PickCancelled(),
      ].forEach(hides);
    });

    test('the data models', () {
      const slot = DocumentSlotModel(
        type: 'Passport',
        uploaded: true,
        fileName: _secretName,
        driveId: _secretDrive,
        createdDate: '2026-11-25T13:09:08.9225517',
      );
      <Object>[
        slot,
        const DocumentsMineModel(complete: true, documents: [slot]),
        const UploadedDocumentModel(
          type: 'Passport',
          fileName: _secretName,
          driveId: _secretDrive,
        ),
      ].forEach(hides);
    });

    test('the model of every captured reply', () {
      for (final name in _mineFixtures) {
        final body =
            fixture('documents/$name.json')['body']! as Map<String, Object?>;
        final model = DocumentsMineModel.fromData(body['data']);

        expectNoSecret(model.toString(), _secretsOf(name));
        expectNoSecret(model.toEntity().toString(), _secretsOf(name));
      }
    });

    test('DocumentsState: loading, loaded with a name and a job, the rest', () {
      <Object>[
        const DocumentsState.loading(),
        const DocumentsState.loaded(
          status: status,
          uploads: {
            DocumentType.passport: job,
            DocumentType.attachment: failedJob,
          },
          offline: true,
          deleting: {DocumentType.passport},
        ),
        const DocumentsState.failure(Failure.network()),
        const DocumentsState.offline(),
      ].forEach(hides);
    });

    test('DocumentsSummaryState', () {
      hides(const DocumentsSummaryState.unknown());
      hides(const DocumentsSummaryState.known(status));
    });

    test('UploadFlowState, every case', () {
      <Object>[
        const UploadFlowState.idle(),
        const UploadFlowState.typePicker(disabled: {DocumentType.passport}),
        const UploadFlowState.confirmReplace(
          type: DocumentType.passport,
          currentName: _secretName,
        ),
        const UploadFlowState.sourcePicker(
          type: DocumentType.attachment,
          currentName: _secretName,
        ),
        const UploadFlowState.picking(type: DocumentType.passport),
        const UploadFlowState.rejected(
          rejection: TooBig(secretSize),
          name: _secretName,
        ),
        const UploadFlowState.accessDenied(
          source: PickSource.photos,
          type: DocumentType.passport,
          currentName: _secretName,
        ),
        const UploadFlowState.started(type: DocumentType.attachment),
        const UploadFlowState.offline(),
      ].forEach(hides);
    });

    test('DocumentPreviewState, every case, with and without bytes', () {
      <Object>[
        const DocumentPreviewState.opening(captured: true, deleting: true),
        DocumentPreviewState.image(bytes: bytes, captured: true),
        DocumentPreviewState.pdf(bytes: bytes, page: 2, pages: 5),
        const DocumentPreviewState.cannotShow(),
        const DocumentPreviewState.failure(retryable: true),
        const DocumentPreviewState.offline(deleting: true),
      ].forEach(hides);
    });

    test('DeleteOutcome and UploadStartResult are plain names', () {
      [
        ...DeleteOutcome.values,
        ...UploadStartResult.values,
        ...UploadFailure.values,
      ].forEach(hides);
    });
  });
}
