import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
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
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late GetIt locator;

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
    registerNetworkDependencies(locator, env);
    registerConnectivityDependencies(locator);
    registerCatalogueDependencies(locator);
  });

  tearDown(() => locator.reset());

  test('the data layer resolves', () {
    expect(
      locator<CatalogueRemoteDataSource>(),
      isA<CatalogueRemoteDataSource>(),
    );
    expect(locator<CatalogueRepository>(), isA<CatalogueRepositoryImpl>());
    expect(locator<BoundedPool>().limit, 4);
  });

  test('every use case resolves', () {
    expect(locator<GetExploreOverviewUseCase>(), isNotNull);
    expect(locator<GetUniversitiesUseCase>(), isNotNull);
    expect(locator<GetUniversityDetailsUseCase>(), isNotNull);
    expect(locator<GetFieldResultsUseCase>(), isNotNull);
    expect(locator<GetUniversityProgrammesUseCase>(), isNotNull);
    expect(locator<GetProgrammeUseCase>(), isNotNull);
    expect(locator<SearchProgrammesUseCase>(), isNotNull);
  });

  test('the cache, pool and repository are one instance each', () {
    expect(
      identical(
        locator<CatalogueMemoryCache>(),
        locator<CatalogueMemoryCache>(),
      ),
      isTrue,
    );
    expect(identical(locator<BoundedPool>(), locator<BoundedPool>()), isTrue);
    expect(
      identical(locator<CatalogueRepository>(), locator<CatalogueRepository>()),
      isTrue,
    );
  });

  test('each screen gets its own bloc or cubit', () async {
    final explore = locator<ExploreCubit>();
    final universities = locator<UniversitiesBloc>();
    expect(identical(explore, locator<ExploreCubit>()), isFalse);
    expect(identical(universities, locator<UniversitiesBloc>()), isFalse);
    expect(explore.state.status, CatalogueStatus.loading);
    expect(universities.state.status, CatalogueStatus.loading);
    await explore.close();
    await universities.close();
  });
}
