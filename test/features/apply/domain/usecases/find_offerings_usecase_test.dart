import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/catalogue/data/models/programme_page_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/university_model.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_fixtures.dart';
import '../../../catalogue/catalogue_mocks.dart';
import '../../apply_samples.dart';

List<Programme> _page(String fixture) {
  final body = catalogueFixtureBody(fixture)! as Map<String, dynamic>;
  return ProgrammePageModel.fromJson(
    body['data']! as Map<String, dynamic>,
  ).toEntity().items;
}

List<University> _universities() {
  final body =
      catalogueFixtureBody('universities_all_200')! as Map<String, dynamic>;
  return [
    for (final json in body['data']! as List<Object?>)
      UniversityModel.fromJson(json! as Map<String, dynamic>).toEntity(),
  ];
}

List<int> _ids(List<Offering> offerings) => [
  for (final o in offerings) o.universityId,
];

void main() {
  late MockCatalogueRepository catalogue;
  late FindOfferingsUseCase useCase;

  setUp(() {
    catalogue = MockCatalogueRepository();
    useCase = FindOfferingsUseCase(catalogue);
    when(
      () => catalogue.getUniversities(),
    ).thenAnswer((_) async => Right(_universities()));
  });

  void search(List<Programme> programmes) => when(
    () => catalogue.searchProgrammes(any(), any()),
  ).thenAnswer((_) async => Right(programmes));

  List<Offering> found(Either<Failure, List<Offering>> result) =>
      result.getOrElse((f) => fail('expected offerings, got $f'));

  group('"Diploma in Accounting" at APU (programs_q_degree_200)', () {
    late Programme subject;

    setUp(() {
      final programmes = _page('programs_q_degree_200');
      search(programmes);
      subject = programmes.firstWhere((p) => p.id == 29);
    });

    test(
      'searches the name as the catalogue spells it, at its level',
      () async {
        await useCase(
          FindOfferingsParams(subject: subject, startUniversityId: 1),
        );
        verify(
          () => catalogue.searchProgrammes('Diploma in Accounting', 6),
        ).called(1);
      },
    );

    test('keeps exact names only: "(ODL)" and "- DDWP UTM Space" out, '
        '"Diploma In Accounting" in (FR-002)', () async {
      final offerings = found(
        await useCase(
          FindOfferingsParams(subject: subject, startUniversityId: 1),
        ),
      );
      final records = [for (final o in offerings) o.programme.id];
      expect(records, isNot(contains(764)));
      expect(records, isNot(contains(1199)));
      expect(records, contains(917));
      expect(offerings, hasLength(13));
      // UTM (17) only has the DDWP record; Lincoln (4) keeps its exact one.
      expect(_ids(offerings), isNot(contains(17)));
      expect(
        offerings.firstWhere((o) => o.universityId == 4).programme.id,
        763,
      );
    });

    test(
      'the start first, then the universities list order (FR-003)',
      () async {
        final offerings = found(
          await useCase(
            FindOfferingsParams(subject: subject, startUniversityId: 1),
          ),
        );
        expect(_ids(offerings), [1, 21, 9, 10, 34, 3, 5, 7, 6, 11, 14, 36, 4]);
        final apu = offerings.first;
        expect(apu.universityName, 'جامعة APU');
        expect(apu.location, 'Malaysia');
        expect(apu.isListed, isTrue);
        expect(apu.programme.fee, '5800');
      },
    );
  });

  test('one university with the programme twice: its first record with a '
      'fee (FR-003a)', () async {
    final noFee = ApplySamples.programme(
      id: 1,
      universityId: 5,
      name: 'Foundation in Design',
      fee: null,
    );
    final withFee = ApplySamples.programme(
      id: 2,
      universityId: 5,
      name: 'Foundation in Design',
      fee: '3000',
    );
    final later = ApplySamples.programme(
      id: 3,
      universityId: 5,
      name: 'Foundation  in design',
      fee: '3100',
    );
    final onlyNoFee = ApplySamples.programme(
      id: 4,
      universityId: 7,
      name: 'Foundation in Design',
      fee: null,
    );
    search([noFee, withFee, later, onlyNoFee]);
    final offerings = found(
      await useCase(FindOfferingsParams(subject: noFee, startUniversityId: 5)),
    );
    expect(_ids(offerings), [5, 7]);
    expect(offerings[0].programme.id, 2);
    // None with a fee: the first.
    expect(offerings[1].programme.id, 4);
  });

  test('a university missing from the list: unlisted, no logo or country, '
      'after the listed ones by name', () async {
    final subject = ApplySamples.programme();
    search([
      ApplySamples.programme(
        id: 90,
        universityId: 37,
        universityName: 'Zeta College',
      ),
      ApplySamples.programme(
        id: 91,
        universityId: 40,
        universityName: 'Alpha College',
      ),
      subject,
      ApplySamples.programme(id: 92, universityId: 21),
    ]);
    final offerings = found(
      await useCase(
        FindOfferingsParams(subject: subject, startUniversityId: 1),
      ),
    );
    expect(_ids(offerings), [1, 21, 40, 37]);
    final zeta = offerings.last;
    expect(zeta.isListed, isFalse);
    expect(zeta.universityName, 'Zeta College');
    expect(zeta.logoUrl, isNull);
    expect(zeta.location, isNull);
  });

  test('two pages (Mechanical Engineering, 17 hits): one row each, a '
      'university with no fee kept', () async {
    final programmes = [
      ..._page('programs_q_two_pages_p1_200'),
      ..._page('programs_q_two_pages_p2_200'),
    ];
    search(programmes);
    final subject = programmes.firstWhere((p) => p.id == 66);
    final offerings = found(
      await useCase(
        FindOfferingsParams(subject: subject, startUniversityId: 1),
      ),
    );
    // 17 records − the "UTM Space" one − APU's second record.
    expect(offerings, hasLength(15));
    expect(offerings.first.programme.id, 66);
    expect(
      offerings.firstWhere((o) => o.universityId == 20).programme.fee,
      isNull,
    );
    expect(_ids(offerings), isNot(contains(6)));
  });

  group('one name in two departments (research R16)', () {
    const name = 'Bachelor of Science (Honours) in Computer Science';
    final at1 = ApplySamples.programme(
      id: 45,
      name: name,
      levelId: 5,
      departmentId: 6,
    );
    final at19 = ApplySamples.programme(
      id: 1784,
      universityId: 19,
      name: name,
      levelId: 5,
      departmentId: 30,
    );
    final also6 = ApplySamples.programme(
      id: 77,
      universityId: 21,
      name: name,
      levelId: 5,
      departmentId: 6,
    );

    setUp(() => search([at1, at19, also6]));

    test('programme 45 (department 6): university 1 and the other '
        'department 6 record, never 19', () async {
      final offerings = found(
        await useCase(FindOfferingsParams(subject: at1, startUniversityId: 1)),
      );
      expect(_ids(offerings), [1, 21]);
    });

    test('programme 1784 (department 30): university 19 alone', () async {
      final offerings = found(
        await useCase(
          FindOfferingsParams(subject: at19, startUniversityId: 19),
        ),
      );
      expect(_ids(offerings), [19]);
      expect(offerings.single.programme.id, 1784);
    });
  });

  test("the subject's own university is listed even if the search missed "
      'it', () async {
    search([ApplySamples.programme(id: 92, universityId: 21)]);
    final offerings = found(
      await useCase(
        FindOfferingsParams(
          subject: ApplySamples.programme(),
          startUniversityId: 1,
        ),
      ),
    );
    expect(_ids(offerings), [1, 21]);
  });

  group('a failure', () {
    final params = FindOfferingsParams(
      subject: ApplySamples.programme(),
      startUniversityId: 1,
    );

    test('of the search', () async {
      when(
        () => catalogue.searchProgrammes(any(), any()),
      ).thenAnswer((_) async => const Left(Failure.network()));
      expect(
        await useCase(params),
        const Left<Failure, List<Offering>>(
          Failure.network(),
        ),
      );
      expect(useCase.cached(params), isNull);
    });

    test('of the universities list', () async {
      search([ApplySamples.programme()]);
      when(
        () => catalogue.getUniversities(),
      ).thenAnswer((_) async => const Left(Failure.timeout()));
      expect(
        await useCase(params),
        const Left<Failure, List<Offering>>(
          Failure.timeout(),
        ),
      );
    });
  });

  test('keeps its last result per programme for the session, ordered for '
      'each start (R15)', () async {
    final programmes = _page('programs_q_degree_200');
    search(programmes);
    final subject = programmes.firstWhere((p) => p.id == 29);
    final fromApu = FindOfferingsParams(subject: subject, startUniversityId: 1);
    expect(useCase.cached(fromApu), isNull);
    final offerings = found(await useCase(fromApu));
    expect(useCase.cached(fromApu), offerings);

    // Same programme, other spelling and start (UCSI's "Diploma In
    // Accounting"): the same rows, UCSI first, APU back in list order.
    final fromUcsi = FindOfferingsParams(
      subject: programmes.firstWhere((p) => p.id == 917),
      startUniversityId: 10,
    );
    expect(_ids(useCase.cached(fromUcsi)!), [
      10, 21, 9, 34, 1, 3, 5, 7, 6, 11, 14, 36, 4, //
    ]);
    // Another level: nothing yet.
    expect(
      useCase.cached(
        FindOfferingsParams(
          subject: ApplySamples.programme(levelId: 5),
          startUniversityId: 1,
        ),
      ),
      isNull,
    );
  });
}
