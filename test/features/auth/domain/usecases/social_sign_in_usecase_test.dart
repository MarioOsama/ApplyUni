import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_social_auth_service.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

class _MockSocialAuthRepository extends Mock implements SocialAuthRepository {}

const _token = 'sentinel.id-token.sig';
const _providerHints = ProviderHints(
  firstName: 'Provider',
  lastName: 'Name',
  email: 'provider@example.com',
);

void main() {
  late List<String> calls;
  late FakeSocialAuthService service;
  late _MockSocialAuthRepository repository;
  late MockAuthPreferencesRepository preferences;
  late SocialSignInSession pending;
  late SocialSignInUseCase useCase;

  setUp(() {
    calls = [];
    service = FakeSocialAuthService(callLog: calls);
    repository = _MockSocialAuthRepository();
    preferences = MockAuthPreferencesRepository();
    pending = SocialSignInSession();
    when(() => preferences.leaveGuestMode()).thenAnswer((_) async {
      calls.add('leaveGuestMode');
    });
    when(() => repository.socialLogin(any(), any())).thenAnswer((_) async {
      calls.add('socialLogin');
      return Right(SocialLoginSignedIn(sampleSession));
    });
    useCase = SocialSignInUseCase(service, repository, preferences, pending);
  });

  setUpAll(() => registerFallbackValue(SocialProvider.google));

  Future<ProviderSignInResult> run({
    SocialProvider provider = SocialProvider.google,
    String? returnTo,
  }) => useCase(SocialSignInParams(provider: provider, returnTo: returnTo));

  void answerWith(SocialLoginOutcome outcome) =>
      when(() => repository.socialLogin(any(), any())).thenAnswer((_) async {
        calls.add('socialLogin');
        return Right(outcome);
      });

  test('exposes what the phone offers', () {
    service.available = const [SocialProvider.google];

    expect(useCase.available, const [SocialProvider.google]);
  });

  group('signed in', () {
    test('sends the token, leaves guest mode, then signs out of the '
        'provider', () async {
      service.queueSignedIn(idToken: _token);

      final result = await run();

      expect(result, ProviderSignedIn(sampleSession));
      verify(
        () => repository.socialLogin(SocialProvider.google, _token),
      ).called(1);
      expect(calls, [
        'signIn:google.com',
        'socialLogin',
        'leaveGuestMode',
        'signOut',
      ]);
      expect(pending.peek(), isNull);
    });

    test('Apple is sent as Apple', () async {
      service.queueSignedIn(provider: SocialProvider.apple, idToken: _token);

      await run(provider: SocialProvider.apple);

      verify(
        () => repository.socialLogin(SocialProvider.apple, _token),
      ).called(1);
    });
  });

  group('another account', () {
    test('signs out of the provider before opening its sheet', () async {
      service.queueSignedIn(idToken: _token);

      await useCase(
        const SocialSignInParams(
          provider: SocialProvider.google,
          chooseAnother: true,
        ),
      );

      expect(calls.take(2), ['signOut', 'signIn:google.com']);
    });

    test('by default it does not sign out first', () async {
      service.queueSignedIn(idToken: _token);

      await run();

      expect(calls.first, 'signIn:google.com');
    });
  });

  group('cancelled', () {
    test('sends nothing, and signs out of the provider', () async {
      service.queueCancelled();

      final result = await run();

      expect(result, const ProviderCancelled());
      verifyNever(() => repository.socialLogin(any(), any()));
      verifyNever(() => preferences.leaveGuestMode());
      expect(calls, ['signIn:google.com', 'signOut']);
      expect(pending.peek(), isNull);
    });
  });

  group('the provider failed', () {
    final cases = {
      SocialFailureReason.network: SocialSignInFailure.network,
      SocialFailureReason.otherAccountExists:
          SocialSignInFailure.otherAccountExists,
      SocialFailureReason.unavailable: SocialSignInFailure.unavailable,
      SocialFailureReason.unknown: SocialSignInFailure.unknown,
    };
    for (final MapEntry(key: reason, value: failure) in cases.entries) {
      test('${reason.name}: no request, signs out, ${failure.name}', () async {
        service.queueFailed(reason);

        final result = await run();

        expect(result, ProviderFailed(failure));
        verifyNever(() => repository.socialLogin(any(), any()));
        expect(calls, ['signIn:google.com', 'signOut']);
        expect(pending.peek(), isNull);
      });
    }
  });

  group('the server needs more', () {
    test('needs an account: keeps the pending sign-in, merges the hints and '
        'does not sign out', () async {
      service.queueSignedIn(
        provider: SocialProvider.apple,
        idToken: _token,
        hints: const ProviderHints(
          firstName: 'Provider',
          lastName: 'Name',
          email: 'provider@example.com',
        ),
        appleAuthorizationCode: 'apple-code',
      );
      answerWith(
        const SocialLoginNeedsAccount(
          ProviderHints(firstName: 'Server', email: 'server@example.com'),
        ),
      );

      final result = await run(
        provider: SocialProvider.apple,
        returnTo: '/applications/42',
      );

      expect(result, const ProviderNeedsAccount());
      expect(service.signOutCalls, 0);
      verifyNever(() => preferences.leaveGuestMode());
      expect(
        pending.peek(),
        const PendingSocialSignIn(
          provider: SocialProvider.apple,
          idToken: _token,
          outcome: PendingNeedsAccount(),
          // The server's values win; the provider fills what it left out.
          hints: ProviderHints(
            firstName: 'Server',
            lastName: 'Name',
            email: 'server@example.com',
          ),
          returnTo: '/applications/42',
          appleAuthorizationCode: 'apple-code',
        ),
      );
    });

    test('needs an account: empty server hints fall back to the provider '
        'ones', () async {
      service.queueSignedIn(idToken: _token, hints: _providerHints);
      answerWith(const SocialLoginNeedsAccount(ProviderHints(firstName: ' ')));

      await run();

      expect(pending.peek()?.hints, _providerHints);
    });

    test('needs a link: keeps the pending sign-in with the account email and '
        'does not sign out', () async {
      service.queueSignedIn(idToken: _token, hints: _providerHints);
      answerWith(const SocialLoginNeedsLink('account@example.com'));

      final result = await run(returnTo: '/saved');

      expect(result, const ProviderNeedsLink());
      expect(service.signOutCalls, 0);
      expect(
        pending.peek(),
        const PendingSocialSignIn(
          provider: SocialProvider.google,
          idToken: _token,
          outcome: PendingNeedsLink('account@example.com'),
          hints: _providerHints,
          returnTo: '/saved',
        ),
      );
    });

    test('a pending sign-in left from before is replaced', () async {
      pending.set(
        const PendingSocialSignIn(
          provider: SocialProvider.apple,
          idToken: 'old',
          outcome: PendingNeedsAccount(),
        ),
      );
      service.queueSignedIn(idToken: _token);
      answerWith(const SocialLoginNeedsLink('a@b.c'));

      await run();

      expect(pending.peek()?.idToken, _token);
    });
  });

  group('refused', () {
    test('refused: signs out and fails', () async {
      service.queueSignedIn(idToken: _token);
      answerWith(const SocialLoginRefused());

      final result = await run();

      expect(result, const ProviderFailed(SocialSignInFailure.refused));
      expect(calls, ['signIn:google.com', 'socialLogin', 'signOut']);
      verifyNever(() => preferences.leaveGuestMode());
      expect(pending.peek(), isNull);
    });

    test('students only: signs out and fails', () async {
      service.queueSignedIn(idToken: _token);
      answerWith(const SocialLoginStudentsOnly());

      final result = await run();

      expect(result, const ProviderFailed(SocialSignInFailure.studentsOnly));
      expect(calls, ['signIn:google.com', 'socialLogin', 'signOut']);
    });
  });

  group('the request failed', () {
    final cases = <Failure, SocialSignInFailure>{
      const Failure.network(): SocialSignInFailure.network,
      const Failure.timeout(): SocialSignInFailure.timeout,
      const Failure.server(statusCode: 500): SocialSignInFailure.server,
      const Failure.validation(fieldErrors: {}): SocialSignInFailure.server,
      const Failure.unauthorized(): SocialSignInFailure.server,
      const Failure.cache(): SocialSignInFailure.unknown,
      const Failure.unknown(): SocialSignInFailure.unknown,
    };
    for (final MapEntry(key: failure, value: expected) in cases.entries) {
      test(
        '${failure.runtimeType} signs out and is ${expected.name}',
        () async {
          service.queueSignedIn(idToken: _token);
          when(
            () => repository.socialLogin(any(), any()),
          ).thenAnswer((_) async => Left(failure));

          final result = await run();

          expect(result, ProviderFailed(expected));
          expect(service.signOutCalls, 1);
          verifyNever(() => preferences.leaveGuestMode());
          expect(pending.peek(), isNull);
        },
      );
    }
  });
}
