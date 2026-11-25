import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_mocks.dart';
import '../../../catalogue/catalogue_samples.dart';

void main() {
  late MockCatalogueRepository catalogue;
  late GetApplicationLabelsUseCase useCase;

  const departmentId = 173; // inside the accounting field
  final found = ProgrammeFound(CatalogueSamples.programme(), null);

  Future<ApplicationLabels> labels({
    int dept = departmentId,
    int? programme = 29,
  }) async {
    final result = await useCase(
      GetApplicationLabelsParams(departmentId: dept, programmeId: programme),
    );
    return result.getOrElse((_) => fail('the use case never fails'));
  }

  void answerFields(Either<Failure, List<Field>> result) =>
      when(() => catalogue.getFields()).thenAnswer((_) async => result);
  void answerProgramme(Either<Failure, ProgrammeLookup> result) => when(
    () => catalogue.getProgramme(any()),
  ).thenAnswer((_) async => result);
  void answerLevels(Either<Failure, List<Level>> result) =>
      when(() => catalogue.getLevels()).thenAnswer((_) async => result);

  setUp(() {
    catalogue = MockCatalogueRepository();
    useCase = GetApplicationLabelsUseCase(catalogue);
    answerFields(const Right([CatalogueSamples.accounting]));
    answerProgramme(Right(found));
    answerLevels(
      const Right([CatalogueSamples.bachelor, CatalogueSamples.diploma]),
    );
  });

  test('a field holds the department → its display name, and the level '
      'with both names', () async {
    final result = await labels();

    expect(result.fieldName, 'Accounting, banking, finance');
    expect(result.level, CatalogueSamples.diploma);
    expect(result.level?.nameAr, 'دبلومه');
    verify(() => catalogue.getProgramme(29)).called(1);
  });

  test("no field holds the department → a null field, never the reply's "
      'capitalised name', () async {
    final result = await labels(dept: 999);

    expect(result.fieldName, isNull);
    expect(result.level, CatalogueSamples.diploma);
  });

  test(
    'a programme that is not found → a null level, the field stays',
    () async {
      answerProgramme(const Right(ProgrammeNotFound()));

      final result = await labels();

      expect(result.level, isNull);
      expect(result.fieldName, 'Accounting, banking, finance');
      verifyNever(() => catalogue.getLevels());
    },
  );

  test("a level id missing from the levels list → the programme's own "
      '{id, name}', () async {
    answerLevels(const Right([CatalogueSamples.bachelor]));

    final result = await labels();

    expect(result.level, const Level(id: 6, nameEn: 'Diploma'));
    expect(result.level?.nameAr, isNull);
  });

  test('no programme id (an application with no items) → only the field is '
      'looked up', () async {
    final result = await labels(programme: null);

    expect(result.fieldName, 'Accounting, banking, finance');
    expect(result.level, isNull);
    verifyNever(() => catalogue.getProgramme(any()));
    verifyNever(() => catalogue.getLevels());
  });

  group('a failure leaves its label null and is never an error', () {
    test('fields fail → a null field, the level stays', () async {
      answerFields(const Left(Failure.network()));
      final result = await labels();
      expect(result.fieldName, isNull);
      expect(result.level, CatalogueSamples.diploma);
    });

    test(
      'the programme lookup fails → a null level, the field stays',
      () async {
        answerProgramme(const Left(Failure.timeout()));
        final result = await labels();
        expect(result.level, isNull);
        expect(result.fieldName, 'Accounting, banking, finance');
      },
    );

    test('the levels fail → a null level', () async {
      answerLevels(const Left(Failure.network()));
      expect((await labels()).level, isNull);
    });

    test('everything fails → empty labels', () async {
      answerFields(const Left(Failure.network()));
      answerProgramme(const Left(Failure.network()));
      expect(await labels(), ApplicationLabels.none);
    });

    test('a repository that throws is still only a missing label', () async {
      when(() => catalogue.getFields()).thenThrow(StateError('boom'));
      when(() => catalogue.getProgramme(any())).thenThrow(StateError('boom'));
      expect((await labels()).isEmpty, isTrue);
    });
  });
}
