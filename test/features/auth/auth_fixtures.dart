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

/// The password recovery and change password fixtures (spec 004), by name:
/// replies of `Auth/forgot-password`, `verify-otp`, `reset-password` and
/// `change-password`, captured on 2026-10-28 (contracts/recovery-api.md §3).
const List<String> recoveryFixtureNames = [
  'forgot_success_200',
  'forgot_unknown_email_200',
  'forgot_too_soon_400',
  'forgot_validation_400',
  'verify_success_200',
  'verify_invalid_code_400',
  'verify_expired_code_400',
  'verify_too_many_attempts_400',
  'verify_validation_400',
  'reset_success_200',
  'reset_invalid_code_400',
  'reset_expired_code_400',
  'reset_weak_password_400',
  'reset_validation_400',
  'change_success_200',
  'change_wrong_current_400',
  'change_weak_password_400',
  'change_confirm_mismatch_400',
  'change_validation_400',
  'change_no_token_401',
];

/// The captured `{status, headers, body}` of `auth/<name>.json`.
Map<String, Object?> authFixture(String name) => fixture('auth/$name.json');

/// The captured body of `auth/<name>.json`.
Object? authFixtureBody(String name) => authFixture(name)['body'];

/// A scripted response replaying `auth/<name>.json`: its status, its
/// headers and its body, re-encoded as the text the server sent.
FakeResponse authFakeResponse(String name) =>
    fixtureFakeResponse('auth/$name.json');

/// A scripted response replaying `social/<name>.json` (spec 009).
FakeResponse socialFakeResponse(String name) =>
    fixtureFakeResponse('social/$name.json');

/// A scripted response replaying `account/<name>.json` (spec 009).
FakeResponse accountFakeResponse(String name) =>
    fixtureFakeResponse('account/$name.json');

/// A scripted response replaying the fixture at [path], relative to
/// `test/fixtures/api/`: its status, its headers and its body, re-encoded as
/// the text the server sent.
FakeResponse fixtureFakeResponse(String path) {
  final data = fixture(path);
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
