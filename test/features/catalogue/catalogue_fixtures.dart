import 'dart:convert';

import 'package:dio/dio.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';

/// The catalogue fixtures (spec 005), by name: replies of `Universities`,
/// `departments`, `degrees`, `programs` and `programs/{id}`, captured on the
/// dev server on 2026-11-07 (and the `q` searches on 2026-11-10) with no token
/// (`test/fixtures/api/catalogue/README.md`, contracts/catalogue-api.md).
const List<String> catalogueFixtureNames = [
  'universities_all_200',
  'departments_list_200',
  'degrees_list_200',
  'programs_page1_200',
  'programs_by_degree_200',
  'programs_by_degree_empty_200',
  'programs_by_university_200',
  'programs_by_university_degree_200',
  'programs_by_university_degree_empty_200',
  'programs_by_department_degree_200',
  'programs_by_department_degree_last_page_200',
  'programs_by_department_200',
  'programs_unknown_university_200',
  'programs_page_beyond_last_200',
  'program_by_id_200',
  'program_by_id_scholarship_200',
  'program_by_id_odd_fee_200',
  'program_by_id_sparse_200',
  'program_by_id_relative_image_200',
  'program_by_id_study_mode_200',
  'program_not_found_400',
  // Spec 006: `programs?q=` searches (README "Search captures").
  'programs_q_degree_200',
  'programs_q_two_pages_p1_200',
  'programs_q_two_pages_p2_200',
  'programs_q_spaces_200',
];

/// The prod captures of 2026-12-16 (spec 010, prod capture plan A6 to A12),
/// made with no session. They are replies of the same endpoints as above, so
/// they parse with the same models (README "Prod captures").
const List<String> catalogueProdFixtureNames = [
  'prod_universities_all_200',
  'prod_departments_list_200',
  'prod_degrees_list_200',
  'prod_programs_page1_200',
  'prod_programs_q_200',
  'prod_program_by_id_200',
  'prod_program_not_found_400',
];

/// The captured `{status, headers, body}` of `catalogue/<name>.json`.
Map<String, Object?> catalogueFixture(String name) =>
    fixture('catalogue/$name.json');

/// The captured body of `catalogue/<name>.json`.
Object? catalogueFixtureBody(String name) => catalogueFixture(name)['body'];

/// A scripted response replaying `catalogue/<name>.json`: its status, its
/// headers and its body, re-encoded as the text the server sent.
FakeResponse catalogueResponse(String name, {Duration? delay}) {
  final data = catalogueFixture(name);
  final body = data['body'];
  final headers = data['headers']! as Map<String, Object?>;
  return FakeResponse(
    statusCode: data['status']! as int,
    headers: {
      for (final MapEntry(:key, :value) in headers.entries) key: ['$value'],
      if (!headers.containsKey(Headers.contentTypeHeader))
        ...FakeResponse.jsonHeaders,
    },
    body: body == null ? null : jsonEncode(body),
    delay: delay,
  );
}
