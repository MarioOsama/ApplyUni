import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_details.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_details_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

void main() {
  late MockCatalogueRepository repository;
  late GetUniversityDetailsUseCase useCase;
  final university = CatalogueSamples.university();
  final atDiploma = CatalogueSamples.page([CatalogueSamples.programme()]);
  final everyLevel = CatalogueSamples.page([
    CatalogueSamples.programme(),
    CatalogueSamples.programme(id: 24, levelId: 5),
  ]);
  final empty = CatalogueSamples.page(const []);

  setUp(() {
    repository = MockCatalogueRepository();
    useCase = GetUniversityDetailsUseCase(repository);
    when(
      () => repository.getUniversity(1),
    ).thenAnswer((_) async => Right(UniversityFound(university)));
  });

  test('a level the university offers: its first page', () async {
    when(
      () => repository.getUniversityProgrammes(1, 6, 1),
    ).thenAnswer((_) async => Right(atDiploma));
    final result = await useCase(
      const UniversityDetailsParams(universityId: 1, levelId: 6),
    );
    expect(
      result.getRight().toNullable(),
      UniversityDetails(
        university: university,
        programmes: atDiploma,
        startLevelId: 6,
      ),
    );
    verifyNever(() => repository.getUniversityProgrammes(1, null, 1));
  });

  test('a level it does not offer: every level, startLevelId null', () async {
    when(
      () => repository.getUniversityProgrammes(1, 10, 1),
    ).thenAnswer((_) async => Right(empty));
    when(
      () => repository.getUniversityProgrammes(1, null, 1),
    ).thenAnswer((_) async => Right(everyLevel));
    final result = await useCase(
      const UniversityDetailsParams(universityId: 1, levelId: 10),
    );
    final details = result.getRight().toNullable();
    expect(details?.programmes, everyLevel);
    expect(details?.startLevelId, isNull);
  });

  test('no level: every level', () async {
    when(
      () => repository.getUniversityProgrammes(1, null, 1),
    ).thenAnswer((_) async => Right(everyLevel));
    final result = await useCase(
      const UniversityDetailsParams(universityId: 1),
    );
    expect(result.getRight().toNullable()?.startLevelId, isNull);
    verify(() => repository.getUniversityProgrammes(1, null, 1)).called(1);
  });

  test('a university not in the catalogue: null', () async {
    when(
      () => repository.getUniversity(999),
    ).thenAnswer((_) async => const Right(UniversityNotFound()));
    final result = await useCase(
      const UniversityDetailsParams(universityId: 999, levelId: 6),
    );
    expect(result, const Right<Failure, UniversityDetails?>(null));
    verifyNever(() => repository.getUniversityProgrammes(any(), any(), any()));
  });

  test('a failure loading the university is returned', () async {
    when(
      () => repository.getUniversity(1),
    ).thenAnswer((_) async => const Left(Failure.network()));
    final result = await useCase(
      const UniversityDetailsParams(universityId: 1),
    );
    expect(result, const Left<Failure, UniversityDetails?>(Failure.network()));
  });

  test('a failure on the level page is returned, with no fallback', () async {
    when(
      () => repository.getUniversityProgrammes(1, 6, 1),
    ).thenAnswer((_) async => const Left(Failure.timeout()));
    final result = await useCase(
      const UniversityDetailsParams(universityId: 1, levelId: 6),
    );
    expect(result, const Left<Failure, UniversityDetails?>(Failure.timeout()));
    verifyNever(() => repository.getUniversityProgrammes(1, null, 1));
  });

  test('a failure on the every-level page is returned', () async {
    when(
      () => repository.getUniversityProgrammes(1, 10, 1),
    ).thenAnswer((_) async => Right(empty));
    when(
      () => repository.getUniversityProgrammes(1, null, 1),
    ).thenAnswer((_) async => const Left(Failure.unknown()));
    final result = await useCase(
      const UniversityDetailsParams(universityId: 1, levelId: 10),
    );
    expect(result, const Left<Failure, UniversityDetails?>(Failure.unknown()));
  });
}
