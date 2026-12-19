import 'package:apply_uni_app/features/catalogue/data/models/degree_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/department_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/model_values.dart';
import 'package:apply_uni_app/features/catalogue/data/models/programme_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/programme_page_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/university_model.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../catalogue_fixtures.dart';

Object? _data(String name) =>
    (catalogueFixtureBody(name)! as Map<String, Object?>)['data'];

List<Map<String, dynamic>> _list(String name) =>
    (_data(name)! as List<Object?>).cast<Map<String, dynamic>>();

Map<String, dynamic> _object(String name) =>
    _data(name)! as Map<String, dynamic>;

ProgrammeModel _programme(String name) =>
    ProgrammeModel.fromJson(_object(name));

void main() {
  group('every catalogue fixture parses (catalogue-api §2)', () {
    final files = catalogueFixtureNames
        .where((name) => name != 'program_not_found_400')
        .toList();

    // 20 from spec 005, plus spec 006's four `programs?q=` searches.
    test('24 captures parse; the 400 is the not-found case', () {
      expect(files, hasLength(24));
    });

    for (final name in files) {
      test(name, () {
        if (name.startsWith('universities')) {
          final items = _list(name).map(UniversityModel.fromJson).toList();
          expect(items, isNotEmpty);
          for (final item in items) {
            item.toEntity();
          }
        } else if (name.startsWith('degrees')) {
          expect(_list(name).map(DegreeModel.fromJson), isNotEmpty);
        } else if (name.startsWith('departments')) {
          expect(_list(name).map(DepartmentModel.fromJson), isNotEmpty);
        } else if (name.startsWith('program_by_id')) {
          expect(_programme(name).toEntity().id, isPositive);
        } else if (name.startsWith('programs')) {
          final page = ProgrammePageModel.fromJson(_object(name)).toEntity();
          expect(page.page, isPositive);
        } else {
          fail('No DTO for $name');
        }
      });
    }
  });

  group('UniversityModel', () {
    final universities = _list(
      'universities_all_200',
    ).map(UniversityModel.fromJson).map((m) => m.toEntity()).toList();

    test('28 universities in catalogue order', () {
      expect(universities, hasLength(28));
    });

    test('a null programme count stays null', () {
      expect(universities.where((u) => u.programmeCount == null), hasLength(1));
    });

    test('fees lose a trailing .0', () {
      final fees = universities.map((u) => u.feeFrom).whereType<String>();
      expect(fees, contains('7000'));
      expect(fees.every((fee) => !fee.endsWith('.0')), isTrue);
    });

    test('images are addresses', () {
      final apu = universities.first;
      expect(apu.logoUrl?.hasScheme, isTrue);
      expect(apu.photoUrl?.hasScheme, isTrue);
    });

    test('blank text becomes null and text is trimmed', () {
      final university = UniversityModel.fromJson(const {
        'id': 9,
        'name': '  Name  ',
        'slug': ' ',
        'country': ' Malaysia ',
        'logoUrl': '',
      }).toEntity();
      expect(university.name, 'Name');
      expect(university.slug, isNull);
      expect(university.country, 'Malaysia');
      expect(university.logoUrl, isNull);
    });
  });

  group('DegreeModel', () {
    final levels = _list(
      'degrees_list_200',
    ).map(DegreeModel.fromJson).map((m) => m.toEntity()).toList();

    test('8 levels with Arabic names', () {
      expect(levels, hasLength(8));
      expect(levels.first.nameEn, 'Certificate');
      expect(levels.first.nameAr, 'شهادة');
    });

    test('a blank Arabic name is null', () {
      final level = DegreeModel.fromJson(const {
        'id': 1,
        'name': 'Certificate',
        'nameAr': ' ',
      }).toEntity();
      expect(level.nameAr, isNull);
      expect(level.arabicName, 'Certificate');
    });
  });

  group('DepartmentModel', () {
    test('158 entries as sent', () {
      final departments = _list(
        'departments_list_200',
      ).map(DepartmentModel.fromJson).toList();
      expect(departments, hasLength(158));
      expect(departments.first.toEntity(), (
        id: 1,
        name: 'ACCOUNTING, BANKING, FINANCE',
      ));
    });
  });

  group('ProgrammeModel', () {
    test('programme 23: typical', () {
      final programme = _programme('program_by_id_200').toEntity();
      expect(programme.id, 23);
      expect(programme.duration, const DurationText('2 Years'));
      expect(programme.fee, r'5800$');
      expect(programme.university.id, 1);
      expect(programme.level.id, 6);
      expect(programme.departmentId, 19);
      expect(programme.scholarship, isNull);
      expect(programme.imageUrl, isNull);
    });

    test('programme 264: scholarship text, duration in years', () {
      final programme = _programme(
        'program_by_id_scholarship_200',
      ).toEntity();
      expect(
        programme.scholarship?.text,
        r'10% discount, $2,350 after discount per year.',
      );
      expect(programme.scholarship?.percentage, isNull);
      expect(programme.duration, const DurationYears(2));
    });

    test('programme 1764: the fee as sent', () {
      expect(
        _programme('program_by_id_odd_fee_200').toEntity().fee,
        'USD7,600',
      );
    });

    test('programme 284: optional parts missing', () {
      final programme = _programme('program_by_id_sparse_200').toEntity();
      expect(programme.duration, isNull);
      expect(programme.intakes, isNull);
      expect(programme.fee, isNull);
    });

    test('programme 1902: a storage path image', () {
      expect(
        _programme(
          'program_by_id_relative_image_200',
        ).toEntity().imageUrl.toString(),
        'https://abeereducation.com/storage/programs_images/'
        '01K0F1M1A8PEQWKSBZJGQ8T4XQ.jpg',
      );
    });

    test('programme 1273: study mode as sent', () {
      expect(
        _programme('program_by_id_study_mode_200').toEntity().studyMode,
        '4000',
      );
    });

    group('scholarshipPercentage (type unconfirmed)', () {
      Map<String, dynamic> withPercentage(Object? value) => {
        ..._object('program_by_id_200'),
        'scholarshipPercentage': value,
      };

      test('a number is kept', () {
        final programme = ProgrammeModel.fromJson(
          withPercentage(30),
        ).toEntity();
        expect(programme.scholarship?.percentage, 30);
      });

      test('"30" is read as 30', () {
        final programme = ProgrammeModel.fromJson(
          withPercentage('30'),
        ).toEntity();
        expect(programme.scholarship?.percentage, 30);
      });

      test('a numeric string is read', () {
        final programme = ProgrammeModel.fromJson(
          withPercentage(' 12.5 '),
        ).toEntity();
        expect(programme.scholarship?.percentage, 12.5);
      });

      test('"30%" and an object count as missing', () {
        for (final value in <Object>['30%', <String, Object?>{}]) {
          final programme = ProgrammeModel.fromJson(
            withPercentage(value),
          ).toEntity();
          expect(programme.scholarship, isNull);
        }
      });
    });
  });

  group('ProgrammePageModel', () {
    test('page 1 of the catalogue', () {
      final page = ProgrammePageModel.fromJson(
        _object('programs_page1_200'),
      ).toEntity();
      expect(page.items, hasLength(15));
      expect(page.total, 2565);
      expect(page.lastPage, 171);
      expect(page.hasMore, isTrue);
    });

    test('a level with none is empty', () {
      final page = ProgrammePageModel.fromJson(
        _object('programs_by_degree_empty_200'),
      ).toEntity();
      expect(page.items, isEmpty);
      expect(page.total, 0);
      expect(page.hasMore, isFalse);
    });

    test('a page past the last has no more', () {
      final page = ProgrammePageModel.fromJson(
        _object('programs_page_beyond_last_200'),
      ).toEntity();
      expect(page.items, isEmpty);
      expect(page.hasMore, isFalse);
    });
  });

  group(
    'prod captures of 2026-12-16 (no session) parse with the same models',
    () {
      final files = catalogueProdFixtureNames
          .where((name) => name != 'prod_program_not_found_400')
          .toList();

      test('six replies parse; the 400 is the not-found case', () {
        expect(files, hasLength(6));
      });

      test('every prod reply is the success wrapper, with the dev headers', () {
        for (final name in files) {
          final fixture = catalogueFixture(name);
          expect(fixture['status'], 200, reason: name);
          expect(fixture['headers'], {
            'content-type': 'application/json; charset=utf-8',
          }, reason: name);
          final body = fixture['body']! as Map<String, Object?>;
          expect(body.keys, unorderedEquals(['success', 'message', 'data']));
          expect(body['success'], isTrue, reason: name);
          expect(body['message'], isEmpty, reason: name);
        }
      });

      test('prod_universities_all_200: 28 universities, all Malaysia', () {
        final universities = _list(
          'prod_universities_all_200',
        ).map(UniversityModel.fromJson).map((m) => m.toEntity()).toList();
        expect(universities, hasLength(28));
        expect(universities.map((u) => u.country).toSet(), {'Malaysia'});
        expect(universities.first.name, 'IMU UNIVERSITY');
        expect(universities.first.logoUrl?.hasScheme, isTrue);
        expect({for (final u in universities) u.id}, hasLength(28));
      });

      test('prod_departments_list_200: 40 entries, one per name', () {
        final departments = _list(
          'prod_departments_list_200',
        ).map(DepartmentModel.fromJson).map((m) => m.toEntity()).toList();
        expect(departments, hasLength(40));
        expect({for (final d in departments) d.name}, hasLength(40));
        expect(departments.first, (
          id: 1,
          name: 'ACCOUNTING, BANKING, FINANCE',
        ));
      });

      test('prod_degrees_list_200: 8 levels with Arabic names', () {
        final levels = _list(
          'prod_degrees_list_200',
        ).map(DegreeModel.fromJson).map((m) => m.toEntity()).toList();
        expect(levels, hasLength(8));
        expect(levels.first.nameEn, 'Certificate');
        expect(levels.first.nameAr, 'شهادة');
        expect(levels.every((level) => level.nameAr != null), isTrue);
      });

      test('prod_programs_page1_200: page 1 of 171, total 2565', () {
        final page = ProgrammePageModel.fromJson(
          _object('prod_programs_page1_200'),
        ).toEntity();
        expect(page.items, hasLength(15));
        expect(page.page, 1);
        expect(page.total, 2565);
        expect(page.lastPage, 171);
        expect(page.hasMore, isTrue);
        expect(page.items.first.id, 23);
      });

      test('prod_programs_q_200: the q search, 318 hits over 22 pages', () {
        final page = ProgrammePageModel.fromJson(
          _object('prod_programs_q_200'),
        ).toEntity();
        expect(page.items, hasLength(15));
        expect(page.page, 1);
        expect(page.total, 318);
        expect(page.lastPage, 22);
        expect(page.hasMore, isTrue);
        for (final programme in page.items) {
          expect(programme.name.toLowerCase(), contains('business'));
        }
      });

      test('prod_program_by_id_200: programme 23, as on dev', () {
        final programme = _programme('prod_program_by_id_200').toEntity();
        expect(programme.id, 23);
        expect(programme.duration, const DurationText('2 Years'));
        expect(programme.fee, r'5800$');
        expect(programme.university.id, 1);
        expect(programme.level.id, 6);
        expect(programme.departmentId, 19);
        expect(programme.scholarship, isNull);
        expect(programme.imageUrl, isNull);
      });

      test('prod_program_not_found_400 is the same wrapper as dev', () {
        final prod = catalogueFixture('prod_program_not_found_400');
        expect(prod, catalogueFixture('program_not_found_400'));
        expect(prod['body'], {
          'success': false,
          'message': 'Program not found.',
          'data': null,
        });
      });
    },
  );

  group('model values', () {
    test('trimmedOrNull', () {
      expect(trimmedOrNull(null), isNull);
      expect(trimmedOrNull('  '), isNull);
      expect(trimmedOrNull(' a '), 'a');
    });

    test('amountText', () {
      expect(amountText(null), isNull);
      expect(amountText(7000.0), '7000');
      expect(amountText(2750.5), '2750.5');
      expect(amountText(2040), '2040');
    });
  });
}
