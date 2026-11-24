import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/saved/data/datasources/saved_remote_data_source.dart';
import 'package:apply_uni_app/features/saved/data/repositories/saved_repository_impl.dart';
import 'package:apply_uni_app/features/saved/data/saved_store.dart';
import 'package:apply_uni_app/features/saved/domain/repositories/saved_repository.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/remove_saved_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/watch_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:get_it/get_it.dart';

/// Registers the saved feature (spec 006): the Saved list kept on the
/// student's account through `Wishlist` (US7).
///
/// Runs after core's `UserDataCleaner`, which drops the list on sign-out and
/// on session expiry (research R5), and after the connectivity use case the
/// writes check first (CLAUDE.md §4: the app layer composes the features).
/// The cubits are factories: P.1's [HeartCubit] takes the programme's id as
/// its parameter, and the Saved tab's [SavedCubit] none.
void registerSavedDependencies(GetIt sl) {
  final store = SavedStore();
  sl
    // One store for the app: the list lives as long as the session.
    ..registerSingleton<SavedStore>(store)
    ..registerLazySingleton<SavedRemoteDataSource>(
      () => SavedRemoteDataSource(sl()),
    )
    ..registerLazySingleton<SavedRepository>(
      () => SavedRepositoryImpl(remote: sl(), store: sl(), logger: sl()),
    )
    ..registerLazySingleton<LoadSavedUseCase>(() => LoadSavedUseCase(sl()))
    ..registerLazySingleton<WatchSavedUseCase>(() => WatchSavedUseCase(sl()))
    ..registerLazySingleton<SaveProgrammeUseCase>(
      () => SaveProgrammeUseCase(sl(), sl()),
    )
    ..registerLazySingleton<RemoveSavedProgrammeUseCase>(
      () => RemoveSavedProgrammeUseCase(sl(), sl()),
    )
    ..registerFactoryParam<HeartCubit, int, void>(
      (programmeId, _) => HeartCubit(
        programmeId: programmeId,
        loadSaved: sl(),
        watchSaved: sl(),
        saveProgramme: sl(),
        removeSaved: sl(),
      ),
    )
    // The Saved tab's cubit: one per tab build, over the shared list.
    ..registerFactory<SavedCubit>(
      () => SavedCubit(
        watchSaved: sl(),
        loadSaved: sl(),
        saveProgramme: sl(),
        removeSavedProgramme: sl(),
      ),
    );
  sl<UserDataCleaner>().register(store);
}
