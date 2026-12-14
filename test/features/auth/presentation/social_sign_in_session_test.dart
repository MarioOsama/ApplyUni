import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLogger extends Mock implements AppLogger {}

const _token = 'eyJ.sentinel-token.sig';
const _email = 'sentinel.student@example.com';
const _first = 'SentinelFirst';
const _last = 'SentinelLast';
const _code = 'sentinel-apple-code';

const _pending = PendingSocialSignIn(
  provider: SocialProvider.apple,
  idToken: _token,
  outcome: PendingNeedsLink(_email),
  hints: ProviderHints(firstName: _first, lastName: _last, email: _email),
  returnTo: '/applications/42',
  appleAuthorizationCode: _code,
);

void main() {
  late SocialSignInSession session;

  setUp(() => session = SocialSignInSession());

  group('SocialSignInSession', () {
    test('starts empty', () {
      expect(session.peek(), isNull);
      expect(session.take(), isNull);
    });

    test('set then peek returns the value and leaves it in place', () {
      session.set(_pending);

      expect(session.peek(), _pending);
      expect(session.peek(), _pending);
    });

    test('set replaces an earlier pending sign-in', () {
      session
        ..set(_pending)
        ..set(
          const PendingSocialSignIn(
            provider: SocialProvider.google,
            idToken: 'other',
            outcome: PendingNeedsAccount(),
          ),
        );

      expect(session.peek()?.provider, SocialProvider.google);
      expect(session.peek()?.outcome, const PendingNeedsAccount());
    });

    test('take returns the value and clears it', () {
      session.set(_pending);

      expect(session.take(), _pending);
      expect(session.peek(), isNull);
      expect(session.take(), isNull);
    });

    test('clear drops the value', () {
      session
        ..set(_pending)
        ..clear();

      expect(session.peek(), isNull);
    });

    test('keeps every field it was given', () {
      session.set(_pending);

      final held = session.peek()!; // Set on the line above.
      expect(held.provider, SocialProvider.apple);
      expect(held.idToken, _token);
      expect(held.outcome, const PendingNeedsLink(_email));
      expect(held.hints.email, _email);
      expect(held.returnTo, '/applications/42');
      expect(held.appleAuthorizationCode, _code);
    });

    test('toString of the holder, the value and the outcomes hide the token, '
        'the hints, the email, the name and the code', () {
      session.set(_pending);

      final text = [
        session.toString(),
        _pending.toString(),
        _pending.outcome.toString(),
        _pending.hints.toString(),
        const PendingNeedsAccount().toString(),
        '$session $_pending',
      ].join(' ');

      for (final secret in [_token, _email, _first, _last, _code]) {
        expect(text, isNot(contains(secret)));
      }
      expect(text, isNot(contains('/applications/42')));
    });
  });

  group('as a UserDataScope', () {
    test('a signed-out clean empties it', () async {
      final cleaner = UserDataCleaner(logger: _MockLogger())..register(session);
      session.set(_pending);

      await cleaner.signedOut();

      expect(session.peek(), isNull);
    });

    test('a session-expiry clean empties it', () async {
      final cleaner = UserDataCleaner(logger: _MockLogger())..register(session);
      session.set(_pending);

      await cleaner.sessionExpired();

      expect(session.peek(), isNull);
    });

    test('onSignedOut and onSessionExpired called directly empty it', () async {
      session.set(_pending);
      await session.onSignedOut();
      expect(session.peek(), isNull);

      session.set(_pending);
      await session.onSessionExpired();
      expect(session.peek(), isNull);
    });
  });
}
