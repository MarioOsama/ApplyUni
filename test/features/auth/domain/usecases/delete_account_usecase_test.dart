import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_social_auth_service.dart';
import '../../../../helpers/mocks.dart';

final _now = DateTime.utc(2026, 12, 10, 12);

/// Deleting the account (spec 009 T053, FR-026 to FR-030): the proof, the
/// fresh provider token, the provider sign-out and the change-password
/// count.
void main() {
  late List<String> calls;
  late FakeSocialAuthService service;
  late MockAuthRepository repository;
  late MockAuthPreferencesRepository preferences;
  late DeleteAccountUseCase useCase;
  late List<DeleteAccountProof> sent;

  When<Future<Either<Failure, DeleteAccountOutcome>>> stubDelete() =>
      when(() => repository.deleteAccount(any()));

  void answerWith(DeleteAccountOutcome outcome) =>
      stubDelete().thenAnswer((i) async {
        sent.add(i.positionalArguments.single as DeleteAccountProof);
        calls.add('deleteAccount');
        return Right(outcome);
      });

  setUpAll(() {
    registerFallbackValue(const DeleteWithPassword('x'));
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    calls = [];
    sent = [];
    service = FakeSocialAuthService(callLog: calls);
    repository = MockAuthRepository();
    preferences = MockAuthPreferencesRepository();
    when(preferences.clearChangeAttempts).thenAnswer((_) async {
      calls.add('clearChangeAttempts');
    });
    when(() => preferences.recordChangeFailure(any())).thenAnswer((_) async {
      calls.add('recordChangeFailure');
      return ChangePasswordAttempts.none;
    });
    answerWith(DeleteAccountOutcome.deleted);
    useCase = DeleteAccountUseCase(
      repository,
      preferences,
      service,
      now: () => _now,
    );
  });

  void verifyCountersUntouched() {
    verifyNever(preferences.clearChangeAttempts);
    verifyNever(() => preferences.recordChangeFailure(any()));
    verifyNever(() => preferences.recordFailure(any()));
    verifyNever(preferences.clearAttempts);
  }

  test('exposes the providers the phone offers', () {
    service.available = const [SocialProvider.google];

    expect(useCase.available, [SocialProvider.google]);
  });

  group('with a password', () {
    test('a deletion clears the change-password count, and never asks the '
        'provider', () async {
      final result = await useCase(const DeleteAccountParams.password('pw'));

      expect(
        result,
        const Right<Failure, DeleteAccountResult>(DeleteAccountDone()),
      );
      expect(sent, [const DeleteWithPassword('pw')]);
      expect(calls, ['deleteAccount', 'clearChangeAttempts']);
      verifyNever(() => preferences.recordFailure(any()));
    });

    test('a wrong password counts one change-password failure at the '
        'clock, and not a sign-in one', () async {
      answerWith(DeleteAccountOutcome.wrongPassword);

      final result = await useCase(const DeleteAccountParams.password('pw'));

      expect(
        result,
        const Right<Failure, DeleteAccountResult>(DeleteAccountWrongPassword()),
      );
      verify(() => preferences.recordChangeFailure(_now)).called(1);
      verifyNever(() => preferences.recordFailure(any()));
      verifyNever(preferences.clearChangeAttempts);
      expect(service.signOutCalls, 0, reason: 'no provider was asked');
    });

    test('a failure changes no count', () async {
      stubDelete().thenAnswer((_) async => const Left(Failure.network()));

      final result = await useCase(const DeleteAccountParams.password('pw'));

      expect(
        result,
        const Left<Failure, DeleteAccountResult>(Failure.network()),
      );
      verifyCountersUntouched();
      expect(service.signOutCalls, 0);
    });
  });

  group('with a provider (AD.5)', () {
    test("asks for a fresh token first, and sends it with Apple's code, "
        'once', () async {
      service.queueSignedIn(
        provider: SocialProvider.apple,
        idToken: 'fresh',
        appleAuthorizationCode: 'code',
      );

      final result = await useCase(
        const DeleteAccountParams.provider(SocialProvider.apple),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountResult>(DeleteAccountDone()),
      );
      expect(calls, [
        'signIn:apple.com',
        'deleteAccount',
        'clearChangeAttempts',
      ]);
      expect(sent, [
        const DeleteWithProvider(
          provider: SocialProvider.apple,
          idToken: 'fresh',
          appleCode: 'code',
        ),
      ]);
      expect(
        service.signOutCalls,
        0,
        reason: 'the repository signs out after a deletion',
      );
    });

    test('a closed sheet sends nothing and signs out', () async {
      service.queueCancelled();

      final result = await useCase(
        const DeleteAccountParams.provider(SocialProvider.google),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountResult>(DeleteAccountCancelled()),
      );
      verifyNever(() => repository.deleteAccount(any()));
      expect(calls, ['signIn:google.com', 'signOut']);
      verifyCountersUntouched();
    });

    for (final (reason, expected) in const [
      (SocialFailureReason.network, SocialSignInFailure.network),
      (
        SocialFailureReason.otherAccountExists,
        SocialSignInFailure.otherAccountExists,
      ),
      (SocialFailureReason.unavailable, SocialSignInFailure.unavailable),
      (SocialFailureReason.unknown, SocialSignInFailure.unknown),
    ]) {
      test(
        'a sheet that fails ($reason) sends nothing and signs out',
        () async {
          service.queueFailed(reason);

          final result = await useCase(
            const DeleteAccountParams.provider(SocialProvider.google),
          );

          expect(
            result,
            Right<Failure, DeleteAccountResult>(
              DeleteAccountProviderFailed(expected),
            ),
          );
          verifyNever(() => repository.deleteAccount(any()));
          expect(service.signOutCalls, 1);
        },
      );
    }

    test("a different account than the student's signs out of the "
        'provider and counts nothing (US4 5a)', () async {
      service.queueSignedIn();
      answerWith(DeleteAccountOutcome.wrongAccount);

      final result = await useCase(
        const DeleteAccountParams.provider(SocialProvider.google),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountResult>(DeleteAccountWrongAccount()),
      );
      expect(calls, ['signIn:google.com', 'deleteAccount', 'signOut']);
      verifyCountersUntouched();
    });

    test('a failure after the sheet signs out of the provider', () async {
      service.queueSignedIn();
      stubDelete().thenAnswer((_) async => const Left(Failure.timeout()));

      final result = await useCase(
        const DeleteAccountParams.provider(SocialProvider.google),
      );

      expect(result.isLeft(), isTrue);
      expect(service.signOutCalls, 1);
      verifyCountersUntouched();
    });
  });

  group('with a password and Apple (AD.5b)', () {
    test('Apple is asked after the password was typed and before the '
        'request, which carries the password and keeps the code', () async {
      service.queueSignedIn(
        provider: SocialProvider.apple,
        appleAuthorizationCode: 'code',
      );

      final result = await useCase(
        const DeleteAccountParams.passwordAndApple('pw'),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountResult>(DeleteAccountDone()),
      );
      expect(calls.take(2), ['signIn:apple.com', 'deleteAccount']);
      expect(sent, [
        const DeleteWithPasswordAndApple(password: 'pw', appleCode: 'code'),
      ]);
    });

    test('a wrong password counts a change-password failure and signs out '
        'of Firebase, dropping the code', () async {
      service.queueSignedIn(
        provider: SocialProvider.apple,
        appleAuthorizationCode: 'code',
      );
      answerWith(DeleteAccountOutcome.wrongPassword);

      final result = await useCase(
        const DeleteAccountParams.passwordAndApple('pw'),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountResult>(DeleteAccountWrongPassword()),
      );
      verify(() => preferences.recordChangeFailure(_now)).called(1);
      expect(service.signOutCalls, 1);
      expect(service.revokedCodes, isEmpty);
    });

    test('a closed Apple sheet sends nothing, so the password is not '
        'counted', () async {
      service.queueCancelled();

      final result = await useCase(
        const DeleteAccountParams.passwordAndApple('pw'),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountResult>(DeleteAccountCancelled()),
      );
      verifyNever(() => repository.deleteAccount(any()));
      verifyCountersUntouched();
    });
  });
}
