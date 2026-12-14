import 'dart:convert';

import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/features/auth/data/models/login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_response_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fixture.dart';
import '../../auth_fixtures.dart';

/// Parses `social/<name>.json` the way the API client does: through 001's
/// envelope parser, with `data` unwrapped.
SocialLoginResponseModel parseSocial(String name) {
  final data = fixture('social/$name.json');
  final response = Response<Object?>(
    requestOptions: RequestOptions(),
    statusCode: data['status']! as int,
    data: jsonEncode(data['body']),
  );
  return const ApiResponseParser().parseSuccess(
    response,
    (json) => SocialLoginResponseModel.fromJson(json! as Map<String, dynamic>),
    unwrap: true,
  );
}

Map<String, dynamic> loggedInData() {
  final body =
      fixture('social/social_login_logged_in_200.json')['body']!
          as Map<String, dynamic>;
  return Map<String, dynamic>.of(body['data']! as Map<String, dynamic>);
}

void main() {
  group('the LoggedIn replies', () {
    const names = [
      'social_login_logged_in_200',
      'social_link_logged_in_200',
      'social_link_already_linked_200',
      'create_with_token_logged_in_200',
    ];

    for (final name in names) {
      test('$name → loggedIn with a session and no hints', () {
        final model = parseSocial(name);

        expect(model.status, SocialLoginStatus.loggedIn);
        expect(model.provider, 'google.com');
        expect(model.email, isNull);
        expect(model.firstName, isNull);
        expect(model.lastName, isNull);
        final login = model.login!;
        expect(login.token, isNotEmpty);
        expect(login.user.id, '00000000-0000-0000-0000-000000000009');
        expect(login.expiration, isNotNull);
        expect(login.toEntity().student.email, 'student@example.com');
      });
    }

    test('hasPassword: false for a provider-only account (G2, G3)', () {
      for (final name in [
        'create_with_token_logged_in_200',
        'social_login_logged_in_200',
      ]) {
        expect(parseSocial(name).login!.hasPassword, isFalse, reason: name);
      }
    });

    test('hasPassword: true after a link (G6, G7)', () {
      for (final name in [
        'social_link_logged_in_200',
        'social_link_already_linked_200',
      ]) {
        expect(parseSocial(name).login!.hasPassword, isTrue, reason: name);
      }
    });

    test('the nested login is the one of auth/login_has_password_200', () {
      final body =
          authFixtureBody('login_has_password_200')! as Map<String, dynamic>;
      final reference = LoginResponseModel.fromJson(
        body['data']! as Map<String, dynamic>,
      );

      final login = parseSocial('social_link_logged_in_200').login!;

      expect(login.user.id, reference.user.id);
      expect(login.hasPassword, reference.hasPassword);
    });
  });

  group('the replies that need another step', () {
    test('social_login_registration_required_200', () {
      final model = parseSocial('social_login_registration_required_200');

      expect(model.status, SocialLoginStatus.registrationRequired);
      expect(model.provider, 'google.com');
      expect(model.login, isNull);
      expect(model.email, 'student@example.com');
      expect(model.firstName, 'Test');
      expect(model.lastName, 'Student');
    });

    test('social_login_after_remove_200 reads as a new user again', () {
      expect(
        parseSocial('social_login_after_remove_200').status,
        SocialLoginStatus.registrationRequired,
      );
    });

    test('social_login_link_required_200', () {
      final model = parseSocial('social_login_link_required_200');

      expect(model.status, SocialLoginStatus.linkRequired);
      expect(model.login, isNull);
      expect(model.email, 'student@example.com');
      expect(model.firstName, 'Test');
      expect(model.lastName, 'Student');
    });
  });

  group('status', () {
    test('is matched case-insensitively', () {
      for (final text in ['LoggedIn', 'loggedin', 'LOGGEDIN', ' LoggedIn ']) {
        expect(
          SocialLoginStatus.parse(text),
          SocialLoginStatus.loggedIn,
          reason: text,
        );
      }
      expect(
        SocialLoginStatus.parse('registrationrequired'),
        SocialLoginStatus.registrationRequired,
      );
      expect(
        SocialLoginStatus.parse('LINKREQUIRED'),
        SocialLoginStatus.linkRequired,
      );
    });

    test('an unknown status, a number, null or no key reads as unknown', () {
      expect(SocialLoginStatus.parse('Banned'), SocialLoginStatus.unknown);
      expect(SocialLoginStatus.parse(2), SocialLoginStatus.unknown);
      expect(SocialLoginStatus.parse(null), SocialLoginStatus.unknown);
      expect(
        SocialLoginResponseModel.fromJson(const {
          'provider': 'google.com',
        }).status,
        SocialLoginStatus.unknown,
      );
      expect(
        SocialLoginResponseModel.fromJson(const {
          'status': 'Banned',
          'provider': 'google.com',
          'login': null,
        }).status,
        SocialLoginStatus.unknown,
      );
    });

    test('LoggedIn with no login can give no session: unknown', () {
      final json = loggedInData()..['login'] = null;

      expect(
        SocialLoginResponseModel.fromJson(json).status,
        SocialLoginStatus.unknown,
      );
    });
  });

  group('hasPassword of the nested login', () {
    test('missing reads true (before spec 009)', () {
      final json = loggedInData();
      (json['login']! as Map<String, dynamic>).remove('hasPassword');

      final model = SocialLoginResponseModel.fromJson(json);

      expect(model.status, SocialLoginStatus.loggedIn);
      expect(model.login!.hasPassword, isTrue);
      expect(model.login!.toEntity().student.hasPassword, isTrue);
    });

    test('false reaches the student', () {
      final model = parseSocial('create_with_token_logged_in_200');

      expect(model.login!.toEntity().student.hasPassword, isFalse);
    });
  });

  test('toString prints the status only: no token, name or email', () {
    for (final name in [
      'social_login_logged_in_200',
      'social_login_link_required_200',
    ]) {
      final text = parseSocial(name).toString();
      expect(text, contains('status'));
      for (final value in ['Test', 'Student', 'example.com', 'eyJ']) {
        expect(text, isNot(contains(value)), reason: '$name $value');
      }
    }
  });
}
