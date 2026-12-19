import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SocialProvider', () {
    test('ids are the ones Firebase and the server use', () {
      expect(SocialProvider.google.id, 'google.com');
      expect(SocialProvider.apple.id, 'apple.com');
    });
  });

  group('ProviderHints', () {
    test('is equal by value and every field is optional', () {
      expect(const ProviderHints(), const ProviderHints());
      expect(
        const ProviderHints(firstName: 'A', lastName: 'B', email: 'c'),
        const ProviderHints(firstName: 'A', lastName: 'B', email: 'c'),
      );
      expect(
        const ProviderHints(firstName: 'A'),
        isNot(const ProviderHints(firstName: 'B')),
      );
    });

    test('toString hides the values', () {
      const hints = ProviderHints(
        firstName: 'Sara',
        lastName: 'Hassan',
        email: 'sara@example.com',
      );

      final text = hints.toString();
      expect(text, isNot(contains('Sara')));
      expect(text, isNot(contains('Hassan')));
      expect(text, isNot(contains('sara@example.com')));
    });
  });

  group('SocialSignInResult', () {
    const signedIn = SocialSignedIn(
      provider: SocialProvider.apple,
      idToken: 'secret-id-token',
      hints: ProviderHints(firstName: 'Sara', email: 'sara@example.com'),
      appleAuthorizationCode: 'secret-apple-code',
    );

    test('SocialSignedIn.toString hides the token, hints and code', () {
      final text = signedIn.toString();

      expect(text, contains('apple.com'));
      expect(text, isNot(contains('secret-id-token')));
      expect(text, isNot(contains('secret-apple-code')));
      expect(text, isNot(contains('Sara')));
      expect(text, isNot(contains('sara@example.com')));
    });

    test('SocialSignedIn defaults to no hints and no code', () {
      const result = SocialSignedIn(
        provider: SocialProvider.google,
        idToken: 't',
      );

      expect(result.hints, const ProviderHints());
      expect(result.appleAuthorizationCode, isNull);
    });

    test('results are equal by value', () {
      expect(const SocialCancelled(), const SocialCancelled());
      expect(
        const SocialFailed(SocialFailureReason.network),
        const SocialFailed(SocialFailureReason.network),
      );
      expect(
        const SocialFailed(SocialFailureReason.network),
        isNot(const SocialFailed(SocialFailureReason.unknown)),
      );
      expect(
        signedIn,
        const SocialSignedIn(
          provider: SocialProvider.apple,
          idToken: 'secret-id-token',
          hints: ProviderHints(firstName: 'Sara', email: 'sara@example.com'),
          appleAuthorizationCode: 'secret-apple-code',
        ),
      );
    });

    test('cancel and failure print without data', () {
      expect(const SocialCancelled().toString(), 'SocialCancelled()');
      expect(
        const SocialFailed(SocialFailureReason.otherAccountExists).toString(),
        'SocialFailed(otherAccountExists)',
      );
    });

    test('the switch over the sealed result is exhaustive', () {
      String name(SocialSignInResult r) => switch (r) {
        SocialSignedIn() => 'in',
        SocialCancelled() => 'cancelled',
        SocialFailed() => 'failed',
      };

      expect(name(signedIn), 'in');
      expect(name(const SocialCancelled()), 'cancelled');
      expect(name(const SocialFailed(SocialFailureReason.unknown)), 'failed');
    });
  });

  group('SocialFailureReason', () {
    test('lists the four reasons the screens tell apart', () {
      expect(SocialFailureReason.values, [
        SocialFailureReason.network,
        SocialFailureReason.otherAccountExists,
        SocialFailureReason.unavailable,
        SocialFailureReason.unknown,
      ]);
    });
  });
}
