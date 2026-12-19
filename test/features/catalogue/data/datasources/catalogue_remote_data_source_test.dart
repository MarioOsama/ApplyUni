import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/catalogue/data/datasources/catalogue_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
// The real API stack over a scripted adapter, with no stored token. It is
// generic; it lives with 003's tests because auth was its first user.
import '../../../auth/auth_api_harness.dart';
import '../../catalogue_fixtures.dart';

/// One captured request (catalogue fixtures README): the call that sends
/// it, and the path and query it must carry.
typedef _Case = ({
  Future<Object> Function(CatalogueRemoteDataSource remote) call,
  String path,
  Map<String, Object?> query,
});

_Case _programmes(
  String path, {
  int? universityId,
  int? degreeId,
  int? departmentId,
  String? query,
  int page = 1,
}) => (
  call: (remote) => remote.getProgrammes(
    universityId: universityId,
    degreeId: degreeId,
    departmentId: departmentId,
    query: query,
    page: page,
  ),
  path: path,
  query: {
    'q': ?query,
    'universityId': ?universityId,
    'degree': ?degreeId,
    'department': ?departmentId,
    'page': page,
  },
);

_Case _programme(int id) => (
  call: (remote) => remote.getProgramme(id),
  path: '/api/programs/$id',
  query: const {},
);

const _mechanical = 'Bachelor of Mechanical Engineering with Honours';

final Map<String, _Case> _cases = {
  'universities_all_200': (
    call: (remote) => remote.getUniversities(),
    path: '/api/Universities',
    query: const {},
  ),
  'departments_list_200': (
    call: (remote) => remote.getDepartments(),
    path: '/api/departments',
    query: const {},
  ),
  'degrees_list_200': (
    call: (remote) => remote.getDegrees(),
    path: '/api/degrees',
    query: const {},
  ),
  'programs_page1_200': _programmes('/api/programs'),
  'programs_by_degree_200': _programmes('/api/programs', degreeId: 6),
  'programs_by_degree_empty_200': _programmes('/api/programs', degreeId: 4),
  'programs_by_university_200': _programmes('/api/programs', universityId: 1),
  'programs_by_university_degree_200': _programmes(
    '/api/programs',
    universityId: 1,
    degreeId: 6,
  ),
  'programs_by_university_degree_empty_200': _programmes(
    '/api/programs',
    universityId: 1,
    degreeId: 10,
  ),
  'programs_by_department_degree_200': _programmes(
    '/api/programs',
    departmentId: 1,
    degreeId: 6,
  ),
  'programs_by_department_degree_last_page_200': _programmes(
    '/api/programs',
    departmentId: 1,
    degreeId: 6,
    page: 2,
  ),
  'programs_by_department_200': _programmes('/api/programs', departmentId: 1),
  'programs_unknown_university_200': _programmes(
    '/api/programs',
    universityId: 999999,
  ),
  'programs_page_beyond_last_200': _programmes(
    '/api/programs',
    universityId: 1,
    page: 999,
  ),
  // Spec 006, research R6: the search by name, sent as `q`.
  'programs_q_degree_200': _programmes(
    '/api/programs',
    query: 'Diploma in Accounting',
    degreeId: 6,
  ),
  'programs_q_two_pages_p1_200': _programmes(
    '/api/programs',
    query: _mechanical,
    degreeId: 5,
  ),
  'programs_q_two_pages_p2_200': _programmes(
    '/api/programs',
    query: _mechanical,
    degreeId: 5,
    page: 2,
  ),
  'programs_q_spaces_200': _programmes(
    '/api/programs',
    query: '  diploma  in accounting ',
    degreeId: 6,
  ),
  'program_by_id_200': _programme(23),
  'program_by_id_scholarship_200': _programme(264),
  'program_by_id_odd_fee_200': _programme(1764),
  'program_by_id_sparse_200': _programme(284),
  'program_by_id_relative_image_200': _programme(1902),
  'program_by_id_study_mode_200': _programme(1273),
};

void main() {
  late AuthApiHarness api;
  late FakeHttpClientAdapter adapter;
  late CatalogueRemoteDataSource remote;

  setUp(() {
    api = AuthApiHarness();
    adapter = api.adapter;
    remote = CatalogueRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  test('every 200 fixture has a case', () {
    expect(
      _cases.keys.toSet(),
      catalogueFixtureNames.where((name) => name.endsWith('_200')).toSet(),
    );
  });

  for (final MapEntry(key: name, value: entry) in _cases.entries) {
    test('$name: GET ${entry.path} ${entry.query} parses', () async {
      adapter.enqueue(catalogueResponse(name));

      final result = await entry.call(remote);

      expect(result, isNotNull);
      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, entry.path);
      expect(request.queryParameters, entry.query);
      expect(request.headers.containsKey('Authorization'), isFalse);
    });
  }

  test('the paths are the endpoint constants', () {
    expect(_cases['universities_all_200']?.path, ApiEndpoints.universities);
    expect(_cases['departments_list_200']?.path, ApiEndpoints.departments);
    expect(_cases['degrees_list_200']?.path, ApiEndpoints.degrees);
    expect(_cases['programs_page1_200']?.path, ApiEndpoints.programs);
    expect(_cases['program_by_id_200']?.path, ApiEndpoints.program(23));
  });

  test('spot values come through', () async {
    adapter
      ..enqueue(catalogueResponse('universities_all_200'))
      ..enqueue(catalogueResponse('programs_page1_200'));

    final universities = await remote.getUniversities();
    final page = await remote.getProgrammes();

    expect(universities, hasLength(28));
    expect(page.total, 2565);
    expect(page.lastPage, 171);
    expect(page.items, hasLength(15));
  });

  test('program_not_found_400 → ServerException(400)', () {
    adapter.enqueue(catalogueResponse('program_not_found_400'));

    return expectLater(
      remote.getProgramme(999999),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 400),
      ),
    );
  });

  test('prod_program_not_found_400 → ServerException(400) like dev', () {
    adapter.enqueue(catalogueResponse('prod_program_not_found_400'));

    return expectLater(
      remote.getProgramme(9999999),
      throwsA(
        isA<ServerException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having((e) => e.message, 'message', 'Program not found.'),
      ),
    );
  });

  test('prod replies parse through the data source', () async {
    adapter
      ..enqueue(catalogueResponse('prod_universities_all_200'))
      ..enqueue(catalogueResponse('prod_programs_page1_200'))
      ..enqueue(catalogueResponse('prod_programs_q_200'))
      ..enqueue(catalogueResponse('prod_program_by_id_200'));

    expect(await remote.getUniversities(), hasLength(28));
    expect((await remote.getProgrammes()).total, 2565);
    expect((await remote.getProgrammes(query: 'business')).total, 318);
    expect((await remote.getProgramme(23)).id, 23);
  });

  test('a body of the wrong shape → ParseException', () {
    adapter.enqueue(
      FakeResponse.json(const {'success': true, 'message': '', 'data': 3}),
    );

    return expectLater(
      remote.getUniversities(),
      throwsA(isA<ParseException>()),
    );
  });

  test('a 401 → UnauthorizedException, unchanged', () {
    adapter.enqueue(const FakeResponse(statusCode: 401));

    return expectLater(
      remote.getDegrees(),
      throwsA(isA<UnauthorizedException>()),
    );
  });
}
