import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/data/repositories/recovery_reply_mapping.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_fixtures.dart';

/// The 400 of fixture [name], as 001's parser hands it over.
ServerException fixture400(String name) {
  final body = authFixtureBody(name)! as Map<String, Object?>;
  return ServerException(400, body['message'] as String?);
}

ServerException reply(String? message, {int status = 400}) =>
    ServerException(status, message);

/// Research R2's table, row by row.
void main() {
  group('resendTooSoonOf', () {
    test('forgot_too_soon_400 → ResendTooSoon(60)', () {
      expect(
        resendTooSoonOf(fixture400('forgot_too_soon_400')),
        const ResendTooSoon(60),
      );
    });

    test('reads the number from the text', () {
      expect(
        resendTooSoonOf(reply('Please wait 42 seconds before …')),
        const ResendTooSoon(42),
      );
    });

    test('60 when no number can be read', () {
      expect(
        resendTooSoonOf(reply('Please WAIT a few SECONDS.')),
        const ResendTooSoon(defaultResendSeconds),
      );
      expect(defaultResendSeconds, 60);
    });

    test('anything else → null', () {
      expect(resendTooSoonOf(reply('Please wait.')), isNull);
      expect(resendTooSoonOf(reply('Invalid or expired code')), isNull);
      expect(resendTooSoonOf(reply(null)), isNull);
      expect(
        resendTooSoonOf(reply('Please wait 60 seconds', status: 500)),
        isNull,
      );
    });
  });

  group('codeRejectionOf', () {
    final cases = {
      'verify_invalid_code_400': const CodeInvalid(),
      'verify_expired_code_400': const CodeExpired(),
      'verify_too_many_attempts_400': const CodeAttemptsExceeded(),
      'reset_invalid_code_400': const CodeInvalid(),
      'reset_expired_code_400': const CodeExpired(),
    };
    for (final MapEntry(key: name, value: outcome) in cases.entries) {
      test('$name → $outcome', () {
        expect(codeRejectionOf(fixture400(name)), outcome);
      });
    }

    test('"Invalid or expired code" is not an expiry: it says "invalid"', () {
      expect(
        codeRejectionOf(reply('INVALID OR EXPIRED CODE')),
        isA<CodeInvalid>(),
      );
    });

    test('matching survives small wording changes', () {
      expect(
        codeRejectionOf(reply('Too many wrong attempts.')),
        const CodeAttemptsExceeded(),
      );
      expect(
        codeRejectionOf(reply('The code expired.')),
        const CodeExpired(),
      );
    });

    test('any other 400, or none at all, falls back to CodeInvalid '
        '(FR-008)', () {
      expect(codeRejectionOf(reply('Something new')), const CodeInvalid());
      expect(codeRejectionOf(reply(null)), const CodeInvalid());
    });

    test('a status other than 400 → null', () {
      expect(codeRejectionOf(reply('Too many', status: 429)), isNull);
      expect(codeRejectionOf(reply(null, status: 500)), isNull);
    });
  });

  group('newPasswordRefusalOf', () {
    for (final name in [
      'reset_weak_password_400',
      'change_weak_password_400',
    ]) {
      test('$name → validation on NewPassword with the message', () {
        final e = fixture400(name);

        expect(
          newPasswordRefusalOf(e),
          Failure.validation(
            fieldErrors: {
              newPasswordField: [e.message!],
            },
          ),
        );
      });
    }

    test('a message without "password" → null', () {
      expect(
        newPasswordRefusalOf(fixture400('reset_invalid_code_400')),
        isNull,
      );
      expect(newPasswordRefusalOf(reply(null)), isNull);
    });

    test('a status other than 400 → null', () {
      expect(newPasswordRefusalOf(reply('Password', status: 500)), isNull);
    });
  });

  group('wrongCurrentPasswordOf', () {
    test('change_wrong_current_400 → WrongCurrentPassword', () {
      expect(
        wrongCurrentPasswordOf(fixture400('change_wrong_current_400')),
        const WrongCurrentPassword(),
      );
    });

    test('the rule messages → null', () {
      expect(
        wrongCurrentPasswordOf(fixture400('change_weak_password_400')),
        isNull,
      );
      expect(wrongCurrentPasswordOf(reply(null)), isNull);
    });

    test('a status other than 400 → null', () {
      expect(
        wrongCurrentPasswordOf(reply('Incorrect password.', status: 401)),
        isNull,
      );
    });
  });
}
