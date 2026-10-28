import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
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
}
