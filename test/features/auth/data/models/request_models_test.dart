import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/features/auth/data/models/change_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/forgot_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/reset_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/verify_otp_request_model.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_samples.dart';

void main() {
  group('LoginRequestModel', () {
    final json = LoginRequestModel.fromParams(sampleSignIn).toJson();

    test("keys are Swagger's LoginRequest; deviceToken is left out when "
        'there is none (FR-027)', () {
      expect(json.keys.toSet(), {'email', 'password'});
      expect(json.containsKey('deviceToken'), isFalse);
    });

    test('the password as typed', () {
      expect(json['email'], 'student@example.com');
      expect(json['password'], ' Pa55 word ');
    });

    test('deviceToken is sent when a push address is ready', () {
      final withToken = LoginRequestModel.fromParams(
        sampleSignIn,
        deviceToken: 'push-address',
      ).toJson();

      expect(withToken.keys.toSet(), {'email', 'password', 'deviceToken'});
      expect(withToken['deviceToken'], 'push-address');
    });

    test('toString hides the device token', () {
      final text = LoginRequestModel.fromParams(
        sampleSignIn,
        deviceToken: 'push-address',
      ).toString();
      expect(text, isNot(contains('push-address')));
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

  group('spec 004 request models (contracts/recovery-api.md §1)', () {
    const email = 'student@example.com';
    const code = '000000';
    // Spaces at both ends: passwords are sent exactly as typed.
    const newPassword = ' N3w Pa55 ';
    const currentPassword = ' Old Pa55 ';

    void expectNothingPrinted(Object model) {
      final text = model.toString();
      for (final value in ['example.com', code, 'Pa55']) {
        expect(text, isNot(contains(value)), reason: value);
      }
    }

    test("ForgotPasswordRequestModel: exactly Swagger's keys", () {
      final model = ForgotPasswordRequestModel.fromParams(
        const RequestCodeParams(email: email),
      );

      expect(model.toJson(), {'email': email});
      expectNothingPrinted(model);
    });

    test("VerifyOtpRequestModel: exactly Swagger's keys", () {
      final model = VerifyOtpRequestModel.fromParams(
        const VerifyCodeParams(email: email, code: code),
      );

      expect(model.toJson(), {'email': email, 'otp': code});
      expectNothingPrinted(model);
    });

    test("ResetPasswordRequestModel: exactly Swagger's keys; the "
        'confirmation is the new password, untrimmed', () {
      final model = ResetPasswordRequestModel.fromParams(
        const ResetPasswordParams(
          email: email,
          code: code,
          newPassword: newPassword,
        ),
      );

      expect(model.toJson(), {
        'email': email,
        'otp': code,
        'newPassword': newPassword,
        'confirmPassword': newPassword,
      });
      expectNothingPrinted(model);
    });

    test("ChangePasswordRequestModel: exactly Swagger's keys; the "
        'confirmation is the new password, untrimmed', () {
      final model = ChangePasswordRequestModel.fromParams(
        const ChangePasswordParams(
          currentPassword: currentPassword,
          newPassword: newPassword,
        ),
      );

      expect(model.toJson(), {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': newPassword,
      });
      expectNothingPrinted(model);
    });
  });
}
