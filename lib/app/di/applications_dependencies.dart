import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/applications/data/datasources/applications_remote_data_source.dart';
import 'package:apply_uni_app/features/applications/data/repositories/applications_repository_impl.dart';
import 'package:apply_uni_app/features/applications/domain/repositories/applications_repository.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_applications_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/watch_applications_changes_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:get_it/get_it.dart';

/// Registers the applications feature (spec 007): the student's sent
/// applications on the Applications tab.
///
/// Runs after the network (the data source needs `ApiClient`), after core's
/// `UserDataCleaner` and `ApplicationsChangedNotifier`, and after the
/// catalogue (the labels use case reads its fields and programmes). It runs
/// after documents' and before apply's (contracts/routing-and-slots.md §5;
/// CLAUDE.md §4: the app layer composes the features). The cubit is a
/// factory: the shell makes one per build, lazily, for a signed-in student.
/// One application's page (US2) has its own factory cubit, made by its
/// route.
void registerApplicationsDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<ApplicationsRemoteDataSource>(
      () => ApplicationsRemoteDataSource(sl()),
    )
    // One repository for the app: it keeps the list for the session, and
    // listens to the notifier a send tells.
    ..registerLazySingleton<ApplicationsRepository>(
      () => ApplicationsRepositoryImpl(
        remote: sl(),
        notifier: sl(),
        logger: sl(),
      ),
    )
    ..registerLazySingleton<GetApplicationsUseCase>(
      () => GetApplicationsUseCase(sl()),
    )
    ..registerLazySingleton<WatchApplicationsChangesUseCase>(
      () => WatchApplicationsChangesUseCase(sl()),
    )
    ..registerLazySingleton<GetApplicationLabelsUseCase>(
      () => GetApplicationLabelsUseCase(sl<CatalogueRepository>()),
    )
    ..registerLazySingleton<GetApplicationUseCase>(
      () => GetApplicationUseCase(sl()),
    )
    ..registerLazySingleton<GetUniversityRowsUseCase>(
      () => GetUniversityRowsUseCase(sl<CatalogueRepository>()),
    )
    ..registerFactory<ApplicationsCubit>(
      () => ApplicationsCubit(
        getApplications: sl(),
        watchChanges: sl(),
        getLabels: sl(),
        getConnectivity: sl(),
      ),
    )
    ..registerFactory<ApplicationDetailsCubit>(
      () => ApplicationDetailsCubit(
        getApplication: sl(),
        getLabels: sl(),
        getRows: sl(),
        getConnectivity: sl(),
      ),
    );
  // The list is the student's personal data: dropped on sign-out and on
  // expiry. The cleaner needs the instance, so it is built here.
  sl<UserDataCleaner>().register(
    sl<ApplicationsRepository>() as UserDataScope,
  );
}
