import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_samples.dart';

void main() {
  const otherSession = Session(
    token: 'other.token.sig',
    userId: sampleUserId,
    expiresAt: null,
    student: sampleStudent,
  );

  group('SignInOutcome', () {
    test('equal by value', () {
      expect(SignedIn(sampleSession), SignedIn(sampleSession));
      expect(SignedIn(sampleSession), isNot(const SignedIn(otherSession)));
      expect(const InvalidCredentials(), const InvalidCredentials());
      expect(const TooManyAttempts(), const TooManyAttempts());
      expect(const InvalidCredentials(), isNot(const TooManyAttempts()));
    });
  });

  group('CreateAccountOutcome', () {
    test('equal by value', () {
      expect(AccountCreated(sampleSession), AccountCreated(sampleSession));
      expect(
        AccountCreated(sampleSession),
        isNot(const AccountCreated(otherSession)),
      );
      expect(const EmailAlreadyUsed(), const EmailAlreadyUsed());
      expect(
        const CreatedButSignInFailed('a@example.com'),
        const CreatedButSignInFailed('a@example.com'),
      );
      expect(
        const CreatedButSignInFailed('a@example.com'),
        isNot(const CreatedButSignInFailed('b@example.com')),
      );
    });

    test('CreatedButSignInFailed never prints the email (FR-037)', () {
      expect(
        const CreatedButSignInFailed('a@example.com').toString(),
        isNot(contains('example.com')),
      );
    });
  });

  group('LaunchState', () {
    test('equal by value', () {
      expect(SignedInAtLaunch(sampleSession), SignedInAtLaunch(sampleSession));
      expect(
        SignedInAtLaunch(sampleSession),
        isNot(const SignedInAtLaunch(otherSession)),
      );
      expect(const ExpiredAtLaunch(), const ExpiredAtLaunch());
      expect(const GuestAtLaunch(), const GuestAtLaunch());
      expect(
        const SignedOutAtLaunch(onboardingSeen: true),
        const SignedOutAtLaunch(onboardingSeen: true),
      );
      expect(
        const SignedOutAtLaunch(onboardingSeen: true),
        isNot(const SignedOutAtLaunch(onboardingSeen: false)),
      );
      expect(const ExpiredAtLaunch(), isNot(const GuestAtLaunch()));
    });
  });

  group('params', () {
    test('SignInParams: equal by value, nothing printed', () {
      expect(
        sampleSignIn,
        const SignInParams(
          email: 'student@example.com',
          password: ' Pa55 word ',
        ),
      );
      expect(
        sampleSignIn,
        isNot(
          const SignInParams(email: 'student@example.com', password: 'x'),
        ),
      );
      final text = sampleSignIn.toString();
      expect(text, isNot(contains('example.com')));
      expect(text, isNot(contains('Pa55')));
    });

    test('CreateAccountParams: equal by value, nothing printed', () {
      expect(
        sampleCreateAccount,
        const CreateAccountParams(
          firstName: 'Test',
          lastName: 'Student',
          email: 'student+003@example.com',
          phoneE164: '+201000000000',
          password: ' Pa55 word ',
        ),
      );
      expect(
        sampleCreateAccount,
        isNot(
          const CreateAccountParams(
            firstName: 'Test',
            lastName: 'Student',
            email: 'student+003@example.com',
            phoneE164: '+201000000001',
            password: ' Pa55 word ',
          ),
        ),
      );
      final text = sampleCreateAccount.toString();
      for (final value in ['Test', 'Student', 'example.com', '+20', 'Pa55']) {
        expect(text, isNot(contains(value)));
      }
    });
  });

  group('spec 004 outcomes', () {
    test('RequestCodeOutcome: equal by value', () {
      expect(const CodeSent(), const CodeSent());
      expect(const CodeSentUnconfirmed(), const CodeSentUnconfirmed());
      expect(const CodeSent(), isNot(const CodeSentUnconfirmed()));
      expect(const ResendTooSoon(60), const ResendTooSoon(60));
      expect(const ResendTooSoon(60), isNot(const ResendTooSoon(42)));
    });

    test('VerifyCodeOutcome: equal by value', () {
      const all = <VerifyCodeOutcome>[
        CodeAccepted(),
        CodeInvalid(),
        CodeExpired(),
        CodeAttemptsExceeded(),
      ];
      for (final a in all) {
        for (final b in all) {
          expect(a == b, identical(a, b), reason: '$a vs $b');
        }
      }
    });

    test('ResetPasswordOutcome: equal by value', () {
      expect(
        PasswordResetAndSignedIn(sampleSession),
        PasswordResetAndSignedIn(sampleSession),
      );
      expect(
        PasswordResetAndSignedIn(sampleSession),
        isNot(const PasswordResetAndSignedIn(otherSession)),
      );
      expect(
        const PasswordResetButSignInFailed('a@example.com'),
        const PasswordResetButSignInFailed('a@example.com'),
      );
      expect(
        const PasswordResetButSignInFailed('a@example.com'),
        isNot(const PasswordResetButSignInFailed('b@example.com')),
      );
      expect(
        const ResetCodeRejected(CodeExpired()),
        const ResetCodeRejected(CodeExpired()),
      );
      expect(
        const ResetCodeRejected(CodeExpired()),
        isNot(const ResetCodeRejected(CodeInvalid())),
      );
    });

    test('ResetCodeRejected takes only the three rejections', () {
      for (final reason in const <VerifyCodeOutcome>[
        CodeInvalid(),
        CodeExpired(),
        CodeAttemptsExceeded(),
      ]) {
        expect(ResetCodeRejected(reason).reason, reason);
      }
      expect(
        () => ResetCodeRejected(_accepted()),
        throwsA(isA<AssertionError>()),
      );
    });

    test('ChangePasswordOutcome: equal by value', () {
      expect(const PasswordChanged(), const PasswordChanged());
      expect(const WrongCurrentPassword(), const WrongCurrentPassword());
      expect(const PasswordChanged(), isNot(const WrongCurrentPassword()));
    });

    test('no outcome prints an email (FR-032)', () {
      expect(
        const PasswordResetButSignInFailed('a@example.com').toString(),
        isNot(contains('example.com')),
      );
    });
  });

  group('spec 004 params', () {
    const email = 'student@example.com';
    const code = '481516';
    const newPassword = 'N3w-Pa55word';
    const currentPassword = 'Old-Pa55word';

    void expectNothingPrinted(Object params) {
      final text = params.toString();
      for (final value in [email, 'example.com', code, 'Pa55']) {
        expect(text, isNot(contains(value)), reason: value);
      }
    }

    test('RequestCodeParams: equal by value, nothing printed', () {
      expect(
        const RequestCodeParams(email: email),
        const RequestCodeParams(email: email),
      );
      expect(
        const RequestCodeParams(email: email),
        isNot(const RequestCodeParams(email: 'other@example.com')),
      );
      expectNothingPrinted(const RequestCodeParams(email: email));
    });

    test('VerifyCodeParams: equal by value, nothing printed', () {
      expect(
        const VerifyCodeParams(email: email, code: code),
        const VerifyCodeParams(email: email, code: code),
      );
      expect(
        const VerifyCodeParams(email: email, code: code),
        isNot(const VerifyCodeParams(email: email, code: '000000')),
      );
      expectNothingPrinted(const VerifyCodeParams(email: email, code: code));
    });

    test('ResetPasswordParams: equal by value, nothing printed', () {
      const params = ResetPasswordParams(
        email: email,
        code: code,
        newPassword: newPassword,
      );
      expect(
        params,
        const ResetPasswordParams(
          email: email,
          code: code,
          newPassword: newPassword,
        ),
      );
      expect(
        params,
        isNot(
          const ResetPasswordParams(
            email: email,
            code: code,
            newPassword: 'other',
          ),
        ),
      );
      expectNothingPrinted(params);
    });

    test('ChangePasswordParams: equal by value, nothing printed', () {
      const params = ChangePasswordParams(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      expect(
        params,
        const ChangePasswordParams(
          currentPassword: currentPassword,
          newPassword: newPassword,
        ),
      );
      expect(
        params,
        isNot(
          const ChangePasswordParams(
            currentPassword: newPassword,
            newPassword: currentPassword,
          ),
        ),
      );
      expectNothingPrinted(params);
    });
  });
}

// Built at run time: a const ResetCodeRejected(CodeAccepted()) fails at
// compile time, and the test must show the assert firing.
VerifyCodeOutcome _accepted() => const CodeAccepted();
