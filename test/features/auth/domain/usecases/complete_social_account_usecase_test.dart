import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/complete_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_pending_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_social_link_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_social_auth_service.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

class _MockSocialAuthRepository extends Mock implements SocialAuthRepository {}

const _token = 'sentinel.id-token.sig';

PendingSocialSignIn _pending({
  ProviderHints hints = const ProviderHints(
    firstName: 'Layla',
    lastName: 'Al-Sayed',
    email: 'Layla@Gmail.com',
  ),
  PendingSocialOutcome outcome = const PendingNeedsAccount(),
}) => PendingSocialSignIn(
  provider: SocialProvider.apple,
  idToken: _token,
  outcome: outcome,
  hints: hints,
  returnTo: '/apply',
  appleAuthorizationCode: 'code',
);

void main() {
  late List<String> calls;
  late FakeSocialAuthService service;
  late _MockSocialAuthRepository repository;
  late MockAuthPreferencesRepository preferences;
  late SocialSignInSession pending;
  late CompleteSocialAccountUseCase useCase;

  When<Future<Either<Failure, CompleteAccountOutcome>>> stubComplete() => when(
    () => repository.completeAccount(
      provider: any(named: 'provider'),
      idToken: any(named: 'idToken'),
      firstName: any(named: 'firstName'),
      lastName: any(named: 'lastName'),
      email: any(named: 'email'),
      phoneE164: any(named: 'phoneE164'),
    ),
  );

  void answerWith(CompleteAccountOutcome outcome) =>
      stubComplete().thenAnswer((_) async => Right(outcome));

  setUp(() {
    calls = [];
    service = FakeSocialAuthService(callLog: calls);
    repository = _MockSocialAuthRepository();
    preferences = MockAuthPreferencesRepository();
    pending = SocialSignInSession()..set(_pending());
    when(() => preferences.leaveGuestMode()).thenAnswer((_) async {
      calls.add('leaveGuestMode');
    });
    answerWith(AccountCompleted(sampleSession));
    useCase = CompleteSocialAccountUseCase(
      repository,
      preferences,
      pending,
      service,
    );
  });

  setUpAll(() => registerFallbackValue(SocialProvider.google));

  const params = CompleteSocialAccountParams(
    firstName: 'Layla',
    lastName: 'Al-Sayed',
    phoneE164: '+201001234567',
  );

  Future<Either<Failure, CompleteAccountOutcome>> run([
    CompleteSocialAccountParams p = params,
  ]) => useCase(p);

  void verifySent({String email = 'Layla@Gmail.com'}) => verify(
    () => repository.completeAccount(
      provider: SocialProvider.apple,
      idToken: _token,
      firstName: 'Layla',
      lastName: 'Al-Sayed',
      email: email,
      phoneE164: '+201001234567',
    ),
  ).called(1);

  group('created', () {
    test('sends the pending token and the provider email, leaves guest '
        'mode, clears the pending sign-in and signs out of the '
        'provider', () async {
      final result = await run();

      expect(result.getRight().toNullable(), AccountCompleted(sampleSession));
      verifySent();
      expect(calls, ['leaveGuestMode', 'signOut']);
      expect(pending.peek(), isNull);
    });
  });

  group('the email', () {
    test('the provider one wins over a typed one', () async {
      await run(
        const CompleteSocialAccountParams(
          firstName: 'Layla',
          lastName: 'Al-Sayed',
          phoneE164: '+201001234567',
          email: 'typed@example.com',
        ),
      );

      verifySent();
    });

    test('with none from the provider, the typed one is sent', () async {
      pending.set(_pending(hints: const ProviderHints(firstName: 'Layla')));

      await run(
        const CompleteSocialAccountParams(
          firstName: 'Layla',
          lastName: 'Al-Sayed',
          phoneE164: '+201001234567',
          email: ' typed@example.com ',
        ),
      );

      verifySent(email: 'typed@example.com');
    });

    test('with none at all, nothing is sent', () async {
      pending.set(_pending(hints: const ProviderHints()));

      final result = await run();

      expect(result.getLeft().toNullable(), const Failure.unknown());
      verifyNever(
        () => repository.completeAccount(
          provider: any(named: 'provider'),
          idToken: any(named: 'idToken'),
          firstName: any(named: 'firstName'),
          lastName: any(named: 'lastName'),
          email: any(named: 'email'),
          phoneE164: any(named: 'phoneE164'),
        ),
      );
    });
  });

  group('nothing to complete', () {
    test('no pending sign-in: unknown failure, nothing sent', () async {
      pending.clear();

      final result = await run();

      expect(result.getLeft().toNullable(), const Failure.unknown());
      expect(calls, isEmpty);
    });

    test('a link pending sign-in is not an account to complete', () async {
      pending.set(_pending(outcome: const PendingNeedsLink('a@b.c')));

      final result = await run();

      expect(result.getLeft().toNullable(), const Failure.unknown());
    });
  });

  group('refusals leave the pending sign-in', () {
    for (final outcome in const <CompleteAccountOutcome>[
      CompletePhoneTaken(),
      CompleteRefused(),
      CompleteAlreadyRegistered(),
    ]) {
      test('$outcome: kept, no sign-out, still signed out', () async {
        answerWith(outcome);

        final result = await run();

        expect(result.getRight().toNullable(), outcome);
        expect(pending.peek(), _pending());
        expect(calls, isEmpty);
      });
    }

    test('a failure leaves it too', () async {
      stubComplete().thenAnswer((_) async => const Left(Failure.network()));

      final result = await run();

      expect(result.getLeft().toNullable(), const Failure.network());
      expect(pending.peek(), _pending());
      expect(calls, isEmpty);
    });
  });

  group('email taken', () {
    test('turns the pending sign-in into a link one, keeping the token '
        'and the email that was sent, without signing out', () async {
      answerWith(const CompleteEmailTaken());

      final result = await run();

      expect(result.getRight().toNullable(), isA<CompleteEmailTaken>());
      final kept = pending.peek()!;
      expect(kept.outcome, const PendingNeedsLink('layla@gmail.com'));
      expect(kept.idToken, _token);
      expect(kept.provider, SocialProvider.apple);
      expect(kept.returnTo, '/apply');
      expect(kept.appleAuthorizationCode, 'code');
      expect(calls, isEmpty);
    });
  });

  test('params hide their values', () {
    expect(params.toString(), isNot(contains('Layla')));
    expect(params.toString(), isNot(contains('+2010')));
  });

  group('the small use cases', () {
    test('GetPendingSocialSignIn reads without clearing', () {
      final get = GetPendingSocialSignInUseCase(pending);

      expect(get(), _pending());
      expect(pending.peek(), isNotNull);
    });

    test('DiscardSocialSignIn clears the pending sign-in and signs '
        'out', () async {
      await DiscardSocialSignInUseCase(pending, service)();

      expect(pending.peek(), isNull);
      expect(calls, ['signOut']);
    });

    test('StartSocialLink replaces the pending sign-in by a link one, '
        'keeping the token', () {
      final start = StartSocialLinkUseCase(pending);

      expect(start(' Other@Example.com '), isTrue);

      final kept = pending.peek()!;
      expect(kept.outcome, const PendingNeedsLink('other@example.com'));
      expect(kept.idToken, _token);
      expect(kept.hints, _pending().hints);
    });

    test('StartSocialLink with nothing pending changes nothing', () {
      pending.clear();

      expect(StartSocialLinkUseCase(pending)('a@b.c'), isFalse);
      expect(pending.peek(), isNull);
    });
  });
}
