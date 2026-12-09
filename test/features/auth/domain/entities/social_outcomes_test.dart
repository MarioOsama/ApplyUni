import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_samples.dart';

void main() {
  const otherSession = Session(
    token: 'other.token.sig',
    userId: sampleUserId,
    expiresAt: null,
    student: sampleStudent,
  );
  const hints = ProviderHints(firstName: 'A', lastName: 'B', email: 'a@b.c');

  group('SocialLoginOutcome', () {
    test('equal by value', () {
      expect(
        SocialLoginSignedIn(sampleSession),
        SocialLoginSignedIn(sampleSession),
      );
      expect(
        SocialLoginSignedIn(sampleSession),
        isNot(const SocialLoginSignedIn(otherSession)),
      );
      expect(
        const SocialLoginNeedsAccount(hints),
        const SocialLoginNeedsAccount(hints),
      );
      expect(
        const SocialLoginNeedsAccount(hints),
        isNot(const SocialLoginNeedsAccount(ProviderHints())),
      );
      expect(
        const SocialLoginNeedsLink('a@b.c'),
        const SocialLoginNeedsLink('a@b.c'),
      );
      expect(
        const SocialLoginNeedsLink('a@b.c'),
        isNot(const SocialLoginNeedsLink('x@y.z')),
      );
      expect(const SocialLoginRefused(), const SocialLoginRefused());
      expect(const SocialLoginStudentsOnly(), const SocialLoginStudentsOnly());
      expect(
        const SocialLoginRefused(),
        isNot(const SocialLoginStudentsOnly()),
      );
    });

    test('toString hides the email, the hints and the session', () {
      expect(
        const SocialLoginNeedsLink('secret@b.c').toString(),
        isNot(contains('secret')),
      );
      expect(
        const SocialLoginNeedsAccount(
          ProviderHints(firstName: 'Secret', email: 'secret@b.c'),
        ).toString(),
        isNot(contains('ecret')),
      );
      expect(
        SocialLoginSignedIn(sampleSession).toString(),
        isNot(contains(sampleSession.token)),
      );
    });
  });

  group('CompleteAccountOutcome', () {
    test('equal by value', () {
      expect(
        AccountCompleted(sampleSession),
        AccountCompleted(sampleSession),
      );
      expect(
        AccountCompleted(sampleSession),
        isNot(const AccountCompleted(otherSession)),
      );
      expect(const CompletePhoneTaken(), const CompletePhoneTaken());
      expect(const CompleteEmailTaken(), const CompleteEmailTaken());
      expect(
        const CompleteAlreadyRegistered(),
        const CompleteAlreadyRegistered(),
      );
      expect(const CompleteRefused(), const CompleteRefused());
      expect(const CompletePhoneTaken(), isNot(const CompleteEmailTaken()));
    });
  });

  group('LinkOutcome', () {
    test('equal by value', () {
      expect(LinkSignedIn(sampleSession), LinkSignedIn(sampleSession));
      expect(
        LinkSignedIn(sampleSession),
        isNot(const LinkSignedIn(otherSession)),
      );
      expect(const LinkWrongPassword(), const LinkWrongPassword());
      expect(const LinkLinkedElsewhere(), const LinkLinkedElsewhere());
      expect(const LinkAlreadyLinked(), const LinkAlreadyLinked());
      expect(const LinkRefused(), const LinkRefused());
      expect(const LinkWrongPassword(), isNot(const LinkRefused()));
    });
  });

  group('ProviderSignInResult', () {
    test('equal by value', () {
      expect(
        ProviderSignedIn(sampleSession),
        ProviderSignedIn(sampleSession),
      );
      expect(
        ProviderSignedIn(sampleSession),
        isNot(const ProviderSignedIn(otherSession)),
      );
      expect(const ProviderCancelled(), const ProviderCancelled());
      expect(const ProviderNeedsAccount(), const ProviderNeedsAccount());
      expect(const ProviderNeedsLink(), const ProviderNeedsLink());
      expect(
        const ProviderFailed(SocialSignInFailure.refused),
        const ProviderFailed(SocialSignInFailure.refused),
      );
      expect(
        const ProviderFailed(SocialSignInFailure.refused),
        isNot(const ProviderFailed(SocialSignInFailure.network)),
      );
      expect(const ProviderNeedsAccount(), isNot(const ProviderNeedsLink()));
    });
  });
}
