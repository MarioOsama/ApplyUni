import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_mocks.dart';
import '../../../catalogue/catalogue_samples.dart';

void main() {
  late MockCatalogueRepository catalogue;
  late GetUniversityRowsUseCase useCase;

  const item = AppliedUniversity(
    universityId: 1,
    programmeId: 29,
    universityName: 'Applied name',
  );

  Programme programmeWith({String? fee}) => Programme(
    id: 29,
    name: 'Diploma in Accounting',
    university: const UniversityRef(id: 1, name: 'Ref'),
    level: const LevelRef(id: 6, name: 'Diploma'),
    departmentId: 1,
    departmentName: 'Accounting',
    fee: fee,
  );

  Future<List<UniversityRowInfo>> rows(List<AppliedUniversity> items) async {
    final result = await useCase(GetUniversityRowsParams(items));
    return result.getOrElse((_) => fail('the use case never fails'));
  }

  void answerUniversity(Either<Failure, UniversityLookup> result) => when(
    () => catalogue.getUniversity(any()),
  ).thenAnswer((_) async => result);
  void answerProgramme(Either<Failure, ProgrammeLookup> result) => when(
    () => catalogue.getProgramme(any()),
  ).thenAnswer((_) async => result);

  setUp(() {
    catalogue = MockCatalogueRepository();
    useCase = GetUniversityRowsUseCase(catalogue);
    answerUniversity(
      Right(UniversityFound(CatalogueSamples.university(name: 'Catalogue'))),
    );
    answerProgramme(Right(ProgrammeFound(programmeWith(fee: r'5800$'), null)));
  });

  group('the university', () {
    test("found → the catalogue's name, and the row opens details", () async {
      final result = await rows([item]);
      expect(result, [
        const UniversityRowInfo(
          name: 'Catalogue',
          fee: r'5800$',
          opensDetails: true,
        ),
      ]);
      verify(() => catalogue.getUniversity(1)).called(1);
    });

    test("not found → the application's own name, no details", () async {
      answerUniversity(const Right(UniversityNotFound()));
      final row = (await rows([item])).single;
      expect(row.name, 'Applied name');
      expect(row.opensDetails, isFalse);
    });

    test("failed → the application's own name, no details", () async {
      answerUniversity(const Left(Failure.network()));
      final row = (await rows([item])).single;
      expect(row.name, 'Applied name');
      expect(row.opensDetails, isFalse);
    });

    test('not found and no name of its own → a null name', () async {
      answerUniversity(const Right(UniversityNotFound()));
      final row = (await rows([
        const AppliedUniversity(universityId: 1, programmeId: 29),
      ])).single;
      expect(row.name, isNull);
      expect(row.opensDetails, isFalse);
    });

    test('a blank application name counts as missing', () async {
      answerUniversity(const Right(UniversityNotFound()));
      final row = (await rows([
        const AppliedUniversity(
          universityId: 1,
          programmeId: 29,
          universityName: '   ',
        ),
      ])).single;
      expect(row.name, isNull);
    });

    test("found with a blank name → the application's name, and the row "
        'still opens details', () async {
      answerUniversity(
        Right(UniversityFound(CatalogueSamples.university(name: ' '))),
      );
      final row = (await rows([item])).single;
      expect(row.name, 'Applied name');
      expect(row.opensDetails, isTrue);
    });
  });

  group('the fee', () {
    test('found with a fee → the fee as sent', () async {
      expect((await rows([item])).single.fee, r'5800$');
      verify(() => catalogue.getProgramme(29)).called(1);
    });

    test('found with no fee → null', () async {
      answerProgramme(Right(ProgrammeFound(programmeWith(), null)));
      expect((await rows([item])).single.fee, isNull);
    });

    test('found with a blank fee → null', () async {
      answerProgramme(Right(ProgrammeFound(programmeWith(fee: '  '), null)));
      expect((await rows([item])).single.fee, isNull);
    });

    test('not found → null', () async {
      answerProgramme(const Right(ProgrammeNotFound()));
      expect((await rows([item])).single.fee, isNull);
    });

    test('failed → null, and the name stays', () async {
      answerProgramme(const Left(Failure.timeout()));
      final row = (await rows([item])).single;
      expect(row.fee, isNull);
      expect(row.name, 'Catalogue');
      expect(row.opensDetails, isTrue);
    });
  });

  group('a lookup that throws is a missing value for its field only', () {
    test('the university lookup throws', () async {
      when(() => catalogue.getUniversity(any())).thenThrow(StateError('boom'));
      final row = (await rows([item])).single;
      expect(row.name, 'Applied name');
      expect(row.opensDetails, isFalse);
      expect(row.fee, r'5800$');
    });

    test('the programme lookup throws', () async {
      when(() => catalogue.getProgramme(any())).thenThrow(StateError('boom'));
      final row = (await rows([item])).single;
      expect(row.fee, isNull);
      expect(row.name, 'Catalogue');
      expect(row.opensDetails, isTrue);
    });

    test('a lookup whose future fails', () async {
      when(
        () => catalogue.getUniversity(any()),
      ).thenAnswer((_) => Future.error(StateError('boom')));
      expect((await rows([item])).single.opensDetails, isFalse);
    });
  });

  test('everything fails → a row of nulls, still a right value', () async {
    answerUniversity(const Left(Failure.network()));
    answerProgramme(const Left(Failure.network()));
    final row = (await rows([
      const AppliedUniversity(universityId: 1, programmeId: 29),
    ])).single;
    expect(row, const UniversityRowInfo(opensDetails: false));
  });

  test("one row per item, in the items' order", () async {
    when(() => catalogue.getUniversity(any())).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as int;
      // The second university is missing from the catalogue.
      return id == 2
          ? const Right(UniversityNotFound())
          : Right(
              UniversityFound(
                CatalogueSamples.university(id: id, name: 'U$id'),
              ),
            );
    });
    when(() => catalogue.getProgramme(any())).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as int;
      return Right(ProgrammeFound(programmeWith(fee: '${id}0 USD'), null));
    });

    final result = await rows([
      const AppliedUniversity(universityId: 1, programmeId: 91),
      const AppliedUniversity(
        universityId: 2,
        programmeId: 92,
        universityName: 'Own 2',
      ),
      const AppliedUniversity(universityId: 3, programmeId: 93),
    ]);

    expect(result, const [
      UniversityRowInfo(name: 'U1', fee: '910 USD', opensDetails: true),
      UniversityRowInfo(name: 'Own 2', fee: '920 USD', opensDetails: false),
      UniversityRowInfo(name: 'U3', fee: '930 USD', opensDetails: true),
    ]);
  });

  test('no items → an empty list, and no lookups', () async {
    expect(await rows(const []), isEmpty);
    verifyNever(() => catalogue.getUniversity(any()));
    verifyNever(() => catalogue.getProgramme(any()));
  });

  test('the params compare by items and print a count only', () {
    expect(
      const GetUniversityRowsParams([item]),
      const GetUniversityRowsParams([item]),
    );
    expect(
      const GetUniversityRowsParams([item]),
      isNot(const GetUniversityRowsParams([])),
    );
    expect(
      const GetUniversityRowsParams([item]).toString(),
      isNot(contains('Applied')),
    );
  });
}
