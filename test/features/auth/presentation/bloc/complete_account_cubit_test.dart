import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/complete_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/name_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../auth_samples.dart';
import '../../complete_account_test_setup.dart';
import '../../sign_up_test_setup.dart';

void main() {
  late FakeCompleteAccount fake;
  late CompleteAccountCubit cubit;

  setUp(() => fake = FakeCompleteAccount());

  tearDown(() => cubit.close());

  /// The cubit after `init`, with a valid number typed.
  Future<CompleteAccountCubit> ready({bool phone = true}) async {
    cubit = fake.cubit();
    await cubit.init();
    if (phone) cubit.phoneChanged('1001234567');
    return cubit;
  }

  CompleteSocialAccountParams sent() =>
      verify(() => fake.complete(captureAny())).captured.single
          as CompleteSocialAccountParams;

  group('init', () {
    test('Google: the names and the email come from the provider, the '
        'email is locked, the phone is empty on +20', () async {
      await ready(phone: false);

      final state = cubit.state;
      expect(state.provider, SocialProvider.google);
      expect(state.firstName.value, 'Layla');
      expect(state.lastName.value, 'Al-Sayed');
      expect(state.email.value, 'layla.alsayed@gmail.com');
      expect(state.emailLocked, isTrue);
      expect(state.phone.value.digits, isEmpty);
      expect(state.country.dialCode, '20');
      expect(state.catalog, sampleCatalog);
      expect(state.touched, isEmpty);
      expect(state.isFormValid, isFalse, reason: 'the phone is required');
    });

    test('Apple with no name: the names are empty and required, the relay '
        'email is locked as it is', () async {
      fake.session.set(
        pendingNeedsAccount(
          provider: SocialProvider.apple,
          hints: const ProviderHints(
            email: 'x7k2q9mt4p@privaterelay.appleid.com',
          ),
        ),
      );
      await ready();

      expect(cubit.state.provider, SocialProvider.apple);
      expect(cubit.state.firstName.value, isEmpty);
      expect(cubit.state.email.value, 'x7k2q9mt4p@privaterelay.appleid.com');
      expect(cubit.state.emailLocked, isTrue);
      expect(cubit.state.isFormValid, isFalse);
    });

    test('no email from the provider: the field is editable and required '
        '(FR-017)', () async {
      fake.session.set(
        pendingNeedsAccount(
          hints: const ProviderHints(firstName: 'Layla', lastName: 'S'),
        ),
      );
      await ready();

      expect(cubit.state.emailLocked, isFalse);
      expect(cubit.state.isFormValid, isFalse);

      cubit.emailChanged('Layla@Example.com');

      expect(cubit.state.email.value, 'Layla@Example.com');
      expect(cubit.state.isFormValid, isTrue);
    });

    test('a locked email can not be edited', () async {
      await ready();

      cubit.emailChanged('other@example.com');

      expect(cubit.state.email.value, 'layla.alsayed@gmail.com');
    });

    test('a country list that fails to load keeps +20', () async {
      when(() => fake.countries(any())).thenAnswer(
        (_) async => const Left(Failure.unknown()),
      );
      await ready();

      expect(cubit.state.catalog, isNull);
      expect(cubit.state.country.dialCode, '20');
    });
  });

  group('validation', () {
    test('a missing name or phone shows the field messages after a submit '
        'and sends nothing', () async {
      fake.session.set(
        pendingNeedsAccount(hints: const ProviderHints(email: 'a@b.co')),
      );
      await ready(phone: false);

      await cubit.submit();

      final state = cubit.state;
      expect(state.firstNameError, NameInputError.empty);
      expect(state.lastNameError, NameInputError.empty);
      expect(state.phoneError, PhoneInputError.empty);
      expect(state.emailError, isNull, reason: "a locked email isn't checked");
      expect(state.firstInvalidField, CompleteAccountField.firstName);
      verifyNever(() => fake.complete(any()));
    });

    test('messages wait until a field is left', () async {
      await ready(phone: false);
      cubit.phoneChanged('12');

      expect(cubit.state.phoneError, isNull);

      cubit.fieldLeft(CompleteAccountField.phone);

      expect(cubit.state.phoneError, PhoneInputError.invalid);
    });

    test('changing the country checks the number again', () async {
      await ready();
      final jordan = sampleCatalog.byIso('JO')!;

      cubit.selectCountry(jordan);

      expect(cubit.state.country, jordan);
      expect(cubit.state.phone.value.iso, 'JO');
    });
  });

  group('submit', () {
    test('creates the account: in progress, then created with the '
        'session', () async {
      await ready();

      await cubit.submit();

      expect(cubit.state.status, FormzSubmissionStatus.success);
      expect(cubit.state.exit, CompleteAccountExit.created);
      expect(cubit.state.session, sampleSession);
      final params = sent();
      expect(params.firstName, 'Layla');
      expect(params.lastName, 'Al-Sayed');
      expect(params.phoneE164, '+201001234567');
      expect(
        params.email,
        isNull,
        reason: 'the provider email is the pending one',
      );
    });

    test('an editable email is sent, lower-cased', () async {
      fake.session.set(
        pendingNeedsAccount(
          hints: const ProviderHints(firstName: 'L', lastName: 'S'),
        ),
      );
      await ready();
      cubit.emailChanged(' Layla@Example.COM ');

      await cubit.submit();

      expect(sent().email, 'layla@example.com');
    });

    test('names are trimmed', () async {
      await ready();
      cubit
        ..firstNameChanged('  Layla ')
        ..lastNameChanged(' Al-Sayed  ');

      await cubit.submit();

      final params = sent();
      expect(params.firstName, 'Layla');
      expect(params.lastName, 'Al-Sayed');
    });

    test('goes through in progress', () async {
      await ready();
      final seen = <FormzSubmissionStatus>[];
      final sub = cubit.stream.listen((s) => seen.add(s.status));

      await cubit.submit();
      await sub.cancel();

      expect(seen, contains(FormzSubmissionStatus.inProgress));
    });

    test('one submission at a time: a second tap is ignored', () async {
      await ready();
      final gate = Completer<Either<Failure, CompleteAccountOutcome>>();
      when(() => fake.complete(any())).thenAnswer((_) => gate.future);

      final first = cubit.submit();
      await Future<void>.delayed(Duration.zero);
      await cubit.submit();
      gate.complete(Right(AccountCompleted(sampleSession)));
      await first;

      verify(() => fake.complete(any())).called(1);
    });

    test('offline: nothing is sent and the message says so', () async {
      when(() => fake.connectivity(any())).thenAnswer(
        (_) async => const Right(ConnectivityStatus.offline),
      );
      await ready();

      await cubit.submit();

      expect(cubit.state.generalError, CompleteAccountError.offline);
      expect(cubit.state.status, FormzSubmissionStatus.failure);
      verifyNever(() => fake.complete(any()));
    });

    test('an unreadable connectivity status is not offline', () async {
      when(() => fake.connectivity(any())).thenAnswer(
        (_) async => const Left(Failure.unknown()),
      );
      await ready();

      await cubit.submit();

      expect(cubit.state.exit, CompleteAccountExit.created);
    });

    test('phone taken: a field error, the form kept, no exit', () async {
      fake.completeWith(const CompletePhoneTaken());
      await ready();

      await cubit.submit();

      final state = cubit.state;
      expect(state.phoneTaken, isTrue);
      expect(state.status, FormzSubmissionStatus.failure);
      expect(state.exit, isNull);
      expect(state.firstName.value, 'Layla');
      expect(state.firstInvalidField, CompleteAccountField.phone);

      cubit.phoneChanged('1112223334');

      expect(cubit.state.phoneTaken, isFalse, reason: 'a new number');
    });

    test('email taken: leaves for Link account', () async {
      fake.completeWith(const CompleteEmailTaken());
      await ready();

      await cubit.submit();

      expect(cubit.state.exit, CompleteAccountExit.link);
    });

    test('refused: the form is kept and the provider is asked again '
        '(expired)', () async {
      fake.completeWith(const CompleteRefused());
      await ready();

      await cubit.submit();

      expect(cubit.state.expired, isTrue);
      expect(cubit.state.exit, isNull);
      expect(cubit.state.phone.value.digits, '1001234567');
    });

    test('already registered with no way on: a general error', () async {
      fake.completeWith(const CompleteAlreadyRegistered());
      await ready();

      await cubit.submit();

      expect(cubit.state.generalError, CompleteAccountError.unknown);
    });

    test(
      'server field errors go to their fields; an edit clears one',
      () async {
        fake.completeFails(
          const Failure.validation(
            fieldErrors: {
              'PhoneNumber': ['bad'],
            },
          ),
        );
        await ready();

        await cubit.submit();

        expect(cubit.state.serverFieldErrors, {CompleteAccountField.phone});
        expect(cubit.state.generalError, isNull);

        cubit.phoneChanged('1001234568');

        expect(cubit.state.serverFieldErrors, isEmpty);
      },
    );

    test('an unknown field key is one general message', () async {
      fake.completeFails(
        const Failure.validation(
          fieldErrors: {
            '': ['bad'],
          },
        ),
      );
      await ready();

      await cubit.submit();

      expect(cubit.state.generalError, CompleteAccountError.rejected);
    });

    test('a field the form locks is a general message', () async {
      fake.completeFails(
        const Failure.validation(
          fieldErrors: {
            'Email': ['bad'],
          },
        ),
      );
      await ready();

      await cubit.submit();

      expect(cubit.state.generalError, CompleteAccountError.rejected);
      expect(cubit.state.serverFieldErrors, isEmpty);
    });

    for (final (failure, error) in const [
      (Failure.network(), CompleteAccountError.offline),
      (Failure.timeout(), CompleteAccountError.timeout),
      (Failure.server(statusCode: 500), CompleteAccountError.server),
      (Failure.unauthorized(), CompleteAccountError.server),
      (Failure.unknown(), CompleteAccountError.unknown),
    ]) {
      test('$failure shows $error and keeps the form', () async {
        fake.completeFails(failure);
        await ready();

        await cubit.submit();

        expect(cubit.state.generalError, error);
        expect(cubit.state.exit, isNull);
        expect(cubit.state.firstName.value, 'Layla');
      });
    }

    test('an edit clears the message and the failure', () async {
      fake.completeFails(const Failure.network());
      await ready();
      await cubit.submit();

      cubit.firstNameChanged('Layla K');

      expect(cubit.state.generalError, isNull);
      expect(cubit.state.status, FormzSubmissionStatus.initial);
    });
  });

  group('Use another account', () {
    test('asks the provider with the chooser, keeps the phone and takes '
        'the new names and email', () async {
      fake.session.set(pendingNeedsAccount(returnTo: '/apply'));
      await ready();
      when(() => fake.signIn(any())).thenAnswer((_) async {
        fake.session.set(
          pendingNeedsAccount(
            hints: const ProviderHints(
              firstName: 'Omar',
              lastName: 'Hassan',
              email: 'omar@gmail.com',
            ),
            returnTo: '/apply',
          ),
        );
        return const ProviderNeedsAccount();
      });

      await cubit.useAnotherAccount();

      verify(
        () => fake.signIn(
          const SocialSignInParams(
            provider: SocialProvider.google,
            returnTo: '/apply',
            chooseAnother: true,
          ),
        ),
      ).called(1);
      final state = cubit.state;
      expect(state.firstName.value, 'Omar');
      expect(state.lastName.value, 'Hassan');
      expect(state.email.value, 'omar@gmail.com');
      expect(state.phone.value.digits, '1001234567');
      expect(state.switching, isFalse);
      expect(state.exit, isNull);
      verifyNever(() => fake.complete(any()));
    });

    test('cancelling the chooser changes nothing', () async {
      await ready();

      await cubit.useAnotherAccount();

      expect(cubit.state.firstName.value, 'Layla');
      expect(cubit.state.switching, isFalse);
      expect(cubit.state.generalError, isNull);
      expect(fake.session.peek(), isNotNull, reason: 'the token is kept');
    });

    test('a failure shows a message and keeps the form', () async {
      when(() => fake.signIn(any())).thenAnswer(
        (_) async => const ProviderFailed(SocialSignInFailure.unavailable),
      );
      await ready();

      await cubit.useAnotherAccount();

      expect(cubit.state.generalError, CompleteAccountError.providerFailed);
      expect(cubit.state.firstName.value, 'Layla');
    });

    test('network and timeout failures say so', () async {
      await ready();
      when(() => fake.signIn(any())).thenAnswer(
        (_) async => const ProviderFailed(SocialSignInFailure.network),
      );
      await cubit.useAnotherAccount();
      expect(cubit.state.generalError, CompleteAccountError.offline);

      when(() => fake.signIn(any())).thenAnswer(
        (_) async => const ProviderFailed(SocialSignInFailure.timeout),
      );
      await cubit.useAnotherAccount();
      expect(cubit.state.generalError, CompleteAccountError.timeout);
    });

    test('an account that exists signs in: the session leaves with the '
        'exit, and the pending sign-in is dropped', () async {
      when(() => fake.signIn(any())).thenAnswer(
        (_) async => ProviderSignedIn(sampleSession),
      );
      await ready();

      await cubit.useAnotherAccount();

      expect(cubit.state.exit, CompleteAccountExit.signedIn);
      expect(cubit.state.session, sampleSession);
      expect(fake.session.peek(), isNull);
      expect(fake.service.signOutCalls, 1);
    });

    test('an account that needs a link leaves for Link account', () async {
      when(() => fake.signIn(any())).thenAnswer(
        (_) async => const ProviderNeedsLink(),
      );
      await ready();

      await cubit.useAnotherAccount();

      expect(cubit.state.exit, CompleteAccountExit.link);
    });

    test('offline: no sheet opens', () async {
      await ready();
      when(() => fake.connectivity(any())).thenAnswer(
        (_) async => const Right(ConnectivityStatus.offline),
      );

      await cubit.useAnotherAccount();

      expect(cubit.state.generalError, CompleteAccountError.offline);
      verifyNever(() => fake.signIn(any()));
    });

    test(
      'while it runs the form is busy and a second call is ignored',
      () async {
        await ready();
        final gate = Completer<ProviderSignInResult>();
        when(() => fake.signIn(any())).thenAnswer((_) => gate.future);

        final first = cubit.useAnotherAccount();
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.switching, isTrue);
        expect(cubit.state.isBusy, isTrue);
        await cubit.useAnotherAccount();
        await cubit.submit();
        gate.complete(const ProviderCancelled());
        await first;

        verify(() => fake.signIn(any())).called(1);
        verifyNever(() => fake.complete(any()));
      },
    );
  });

  group('expired token (Waiting too long)', () {
    Future<void> expire() async {
      fake.completeWith(const CompleteRefused());
      await ready();
      await cubit.submit();
      expect(cubit.state.expired, isTrue);
    }

    test('asks the same provider again, keeps the fields and sends the '
        'account again', () async {
      await expire();
      cubit.firstNameChanged('Layla K');
      fake.completeWith(AccountCompleted(sampleSession));
      when(() => fake.signIn(any())).thenAnswer((_) async {
        // A fresh token for the same account.
        fake.session.set(pendingNeedsAccount());
        return const ProviderNeedsAccount();
      });

      await cubit.continueWithProvider();

      verify(
        () => fake.signIn(
          const SocialSignInParams(provider: SocialProvider.google),
        ),
      ).called(1);
      expect(cubit.state.expired, isFalse);
      expect(cubit.state.firstName.value, 'Layla K');
      expect(cubit.state.exit, CompleteAccountExit.created);
      verify(() => fake.complete(any())).called(2);
    });

    test("a different account in the provider's sheet replaces the form "
        'and sends nothing', () async {
      await expire();
      when(() => fake.signIn(any())).thenAnswer((_) async {
        fake.session.set(
          pendingNeedsAccount(
            hints: const ProviderHints(
              firstName: 'Omar',
              lastName: 'Hassan',
              email: 'omar@gmail.com',
            ),
          ),
        );
        return const ProviderNeedsAccount();
      });

      await cubit.continueWithProvider();

      expect(cubit.state.email.value, 'omar@gmail.com');
      expect(cubit.state.firstName.value, 'Omar');
      expect(cubit.state.expired, isFalse);
      verify(() => fake.complete(any())).called(1);
    });

    test('cancelling the sheet keeps the expired state', () async {
      await expire();

      await cubit.continueWithProvider();

      expect(cubit.state.expired, isTrue);
      expect(cubit.state.switching, isFalse);
    });
  });

  group('Link it instead', () {
    test(
      'turns the pending sign-in into a link one and exits to A.23',
      () async {
        await ready();

        cubit.linkInstead();

        expect(cubit.state.exit, CompleteAccountExit.linkExisting);
        expect(
          fake.session.peek()!.outcome,
          const PendingNeedsLink('layla.alsayed@gmail.com'),
        );
      },
    );

    test('is ignored while busy', () async {
      await ready();
      final gate = Completer<ProviderSignInResult>();
      when(() => fake.signIn(any())).thenAnswer((_) => gate.future);
      final running = cubit.useAnotherAccount();
      await Future<void>.delayed(Duration.zero);

      cubit.linkInstead();
      gate.complete(const ProviderCancelled());
      await running;

      expect(cubit.state.exit, isNull);
      expect(fake.session.peek()!.outcome, isA<PendingNeedsAccount>());
    });
  });

  group('back', () {
    test('signs out of the provider, drops the pending sign-in and '
        'exits; nothing was sent', () async {
      await ready();

      await cubit.leave();

      expect(cubit.state.exit, CompleteAccountExit.left);
      expect(fake.session.peek(), isNull);
      expect(fake.service.signOutCalls, 1);
      verifyNever(() => fake.complete(any()));
    });

    test('is ignored while a request runs', () async {
      await ready();
      final gate = Completer<Either<Failure, CompleteAccountOutcome>>();
      when(() => fake.complete(any())).thenAnswer((_) => gate.future);
      final first = cubit.submit();
      await Future<void>.delayed(Duration.zero);

      await cubit.leave();
      gate.complete(Right(AccountCompleted(sampleSession)));
      await first;

      expect(cubit.state.exit, CompleteAccountExit.created);
      expect(fake.service.signOutCalls, 0);
    });
  });

  test('toString hides names, email, phone and session', () async {
    await ready();
    await cubit.submit();

    final text = '${cubit.state}';

    for (final secret in [
      'Layla',
      'Al-Sayed',
      'layla.alsayed',
      '1001234567',
      sampleSession.token,
    ]) {
      expect(text, isNot(contains(secret)));
    }
  });

  test('EmailInput stays the sign-up one', () {
    expect(const EmailInput.pure('a@b.co').normalized, 'a@b.co');
  });
}
