import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/link_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../auth_samples.dart';
import '../../link_account_test_setup.dart';

/// Link account (A.19, A.20) and what both link cubits share (spec 009 T041).
void main() {
  late FakeLinkAccount fake;
  late LinkAccountCubit cubit;

  setUp(() => fake = FakeLinkAccount());

  tearDown(() => cubit.close());

  /// The cubit after `init`, with a password typed.
  Future<LinkAccountCubit> ready({String? password = ' pass word '}) async {
    cubit = fake.accountCubit();
    await cubit.init();
    if (password != null) cubit.passwordChanged(password);
    return cubit;
  }

  LinkSocialAccountParams sent() =>
      verify(() => fake.link(captureAny())).captured.single
          as LinkSocialAccountParams;

  // Moves the clock one second and ticks.
  Future<void> second() async {
    fake.clock = fake.clock.add(const Duration(seconds: 1));
    await fake.ticker.tick();
  }

  group('init', () {
    test("the provider and the account's email, locked, from the pending "
        'sign-in; the password is empty', () async {
      fake.session.set(
        pendingNeedsLink(
          provider: SocialProvider.apple,
          email: 'layla@icloud.com',
        ),
      );
      await ready(password: null);

      expect(cubit.state.provider, SocialProvider.apple);
      expect(cubit.state.email.value, 'layla@icloud.com');
      expect(cubit.state.emailLocked, isTrue);
      expect(cubit.state.password.value, isEmpty);
      expect(cubit.state.canSubmit, isFalse);
      expect(cubit.state.waitRemaining, isNull);
    });

    test('picks up a wait that is still running, also one started on Sign '
        'in (the counter is shared)', () async {
      fake.waitFor(12);
      await ready();

      expect(cubit.state.waitRemaining, const Duration(seconds: 12));
      expect(fake.ticker.intervals, [const Duration(seconds: 1)]);
    });
  });

  group('submit', () {
    test('with no password nothing is sent', () async {
      await ready(password: null);

      await cubit.submit();

      verifyNever(() => fake.link(any()));
      expect(cubit.state.status, FormzSubmissionStatus.initial);
    });

    test('links with the password exactly as typed and no email, then '
        'reports the session', () async {
      await ready();

      await cubit.submit();

      expect(sent(), const LinkSocialAccountParams(password: ' pass word '));
      expect(cubit.state.status, FormzSubmissionStatus.success);
      expect(cubit.state.exit, LinkExit.signedIn);
      expect(cubit.state.session, sampleSession);
    });

    test('goes through inProgress', () async {
      final gate = Completer<Either<Failure, LinkOutcome>>();
      when(() => fake.link(any())).thenAnswer((_) => gate.future);
      await ready();
      final states = <FormzSubmissionStatus>[];
      final sub = cubit.stream.listen((s) => states.add(s.status));

      final run = cubit.submit();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.isBusy, isTrue);
      gate.complete(Right(LinkSignedIn(sampleSession)));
      await run;
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, contains(FormzSubmissionStatus.inProgress));
      expect(states.last, FormzSubmissionStatus.success);
    });

    test('a second tap in the same frame sends once', () async {
      await ready();

      final both = [cubit.submit(), cubit.submit()];
      await Future.wait(both);

      verify(() => fake.link(any())).called(1);
    });

    test('offline: nothing is sent and the message says so', () async {
      when(
        () => fake.connectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));
      await ready();

      await cubit.submit();

      verifyNever(() => fake.link(any()));
      expect(cubit.state.error, LinkError.offline);
      expect(cubit.state.status, FormzSubmissionStatus.failure);
    });

    test('an unreadable connectivity does not stop the request', () async {
      when(
        () => fake.connectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      await ready();

      await cubit.submit();

      verify(() => fake.link(any())).called(1);
    });
  });

  group('wrong password (A.20)', () {
    test('the password is cleared and the email kept; the message is '
        'under the field, not above the button', () async {
      fake.linkWith(const LinkWrongPassword());
      await ready();

      await cubit.submit();

      expect(cubit.state.wrongPassword, isTrue);
      expect(cubit.state.error, isNull);
      expect(cubit.state.password.value, isEmpty);
      expect(cubit.state.email.value, 'layla@gmail.com');
      expect(cubit.state.status, FormzSubmissionStatus.failure);
      expect(cubit.state.canSubmit, isFalse);
    });

    test('typing again clears the message and allows another try', () async {
      fake.linkWith(const LinkWrongPassword());
      await ready();
      await cubit.submit();

      cubit.passwordChanged('second');

      expect(cubit.state.wrongPassword, isFalse);
      expect(cubit.state.status, FormzSubmissionStatus.initial);
      expect(cubit.state.canSubmit, isTrue);
    });

    test('the fifth starts the 30 s wait, counted down by the clock', () async {
      fake.linkWith(const LinkWrongPassword());
      await ready();
      fake.waitFor(30);

      await cubit.submit();

      expect(cubit.state.waitRemaining, const Duration(seconds: 30));
      await second();
      expect(cubit.state.waitRemaining, const Duration(seconds: 29));
      // A late tick reads the clock rather than counting one second.
      fake.clock = fake.clock.add(const Duration(seconds: 5));
      await fake.ticker.tick();
      expect(cubit.state.waitRemaining, const Duration(seconds: 24));

      // Nothing is sent while waiting, and typing keeps the message.
      cubit.passwordChanged('again');
      expect(cubit.state.wrongPassword, isTrue);
      clearInteractions(fake.link);
      await cubit.submit();
      verifyNever(() => fake.link(any()));

      // The wait ends: the message and the countdown go, the ticker stops.
      fake.clock = fake.clock.add(const Duration(seconds: 24));
      await fake.ticker.tick();
      expect(cubit.state.waitRemaining, isNull);
      expect(cubit.state.status, FormzSubmissionStatus.initial);
      expect(fake.ticker.activeListeners, 0);
      await cubit.submit();
      verify(() => fake.link(any())).called(1);
    });

    test('closing stops the countdown', () async {
      fake.waitFor(30);
      await ready();

      await cubit.close();

      expect(fake.ticker.activeListeners, 0);
    });
  });

  group('other results', () {
    test(
      'linked to another account: its own message, nothing changes',
      () async {
        fake.linkWith(const LinkLinkedElsewhere());
        await ready();

        await cubit.submit();

        expect(cubit.state.error, LinkError.linkedElsewhere);
        expect(cubit.state.wrongPassword, isFalse);
        expect(cubit.state.password.value, ' pass word ');
        expect(cubit.state.exit, isNull);
      },
    );

    test(
      'already linked (not an answer of a link): a general message',
      () async {
        fake.linkWith(const LinkAlreadyLinked());
        await ready();

        await cubit.submit();

        expect(cubit.state.error, LinkError.general);
      },
    );

    final failures = <Failure, LinkError>{
      const Failure.network(): LinkError.offline,
      const Failure.timeout(): LinkError.timeout,
      const Failure.server(statusCode: 500): LinkError.general,
      const Failure.unauthorized(): LinkError.general,
      const Failure.validation(
        fieldErrors: {
          'Password': ['x'],
        },
      ): LinkError.general,
      const Failure.cache(): LinkError.general,
      const Failure.unknown(): LinkError.general,
    };
    for (final MapEntry(key: failure, value: error) in failures.entries) {
      test('$failure shows $error and keeps what was typed', () async {
        fake.linkFails(failure);
        await ready();

        await cubit.submit();

        expect(cubit.state.error, error);
        expect(cubit.state.status, FormzSubmissionStatus.failure);
        expect(cubit.state.password.value, ' pass word ');
      });
    }

    test('editing clears the message above the button', () async {
      fake.linkFails(const Failure.timeout());
      await ready();
      await cubit.submit();

      cubit.passwordChanged('x');

      expect(cubit.state.error, isNull);
    });
  });

  group('the token expired (the spec\'s "Waiting too long")', () {
    setUp(() => fake.linkWith(const LinkRefused()));

    test('the form is kept and the provider is asked again', () async {
      await ready();

      await cubit.submit();

      expect(cubit.state.expired, isTrue);
      expect(cubit.state.password.value, ' pass word ');
    });

    test('the same account: sends again with what was typed', () async {
      await ready();
      await cubit.submit();
      fake.session.set(pendingNeedsLink(returnTo: '/apply'));
      when(
        () => fake.signIn(any()),
      ).thenAnswer((_) async => const ProviderNeedsLink());
      fake.linkWith(const LinkWrongPassword());
      clearInteractions(fake.link);

      await cubit.continueWithProvider();

      final params =
          verify(() => fake.signIn(captureAny())).captured.single
              as SocialSignInParams;
      expect(params.provider, SocialProvider.google);
      expect(params.returnTo, '/apply');
      expect(sent().password, ' pass word ');
      expect(cubit.state.expired, isFalse);
      expect(cubit.state.switching, isFalse);
    });

    test("another provider account: its email replaces the form's, the "
        'password is typed again and nothing is sent', () async {
      await ready();
      await cubit.submit();
      clearInteractions(fake.link);
      fake.session.set(pendingNeedsLink(email: 'other@gmail.com'));
      when(
        () => fake.signIn(any()),
      ).thenAnswer((_) async => const ProviderNeedsLink());

      await cubit.continueWithProvider();

      verifyNever(() => fake.link(any()));
      expect(cubit.state.email.value, 'other@gmail.com');
      expect(cubit.state.password.value, isEmpty);
      expect(cubit.state.expired, isFalse);
    });

    test('cancelling the sheet changes nothing', () async {
      await ready();
      await cubit.submit();

      await cubit.continueWithProvider();

      expect(cubit.state.expired, isTrue);
      expect(cubit.state.switching, isFalse);
      expect(cubit.state.error, isNull);
    });

    test('a failed sheet shows the provider message', () async {
      await ready();
      await cubit.submit();
      when(() => fake.signIn(any())).thenAnswer(
        (_) async => const ProviderFailed(SocialSignInFailure.refused),
      );

      await cubit.continueWithProvider();

      expect(cubit.state.error, LinkError.providerFailed);
      expect(cubit.state.switching, isFalse);
    });

    test('the provider answers that an account exists: signed in', () async {
      await ready();
      await cubit.submit();
      when(
        () => fake.signIn(any()),
      ).thenAnswer((_) async => ProviderSignedIn(sampleSession));

      await cubit.continueWithProvider();

      expect(cubit.state.exit, LinkExit.signedIn);
      expect(cubit.state.session, sampleSession);
    });

    test('the provider answers that none exists: Complete your account '
        'opens', () async {
      await ready();
      await cubit.submit();
      when(
        () => fake.signIn(any()),
      ).thenAnswer((_) async => const ProviderNeedsAccount());

      await cubit.continueWithProvider();

      expect(cubit.state.exit, LinkExit.completeAccount);
    });

    test('offline: the sheet is not opened', () async {
      await ready();
      await cubit.submit();
      when(
        () => fake.connectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));

      await cubit.continueWithProvider();

      verifyNever(() => fake.signIn(any()));
      expect(cubit.state.error, LinkError.offline);
    });
  });

  group('editing', () {
    test('the locked email ignores edits', () async {
      await ready();

      cubit.emailChanged('someone@else.com');

      expect(cubit.state.email.value, 'layla@gmail.com');
    });
  });

  group('ways out', () {
    test('Cancel and back sign out of the provider, drop the pending '
        'sign-in and tell the page to close', () async {
      await ready();

      await cubit.leave();

      expect(cubit.state.exit, LinkExit.left);
      expect(fake.session.peek(), isNull);
      expect(fake.service.signOutCalls, 1);
    });

    test('Forgot password? does the same and asks for the reset', () async {
      await ready();

      await cubit.forgotPassword();

      expect(cubit.state.exit, LinkExit.forgotPassword);
      expect(cubit.state.email.value, 'layla@gmail.com');
      expect(fake.session.peek(), isNull);
      expect(fake.service.signOutCalls, 1);
    });

    test('it works while the wait runs', () async {
      fake.waitFor(30);
      await ready();

      await cubit.forgotPassword();

      expect(cubit.state.exit, LinkExit.forgotPassword);
    });

    test('nothing leaves while a request runs', () async {
      final gate = Completer<Either<Failure, LinkOutcome>>();
      when(() => fake.link(any())).thenAnswer((_) => gate.future);
      await ready();
      final run = cubit.submit();
      await Future<void>.delayed(Duration.zero);

      await cubit.leave();
      await cubit.forgotPassword();

      expect(cubit.state.exit, isNull);
      expect(fake.session.peek(), isNotNull);
      gate.complete(Right(LinkSignedIn(sampleSession)));
      await run;
    });
  });

  test('the state hides the email, the password and the session', () async {
    await ready(password: 'sentinel-password');
    await cubit.submit();

    final text = cubit.state.toString();

    expect(text, isNot(contains('sentinel')));
    expect(text, isNot(contains('layla@gmail.com')));
    expect(text, isNot(contains('header.payload.sig')));
  });
}
