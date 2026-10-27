import 'dart:convert';

import 'package:dio/dio.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';

/// Every captured auth fixture, by name (`test/fixtures/api/auth/`).
const List<String> authFixtureNames = [
  'login_validation_400',
  'login_invalid_credentials_400',
  'login_success_200',
  'login_wrong_password_400',
  'create_validation_400',
  'create_success_200',
  'create_email_taken_400',
  'create_password_no_symbol_400',
  'create_password_no_digit_400',
  'create_password_no_upper_400',
  'create_password_no_lower_400',
  'logout_no_token_302',
  'logout_with_token_302',
];

/// The captured `{status, headers, body}` of `auth/<name>.json`.
Map<String, Object?> authFixture(String name) => fixture('auth/$name.json');

/// The captured body of `auth/<name>.json`.
Object? authFixtureBody(String name) => authFixture(name)['body'];

/// A scripted response replaying `auth/<name>.json`: its status, its
/// headers and its body, re-encoded as the text the server sent.
FakeResponse authFakeResponse(String name) {
  final data = authFixture(name);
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
  );
}

/// The token of `login_success_200.json`: real claim names, fake values,
/// `exp` 4102531200, no signature.
String get fixtureToken {
  final body = authFixtureBody('login_success_200')! as Map<String, Object?>;
  final data = body['data']! as Map<String, Object?>;
  return data['token']! as String;
}
