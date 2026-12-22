import 'dart:convert';

import 'package:dio/dio.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';

/// The apply fixtures (spec 006), by name: replies of `Application/apply`,
/// `Application/mine` and `Dropdowns/Countries`, captured on the dev server
/// on 2026-11-21 and 2026-11-22 with a throwaway student
/// (`apply_no_token_401` is from 2026-11-10); see
/// `test/fixtures/api/apply/README.md` and contracts/apply-saved-api.md §2.
const List<String> applyFixtureNames = [
  'apply_success_200',
  'apply_duplicate_200',
  'apply_empty_items_400',
  'apply_blank_name_400',
  'apply_unknown_university_400',
  'apply_unknown_programme_400',
  'apply_mismatch_400',
  'apply_mixed_department_400',
  'apply_country_code_400',
  'apply_country_code_200',
  'apply_old_body_400',
  'apply_documents_missing_400',
  'apply_no_token_401',
  'mine_empty_200',
  'mine_one_200',
  'mine_three_200',
  'countries_200',
  // Captured on prod on 2026-12-22 (spec 010, T013/T014).
  'prod_countries_200',
  'prod_apply_success_200',
];

/// The captured `{status, headers, body}` of `apply/<name>.json`.
Map<String, Object?> applyFixture(String name) => fixture('apply/$name.json');

/// The captured body of `apply/<name>.json`.
Object? applyFixtureBody(String name) => applyFixture(name)['body'];

/// A scripted response replaying `apply/<name>.json`: its status, its headers
/// and its body, re-encoded as the text the server sent.
FakeResponse applyResponse(String name, {Duration? delay}) =>
    _replay(applyFixture(name), delay);

FakeResponse _replay(Map<String, Object?> data, Duration? delay) {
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
