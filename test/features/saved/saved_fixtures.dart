import 'dart:convert';

import 'package:dio/dio.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';

/// The Saved fixtures (spec 006), by name: replies of the `Wishlist`
/// endpoints, captured on the dev server on 2026-11-10 with a throwaway
/// student (`test/fixtures/api/saved/README.md`, contracts/apply-saved-api.md
/// §1), plus the four `prod_*` replies captured on prod on 2026-12-22.
const List<String> savedFixtureNames = [
  'wishlist_list_empty_200',
  'wishlist_list_three_200',
  'wishlist_add_200',
  'wishlist_add_again_200',
  'wishlist_add_unknown_program_400',
  'wishlist_remove_200',
  'wishlist_remove_not_saved_400',
  'wishlist_no_token_401',
  'prod_wishlist_list_empty_200',
  'prod_wishlist_list_two_200',
  'prod_wishlist_add_200',
  'prod_wishlist_remove_200',
];

/// Hand-made fixtures standing in for replies never captured. Each is listed
/// in the README's PROVISIONAL table.
const List<String> savedProvisionalFixtureNames = [
  'wishlist_item_null_program_PROVISIONAL',
];

/// The captured `{status, headers, body}` of `saved/<name>.json`.
Map<String, Object?> savedFixture(String name) => fixture('saved/$name.json');

/// The captured body of `saved/<name>.json`.
Object? savedFixtureBody(String name) => savedFixture(name)['body'];

/// A scripted response replaying `saved/<name>.json`: its status, its headers
/// and its body, re-encoded as the text the server sent.
FakeResponse savedResponse(String name, {Duration? delay}) =>
    _replay(savedFixture(name), delay);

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
