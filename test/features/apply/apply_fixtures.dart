import 'dart:convert';

import 'package:dio/dio.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';

/// The apply fixtures (spec 006), by name: replies of `Application/apply`
/// and `Application/mine`, captured on the dev server on 2026-11-10 with
/// throwaway students (`test/fixtures/api/apply/README.md`,
/// contracts/apply-saved-api.md §2).
const List<String> applyFixtureNames = [
  'apply_success_200',
  'apply_updated_200',
  'apply_empty_body_400',
  'apply_no_universities_400',
  'apply_blank_name_400',
  'apply_unknown_university_400',
  'apply_country_code_500',
  'apply_no_token_401',
  'mine_none_400',
  'mine_one_200',
  'mine_one_two_universities_200',
];

/// Fixtures standing in for replies never captured. Each is listed in the
/// README's PROVISIONAL table and blocks the store release until replaced.
const List<String> applyProvisionalFixtureNames = [
  'mine_list_PROVISIONAL',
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
