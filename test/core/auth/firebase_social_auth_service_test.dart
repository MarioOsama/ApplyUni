import 'package:apply_uni_app/core/auth/firebase_social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';

class _MockGoogle extends Mock implements GoogleSignInAdapter {}

class _MockFirebase extends Mock implements FirebaseAuthAdapter {}

class _CapturingOutput extends LogOutput {
  final List<OutputEvent> events = [];

  String get text => events.expand((event) => event.lines).join('\n');

  @override
  void output(OutputEvent event) => events.add(event);
}

void main() {
  late _MockGoogle google;
  late _MockFirebase firebase;
  late _CapturingOutput output;
  late FirebaseSocialAuthService service;

  FirebaseSocialAuthService build({TargetPlatform? platform}) =>
      FirebaseSocialAuthService(
        logger: AppLogger(redactor: const Redactor(), output: output),
        google: google,
        firebase: firebase,
        platform: platform ?? TargetPlatform.android,
      );

  const googleUser = FirebaseSignInResult(
    idToken: 'firebase-id-token',
    displayName: 'Sara Abdel Rahman',
    email: 'sara@example.com',
  );

  setUp(() {
    google = _MockGoogle();
    firebase = _MockFirebase();
    output = _CapturingOutput();
    service = build();
    when(() => google.initialize()).thenAnswer((_) async {});
    when(() => google.authenticate()).thenAnswer((_) async => 'google-token');
    when(() => google.signOut()).thenAnswer((_) async {});
    when(
      () => firebase.signInWithGoogle(any()),
    ).thenAnswer((_) async => googleUser);
    when(() => firebase.signOut()).thenAnswer((_) async {});
    when(() => firebase.revokeApple(any())).thenAnswer((_) async {});
    when(() => firebase.deleteCurrentUser()).thenAnswer((_) async {});
  });

  group('available', () {
    test('is Google only on Android', () {
      expect(build().available, [SocialProvider.google]);
    });

    test('is Google and Apple on iOS', () {
      expect(build(platform: TargetPlatform.iOS).available, [
        SocialProvider.google,
        SocialProvider.apple,
      ]);
    });

    test('uses the running platform when none is given', () {
      final real = FirebaseSocialAuthService(
        logger: AppLogger(redactor: const Redactor(), output: output),
        google: google,
        firebase: firebase,
      );

      // The test host reports android unless a test overrides it.
      expect(real.available, [SocialProvider.google]);
    });
  });

  group('Google', () {
    test('signs in, asks Firebase for a fresh token and splits the name at '
        'the first space', () async {
      final result = await service.signIn(SocialProvider.google);

      expect(
        result,
        const SocialSignedIn(
          provider: SocialProvider.google,
          idToken: 'firebase-id-token',
          hints: ProviderHints(
            firstName: 'Sara',
            lastName: 'Abdel Rahman',
            email: 'sara@example.com',
          ),
        ),
      );
      verifyInOrder([
        () => google.initialize(),
        () => google.authenticate(),
        () => firebase.signInWithGoogle('google-token'),
      ]);
    });

    test('initialises the plugin once per run', () async {
      await service.signIn(SocialProvider.google);
      await service.signIn(SocialProvider.google);

      verify(() => google.initialize()).called(1);
      verify(() => google.authenticate()).called(2);
    });

    test('initialises once even when two sign-ins start together', () async {
      await Future.wait([
        service.signIn(SocialProvider.google),
        service.signIn(SocialProvider.google),
      ]);

      verify(() => google.initialize()).called(1);
    });

    test('retries the initialisation after it failed', () async {
      when(() => google.initialize()).thenAnswer((_) async {
        throw const SocialProviderException(
          SocialErrorSource.google,
          'providerConfigurationError',
        );
      });
      expect(
        await service.signIn(SocialProvider.google),
        const SocialFailed(SocialFailureReason.unavailable),
      );

      when(() => google.initialize()).thenAnswer((_) async {});
      expect(
        await service.signIn(SocialProvider.google),
        isA<SocialSignedIn>(),
      );
      verify(() => google.initialize()).called(2);
    });

    test('a name with no space is a first name only', () async {
      when(() => firebase.signInWithGoogle(any())).thenAnswer(
        (_) async => const FirebaseSignInResult(
          idToken: 't',
          displayName: '  Sara ',
          email: 'sara@example.com',
        ),
      );

      final result = await service.signIn(SocialProvider.google);

      final hints = (result as SocialSignedIn).hints;
      expect(hints.firstName, 'Sara');
      expect(hints.lastName, isNull);
    });

    test('a missing or blank name and email give empty hints', () async {
      when(() => firebase.signInWithGoogle(any())).thenAnswer(
        (_) async => const FirebaseSignInResult(
          idToken: 't',
          displayName: '   ',
          email: '',
        ),
      );

      final result = await service.signIn(SocialProvider.google);

      expect((result as SocialSignedIn).hints, const ProviderHints());
    });

    test('has no Apple code', () async {
      final result = await service.signIn(SocialProvider.google);

      expect((result as SocialSignedIn).appleAuthorizationCode, isNull);
    });

    test('no ID token from Google is an unknown failure', () async {
      when(() => google.authenticate()).thenAnswer((_) async => null);

      expect(
        await service.signIn(SocialProvider.google),
        const SocialFailed(SocialFailureReason.unknown),
      );
      verifyNever(() => firebase.signInWithGoogle(any()));
    });

    test('no ID token from Firebase is an unknown failure', () async {
      when(() => firebase.signInWithGoogle(any())).thenAnswer(
        (_) async => const FirebaseSignInResult(idToken: null),
      );

      expect(
        await service.signIn(SocialProvider.google),
        const SocialFailed(SocialFailureReason.unknown),
      );
    });
  });

  group('Apple', () {
    setUp(() {
      service = build(platform: TargetPlatform.iOS);
      when(() => firebase.signInWithApple()).thenAnswer(
        (_) async => const FirebaseSignInResult(
          idToken: 'firebase-apple-token',
          displayName: 'Omar Said',
          email: 'relay@privaterelay.appleid.com',
          authorizationCode: 'apple-code',
        ),
      );
    });

    test('returns the token, the hints and the authorization code', () async {
      final result = await service.signIn(SocialProvider.apple);

      expect(
        result,
        const SocialSignedIn(
          provider: SocialProvider.apple,
          idToken: 'firebase-apple-token',
          hints: ProviderHints(
            firstName: 'Omar',
            lastName: 'Said',
            email: 'relay@privaterelay.appleid.com',
          ),
          appleAuthorizationCode: 'apple-code',
        ),
      );
      verifyNever(() => google.initialize());
    });

    test('is unavailable on Android, without touching the plugin', () async {
      service = build();

      expect(
        await service.signIn(SocialProvider.apple),
        const SocialFailed(SocialFailureReason.unavailable),
      );
      verifyNever(() => firebase.signInWithApple());
    });
  });

  group('error mapping', () {
    Future<SocialSignInResult> failGoogleWith(String code) {
      when(() => google.authenticate()).thenAnswer((_) async {
        throw SocialProviderException(SocialErrorSource.google, code);
      });
      return service.signIn(SocialProvider.google);
    }

    Future<SocialSignInResult> failFirebaseWith(
      String code, {
      SocialProvider provider = SocialProvider.google,
    }) {
      final failure = SocialProviderException(SocialErrorSource.firebase, code);
      when(() => firebase.signInWithGoogle(any())).thenAnswer((_) async {
        throw failure;
      });
      when(() => firebase.signInWithApple()).thenAnswer((_) async {
        throw failure;
      });
      if (provider == SocialProvider.apple) {
        service = build(platform: TargetPlatform.iOS);
      }
      return service.signIn(provider);
    }

    test('Google cancel is a cancel', () async {
      expect(await failGoogleWith('canceled'), const SocialCancelled());
    });

    test('Apple cancel is a cancel', () async {
      expect(
        await failFirebaseWith('canceled', provider: SocialProvider.apple),
        const SocialCancelled(),
      );
    });

    test('a closed web sheet is a cancel', () async {
      expect(
        await failFirebaseWith('web-context-canceled'),
        const SocialCancelled(),
      );
    });

    test('a cancel is not logged above debug', () async {
      await failGoogleWith('canceled');

      expect(
        output.events.map((e) => e.level),
        everyElement(Level.debug),
      );
    });

    test('network-request-failed is network', () async {
      expect(
        await failFirebaseWith('network-request-failed'),
        const SocialFailed(SocialFailureReason.network),
      );
    });

    test(
      'account-exists-with-different-credential is otherAccountExists',
      () async {
        expect(
          await failFirebaseWith('account-exists-with-different-credential'),
          const SocialFailed(SocialFailureReason.otherAccountExists),
        );
      },
    );

    test('Google without Play services is unavailable', () async {
      expect(
        await failGoogleWith('providerConfigurationError'),
        const SocialFailed(SocialFailureReason.unavailable),
      );
      expect(
        await failGoogleWith('clientConfigurationError'),
        const SocialFailed(SocialFailureReason.unavailable),
      );
      expect(
        await failGoogleWith('uiUnavailable'),
        const SocialFailed(SocialFailureReason.unavailable),
      );
    });

    test('a provider that is not set up in Firebase is unavailable', () async {
      expect(
        await failFirebaseWith('operation-not-allowed'),
        const SocialFailed(SocialFailureReason.unavailable),
      );
    });

    test('any other code is unknown', () async {
      expect(
        await failGoogleWith('interrupted'),
        const SocialFailed(SocialFailureReason.unknown),
      );
      expect(
        await failFirebaseWith('invalid-credential'),
        const SocialFailed(SocialFailureReason.unknown),
      );
    });

    test('an error that is not a provider error is unknown and never '
        'thrown', () async {
      when(() => google.authenticate()).thenThrow(StateError('boom'));

      expect(
        await service.signIn(SocialProvider.google),
        const SocialFailed(SocialFailureReason.unknown),
      );
    });
  });

  group('privacy', () {
    test('a failure logs the code at warning, and nothing else', () async {
      when(() => firebase.signInWithGoogle(any())).thenAnswer((_) async {
        throw const SocialProviderException(
          SocialErrorSource.firebase,
          'account-exists-with-different-credential',
        );
      });

      await service.signIn(SocialProvider.google);

      expect(output.events.map((e) => e.level), [Level.warning]);
      expect(output.text, contains('account-exists-with-different-credential'));
      expect(output.text, contains('google.com'));
    });

    test('an unexpected error logs its type, never its text', () async {
      when(() => google.authenticate()).thenThrow(
        StateError('sara@example.com eyJhbGciOi.eyJzdWIi.c2ln secret-text'),
      );

      await service.signIn(SocialProvider.google);

      expect(output.text, contains('StateError'));
      expect(output.text, isNot(contains('sara@example.com')));
      expect(output.text, isNot(contains('secret-text')));
      expect(output.text, isNot(contains('eyJ')));
    });

    test('the token, the name and the email never reach the log', () async {
      await service.signIn(SocialProvider.google);
      when(() => firebase.signInWithGoogle(any())).thenAnswer((_) async {
        throw const SocialProviderException(
          SocialErrorSource.firebase,
          'invalid-credential',
        );
      });
      await service.signIn(SocialProvider.google);
      await service.signOut();
      await service.revokeApple('apple-code');

      for (final secret in [
        'firebase-id-token',
        'google-token',
        'Sara',
        'sara@example.com',
        'apple-code',
      ]) {
        expect(output.text, isNot(contains(secret)));
      }
    });
  });

  group('revokeApple', () {
    test('returns true when Firebase withdrew the authorization', () async {
      expect(await service.revokeApple('apple-code'), isTrue);

      verify(() => firebase.revokeApple('apple-code')).called(1);
    });

    test(
      'swallows a provider error, logs its code and returns false',
      () async {
        when(() => firebase.revokeApple(any())).thenAnswer((_) async {
          throw const SocialProviderException(
            SocialErrorSource.firebase,
            'invalid-credential',
          );
        });

        expect(await service.revokeApple('apple-code'), isFalse);
        expect(output.text, contains('invalid-credential'));
        expect(output.events.map((e) => e.level), [Level.warning]);
      },
    );

    test('swallows any other error', () async {
      when(() => firebase.revokeApple(any())).thenThrow(StateError('x'));

      expect(await service.revokeApple('apple-code'), isFalse);
      expect(output.text, contains('StateError'));
    });
  });

  group('deleteSignedInUser', () {
    test('returns true when Firebase deleted the user', () async {
      expect(await service.deleteSignedInUser(), isTrue);

      verify(() => firebase.deleteCurrentUser()).called(1);
      expect(output.events, isEmpty);
    });

    test('returns false and logs only the code when Firebase asks for a recent '
        'sign-in', () async {
      when(() => firebase.deleteCurrentUser()).thenAnswer((_) async {
        throw const SocialProviderException(
          SocialErrorSource.firebase,
          'requires-recent-login',
        );
      });

      expect(await service.deleteSignedInUser(), isFalse);
      expect(output.text, contains('requires-recent-login'));
      expect(output.events.map((e) => e.level), [Level.warning]);
    });

    test('returns false when nobody is signed in', () async {
      when(() => firebase.deleteCurrentUser()).thenAnswer((_) async {
        throw const SocialProviderException(
          SocialErrorSource.firebase,
          'no-current-user',
        );
      });

      expect(await service.deleteSignedInUser(), isFalse);
      expect(output.text, contains('no-current-user'));
    });

    test('swallows any other error and logs only its type', () async {
      when(
        () => firebase.deleteCurrentUser(),
      ).thenThrow(StateError('sara@example.com'));

      expect(await service.deleteSignedInUser(), isFalse);
      expect(output.text, contains('StateError'));
      expect(output.text, isNot(contains('sara@example.com')));
    });
  });

  group('signOut', () {
    test('signs out of Firebase and Google', () async {
      await service.signOut();

      verify(() => firebase.signOut()).called(1);
      verify(() => google.signOut()).called(1);
      expect(output.events, isEmpty);
    });

    test('swallows a Firebase error and still signs out of Google', () async {
      when(() => firebase.signOut()).thenAnswer((_) async {
        throw const SocialProviderException(
          SocialErrorSource.firebase,
          'network-request-failed',
        );
      });

      await service.signOut();

      verify(() => google.signOut()).called(1);
      expect(output.text, contains('network-request-failed'));
    });

    test('swallows a Google error', () async {
      when(() => google.signOut()).thenThrow(StateError('x'));

      await service.signOut();

      verify(() => firebase.signOut()).called(1);
      expect(output.text, contains('StateError'));
    });

    test('does not need the Google plugin to be initialised', () async {
      await service.signOut();

      verifyNever(() => google.initialize());
    });
  });

  group('SocialProviderException', () {
    test('prints its source and code', () {
      expect(
        const SocialProviderException(
          SocialErrorSource.google,
          'canceled',
        ).toString(),
        'SocialProviderException(google, canceled)',
      );
    });
  });

  group('FirebaseSignInResult', () {
    test('toString hides its content', () {
      expect(
        const FirebaseSignInResult(idToken: 'secret').toString(),
        isNot(contains('secret')),
      );
    });
  });
}
