import 'package:apply_uni_app/features/catalogue/data/datasources/catalogue_remote_data_source.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_field_results_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_universities_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/field_results_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';

/// A mocked [CatalogueRepository], for the use case tests.
class MockCatalogueRepository extends Mock implements CatalogueRepository {}

/// A mocked [CatalogueRemoteDataSource], for the repository tests.
class MockCatalogueRemoteDataSource extends Mock
    implements CatalogueRemoteDataSource {}

/// A mocked [GetExploreOverviewUseCase], for `ExploreCubit`'s tests.
class MockGetExploreOverviewUseCase extends Mock
    implements GetExploreOverviewUseCase {}

/// A mocked [GetUniversitiesUseCase], for `UniversitiesBloc`'s tests.
class MockGetUniversitiesUseCase extends Mock
    implements GetUniversitiesUseCase {}

/// A mocked [ExploreCubit], for pages and router tests that only need
/// Explore on screen.
class MockExploreCubit extends MockCubit<ExploreState>
    implements ExploreCubit {}

/// A mocked [UniversitiesBloc], for the Universities page's tests.
class MockUniversitiesBloc
    extends MockBloc<UniversitiesEvent, UniversitiesState>
    implements UniversitiesBloc {}

/// A mocktail [GetFieldResultsUseCase].
class MockGetFieldResultsUseCase extends Mock
    implements GetFieldResultsUseCase {}

/// A [FieldResultsCubit] whose states a page test sets.
class MockFieldResultsCubit extends MockCubit<FieldResultsState>
    implements FieldResultsCubit {}
