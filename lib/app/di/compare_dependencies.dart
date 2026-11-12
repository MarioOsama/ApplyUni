import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/data/repositories/comparison_repository_impl.dart';
import 'package:apply_uni_app/features/compare/domain/repositories/comparison_repository.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/add_to_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/replace_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/update_compared_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_picks_cubit.dart';
import 'package:get_it/get_it.dart';

/// Registers the compare feature (spec 006): the comparison of up to 3
/// programmes (US8).
///
/// Runs after the catalogue, whose `GetProgrammeUseCase` the replace use
/// case reads (CLAUDE.md §4: the app layer composes the features). The
/// store is not registered with the `UserDataCleaner`: the comparison holds
/// public catalogue data and survives sign-out (research R4). The cubits
/// are added with the stories that need them.
void registerCompareDependencies(GetIt sl) {
  sl
    // One store for the app: the comparison lives as long as the app.
    ..registerSingleton<ComparisonStore>(ComparisonStore())
    ..registerLazySingleton<ComparisonRepository>(
      () => ComparisonRepositoryImpl(sl()),
    )
    ..registerLazySingleton<AddToComparisonUseCase>(
      () => AddToComparisonUseCase(sl()),
    )
    ..registerLazySingleton<RemoveFromComparisonUseCase>(
      () => RemoveFromComparisonUseCase(sl()),
    )
    ..registerLazySingleton<WatchComparisonUseCase>(
      () => WatchComparisonUseCase(sl()),
    )
    ..registerLazySingleton<UpdateComparedProgrammeUseCase>(
      () => UpdateComparedProgrammeUseCase(sl()),
    )
    ..registerLazySingleton<ReplaceComparisonUseCase>(
      () => ReplaceComparisonUseCase(sl(), sl()),
    )
    // P.1's compare button: a new one for each catalogue page, over the
    // shared comparison.
    ..registerFactory<CompareButtonCubit>(
      () => CompareButtonCubit(
        addToComparison: sl(),
        removeFromComparison: sl(),
        watchComparison: sl(),
      ),
    )
    // The Compare page (C.1 – C.3, C.6): a new one for each visit.
    ..registerFactory<CompareCubit>(
      () => CompareCubit(
        watchComparison: sl(),
        removeFromComparison: sl(),
        updateComparedProgramme: sl(),
        getProgramme: sl(),
        getOverview: sl(),
      ),
    )
    // The Saved tab's "Compare {n} programmes" (F.2): one for each Saved tab.
    ..registerFactory<ComparePicksCubit>(
      () => ComparePicksCubit(replaceComparison: sl()),
    );
}
