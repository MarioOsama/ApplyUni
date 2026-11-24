import 'package:apply_uni_app/core/utils/bounded_pool.dart';
import 'package:apply_uni_app/features/catalogue/data/catalogue_memory_cache.dart';
import 'package:apply_uni_app/features/catalogue/data/datasources/catalogue_remote_data_source.dart';
import 'package:apply_uni_app/features/catalogue/data/repositories/catalogue_repository_impl.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_field_results_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_programme_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_universities_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_details_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_programmes_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/search_programmes_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/field_results_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_bloc.dart';
import 'package:get_it/get_it.dart';

/// How many catalogue requests run at once (research R6: the dev server
/// gains nothing past 4).
const int catalogueRequestLimit = 4;

/// Registers the catalogue feature (spec 005): its data source, request
/// pool, session cache, repository, use cases, and the screens' blocs and
/// cubits (factories: each route creates its own).
///
/// Needs the network (`ApiClient`) and the connectivity use case, so it
/// runs after `registerNetworkDependencies` and
/// `registerConnectivityDependencies`.
void registerCatalogueDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<CatalogueRemoteDataSource>(
      () => CatalogueRemoteDataSource(sl()),
    )
    // Only the catalogue uses the pool, so it is registered as the
    // catalogue's own.
    ..registerLazySingleton<BoundedPool>(
      () => BoundedPool(catalogueRequestLimit),
    )
    ..registerLazySingleton<CatalogueMemoryCache>(CatalogueMemoryCache.new)
    ..registerLazySingleton<CatalogueRepository>(
      () => CatalogueRepositoryImpl(dataSource: sl(), pool: sl(), cache: sl()),
    )
    ..registerLazySingleton<GetExploreOverviewUseCase>(
      () => GetExploreOverviewUseCase(sl()),
    )
    ..registerLazySingleton<GetUniversitiesUseCase>(
      () => GetUniversitiesUseCase(sl()),
    )
    ..registerLazySingleton<GetUniversityDetailsUseCase>(
      () => GetUniversityDetailsUseCase(sl()),
    )
    ..registerLazySingleton<GetFieldResultsUseCase>(
      () => GetFieldResultsUseCase(sl()),
    )
    ..registerLazySingleton<GetUniversityProgrammesUseCase>(
      () => GetUniversityProgrammesUseCase(sl()),
    )
    ..registerLazySingleton<GetProgrammeUseCase>(
      () => GetProgrammeUseCase(sl()),
    )
    // Apply's search for the universities offering a programme (spec 006).
    ..registerLazySingleton<SearchProgrammesUseCase>(
      () => SearchProgrammesUseCase(sl()),
    )
    ..registerFactory<ExploreCubit>(
      () => ExploreCubit(getOverview: sl(), getConnectivity: sl()),
    )
    ..registerFactory<UniversitiesBloc>(
      () => UniversitiesBloc(getUniversities: sl(), getConnectivity: sl()),
    )
    ..registerFactory<FieldResultsCubit>(
      () => FieldResultsCubit(
        getOverview: sl(),
        getFieldResults: sl(),
        getConnectivity: sl(),
      ),
    )
    ..registerFactory<UniversityDetailsCubit>(
      () => UniversityDetailsCubit(
        getUniversities: sl(),
        getDetails: sl(),
        getProgrammes: sl(),
        getOverview: sl(),
        getConnectivity: sl(),
      ),
    )
    ..registerFactory<UniversityProgrammesBloc>(
      () => UniversityProgrammesBloc(
        getUniversities: sl(),
        getProgrammes: sl(),
        getOverview: sl(),
        getConnectivity: sl(),
      ),
    )
    ..registerFactory<ProgrammeDetailsCubit>(
      () => ProgrammeDetailsCubit(
        getProgramme: sl(),
        getOverview: sl(),
        getConnectivity: sl(),
      ),
    );
}
