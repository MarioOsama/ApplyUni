import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_social_auth_service.dart';

void main() {
  late FakeSocialAuthService fake;

  setUp(() => fake = FakeSocialAuthService());

  group('FakeSocialAuthService', () {
    test('offers both providers unless told otherwise, and available is '
        'settable', () {
      expect(fake.available, [SocialProvider.google, SocialProvider.apple]);

      fake.available = const [SocialProvider.google];

      expect(fake.available, [SocialProvider.google]);
    });

    test('answers each signIn call with the next queued result', () async {
      fake
        ..queueSignedIn(
          idToken: 'one',
          hints: const ProviderHints(firstName: 'Sara'),
        )
        ..queueCancelled()
        ..queueFailed(SocialFailureReason.network)
        ..queue(
          const SocialSignedIn(
            provider: SocialProvider.apple,
            idToken: 'two',
            appleAuthorizationCode: 'code',
          ),
        );

      expect(
        await fake.signIn(SocialProvider.google),
        const SocialSignedIn(
          provider: SocialProvider.google,
          idToken: 'one',
          hints: ProviderHints(firstName: 'Sara'),
        ),
      );
      expect(await fake.signIn(SocialProvider.google), const SocialCancelled());
      expect(
        await fake.signIn(SocialProvider.google),
        const SocialFailed(SocialFailureReason.network),
      );
      expect(
        await fake.signIn(SocialProvider.apple),
        const SocialSignedIn(
          provider: SocialProvider.apple,
          idToken: 'two',
          appleAuthorizationCode: 'code',
        ),
      );
      expect(fake.pendingResults, 0);
    });

    test('a call with nothing queued fails loudly', () {
      expect(
        () => fake.signIn(SocialProvider.google),
        throwsA(isA<StateError>()),
      );
    });

    test('records the providers, the codes and the sign-outs', () async {
      fake.queueCancelled();

      await fake.signIn(SocialProvider.apple);
      final revoked = await fake.revokeApple('apple-code');
      await fake.signOut();
      await fake.signOut();

      expect(fake.signInCalls, [SocialProvider.apple]);
      expect(fake.revokedCodes, ['apple-code']);
      expect(revoked, isTrue);
      expect(fake.signOutCalls, 2);
    });

    test('revokeApple answers what it is told to', () async {
      fake.revokeResult = false;

      expect(await fake.revokeApple('c'), isFalse);
    });

    test(
      'deleteSignedInUser answers what it is told to and is counted',
      () async {
        expect(await fake.deleteSignedInUser(), isTrue);

        fake.deleteUserResult = false;

        expect(await fake.deleteSignedInUser(), isFalse);
        expect(fake.deleteUserCalls, 2);
        expect(fake.callLog, ['deleteSignedInUser', 'deleteSignedInUser']);
      },
    );

    test('the call log keeps the order of every call', () async {
      fake
        ..queueCancelled()
        ..queueCancelled();

      await fake.signIn(SocialProvider.google);
      await fake.signOut();
      await fake.signIn(SocialProvider.apple);
      await fake.revokeApple('c');
      await fake.signOut();

      expect(fake.callLog, [
        'signIn:google.com',
        'signOut',
        'signIn:apple.com',
        'revokeApple',
        'signOut',
      ]);
    });

    test('shares a call log with other fakes', () async {
      final shared = <String>[];
      final other = FakeSocialAuthService(callLog: shared);
      shared.add('logout request');
      await other.signOut();

      expect(shared, ['logout request', 'signOut']);
      expect(other.callLog, same(shared));
    });

    test('holds signIn at the gate until it opens', () async {
      final gate = Completer<void>();
      fake
        ..gate = gate.future
        ..queueCancelled();

      var done = false;
      final pending = fake.signIn(SocialProvider.google).then((r) {
        done = true;
        return r;
      });
      await pumpEventQueue();

      expect(done, isFalse);
      expect(fake.signInCalls, [SocialProvider.google]);

      gate.complete();
      expect(await pending, const SocialCancelled());
    });
  });
}
