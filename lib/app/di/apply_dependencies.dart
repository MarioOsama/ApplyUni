import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_programme_labels_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/start_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/toggle_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:get_it/get_it.dart';

/// Registers the apply feature (spec 006): the selection, the search for
/// the universities offering a programme, the draft, the send and past
/// applications (US1 – US4).
///
/// Runs after the catalogue, whose repository it reads, and after core's
/// `UserDataCleaner`, which drops the selection on sign-out (research R5;
/// CLAUDE.md §4: the app layer composes the features).
void registerApplyDependencies(GetIt sl) {
  final store = SelectionStore();
  sl
    // One store for the app: the selection lives as long as the process
    // (FR-009).
    ..registerSingleton<SelectionStore>(store)
    ..registerLazySingleton<SelectionRepository>(
      () => SelectionRepositoryImpl(sl()),
    )
    // A singleton: it keeps what it found per programme for the session
    // (research R15).
    ..registerLazySingleton<FindOfferingsUseCase>(
      () => FindOfferingsUseCase(sl()),
    )
    ..registerLazySingleton<StartSelectionUseCase>(
      () => StartSelectionUseCase(sl(), sl()),
    )
    ..registerLazySingleton<ToggleUniversityUseCase>(
      () => ToggleUniversityUseCase(sl()),
    )
    ..registerLazySingleton<RemoveUniversityUseCase>(
      () => RemoveUniversityUseCase(sl()),
    )
    ..registerLazySingleton<WatchSelectionUseCase>(
      () => WatchSelectionUseCase(sl()),
    )
    ..registerLazySingleton<ClearSelectionUseCase>(
      () => ClearSelectionUseCase(sl()),
    )
    ..registerLazySingleton<RefreshSelectionUseCase>(
      () => RefreshSelectionUseCase(sl()),
    )
    ..registerLazySingleton<GetProgrammeLabelsUseCase>(
      () => GetProgrammeLabelsUseCase(sl()),
    )
    ..registerFactory<ApplyStarterCubit>(() => ApplyStarterCubit(sl()))
    ..registerFactory<PickUniversitiesCubit>(
      () => PickUniversitiesCubit(
        findOfferings: sl(),
        toggleUniversity: sl(),
        watchSelection: sl(),
        clearSelection: sl(),
        refreshSelection: sl(),
        getConnectivity: sl(),
      ),
    )
    ..registerFactory<SelectionCubit>(
      () => SelectionCubit(
        watchSelection: sl(),
        removeUniversity: sl(),
        clearSelection: sl(),
        getLabels: sl(),
      ),
    );
  sl<UserDataCleaner>().register(store);
}
