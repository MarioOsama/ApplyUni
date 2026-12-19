import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/bounded_pool.dart';
import 'package:apply_uni_app/features/catalogue/data/catalogue_memory_cache.dart';
import 'package:apply_uni_app/features/catalogue/data/models/degree_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/department_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/programme_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/programme_page_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/university_model.dart';
import 'package:apply_uni_app/features/catalogue/data/repositories/catalogue_repository_impl.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_lookup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../catalogue_fixtures.dart';
import '../../catalogue_mocks.dart';

Object? _data(String name) =>
    (catalogueFixtureBody(name)! as Map<String, Object?>)['data'];

List<Map<String, dynamic>> _list(String name) =>
    (_data(name)! as List<Object?>).cast<Map<String, dynamic>>();

Map<String, dynamic> _object(String name) =>
    _data(name)! as Map<String, dynamic>;

final List<UniversityModel> _universities = _list(
  'universities_all_200',
).map(UniversityModel.fromJson).toList();
final List<DepartmentModel> _departments = _list(
  'departments_list_200',
).map(DepartmentModel.fromJson).toList();
final List<DegreeModel> _degrees = _list(
  'degrees_list_200',
).map(DegreeModel.fromJson).toList();

ProgrammePageModel _page(String name) =>
    ProgrammePageModel.fromJson(_object(name));

ProgrammePageModel _emptyPage({int total = 0}) => ProgrammePageModel(
  items: const [],
  page: 1,
  perPage: 15,
  total: total,
  lastPage: total == 0 ? 0 : 1,
);

/// Each degree id's total: degree 4 (International Schools) has none.
const _levelTotals = {1: 12, 2: 40, 4: 0, 5: 900, 6: 400, 7: 700, 8: 60, 10: 3};

void main() {
  late MockCatalogueRemoteDataSource source;
  late CatalogueRepositoryImpl repository;

  setUp(() {
    source = MockCatalogueRemoteDataSource();
    repository = CatalogueRepositoryImpl(
      dataSource: source,
      pool: BoundedPool(4),
      cache: CatalogueMemoryCache(),
    );
  });

  void stubCatalogue() {
    when(source.getUniversities).thenAnswer((_) async => _universities);
    when(source.getDepartments).thenAnswer((_) async => _departments);
    when(source.getDegrees).thenAnswer((_) async => _degrees);
    when(
      source.getProgrammes,
    ).thenAnswer((_) async => _page('programs_page1_200'));
    for (final MapEntry(key: id, value: total) in _levelTotals.entries) {
      when(
        () => source.getProgrammes(degreeId: id),
      ).thenAnswer((_) async => _emptyPage(total: total));
    }
  }

  group('getExploreOverview', () {
    test('loads universities, fields, levels and totals', () async {
      stubCatalogue();

      final overview = (await repository.getExploreOverview())
          .getRight()
          .toNullable();

      expect(overview, isNotNull);
      expect(overview?.universities, hasLength(28));
      expect(overview?.universities.first.id, 35, reason: 'catalogue order');
      expect(overview?.fields, hasLength(40));
      expect(overview?.totalProgrammes, 2565);
      expect(overview?.programmesPerLevel, _levelTotals);
      expect(overview?.programmeCountFor(6), 400);
      for (final id in _levelTotals.keys) {
        verify(() => source.getProgrammes(degreeId: id)).called(1);
      }
    });

    test('the chips hide degree 4 and follow study order', () async {
      stubCatalogue();

      final overview = (await repository.getExploreOverview())
          .getRight()
          .toNullable();
      final ids = overview?.levels.map((level) => level.id).toList();

      expect(ids, isNot(contains(4)));
      expect(ids, hasLength(7));
      expect(overview?.programmesPerLevel[4], 0);
    });

    test('universities are requested first', () async {
      final order = <String>[];
      when(source.getUniversities).thenAnswer((_) async {
        order.add('universities');
        return _universities;
      });
      when(source.getDepartments).thenAnswer((_) async {
        order.add('departments');
        return _departments;
      });
      when(source.getDegrees).thenAnswer((_) async {
        order.add('degrees');
        return _degrees;
      });
      when(source.getProgrammes).thenAnswer((_) async {
        order.add('total');
        return _page('programs_page1_200');
      });
      for (final id in _levelTotals.keys) {
        when(
          () => source.getProgrammes(degreeId: id),
        ).thenAnswer((_) async => _emptyPage(total: 1));
      }

      await repository.getExploreOverview();

      expect(order.first, 'universities');
    });

    test('a second call is served from the cache; refresh reloads', () async {
      stubCatalogue();

      await repository.getExploreOverview();
      await repository.getExploreOverview();
      verify(source.getUniversities).called(1);
      verify(source.getDegrees).called(1);
      verify(() => source.getProgrammes(degreeId: 6)).called(1);

      await repository.getExploreOverview(refresh: true);
      verify(source.getUniversities).called(1);
      verify(source.getDepartments).called(2);
      verify(() => source.getProgrammes(degreeId: 6)).called(1);
    });

    test('one failed request fails the overview', () async {
      stubCatalogue();
      when(
        () => source.getProgrammes(degreeId: 7),
      ).thenThrow(const NetworkException());

      final result = await repository.getExploreOverview();

      expect(result, const Left<Failure, Never>(Failure.network()));
    });

    test('a failure is not cached: try again reloads', () async {
      stubCatalogue();
      when(source.getDegrees).thenThrow(const TimeoutException());
      expect(
        await repository.getExploreOverview(),
        const Left<Failure, Never>(Failure.timeout()),
      );

      when(source.getDegrees).thenAnswer((_) async => _degrees);
      expect((await repository.getExploreOverview()).isRight(), isTrue);
      verify(source.getUniversities).called(1);
    });
  });

  group('failure mapping (catalogue-api §3)', () {
    final rows = <String, (AppException, Failure)>{
      'no connection': (const NetworkException(), const Failure.network()),
      'timeout': (const TimeoutException(), const Failure.timeout()),
      '401': (const UnauthorizedException(), const Failure.unauthorized()),
      '404 (prod has no departments)': (
        const ServerException(404, null),
        const Failure.server(statusCode: 404),
      ),
      '5xx': (
        const ServerException(503, null),
        const Failure.server(statusCode: 503),
      ),
      'unparseable body': (const ParseException(), const Failure.unknown()),
      'other 400 wrapper': (
        const ServerException(400, 'Bad'),
        const Failure.server(statusCode: 400, message: 'Bad'),
      ),
      '400 problem details': (
        const ValidationException({
          'page': ['bad'],
        }, null),
        const Failure.validation(
          fieldErrors: {
            'page': ['bad'],
          },
        ),
      ),
    };

    for (final MapEntry(key: name, value: (exception, failure))
        in rows.entries) {
      test('$name → ${failure.runtimeType}', () async {
        when(source.getUniversities).thenThrow(exception);

        expect(
          await repository.getUniversities(),
          Left<Failure, Never>(failure),
        );
      });
    }

    test('a bug in parsing is unknown, never thrown', () async {
      when(source.getUniversities).thenThrow(StateError('bug'));

      expect(
        await repository.getUniversities(),
        const Left<Failure, Never>(Failure.unknown()),
      );
    });
  });

  group('getUniversities / getUniversity', () {
    test('the list, cached', () async {
      when(source.getUniversities).thenAnswer((_) async => _universities);

      final first = await repository.getUniversities();
      await repository.getUniversities();

      expect(first.getRight().toNullable(), hasLength(28));
      verify(source.getUniversities).called(1);
    });

    test('refresh reloads', () async {
      when(source.getUniversities).thenAnswer((_) async => _universities);

      await repository.getUniversities();
      await repository.getUniversities(refresh: true);

      verify(source.getUniversities).called(2);
    });

    test('a listed id is found', () async {
      when(source.getUniversities).thenAnswer((_) async => _universities);

      final result = await repository.getUniversity(1);

      expect(
        result.getRight().toNullable(),
        isA<UniversityFound>().having((f) => f.university.id, 'id', 1),
      );
    });

    test('an id not in the list is not found', () async {
      when(source.getUniversities).thenAnswer((_) async => _universities);

      expect(
        await repository.getUniversity(37),
        const Right<Failure, UniversityLookup>(UniversityNotFound()),
      );
    });

    test('offline is a failure, not not found', () async {
      when(source.getUniversities).thenThrow(const NetworkException());

      expect(
        await repository.getUniversity(1),
        const Left<Failure, Never>(Failure.network()),
      );
    });
  });

  group('getFieldResults', () {
    void stubField() {
      when(source.getUniversities).thenAnswer((_) async => _universities);
      when(source.getDepartments).thenAnswer((_) async => _departments);
      when(
        () => source.getProgrammes(
          departmentId: any(named: 'departmentId'),
          degreeId: any(named: 'degreeId'),
          page: any(named: 'page'),
        ),
      ).thenAnswer(
        (_) async => _page('programs_by_department_degree_last_page_200'),
      );
    }

    test('an unknown field id is Right(null)', () async {
      stubField();

      expect(
        await repository.getFieldResults(999999, null),
        const Right<Failure, FieldResults?>(null),
      );
    });

    test('a known field is loaded, then served from the cache', () async {
      stubField();

      final result = await repository.getFieldResults(1, 6);
      await repository.getFieldResults(1, 6);

      final results = result.getRight().toNullable();
      expect(results?.field.id, 1);
      expect(results?.levelId, 6);
      expect(results?.groups, isNotEmpty);
      final calls = verify(
        () => source.getProgrammes(
          departmentId: captureAny(named: 'departmentId'),
          degreeId: 6,
        ),
      ).captured;
      expect(calls, results?.field.departmentIds);
    });

    test('another level is another entry; refresh reloads', () async {
      stubField();

      await repository.getFieldResults(1, 6);
      await repository.getFieldResults(1, null);
      await repository.getFieldResults(1, 6, refresh: true);

      verify(
        () => source.getProgrammes(
          departmentId: 1,
          degreeId: 6,
        ),
      ).called(2);
      verify(
        () => source.getProgrammes(departmentId: 1),
      ).called(1);
    });

    test('a failed page fails the results', () async {
      stubField();
      when(
        () => source.getProgrammes(
          departmentId: 173,
          degreeId: 6,
        ),
      ).thenThrow(const ServerException(500, null));

      expect(
        await repository.getFieldResults(1, 6),
        const Left<Failure, Never>(Failure.server(statusCode: 500)),
      );
    });
  });

  group('getUniversityProgrammes', () {
    test('one page, not cached', () async {
      when(
        () => source.getProgrammes(universityId: 1, degreeId: 6, page: 2),
      ).thenAnswer((_) async => _page('programs_by_university_degree_200'));

      final first = await repository.getUniversityProgrammes(1, 6, 2);
      await repository.getUniversityProgrammes(1, 6, 2);

      expect(first.getRight().toNullable()?.items, isNotEmpty);
      verify(
        () => source.getProgrammes(universityId: 1, degreeId: 6, page: 2),
      ).called(2);
    });

    test('an empty level is an empty page', () async {
      when(
        () => source.getProgrammes(universityId: 1, degreeId: 10),
      ).thenAnswer(
        (_) async => _page('programs_by_university_degree_empty_200'),
      );

      final page = (await repository.getUniversityProgrammes(
        1,
        10,
        1,
      )).getRight().toNullable();

      expect(page?.items, isEmpty);
      expect(page?.total, 0);
    });
  });

  group('getProgramme', () {
    ProgrammeModel programme(String name) =>
        ProgrammeModel.fromJson(_object(name));

    test('found, with its listed university', () async {
      when(source.getUniversities).thenAnswer((_) async => _universities);
      when(
        () => source.getProgramme(23),
      ).thenAnswer((_) async => programme('program_by_id_200'));

      final lookup = (await repository.getProgramme(
        23,
      )).getRight().toNullable();

      expect(
        lookup,
        isA<ProgrammeFound>()
            .having((f) => f.programme.id, 'programme', 23)
            .having((f) => f.university?.id, 'university', 1),
      );
    });

    test('an unlisted university is attached as null', () async {
      when(source.getUniversities).thenAnswer((_) async => _universities);
      final json = {
        ..._object('program_by_id_200'),
        'university': {'id': 37, 'name': 'Unlisted'},
      };
      when(
        () => source.getProgramme(23),
      ).thenAnswer((_) async => ProgrammeModel.fromJson(json));

      final lookup = (await repository.getProgramme(
        23,
      )).getRight().toNullable();

      expect(
        lookup,
        isA<ProgrammeFound>().having((f) => f.university, 'university', null),
      );
    });

    test('the 400 is not found', () async {
      when(source.getUniversities).thenAnswer((_) async => _universities);
      when(
        () => source.getProgramme(999999),
      ).thenThrow(const ServerException(400, 'Program not found.'));

      expect(
        await repository.getProgramme(999999),
        const Right<Failure, ProgrammeLookup>(ProgrammeNotFound()),
      );
    });

    test('other server errors stay failures', () async {
      when(source.getUniversities).thenAnswer((_) async => _universities);
      when(
        () => source.getProgramme(23),
      ).thenThrow(const ServerException(502, null));

      expect(
        await repository.getProgramme(23),
        const Left<Failure, Never>(Failure.server(statusCode: 502)),
      );
    });

    test('offline is a failure, not not found', () async {
      when(source.getUniversities).thenAnswer((_) async => _universities);
      when(() => source.getProgramme(23)).thenThrow(const NetworkException());

      expect(
        await repository.getProgramme(23),
        const Left<Failure, Never>(Failure.network()),
      );
    });

    test('cached by id; refresh reloads', () async {
      when(source.getUniversities).thenAnswer((_) async => _universities);
      when(
        () => source.getProgramme(23),
      ).thenAnswer((_) async => programme('program_by_id_200'));

      await repository.getProgramme(23);
      await repository.getProgramme(23);
      verify(() => source.getProgramme(23)).called(1);

      await repository.getProgramme(23, refresh: true);
      verify(() => source.getProgramme(23)).called(1);
      verify(source.getUniversities).called(1);
    });
  });

  group('searchProgrammes (spec 006, research R6)', () {
    const accounting = 'Diploma in Accounting';
    const mechanical = 'Bachelor of Mechanical Engineering with Honours';

    void stubAccounting() => when(
      () => source.getProgrammes(query: accounting, degreeId: 6),
    ).thenAnswer((_) async => _page('programs_q_degree_200'));

    void stubMechanical({bool failSecondPage = false}) {
      when(
        () => source.getProgrammes(query: mechanical, degreeId: 5),
      ).thenAnswer((_) async => _page('programs_q_two_pages_p1_200'));
      final second = when(
        () => source.getProgrammes(query: mechanical, degreeId: 5, page: 2),
      );
      if (failSecondPage) {
        second.thenThrow(const ServerException(500, null));
      } else {
        second.thenAnswer((_) async => _page('programs_q_two_pages_p2_200'));
      }
    }

    test('one page: sends the name trimmed as q, at the level', () async {
      stubAccounting();

      final hits = (await repository.searchProgrammes(
        '  $accounting ',
        6,
      )).getRight().toNullable();

      expect(hits, hasLength(15));
      expect(hits?.first.id, 29);
      // A substring match: near names come too, for apply to filter.
      expect(hits?.map((p) => p.name), contains('Diploma in Accounting (ODL)'));
      verify(
        () => source.getProgrammes(query: accounting, degreeId: 6),
      ).called(1);
      verifyNoMoreInteractions(source);
    });

    test('every page, in catalogue order', () async {
      stubMechanical();

      final hits = (await repository.searchProgrammes(
        mechanical,
        5,
      )).getRight().toNullable();

      expect(hits, hasLength(17));
      expect(hits?.take(2).map((p) => p.id), [66, 67]);
      expect(hits?.skip(15).map((p) => p.id), [3009, 3089]);
    });

    test('nothing found is an empty list', () async {
      when(
        () => source.getProgrammes(query: 'Nothing', degreeId: 6),
      ).thenAnswer((_) async => _page('programs_q_spaces_200'));

      expect(
        (await repository.searchProgrammes(
          'Nothing',
          6,
        )).getRight().toNullable(),
        isEmpty,
      );
    });

    test('a failed page fails the whole search, and is not cached', () async {
      stubMechanical(failSecondPage: true);

      expect(
        await repository.searchProgrammes(mechanical, 5),
        const Left<Failure, Never>(Failure.server(statusCode: 500)),
      );

      stubMechanical();
      expect(
        (await repository.searchProgrammes(
          mechanical,
          5,
        )).getRight().toNullable(),
        hasLength(17),
      );
      verify(
        () => source.getProgrammes(query: mechanical, degreeId: 5),
      ).called(2);
    });

    test('cached per name (trimmed, case ignored) and level; callers '
        'during a load share it', () async {
      stubAccounting();

      final results = await Future.wait([
        repository.searchProgrammes(accounting, 6),
        repository.searchProgrammes(accounting, 6),
      ]);
      await repository.searchProgrammes(' diploma in ACCOUNTING ', 6);

      expect(results.first, results.last);
      verify(
        () => source.getProgrammes(query: accounting, degreeId: 6),
      ).called(1);

      when(
        () => source.getProgrammes(query: accounting, degreeId: 5),
      ).thenAnswer((_) async => _page('programs_q_spaces_200'));
      await repository.searchProgrammes(accounting, 5);
      verify(
        () => source.getProgrammes(query: accounting, degreeId: 5),
      ).called(1);
    });

    test('inner spaces are not collapsed: the server reads them, so each '
        'spelling is its own search', () async {
      const doubled = 'Diploma in  Accounting';
      when(
        () => source.getProgrammes(query: doubled, degreeId: 6),
      ).thenAnswer((_) async => _page('programs_q_spaces_200'));
      stubAccounting();

      final first = await repository.searchProgrammes(doubled, 6);
      final second = await repository.searchProgrammes(accounting, 6);

      expect(first.getRight().toNullable(), isEmpty);
      expect(second.getRight().toNullable(), hasLength(15));
    });
  });

  group('getLevels / getFields', () {
    test('every level in study order, hidden ones included', () async {
      when(source.getDegrees).thenAnswer((_) async => _degrees);

      final levels = (await repository.getLevels()).getRight().toNullable();

      expect(levels, hasLength(8));
      expect(levels?.map((level) => level.id), contains(4));
    });

    test('every field, cached with the overview', () async {
      when(source.getDepartments).thenAnswer((_) async => _departments);

      final fields = (await repository.getFields()).getRight().toNullable();
      await repository.getFields();

      expect(fields, hasLength(40));
      verify(source.getDepartments).called(1);
    });
  });
}
