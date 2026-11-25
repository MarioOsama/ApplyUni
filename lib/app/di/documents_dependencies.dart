import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/repositories/documents_repository_impl.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_uploads_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:get_it/get_it.dart';

/// Registers the documents feature (spec 007): the student's passport and
/// attachment, read from `Documents/mine`.
///
/// Runs after the network (the data source needs `ApiClient`) and after
/// core's `UserDataCleaner`, which drops the status on sign-out and on
/// session expiry (CLAUDE.md §4: the app layer composes the features).
/// Apply reads `GetDocumentsStatusUseCase` through its own registration, so
/// this runs before apply's (contracts/routing-and-slots.md §5). The upload
/// store, file preparer and the other use cases are added by the stories
/// that need them. The connectivity use cases come from core.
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
    ..registerLazySingleton<WatchDocumentsStatusUseCase>(
      () => WatchDocumentsStatusUseCase(sl()),
    )
    // Until T041 this is a stub with no dependencies.
    ..registerLazySingleton<WatchUploadsUseCase>(WatchUploadsUseCase.new)
    ..registerFactory<DocumentsCubit>(
      () => DocumentsCubit(
        getStatus: sl(),
        watchStatus: sl(),
        watchUploads: sl(),
        watchConnectivity: sl(),
        getConnectivity: sl(),
      ),
    )
    ..registerFactory<DocumentsSummaryCubit>(
      () => DocumentsSummaryCubit(getStatus: sl(), watchStatus: sl()),
    );
  // The status is the student's personal data: dropped on sign-out and on
  // expiry. The cleaner needs the instance, so it is built here.
  sl<UserDataCleaner>().register(sl<DocumentsRepository>() as UserDataScope);
}
