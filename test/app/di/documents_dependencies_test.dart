import 'dart:async';
import 'dart:io';

import 'package:apply_uni_app/app/di/documents_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/document_upload_store.dart';
import 'package:apply_uni_app/features/documents/data/file_preparer.dart';
import 'package:apply_uni_app/features/documents/data/models/documents_mine_model.dart';
import 'package:apply_uni_app/features/documents/data/models/uploaded_document_model.dart';
import 'package:apply_uni_app/features/documents/data/picked_file_discarder.dart';
import 'package:apply_uni_app/features/documents/data/repositories/documents_repository_impl.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/cancel_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/dismiss_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_document_content_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/pick_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/retry_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/start_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_uploads_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/mocks.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late GetIt locator;
  late _MockApiClient client;

  Future<DocumentsMineModel> mineCall() => client.get<DocumentsMineModel>(
    ApiEndpoints.documentsMine,
    parse: any(named: 'parse'),
  );

  setUpAll(() => registerFallbackValue(FormData()));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    locator = GetIt.asNewInstance();
    final env = Env.fromMap(const {
      'FLAVOR': 'dev',
      'API_BASE_URL': 'https://api.example.com',
    }, expected: Flavor.dev);
    registerCoreDependencies(
      locator,
      env,
      await SharedPreferences.getInstance(),
    );
    // A scripted client in place of the network stack: no real network.
    client = _MockApiClient();
    when(mineCall).thenAnswer((_) async => const DocumentsMineModel());
    locator.registerLazySingleton<ApiClient>(() => client);
    // The documents cubit watches the connection: a scripted service, so
    // no platform channel is touched.
    final connectivity = MockConnectivityService();
    when(
      () => connectivity.onStatusChanged,
    ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
    when(
      connectivity.currentStatus,
    ).thenAnswer((_) async => ConnectivityStatus.online);
    await locator.unregister<ConnectivityService>();
    locator.registerLazySingleton<ConnectivityService>(() => connectivity);
    registerConnectivityDependencies(locator);
    registerDocumentsDependencies(locator);
  });

  tearDown(() => locator.reset());

  test('the data source, repository and use case resolve', () {
    expect(locator<DocumentsRemoteDataSource>(), isNotNull);
    expect(locator<DocumentsRepository>(), isA<DocumentsRepositoryImpl>());
    expect(locator<GetDocumentsStatusUseCase>(), isNotNull);
  });

  test('each is one instance for the app', () {
    expect(
      identical(
        locator<DocumentsRemoteDataSource>(),
        locator<DocumentsRemoteDataSource>(),
      ),
      isTrue,
    );
    expect(
      identical(locator<DocumentsRepository>(), locator<DocumentsRepository>()),
      isTrue,
    );
    expect(
      identical(
        locator<GetDocumentsStatusUseCase>(),
        locator<GetDocumentsStatusUseCase>(),
      ),
      isTrue,
    );
  });

  test('the content use case is one instance, over the repository', () {
    expect(
      identical(
        locator<GetDocumentContentUseCase>(),
        locator<GetDocumentContentUseCase>(),
      ),
      isTrue,
    );
  });

  test('the delete use case is one instance, over the repository', () {
    expect(
      identical(
        locator<DeleteDocumentUseCase>(),
        locator<DeleteDocumentUseCase>(),
      ),
      isTrue,
    );
  });

  test('the watch use cases are one instance each, over the repository', () {
    expect(
      identical(
        locator<WatchDocumentsStatusUseCase>(),
        locator<WatchDocumentsStatusUseCase>(),
      ),
      isTrue,
    );
    expect(
      identical(locator<WatchUploadsUseCase>(), locator<WatchUploadsUseCase>()),
      isTrue,
    );
  });

  test('the upload store is one instance for the app, seen as the '
      'DocumentUploads contract', () {
    expect(
      identical(locator<DocumentUploadStore>(), locator<DocumentUploadStore>()),
      isTrue,
    );
    expect(
      identical(locator<DocumentUploads>(), locator<DocumentUploadStore>()),
      isTrue,
    );
  });

  test('one file preparer is both the picker and the discarder', () {
    expect(locator<DocumentPicker>(), same(locator<FilePreparer>()));
    expect(locator<PickedFileDiscarder>(), same(locator<FilePreparer>()));
  });

  test('the upload use cases are one instance each', () {
    expect(
      identical(locator<StartUploadUseCase>(), locator<StartUploadUseCase>()),
      isTrue,
    );
    expect(
      identical(locator<RetryUploadUseCase>(), locator<RetryUploadUseCase>()),
      isTrue,
    );
    expect(
      identical(locator<CancelUploadUseCase>(), locator<CancelUploadUseCase>()),
      isTrue,
    );
    expect(
      identical(
        locator<DismissUploadUseCase>(),
        locator<DismissUploadUseCase>(),
      ),
      isTrue,
    );
  });

  test('the pick use case is one instance, over the picker', () {
    expect(
      identical(locator<PickDocumentUseCase>(), locator<PickDocumentUseCase>()),
      isTrue,
    );
  });

  test('the upload flow cubit is new each time, idle, and asks for '
      'nothing when made', () async {
    final first = locator<UploadFlowCubit>();
    final second = locator<UploadFlowCubit>();
    addTearDown(first.close);
    addTearDown(second.close);

    expect(identical(first, second), isFalse);
    expect(first.state, const UploadFlowState.idle());
    verifyNever(mineCall);
  });

  test('the upload store is a registered UserDataScope: sign-out and expiry '
      'cancel what runs', () async {
    final dir = await Directory.systemTemp.createTemp('documents_di_test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/stored.jpg')..writeAsBytesSync([1, 2, 3]);
    // An upload that never answers.
    final pending = Completer<UploadedDocumentModel>();
    addTearDown(() {
      if (!pending.isCompleted) pending.completeError(StateError('end'));
    });
    when(
      () => client.upload<UploadedDocumentModel>(
        ApiEndpoints.documentsUpload,
        data: any(named: 'data'),
        parse: any(named: 'parse'),
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
        sendTimeout: any(named: 'sendTimeout'),
        receiveTimeout: any(named: 'receiveTimeout'),
      ),
    ).thenAnswer((_) => pending.future);
    final uploads = locator<DocumentUploads>();
    final seen = <List<UploadJob>>[];
    final subscription = uploads.jobs.listen(seen.add);
    addTearDown(subscription.cancel);

    for (final end in [
      () => locator<UserDataCleaner>().signedOut(),
      () => locator<UserDataCleaner>().sessionExpired(),
    ]) {
      await uploads.start(
        DocumentType.passport,
        PickedFile(
          name: 'a.jpg',
          lengthInBytes: 3,
          kind: FileKind.jpg,
          path: file.path,
        ),
      );
      await pumpEventQueue();
      expect(seen.last.map((job) => job.type), [DocumentType.passport]);

      await end();
      await pumpEventQueue();

      expect(seen.last, isEmpty);
      // The temporary copy is gone with the job.
      expect(file.existsSync(), isFalse);
      file.writeAsBytesSync([1, 2, 3]);
    }
  });

  test('the cubits are new each time, and ask for nothing when made', () {
    final documents = locator<DocumentsCubit>();
    final summary = locator<DocumentsSummaryCubit>();
    addTearDown(documents.close);
    addTearDown(summary.close);

    expect(identical(documents, locator<DocumentsCubit>()), isFalse);
    expect(identical(summary, locator<DocumentsSummaryCubit>()), isFalse);
    expect(summary.state, const DocumentsSummaryState.unknown());
    expect(documents.state, const DocumentsState.loading());
    verifyNever(mineCall);
  });

  test('the preview cubit is new each time and opens nothing when made', () {
    final first = locator<DocumentPreviewCubit>();
    final second = locator<DocumentPreviewCubit>();
    addTearDown(first.close);
    addTearDown(second.close);

    expect(identical(first, second), isFalse);
    expect(first.state, const DocumentPreviewState.opening());
    verifyNever(mineCall);
  });

  test('the use case reads the repository, which keeps the status for the '
      'session', () async {
    await locator<GetDocumentsStatusUseCase>()(
      const GetDocumentsStatusParams(),
    );
    await locator<GetDocumentsStatusUseCase>()(
      const GetDocumentsStatusParams(),
    );
    verify(mineCall).called(1);
  });

  test('the repository is a registered UserDataScope: sign-out and expiry '
      'clear it', () async {
    final useCase = locator<GetDocumentsStatusUseCase>();
    const params = GetDocumentsStatusParams();
    await useCase(params);
    verify(mineCall).called(1);

    await locator<UserDataCleaner>().signedOut();
    await useCase(params);
    verify(mineCall).called(1);

    await locator<UserDataCleaner>().sessionExpired();
    await useCase(params);
    verify(mineCall).called(1);
  });
}
