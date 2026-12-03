// The upload flow end to end on My documents (spec 007 US5, T046): the real
// route, cubits, use cases, store and repository, over a fake picker and a
// scripted data source. No real network and no real file picker.
import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/documents_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/document_upload_store.dart';
import 'package:apply_uni_app/features/documents/data/models/documents_mine_model.dart';
import 'package:apply_uni_app/features/documents/data/models/uploaded_document_model.dart';
import 'package:apply_uni_app/features/documents/data/picked_file_discarder.dart';
import 'package:apply_uni_app/features/documents/data/repositories/documents_repository_impl.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/cancel_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/discard_picked_file_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/dismiss_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/pick_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/retry_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/start_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_uploads_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/file_rejected_banner.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/upload_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockRemote extends Mock implements DocumentsRemoteDataSource {}

/// Gives the picks in the order the test queued them, and records what was
/// asked.
class _FakePicker implements DocumentPicker {
  final List<PickResult> queue = [];
  final List<(PickSource, DocumentType, String)> calls = [];

  @override
  Future<PickResult> pick(
    PickSource source,
    DocumentType type, {
    Set<String> takenNames = const {},
  }) async {
    calls.add((source, type, (takenNames.toList()..sort()).join('|')));
    return queue.removeAt(0);
  }

  @override
  Future<void> discard(PickedFile file) async {}
}

/// D.7's "Open Settings": answers [canOpenResult] and records each open.
class _FakeSettingsOpener implements AppSettingsOpener {
  bool canOpenResult = true;
  int opened = 0;

  // Spec 008's notification helpers are not used by the upload flow.
  @override
  Future<bool> canAskNotificationsAgain() async => false;

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<bool> canOpen() async => canOpenResult;

  @override
  Future<void> open() async => opened++;
}

class _FakeDiscarder implements PickedFileDiscarder {
  final List<String> discarded = [];

  @override
  Future<void> discard(PickedFile file) async => discarded.add(file.path);

  @override
  Future<void> clearPickerCache() async {}
}

/// One call of the data source's `upload`, held open until the test ends it.
class _UploadCall {
  _UploadCall(this.type, this.file, this.onProgress);

  final DocumentType type;
  final PickedFile file;
  final void Function(UploadProgress)? onProgress;
  final Completer<UploadedDocumentModel> reply =
      Completer<UploadedDocumentModel>();

  void progress(int sent, int total) =>
      onProgress!(UploadProgress(sent: sent, total: total));
}

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

PickedFile _file(String name, FileKind kind, {int size = 1000}) => PickedFile(
  name: name,
  lengthInBytes: size,
  kind: kind,
  path: '/tmp/picked/$name',
);

var _nextId = 100;

Map<String, Object?> _slot(DocumentType type, String? name) => {
  'type': type.wireValue,
  'uploaded': name != null,
  'files': [
    if (name != null)
      {
        'id': _nextId++,
        'fileName': name,
        'driveId': 'FAKE-DRIVE-ID-01',
        'createdDate': '2026-11-25T13:09:08',
      },
  ],
};

DocumentsMineModel _server({String? passport, String? attachment}) =>
    DocumentsMineModel.fromData({
      'complete': passport != null && attachment != null,
      'maxAttachments': 10,
      'documents': [
        _slot(DocumentType.attachment, attachment),
        _slot(DocumentType.passport, passport),
      ],
    });

/// A server with [attachments] attachment files, named `attachment-N.pdf`.
DocumentsMineModel _serverWith({
  String? passport,
  int attachments = 0,
  int max = 10,
}) => DocumentsMineModel.fromData({
  'complete': passport != null && attachments > 0,
  'maxAttachments': max,
  'documents': [
    {
      'type': DocumentType.attachment.wireValue,
      'uploaded': attachments > 0,
      'files': [
        for (var i = 0; i < attachments; i++)
          {
            'id': 500 + i,
            'fileName': 'attachment-$i.pdf',
            'driveId': 'FAKE-DRIVE-ID-01',
            'createdDate': '2026-11-25T13:09:08',
          },
      ],
    },
    _slot(DocumentType.passport, passport),
  ],
});

void main() {
  late _MockRemote remote;
  late _FakePicker picker;
  late _FakeDiscarder discarder;
  late _FakeSettingsOpener settings;
  late MockConnectivityService connectivity;
  late DocumentsRepositoryImpl repository;
  late DocumentUploadStore store;
  late DocumentsMineModel onServer;
  late List<_UploadCall> uploads;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(DocumentType.passport);
    registerFallbackValue(_file('x.pdf', FileKind.pdf));
  });

  setUp(() {
    remote = _MockRemote();
    picker = _FakePicker();
    discarder = _FakeDiscarder();
    settings = _FakeSettingsOpener();
    connectivity = MockConnectivityService();
    onServer = _server();
    uploads = [];
    when(connectivity.currentStatus).thenAnswer(
      (_) async => ConnectivityStatus.online,
    );
    when(
      () => connectivity.onStatusChanged,
    ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
    when(remote.getMine).thenAnswer((_) async => onServer);
    when(
      () => remote.upload(
        type: any(named: 'type'),
        file: any(named: 'file'),
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((invocation) {
      final call = _UploadCall(
        invocation.namedArguments[#type]! as DocumentType,
        invocation.namedArguments[#file]! as PickedFile,
        invocation.namedArguments[#onProgress]
            as void Function(UploadProgress)?,
      );
      uploads.add(call);
      return call.reply.future;
    });
    repository = DocumentsRepositoryImpl(
      remote: remote,
      logger: MockAppLogger(),
    );
    store = DocumentUploadStore(
      remote: remote,
      repository: repository,
      discarder: discarder,
      connectivity: connectivity,
      logger: MockAppLogger(),
    );

    final watchConnectivity = MockWatchConnectivityUseCase();
    when(
      () => watchConnectivity(any()),
    ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl
      ..registerLazySingleton<AppSettingsOpener>(() => settings)
      ..registerFactory<ConnectivityCubit>(() => connectivityCubit)
      ..registerFactory<DocumentsCubit>(
        () => DocumentsCubit(
          getStatus: GetDocumentsStatusUseCase(repository),
          watchStatus: WatchDocumentsStatusUseCase(repository),
          watchUploads: WatchUploadsUseCase(store),
          retryUpload: RetryUploadUseCase(store),
          cancelUpload: CancelUploadUseCase(store),
          dismissUpload: DismissUploadUseCase(store),
          deleteDocument: DeleteDocumentUseCase(repository),
          watchConnectivity: watchConnectivity,
          getConnectivity: GetConnectivityStatusUseCase(connectivity),
        ),
      )
      ..registerFactory<UploadFlowCubit>(
        () => UploadFlowCubit(
          pickDocument: PickDocumentUseCase(
            picker: picker,
            documents: repository,
            uploads: store,
          ),
          startUpload: StartUploadUseCase(store),
          discardPickedFile: DiscardPickedFileUseCase(picker),
        ),
      );
  });

  tearDown(sl.reset);

  Future<void> openDocuments(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: '/documents',
      routes: [
        ...DocumentsRoutes.rootRoutes(),
        GoRoute(
          path: '/profile',
          builder: (_, _) => const Text('profile placeholder'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(router);
  }

  /// Lets frames and the store's futures run without waiting for an
  /// animation that never ends (the indeterminate bar).
  Future<void> run(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder inSheet(String text) => find.descendant(
    of: find.byType(AppPickerSheet<DocumentType>),
    // The picker isolates its labels for bidi.
    matching: find.text(isolate(text)),
  );

  Finder inSourceSheet(String text) => find.descendant(
    of: find.byType(AppPickerSheet<PickSource>),
    matching: find.text(isolate(text)),
  );

  /// Upload -> D.2 -> [type] -> (D.3) -> [source].
  Future<void> chooseSource(
    WidgetTester tester,
    DocumentType type,
    PickSource source,
  ) async {
    await tester.tap(find.text(_en.documentsUpload));
    await tester.pumpAndSettle();
    await tester.tap(
      inSheet(
        type == DocumentType.passport
            ? _en.documentsPassport
            : _en.documentsAttachment,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      inSourceSheet(switch (source) {
        PickSource.camera => _en.documentsSourceCamera,
        PickSource.photos => _en.documentsSourcePhotos,
        PickSource.files => _en.documentsSourceFile,
      }),
    );
    await run(tester);
  }

  group('a first file', () {
    testWidgets('a PDF from Files: progress, then the stored row once the '
        'list reloads', (tester) async {
      await openDocuments(tester);
      expect(find.text(_en.documentsEmptyTitle), findsOneWidget);
      picker.queue.add(Picked(_file('transcript.pdf', FileKind.pdf)));

      // D.10's own button starts it.
      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(_en.documentsAttachment));
      await tester.pumpAndSettle();
      await tester.tap(inSourceSheet(_en.documentsSourceFile));
      await run(tester);

      expect(picker.calls.single, (
        PickSource.files,
        DocumentType.attachment,
        '',
      ));
      expect(uploads.single.type, DocumentType.attachment);
      expect(find.byType(UploadRow), findsOneWidget);
      expect(find.text(ltr('transcript.pdf')), findsOneWidget);

      uploads.single.progress(400, 1000);
      await run(tester);
      expect(
        find.text(
          '${_en.documentsUploading} ${ltr(_en.documentsProgress(40))}',
        ),
        findsOneWidget,
      );

      onServer = _server(attachment: 'transcript.pdf');
      uploads.single.reply.complete(
        UploadedDocumentModel(type: DocumentType.attachment.wireValue),
      );
      await run(tester);

      expect(find.byType(UploadRow), findsNothing);
      expect(find.text(ltr('transcript.pdf')), findsOneWidget);
      expect(find.text(_en.documentsAttachmentsGroup), findsOneWidget);
      // Back on the list: the privacy note and the trash.
      expect(find.text(_en.documentsPrivacyNote), findsOneWidget);
      expect(discarder.discarded, ['/tmp/picked/transcript.pdf']);
    });

    testWidgets('a camera photo goes up under the name the picker gave it, '
        'and the picker is told no file is there yet', (tester) async {
      await openDocuments(tester);
      picker.queue.add(
        Picked(_file('passport-2026-11-25.jpg', FileKind.jpg, size: 2000)),
      );

      await chooseSource(tester, DocumentType.passport, PickSource.camera);

      expect(picker.calls.single, (
        PickSource.camera,
        DocumentType.passport,
        '',
      ));
      expect(uploads.single.file.name, 'passport-2026-11-25.jpg');
      expect(find.text(ltr('passport-2026-11-25.jpg')), findsOneWidget);
    });

    testWidgets('a library photo goes up under the generated name, never the '
        "picker's media-id name", (tester) async {
      await openDocuments(tester);
      // The preparer names library photos like camera photos (FR-015a), so
      // the row shows that name.
      picker.queue.add(
        Picked(_file('attachment-2026-11-25.jpg', FileKind.jpg, size: 2000)),
      );

      await chooseSource(tester, DocumentType.attachment, PickSource.photos);

      expect(picker.calls.single, (
        PickSource.photos,
        DocumentType.attachment,
        '',
      ));
      expect(uploads.single.file.name, 'attachment-2026-11-25.jpg');
      expect(find.text(ltr('attachment-2026-11-25.jpg')), findsOneWidget);
    });
  });

  group('a refused file', () {
    testWidgets('too big: D.6, no upload call, on the empty screen', (
      tester,
    ) async {
      await openDocuments(tester);
      picker.queue.add(const Rejected(TooBig(20 * 1024 * 1024), 'scan-2.pdf'));

      await chooseSource(tester, DocumentType.attachment, PickSource.files);

      expect(find.byType(FileRejectedBanner), findsOneWidget);
      expect(find.text(_en.documentsRejectedBigTitle), findsOneWidget);
      expect(find.textContaining('scan-2.pdf'), findsOneWidget);
      verifyNever(
        () => remote.upload(
          type: any(named: 'type'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      );
      expect(find.byType(UploadRow), findsNothing);
    });

    testWidgets('on the list too, and the next Upload tap clears it', (
      tester,
    ) async {
      onServer = _server(passport: 'passport.jpg');
      await openDocuments(tester);
      picker.queue.add(const Rejected(UnsupportedType(), 'notes.txt'));

      await chooseSource(tester, DocumentType.attachment, PickSource.files);
      expect(find.byType(FileRejectedBanner), findsOneWidget);

      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();
      expect(find.byType(FileRejectedBanner), findsNothing);
      expect(uploads, isEmpty);
    });
  });

  group('a filled slot', () {
    testWidgets('Replace, then "Keep the current one": nothing is picked '
        'or sent', (tester) async {
      onServer = _server(passport: 'old-passport.jpg');
      await openDocuments(tester);

      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(_en.documentsPassport));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsReplacePassportTitle), findsOneWidget);
      await tester.tap(find.text(_en.documentsKeepCurrent));
      await run(tester);

      expect(picker.calls, isEmpty);
      expect(uploads, isEmpty);
      expect(find.text(ltr('old-passport.jpg')), findsOneWidget);
      // The flow is idle again: Upload opens D.2.
      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsPickTypeTitle), findsOneWidget);
    });

    testWidgets('Replace, then upload: the old row stays until the new '
        'file is done', (tester) async {
      onServer = _server(passport: 'old-passport.jpg');
      await openDocuments(tester);
      picker.queue.add(Picked(_file('new-passport.jpg', FileKind.jpg)));

      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(_en.documentsPassport));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.documentsReplace));
      await tester.pumpAndSettle();
      await tester.tap(inSourceSheet(_en.documentsSourcePhotos));
      await run(tester);

      // The picker is told the current file's name, so a camera or library
      // photo can avoid it.
      expect(picker.calls.single, (
        PickSource.photos,
        DocumentType.passport,
        'old-passport.jpg',
      ));
      expect(find.text(ltr('old-passport.jpg')), findsOneWidget);
      expect(find.text(ltr('new-passport.jpg')), findsOneWidget);
      expect(find.byType(AppFileRow), findsNWidgets(2));

      onServer = _server(passport: 'new-passport.jpg');
      uploads.single.reply.complete(
        UploadedDocumentModel(type: DocumentType.passport.wireValue),
      );
      await run(tester);

      expect(find.text(ltr('old-passport.jpg')), findsNothing);
      expect(find.text(ltr('new-passport.jpg')), findsOneWidget);
      expect(find.byType(AppFileRow), findsOneWidget);
      expect(find.byType(UploadRow), findsNothing);
    });
  });

  group('attachments, up to ten (spec 007 FR-018)', () {
    testWidgets('an attachment is never asked to replace: D.2 goes straight '
        'to D.3, and the new file is added under the stored ones', (
      tester,
    ) async {
      onServer = _serverWith(passport: 'passport.jpg', attachments: 2);
      await openDocuments(tester);
      expect(find.text(_en.documentsFilesCount(2)), findsOneWidget);
      picker.queue.add(Picked(_file('third.pdf', FileKind.pdf)));

      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(_en.documentsAttachment));
      await tester.pumpAndSettle();

      expect(find.text(_en.documentsReplacePassportTitle), findsNothing);
      expect(find.text(_en.documentsAddAttachmentTitle), findsOneWidget);
      await tester.tap(inSourceSheet(_en.documentsSourceFile));
      await run(tester);

      // The picker is told no file is there to avoid: attachments add.
      expect(picker.calls.single.$2, DocumentType.attachment);
      expect(uploads.single.type, DocumentType.attachment);
      expect(find.text(ltr('third.pdf')), findsOneWidget);
      expect(find.text(ltr('attachment-0.pdf')), findsOneWidget);
      expect(find.text(ltr('attachment-1.pdf')), findsOneWidget);

      onServer = _serverWith(passport: 'passport.jpg', attachments: 3);
      uploads.single.reply.complete(
        UploadedDocumentModel(type: DocumentType.attachment.wireValue),
      );
      await run(tester);

      expect(find.byType(UploadRow), findsNothing);
      expect(find.text(_en.documentsFilesCount(3)), findsOneWidget);
      expect(find.text(ltr('attachment-2.pdf')), findsOneWidget);
    });

    testWidgets('with ten attachments D.2 disables Attachment and says '
        'why; the passport still works', (tester) async {
      onServer = _serverWith(passport: 'passport.jpg', attachments: 10);
      await openDocuments(tester);
      expect(find.text(_en.documentsFilesCount(10)), findsOneWidget);

      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();

      expect(find.text(_en.documentsAttachmentLimitNote(10)), findsOneWidget);
      await tester.tap(inSheet(_en.documentsAttachment));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsAddAttachmentTitle), findsNothing);
      expect(find.byType(AppPickerSheet<DocumentType>), findsOneWidget);
      await tester.tap(inSheet(_en.documentsPassport));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsReplacePassportTitle), findsOneWidget);
    });

    testWidgets('deleting one frees a place: Attachment works again', (
      tester,
    ) async {
      onServer = _serverWith(passport: 'passport.jpg', attachments: 10);
      when(() => remote.delete(any())).thenAnswer((_) async {
        onServer = _serverWith(passport: 'passport.jpg', attachments: 9);
      });
      await openDocuments(tester);

      await tester.tap(
        find.bySemanticsLabel(_en.documentsDeleteLabel('attachment-0.pdf')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AppConfirmSheet),
          matching: find.widgetWithText(AppButton, _en.documentsDelete),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsFilesCount(9)), findsOneWidget);

      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsAttachmentLimitNote(10)), findsNothing);
      await tester.tap(inSheet(_en.documentsAttachment));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsAddAttachmentTitle), findsOneWidget);
    });

    testWidgets('the server refuses an eleventh (another phone): D.5 gives '
        'the limit reason with the close button only', (tester) async {
      onServer = _serverWith(passport: 'passport.jpg', attachments: 9);
      await openDocuments(tester);
      picker.queue.add(Picked(_file('extra.pdf', FileKind.pdf)));
      await chooseSource(tester, DocumentType.attachment, PickSource.files);

      // Another phone filled the last place meanwhile.
      onServer = _serverWith(passport: 'passport.jpg', attachments: 10);
      uploads.single.reply.completeError(
        const ServerException(400, 'English server text, never shown'),
      );
      await run(tester);

      expect(
        find.text(_en.documentsFailedAttachmentLimit(10)),
        findsOneWidget,
      );
      expect(find.text('English server text, never shown'), findsNothing);
      expect(find.text(_en.documentsRetry), findsNothing);
      expect(find.text(ltr('extra.pdf')), findsOneWidget);
      // The X closes the row (ten rows above it: scroll to it).
      final close = find.descendant(
        of: find.byType(UploadRow),
        matching: find.byIcon(AppIcons.x),
      );
      await tester.ensureVisible(close);
      await tester.pump();
      await tester.tap(close);
      await run(tester);
      expect(find.byType(UploadRow), findsNothing);
    });

    testWidgets('a refusal with places left reads as a plain failure, with '
        'Retry', (tester) async {
      onServer = _serverWith(passport: 'passport.jpg', attachments: 2);
      await openDocuments(tester);
      picker.queue.add(Picked(_file('extra.pdf', FileKind.pdf)));
      await chooseSource(tester, DocumentType.attachment, PickSource.files);

      uploads.single.reply.completeError(
        const ServerException(400, 'something else'),
      );
      await run(tester);

      expect(find.text(_en.documentsFailedServer), findsOneWidget);
      expect(find.text(_en.documentsRetry), findsOneWidget);
    });
  });

  group('camera or photos access refused (D.7)', () {
    Finder inAccessSheet(String text) => find.descendant(
      of: find.byType(AppConfirmSheet),
      matching: find.text(text),
    );

    Future<void> refuse(
      WidgetTester tester, {
      PickSource source = PickSource.camera,
      DocumentType type = DocumentType.passport,
    }) async {
      picker.queue.add(AccessDenied(source));
      await chooseSource(tester, type, source);
    }

    void expectNothingSent() {
      expect(uploads, isEmpty);
      verifyNever(
        () => remote.upload(
          type: any(named: 'type'),
          file: any(named: 'file'),
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      );
    }

    testWidgets('the camera refused: D.7 with the three actions and the '
        'passport wording', (tester) async {
      await openDocuments(tester);
      await refuse(tester);
      await tester.pumpAndSettle();

      expect(find.byType(AppConfirmSheet), findsOneWidget);
      expect(inAccessSheet(_en.documentsCameraOffTitle), findsOneWidget);
      expect(
        inAccessSheet(_en.documentsCameraOffPassportBody),
        findsOneWidget,
      );
      expect(inAccessSheet(_en.documentsOpenSettings), findsOneWidget);
      expect(inAccessSheet(_en.documentsChooseFileInstead), findsOneWidget);
      expect(inAccessSheet(_en.documentsNotNow), findsOneWidget);
      expectNothingSent();
    });

    testWidgets('photos refused for an attachment: the photos wording', (
      tester,
    ) async {
      await openDocuments(tester);
      await refuse(
        tester,
        source: PickSource.photos,
        type: DocumentType.attachment,
      );
      await tester.pumpAndSettle();

      expect(inAccessSheet(_en.documentsPhotosOffTitle), findsOneWidget);
      expect(
        inAccessSheet(_en.documentsPhotosOffAttachmentBody),
        findsOneWidget,
      );
    });

    testWidgets('"Choose a file instead": the Files pick runs for the same '
        'type, and its file uploads', (tester) async {
      await openDocuments(tester);
      await refuse(tester, type: DocumentType.attachment);
      await tester.pumpAndSettle();
      picker.queue.add(Picked(_file('transcript.pdf', FileKind.pdf)));

      await tester.tap(inAccessSheet(_en.documentsChooseFileInstead));
      await run(tester);

      expect(picker.calls.last, (
        PickSource.files,
        DocumentType.attachment,
        '',
      ));
      expect(uploads.single.type, DocumentType.attachment);
      expect(find.byType(AppConfirmSheet), findsNothing);
      expect(settings.opened, 0);
    });

    testWidgets('"Open Settings": the opener runs, nothing is uploaded, and '
        'Upload works again', (tester) async {
      await openDocuments(tester);
      await refuse(tester);
      await tester.pumpAndSettle();

      await tester.tap(inAccessSheet(_en.documentsOpenSettings));
      await run(tester);

      expect(settings.opened, 1);
      expect(picker.calls, hasLength(1), reason: 'no retry on return');
      expectNothingSent();
      expect(find.byType(AppConfirmSheet), findsNothing);
      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsPickTypeTitle), findsOneWidget);
    });

    testWidgets('"Not now": idle, nothing is uploaded, and Upload works '
        'again', (tester) async {
      await openDocuments(tester);
      await refuse(tester);
      await tester.pumpAndSettle();

      await tester.tap(inAccessSheet(_en.documentsNotNow));
      await run(tester);

      expect(settings.opened, 0);
      expect(picker.calls, hasLength(1));
      expectNothingSent();
      expect(find.byType(AppConfirmSheet), findsNothing);
      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsPickTypeTitle), findsOneWidget);
    });

    testWidgets('dismissing the sheet is "Not now"', (tester) async {
      await openDocuments(tester);
      await refuse(tester);
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(20, 20));
      await run(tester);

      expect(find.byType(AppConfirmSheet), findsNothing);
      expectNothingSent();
      await tester.tap(find.text(_en.documentsUpload));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsPickTypeTitle), findsOneWidget);
    });

    testWidgets('where Settings cannot open (Android): no Settings button, '
        'the message and two actions', (tester) async {
      settings.canOpenResult = false;
      await openDocuments(tester);
      await refuse(tester);
      await tester.pumpAndSettle();

      expect(inAccessSheet(_en.documentsCameraOffTitle), findsOneWidget);
      expect(inAccessSheet(_en.documentsOpenSettings), findsNothing);
      expect(inAccessSheet(_en.documentsChooseFileInstead), findsOneWidget);
      expect(inAccessSheet(_en.documentsNotNow), findsOneWidget);
    });
  });

  group('no connection and failures', () {
    testWidgets('picking with no connection: the offline snackbar, no job, '
        'the file is discarded', (tester) async {
      await openDocuments(tester);
      picker.queue.add(Picked(_file('transcript.pdf', FileKind.pdf)));
      // The phone lost the connection after the page last looked.
      when(
        connectivity.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.offline);

      await chooseSource(tester, DocumentType.attachment, PickSource.files);
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(_en.offlineBanner),
        ),
        findsOneWidget,
      );
      expect(uploads, isEmpty);
      expect(find.byType(UploadRow), findsNothing);
      expect(discarder.discarded, ['/tmp/picked/transcript.pdf']);
    });

    testWidgets('a failed upload shows D.5, and Retry sends the same file '
        'again until it is done', (tester) async {
      await openDocuments(tester);
      picker.queue.add(Picked(_file('transcript.pdf', FileKind.pdf)));
      await chooseSource(tester, DocumentType.attachment, PickSource.files);

      uploads.single.reply.completeError(
        DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'offline',
        ),
      );
      await run(tester);
      // The store maps what the data source throws; a plain error is the
      // server line.
      expect(find.text(_en.documentsRetry), findsOneWidget);

      await tester.tap(find.text(_en.documentsRetry));
      await run(tester);
      expect(uploads, hasLength(2));
      expect(uploads.last.file.path, uploads.first.file.path);
      expect(find.text(_en.documentsRetry), findsNothing);

      onServer = _server(attachment: 'transcript.pdf');
      uploads.last.reply.complete(
        UploadedDocumentModel(type: DocumentType.attachment.wireValue),
      );
      await run(tester);

      expect(find.byType(UploadRow), findsNothing);
      expect(find.text(ltr('transcript.pdf')), findsOneWidget);
    });

    testWidgets('a failed attachment upload does not block picking another: '
        'the new file gets its own row beside the failed one', (tester) async {
      await openDocuments(tester);
      picker.queue
        ..add(Picked(_file('first.pdf', FileKind.pdf)))
        ..add(Picked(_file('second.pdf', FileKind.pdf)));
      await chooseSource(tester, DocumentType.attachment, PickSource.files);
      uploads.single.reply.completeError(StateError('server'));
      await run(tester);
      expect(find.text(_en.documentsRetry), findsOneWidget);

      await chooseSource(tester, DocumentType.attachment, PickSource.files);

      expect(uploads, hasLength(2));
      expect(uploads.last.file.name, 'second.pdf');
      expect(find.text(ltr('second.pdf')), findsOneWidget);
      // The failed file keeps its row (and its Retry); nothing is discarded.
      expect(find.text(ltr('first.pdf')), findsOneWidget);
      expect(discarder.discarded, isEmpty);
    });

    testWidgets('closing a running upload cancels it and removes the row', (
      tester,
    ) async {
      await openDocuments(tester);
      picker.queue.add(Picked(_file('transcript.pdf', FileKind.pdf)));
      await chooseSource(tester, DocumentType.attachment, PickSource.files);
      final token =
          verify(
                () => remote.upload(
                  type: any(named: 'type'),
                  file: any(named: 'file'),
                  onProgress: any(named: 'onProgress'),
                  cancelToken: captureAny(named: 'cancelToken'),
                ),
              ).captured.single
              as CancelToken;

      await tester.tap(find.byIcon(AppIcons.x));
      await run(tester);
      expect(token.isCancelled, isTrue);
      // The real client ends a cancelled call with this.
      uploads.single.reply.completeError(const RequestCancelledException());
      await run(tester);

      expect(find.byType(UploadRow), findsNothing);
      expect(discarder.discarded, ['/tmp/picked/transcript.pdf']);
    });
  });

  testWidgets('two Upload taps before the sheet shows open one sheet', (
    tester,
  ) async {
    await openDocuments(tester);
    final upload = tester.widget<AppButton>(
      find.widgetWithText(AppButton, _en.documentsUpload),
    );

    // Both land before a frame: a tap can't reach the button once the
    // sheet's barrier is up.
    upload.onPressed!();
    upload.onPressed!();
    await tester.pumpAndSettle();

    expect(find.byType(AppPickerSheet<DocumentType>), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(_en.actionClose));
    await tester.pumpAndSettle();
    expect(find.byType(AppPickerSheet<DocumentType>), findsNothing);
  });

  testWidgets('leaving My documents mid-upload and coming back still shows '
      'the progress: the store outlives the page', (tester) async {
    await openDocuments(tester);
    picker.queue.add(Picked(_file('transcript.pdf', FileKind.pdf)));
    await chooseSource(tester, DocumentType.attachment, PickSource.files);
    uploads.single.progress(620, 1000);
    await run(tester);

    router.go('/profile');
    await tester.pumpAndSettle();
    expect(find.byType(DocumentsPage), findsNothing);
    // The job runs on: the send wasn't cancelled.
    expect(uploads, hasLength(1));
    expect(uploads.single.reply.isCompleted, isFalse);

    router.go('/documents');
    await run(tester);

    expect(find.byType(DocumentsPage), findsOneWidget);
    expect(find.byType(UploadRow), findsOneWidget);
    expect(
      find.text('${_en.documentsUploading} ${ltr(_en.documentsProgress(62))}'),
      findsOneWidget,
    );

    // It finishes while the page is open again.
    onServer = _server(attachment: 'transcript.pdf');
    uploads.single.reply.complete(
      UploadedDocumentModel(type: DocumentType.attachment.wireValue),
    );
    await run(tester);
    expect(find.byType(UploadRow), findsNothing);
    expect(find.text(ltr('transcript.pdf')), findsOneWidget);
  });

  group("Profile's summary row", () {
    test("follows a finished upload through the repository's status "
        'changes', () async {
      final summary = DocumentsSummaryCubit(
        getStatus: GetDocumentsStatusUseCase(repository),
        watchStatus: WatchDocumentsStatusUseCase(repository),
      );
      addTearDown(summary.close);
      await summary.load();
      expect(summary.state, DocumentsSummaryState.known(onServer.toEntity()));
      expect(
        (summary.state as DocumentsSummaryKnown).status,
        const DocumentsStatus(complete: false),
      );

      await store.start(
        DocumentType.passport,
        _file('passport.jpg', FileKind.jpg),
      );
      await pumpEventQueue();
      onServer = _server(passport: 'passport.jpg');
      uploads.single.reply.complete(
        UploadedDocumentModel(type: DocumentType.passport.wireValue),
      );
      await pumpEventQueue();

      final status = (summary.state as DocumentsSummaryKnown).status;
      expect(status.passport?.fileName, 'passport.jpg');
      expect(status.attachments, isEmpty);
      expect(status.complete, isFalse);
    });
  });
}
