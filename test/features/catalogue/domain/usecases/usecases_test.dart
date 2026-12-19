import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_field_results_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_programme_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_universities_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_programmes_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

void main() {
  late MockCatalogueRepository repository;

  setUp(() => repository = MockCatalogueRepository());

  const failure = Failure.network();

  group('GetExploreOverviewUseCase', () {
    const overview = ExploreOverview(
      universities: [],
      levels: [],
      fields: [],
      totalProgrammes: 0,
      programmesPerLevel: {},
    );

    test('passes refresh and returns the overview', () async {
      when(
        () => repository.getExploreOverview(refresh: true),
      ).thenAnswer((_) async => const Right(overview));
      final result = await GetExploreOverviewUseCase(
        repository,
      )(const RefreshParams(refresh: true));
      expect(result, const Right<Failure, ExploreOverview>(overview));
    });

    test('returns the failure', () async {
      when(
        () => repository.getExploreOverview(),
      ).thenAnswer((_) async => const Left(failure));
      final result = await GetExploreOverviewUseCase(
        repository,
      )(const RefreshParams());
      expect(result, const Left<Failure, ExploreOverview>(failure));
    });
  });

  test('GetUniversitiesUseCase passes refresh and returns the list', () async {
    final list = [CatalogueSamples.university()];
    when(
      () => repository.getUniversities(),
    ).thenAnswer((_) async => Right(list));
    final result = await GetUniversitiesUseCase(
      repository,
    )(const RefreshParams());
    expect(result.getRight().toNullable(), list);
  });

  test('GetFieldResultsUseCase passes the field, level and refresh', () async {
    when(
      () => repository.getFieldResults(1, 6, refresh: true),
    ).thenAnswer((_) async => const Right(null));
    final result = await GetFieldResultsUseCase(repository)(
      const FieldResultsParams(fieldId: 1, levelId: 6, refresh: true),
    );
    expect(result, const Right<Failure, FieldResults?>(null));
  });

  test('GetUniversityProgrammesUseCase passes the page', () async {
    final page = CatalogueSamples.page(const [], page: 3, lastPage: 3);
    when(
      () => repository.getUniversityProgrammes(1, null, 3),
    ).thenAnswer((_) async => Right(page));
    final result = await GetUniversityProgrammesUseCase(
      repository,
    )(const UniversityProgrammesParams(universityId: 1, page: 3));
    expect(result.getRight().toNullable(), page);
  });

  test('GetProgrammeUseCase passes the id and refresh', () async {
    when(
      () => repository.getProgramme(42, refresh: true),
    ).thenAnswer((_) async => const Right(ProgrammeNotFound()));
    final result = await GetProgrammeUseCase(
      repository,
    )(const ProgrammeParams(programmeId: 42, refresh: true));
    expect(result, const Right<Failure, ProgrammeLookup>(ProgrammeNotFound()));
  });
}
