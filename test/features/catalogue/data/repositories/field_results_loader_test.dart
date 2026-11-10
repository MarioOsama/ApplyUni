import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/utils/bounded_pool.dart';
import 'package:apply_uni_app/features/catalogue/data/datasources/catalogue_remote_data_source.dart';
import 'package:apply_uni_app/features/catalogue/data/models/id_name_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/programme_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/programme_page_model.dart';
import 'package:apply_uni_app/features/catalogue/data/repositories/field_results_loader.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../catalogue_samples.dart';

/// One programme on a fake page: its id and its university.
typedef _Item = ({int id, int universityId, String universityName});

/// A data source serving scripted pages per department id. It records each
/// call and how many ran at once.
class _FakeDataSource implements CatalogueRemoteDataSource {
  _FakeDataSource(this.pagesById, {this.failing});

  /// Each department id's pages, page 1 first.
  final Map<int, List<List<_Item>>> pagesById;

  /// The `(departmentId, page)` that throws, if any.
  final (int, int)? failing;

  final List<({int? departmentId, int? degreeId, int page})> calls = [];
  int _active = 0;
  int peak = 0;

  @override
  Future<ProgrammePageModel> getProgrammes({
    int? universityId,
    int? degreeId,
    int? departmentId,
    String? query,
    int page = 1,
  }) async {
    calls.add((departmentId: departmentId, degreeId: degreeId, page: page));
    _active++;
    if (_active > peak) peak = _active;
    await Future<void>.delayed(const Duration(milliseconds: 2));
    _active--;
    if (failing == (departmentId, page)) throw const NetworkException();
    final pages = pagesById[departmentId] ?? const [<_Item>[]];
    final items = page <= pages.length ? pages[page - 1] : const <_Item>[];
    return ProgrammePageModel(
      items: [
        for (final item in items)
          ProgrammeModel(
            id: item.id,
            name: 'Programme ${item.id}',
            university: IdNameModel(
              id: item.universityId,
              name: item.universityName,
            ),
            degree: const IdNameModel(id: 6, name: 'Diploma'),
            department: IdNameModel(id: departmentId ?? 0, name: 'Dept'),
          ),
      ],
      page: page,
      perPage: 15,
      total: pages.fold(0, (sum, p) => sum + p.length),
      lastPage: pages.length,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

_Item _at(int id, int universityId, [String? name]) => (
  id: id,
  universityId: universityId,
  universityName: name ?? 'U$universityId',
);

Field _field(List<int> ids) => Field(
  id: ids.first,
  key: 'engineering',
  displayName: 'Engineering',
  departmentIds: ids,
);

void main() {
  final listed = [
    CatalogueSamples.university(name: 'U1'),
    CatalogueSamples.university(id: 2, name: 'U2'),
    CatalogueSamples.university(id: 3, name: 'U3'),
  ];

  // 1, 2 and 8 pages: 1 + 2 + 8 = 11 requests.
  Map<int, List<List<_Item>>> elevenPages() => {
    10: [
      [_at(1, 2)],
    ],
    20: [
      [_at(2, 1)],
      [_at(3, 2)],
    ],
    30: [
      for (var page = 0; page < 8; page++) [_at(100 + page, 3)],
    ],
  };

  test('reads every page of every id: 11 calls, at most 4 at once', () async {
    final source = _FakeDataSource(elevenPages());
    final loader = FieldResultsLoader(source, BoundedPool(4));

    final results = await loader.load(_field([10, 20, 30]), null, listed);

    expect(source.calls, hasLength(11));
    expect(source.peak, lessThanOrEqualTo(4));
    expect(source.peak, greaterThan(1), reason: 'the pool runs in parallel');
    expect(
      source.calls.where((c) => c.departmentId == 30).map((c) => c.page),
      unorderedEquals([1, 2, 3, 4, 5, 6, 7, 8]),
    );
    expect(results.programmeCount, 11);
  });

  test('the level is passed on every call', () async {
    final source = _FakeDataSource(elevenPages());

    final results = await FieldResultsLoader(
      source,
      BoundedPool(4),
    ).load(_field([10, 20, 30]), 6, listed);

    expect(source.calls.every((c) => c.degreeId == 6), isTrue);
    expect(results.levelId, 6);
  });

  test('no level sends no degree', () async {
    final source = _FakeDataSource(elevenPages());

    await FieldResultsLoader(
      source,
      BoundedPool(4),
    ).load(_field([10, 20, 30]), null, listed);

    expect(source.calls.every((c) => c.degreeId == null), isTrue);
  });

  test(
    'groups follow the list; unlisted universities come last by name',
    () async {
      final source = _FakeDataSource({
        10: [
          [_at(1, 37, 'Zeta College'), _at(2, 3), _at(3, 1)],
        ],
        20: [
          [_at(4, 99, 'Alpha Institute'), _at(5, 1), _at(6, 3)],
        ],
      });

      final results = await FieldResultsLoader(
        source,
        BoundedPool(4),
      ).load(_field([10, 20]), null, listed);

      expect(results.groups.map((g) => g.university.id), [1, 3, 99, 37]);
      expect(results.groups[0].listed, listed[0]);
      expect(results.groups[2].listed, isNull);
      expect(results.groups.last.listed, isNull);
      expect(results.groups.last.university.name, 'Zeta College');
      // Catalogue order inside a university: id 10's pages before id 20's.
      expect(results.groups[0].programmes.map((p) => p.id), [3, 5]);
      expect(results.groups[1].programmes.map((p) => p.id), [2, 6]);
      expect(results.universityCount, 4);
    },
  );

  test('one failing page fails the whole load', () {
    final source = _FakeDataSource(elevenPages(), failing: (30, 5));

    return expectLater(
      FieldResultsLoader(
        source,
        BoundedPool(4),
      ).load(_field([10, 20, 30]), null, listed),
      throwsA(isA<NetworkException>()),
    );
  });

  test('ids with no programmes give zero groups', () async {
    final source = _FakeDataSource({
      10: [<_Item>[]],
      20: [<_Item>[]],
    });

    final results = await FieldResultsLoader(
      source,
      BoundedPool(4),
    ).load(_field([10, 20]), 4, listed);

    expect(results.groups, isEmpty);
    expect(source.calls, hasLength(2));
  });

  test('a pool of 1 still finishes, one call at a time', () async {
    final source = _FakeDataSource(elevenPages());

    final results = await FieldResultsLoader(source, BoundedPool(1))
        .load(_field([10, 20, 30]), null, listed)
        .timeout(const Duration(seconds: 5));

    expect(results.programmeCount, 11);
    expect(source.peak, 1);
  });
}
