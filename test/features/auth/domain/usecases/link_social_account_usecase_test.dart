import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/link_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_social_auth_service.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

class _MockSocialAuthRepository extends Mock implements SocialAuthRepository {}

const _token = 'sentinel.id-token.sig';
final _now = DateTime.utc(2026, 12, 10, 12);

PendingSocialSignIn _pending({
  String email = 'layla@gmail.com',
  ProviderHints hints = const ProviderHints(email: 'Layla@Gmail.com'),
  PendingSocialOutcome? outcome,
}) => PendingSocialSignIn(
  provider: SocialProvider.apple,
  idToken: _token,
  outcome: outcome ?? PendingNeedsLink(email),
  hints: hints,
  returnTo: '/apply',
);

void main() {
  late List<String> calls;
  late FakeSocialAuthService service;
  late _MockSocialAuthRepository repository;
  late MockAuthPreferencesRepository preferences;
  late SocialSignInSession pending;
  late LinkSocialAccountUseCase useCase;

  When<Future<Either<Failure, LinkOutcome>>> stubLink() => when(
    () => repository.link(
      provider: any(named: 'provider'),
      idToken: any(named: 'idToken'),
      password: any(named: 'password'),
      email: any(named: 'email'),
    ),
  );

  void answerWith(LinkOutcome outcome) =>
      stubLink().thenAnswer((_) async => Right(outcome));

  setUpAll(() {
    registerFallbackValue(SocialProvider.google);
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    calls = [];
    service = FakeSocialAuthService(callLog: calls);
    repository = _MockSocialAuthRepository();
    preferences = MockAuthPreferencesRepository();
    pending = SocialSignInSession()..set(_pending());
    when(() => preferences.leaveGuestMode()).thenAnswer((_) async {
      calls.add('leaveGuestMode');
    });
    when(() => preferences.clearAttempts()).thenAnswer((_) async {
      calls.add('clearAttempts');
    });
    when(() => preferences.recordFailure(any())).thenAnswer((_) async {
      calls.add('recordFailure');
      return SignInAttempts.none;
    });
    answerWith(LinkSignedIn(sampleSession));
    useCase = LinkSocialAccountUseCase(
      repository,
      preferences,
      pending,
      service,
      now: () => _now,
    );
  });

  Future<Either<Failure, LinkOutcome>> run([String? email]) =>
      useCase(LinkSocialAccountParams(password: ' pass word ', email: email));

  void verifySent({String? email}) => verify(
    () => repository.link(
      provider: SocialProvider.apple,
      idToken: _token,
      password: ' pass word ',
      email: email,
    ),
  ).called(1);

  group('linked', () {
    test('sends the pending token and the password as typed, leaves guest '
        'mode, clears the count and the pending sign-in, and signs out of '
        'the provider', () async {
      final result = await run();

      expect(result.getRight().toNullable(), LinkSignedIn(sampleSession));
      verifySent();
      expect(calls, ['leaveGuestMode', 'clearAttempts', 'signOut']);
      expect(pending.peek(), isNull);
    });
  });

  group('wrong password', () {
    test('counts one failure at the clock and keeps the pending sign-in; '
        'the provider stays signed in', () async {
      answerWith(const LinkWrongPassword());

      final result = await run();

      expect(result.getRight().toNullable(), const LinkWrongPassword());
      verify(() => preferences.recordFailure(_now)).called(1);
      verifyNever(() => preferences.clearAttempts());
      expect(calls, ['recordFailure']);
      expect(pending.peek(), isNotNull);
    });
  });

  group('other outcomes change nothing', () {
    for (final outcome in <LinkOutcome>[
      const LinkLinkedElsewhere(),
      const LinkRefused(),
      const LinkAlreadyLinked(),
    ]) {
      test('${outcome.runtimeType}: no count, no sign-out, the pending '
          'sign-in is kept', () async {
        answerWith(outcome);

        final result = await run();

        expect(result.getRight().toNullable(), outcome);
        expect(calls, isEmpty);
        expect(pending.peek(), isNotNull);
      });
    }

    test('a failure is passed on and changes nothing', () async {
      stubLink().thenAnswer((_) async => const Left(Failure.network()));

      final result = await run();

      expect(result.getLeft().toNullable(), const Failure.network());
      expect(calls, isEmpty);
      expect(pending.peek(), isNotNull);
    });
  });

  group('the email sent', () {
    test("Link account sends none when the account is the token's own "
        '(compared ignoring case)', () async {
      await run();

      verifySent();
    });

    test("Link account sends the account's email when the provider shared "
        'none (the student typed it on Complete your account)', () async {
      pending.set(_pending(hints: const ProviderHints()));

      await run();

      verifySent(email: 'layla@gmail.com');
    });

    test("Link account sends the account's email when it differs from the "
        "provider's", () async {
      pending.set(_pending(email: 'layla@work.com'));

      await run();

      verifySent(email: 'layla@work.com');
    });

    test('Link your existing account sends the typed email, trimmed and '
        'lower-cased', () async {
      await run(' Layla@Work.COM ');

      verifySent(email: 'layla@work.com');
    });
  });

  group('without a pending sign-in that needs a link', () {
    test('none: an unknown failure and nothing is sent', () async {
      pending.clear();

      final result = await run();

      expect(result.getLeft().toNullable(), const Failure.unknown());
      verifyNever(
        () => repository.link(
          provider: any(named: 'provider'),
          idToken: any(named: 'idToken'),
          password: any(named: 'password'),
          email: any(named: 'email'),
        ),
      );
      expect(calls, isEmpty);
    });

    test("one that needs an account is not this flow's", () async {
      pending.set(_pending(outcome: const PendingNeedsAccount()));

      final result = await run();

      expect(result.getLeft().toNullable(), const Failure.unknown());
      expect(pending.peek(), isNotNull);
    });
  });

  test('the params hide the password and the email', () {
    const params = LinkSocialAccountParams(
      password: 'sentinel-password',
      email: 'sentinel@example.com',
    );

    expect(params.toString(), isNot(contains('sentinel')));
  });
}
