import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/document_upload_store.dart';
import 'package:apply_uni_app/features/documents/data/file_preparer.dart';
import 'package:apply_uni_app/features/documents/data/picked_file_discarder.dart';
import 'package:apply_uni_app/features/documents/data/repositories/documents_repository_impl.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/cancel_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/discard_picked_file_usecase.dart';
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
import 'package:get_it/get_it.dart';

/// Registers the documents feature (spec 007): the student's passport and
/// attachment, read from `Documents/mine` and filled by uploads.
///
/// Runs after the network (the data source needs `ApiClient`) and after
/// core's `UserDataCleaner`, which drops the status on sign-out and on
/// session expiry (CLAUDE.md §4: the app layer composes the features).
/// Apply reads `GetDocumentsStatusUseCase` through its own registration, so
/// this runs before apply's (contracts/routing-and-slots.md §5). The upload
/// store keeps the uploads for the life of the app, so it is one instance,
/// and a `UserDataScope` that cancels them on sign-out and expiry. The file
/// preparer is one instance too, seen both as the picker and as the
/// discarder of temporary files. The connectivity use cases and screen privacy
/// come from core; the preview cubit turns the latter on and off.
void registerDocumentsDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<DocumentsRemoteDataSource>(
      () => DocumentsRemoteDataSource(sl()),
    )
    // One repository for the app: it keeps the status for the session.
    ..registerLazySingleton<DocumentsRepository>(
      () => DocumentsRepositoryImpl(remote: sl(), logger: sl()),
    )
    ..registerLazySingleton<GetDocumentsStatusUseCase>(
      () => GetDocumentsStatusUseCase(sl()),
    )
    ..registerLazySingleton<GetDocumentContentUseCase>(
      () => GetDocumentContentUseCase(sl()),
    )
    ..registerLazySingleton<DeleteDocumentUseCase>(
      () => DeleteDocumentUseCase(sl()),
    )
    ..registerLazySingleton<WatchDocumentsStatusUseCase>(
      () => WatchDocumentsStatusUseCase(sl()),
    )
    // One preparer, two roles: the store deletes the files it picks.
    ..registerLazySingleton<FilePreparer>(FilePreparer.new)
    ..registerLazySingleton<DocumentPicker>(() => sl<FilePreparer>())
    ..registerLazySingleton<PickedFileDiscarder>(() => sl<FilePreparer>())
    // One store for the app: a job must outlive the screen that started it.
    ..registerLazySingleton<DocumentUploadStore>(
      () => DocumentUploadStore(
        remote: sl(),
        repository: sl(),
        discarder: sl(),
        connectivity: sl(),
        logger: sl(),
      ),
    )
    ..registerLazySingleton<DocumentUploads>(() => sl<DocumentUploadStore>())
    ..registerLazySingleton<StartUploadUseCase>(() => StartUploadUseCase(sl()))
    ..registerLazySingleton<RetryUploadUseCase>(() => RetryUploadUseCase(sl()))
    ..registerLazySingleton<CancelUploadUseCase>(
      () => CancelUploadUseCase(sl()),
    )
    ..registerLazySingleton<DismissUploadUseCase>(
      () => DismissUploadUseCase(sl()),
    )
    ..registerLazySingleton<WatchUploadsUseCase>(
      () => WatchUploadsUseCase(sl()),
    )
    ..registerLazySingleton<PickDocumentUseCase>(
      () => PickDocumentUseCase(picker: sl(), documents: sl(), uploads: sl()),
    )
    ..registerLazySingleton<DiscardPickedFileUseCase>(
      () => DiscardPickedFileUseCase(sl()),
    )
    ..registerFactory<DocumentsCubit>(
      () => DocumentsCubit(
        getStatus: sl(),
        watchStatus: sl(),
        watchUploads: sl(),
        retryUpload: sl(),
        cancelUpload: sl(),
        dismissUpload: sl(),
        deleteDocument: sl(),
        watchConnectivity: sl(),
        getConnectivity: sl(),
      ),
    )
    ..registerFactory<UploadFlowCubit>(
      () => UploadFlowCubit(
        pickDocument: sl(),
        startUpload: sl(),
        discardPickedFile: sl(),
      ),
    )
    ..registerFactory<DocumentPreviewCubit>(
      () => DocumentPreviewCubit(
        getStatus: sl(),
        getContent: sl(),
        deleteDocument: sl(),
        getConnectivity: sl(),
        screenPrivacy: sl(),
      ),
    )
    ..registerFactory<DocumentsSummaryCubit>(
      () => DocumentsSummaryCubit(getStatus: sl(), watchStatus: sl()),
    );
  // The status and the uploads are the student's personal data: dropped on
  // sign-out and on expiry. The cleaner needs the instances, so they are
  // built here.
  sl<UserDataCleaner>()
    ..register(sl<DocumentsRepository>() as UserDataScope)
    ..register(sl<DocumentUploadStore>());
}
