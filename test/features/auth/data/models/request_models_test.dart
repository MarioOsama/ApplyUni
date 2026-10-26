import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_request_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_samples.dart';

void main() {
  group('LoginRequestModel', () {
    final json = LoginRequestModel.fromParams(sampleSignIn).toJson();

    test("keys are exactly Swagger's LoginRequest", () {
      expect(json.keys.toSet(), {'email', 'password', 'deviceToken'});
    });

    test('deviceToken is sent as null; the password as typed', () {
      expect(json.containsKey('deviceToken'), isTrue);
      expect(json['deviceToken'], isNull);
      expect(json['email'], 'student@example.com');
      expect(json['password'], ' Pa55 word ');
    });

    test('toString prints nothing personal', () {
      final text = LoginRequestModel.fromParams(sampleSignIn).toString();
      expect(text, isNot(contains('example.com')));
      expect(text, isNot(contains('Pa55')));
    });
  });

  group('CreateAccountRequestModel', () {
    final json = CreateAccountRequestModel.fromParams(
      sampleCreateAccount,
    ).toJson();

    test("keys are exactly Swagger's AddUserExternalDto, no extra key", () {
      expect(json.keys.toSet(), {
        'email',
        'userName',
        'firstName',
        'lastName',
        'password',
        'phoneNumber',
        'userType',
      });
    });

    test('userType 2, username = email, phone in E.164, password as typed', () {
      expect(json['userType'], 2);
      expect(json['email'], 'student+003@example.com');
      expect(json['userName'], 'student+003@example.com');
      expect(json['firstName'], 'Test');
      expect(json['lastName'], 'Student');
      expect(json['phoneNumber'], '+201000000000');
      expect(json['password'], ' Pa55 word ');
    });

    test('toString prints nothing personal', () {
      final text = CreateAccountRequestModel.fromParams(
        sampleCreateAccount,
      ).toString();
      for (final value in ['Test', 'Student', 'example.com', '+20', 'Pa55']) {
        expect(text, isNot(contains(value)));
      }
    });
  });

  test('the redactor removes every personal value of both bodies', () {
    const redactor = Redactor();
    final bodies = [
      LoginRequestModel.fromParams(sampleSignIn).toJson(),
      CreateAccountRequestModel.fromParams(sampleCreateAccount).toJson(),
    ];
    for (final body in bodies) {
      final text = '${redactor.redact(body)}';
      for (final value in ['example.com', 'Pa55', 'Test', '+201000000000']) {
        expect(text, isNot(contains(value)), reason: value);
      }
    }
  });
}
