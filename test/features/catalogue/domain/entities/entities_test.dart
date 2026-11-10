import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../catalogue_samples.dart';

void main() {
  group('equality', () {
    test('values with the same fields are equal', () {
      expect(CatalogueSamples.university(), CatalogueSamples.university());
      expect(CatalogueSamples.programme(), CatalogueSamples.programme());
      expect(const DurationYears(3), const DurationYears(3));
      expect(const DurationText('x'), isNot(const DurationYears(3)));
      expect(const ProgrammeNotFound(), const ProgrammeNotFound());
      expect(
        UniversityFound(CatalogueSamples.university()),
        isNot(UniversityFound(CatalogueSamples.university(id: 2))),
      );
    });

    test('scholarships, pages and found programmes compare by value', () {
      expect(
        const Scholarship(text: 'a', percentage: 10),
        const Scholarship(text: 'a', percentage: 10),
      );
      expect(
        const Scholarship(percentage: 10),
        isNot(const Scholarship(percentage: 20)),
      );
      expect(
        CatalogueSamples.page([CatalogueSamples.programme()]),
        CatalogueSamples.page([CatalogueSamples.programme()]),
      );
      expect(
        CatalogueSamples.page([], lastPage: 2),
        isNot(CatalogueSamples.page([])),
      );
      expect(
        ProgrammeFound(CatalogueSamples.programme(), null),
        ProgrammeFound(CatalogueSamples.programme(), null),
      );
      expect(
        ProgrammeFound(CatalogueSamples.programme(), null),
        isNot(
          ProgrammeFound(
            CatalogueSamples.programme(),
            CatalogueSamples.university(),
          ),
        ),
      );
      // Two instances, not one canonical const, so their props compare.
      // ignore: prefer_const_constructors
      expect(ProgrammeNotFound(), ProgrammeNotFound());
    });
  });

  group('Level', () {
    test('the Arabic name falls back to the English one', () {
      expect(CatalogueSamples.diploma.arabicName, 'دبلومه');
      expect(const Level(id: 9, nameEn: 'Pre-U').arabicName, 'Pre-U');
    });
  });

  group('ProgrammePage.hasMore', () {
    final one = [CatalogueSamples.programme()];

    test('true before the last page', () {
      expect(CatalogueSamples.page(one, lastPage: 3).hasMore, isTrue);
    });

    test('false on the last page', () {
      expect(CatalogueSamples.page(one, page: 3, lastPage: 3).hasMore, isFalse);
    });

    test('false on an empty page past the last', () {
      expect(
        CatalogueSamples.page(const [], page: 2, lastPage: 3).hasMore,
        isFalse,
      );
    });
  });

  group('FieldResults', () {
    UniversityProgrammes group(int id, int count) => UniversityProgrammes(
      university: UniversityRef(id: id, name: 'U$id'),
      listed: null,
      programmes: [
        for (var i = 0; i < count; i++)
          CatalogueSamples.programme(id: id * 100 + i, universityId: id),
      ],
    );

    test('counts universities and programmes', () {
      final results = FieldResults(
        field: CatalogueSamples.accounting,
        levelId: null,
        groups: [group(1, 3), group(2, 1)],
      );
      expect(results.universityCount, 2);
      expect(results.programmeCount, 4);
    });

    test('a card shows two programmes and counts the rest', () {
      expect(group(1, 5).preview, hasLength(2));
      expect(group(1, 5).moreCount, 3);
      expect(group(1, 2).moreCount, 0);
      expect(group(1, 1).preview, hasLength(1));
    });
  });

  group('ExploreOverview.programmeCountFor', () {
    const overview = ExploreOverview(
      universities: [],
      levels: [],
      fields: [],
      totalProgrammes: 2565,
      programmesPerLevel: {6: 400},
    );

    test('the total with no level, the level total with one', () {
      expect(overview.programmeCountFor(null), 2565);
      expect(overview.programmeCountFor(6), 400);
    });
  });

  test('a scholarship needs a text or a percentage', () {
    expect(Scholarship.new, throwsA(isA<AssertionError>()));
    expect(const Scholarship(percentage: 30).text, isNull);
  });
}
