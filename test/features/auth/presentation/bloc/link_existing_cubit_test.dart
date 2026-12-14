import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/link_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:mocktail/mocktail.dart';

import '../../auth_samples.dart';
import '../../link_account_test_setup.dart';

/// Link your existing account (A.23): what differs from Link account, the
/// typed email (spec 009 T041). The password, wait and exits are covered in
/// `link_account_cubit_test.dart`, through the same base.
void main() {
  late FakeLinkAccount fake;
  late LinkExistingCubit cubit;

  setUp(() => fake = FakeLinkAccount());

  tearDown(() => cubit.close());

  Future<LinkExistingCubit> ready() async {
    cubit = fake.existingCubit();
    await cubit.init();
    return cubit;
  }

  LinkSocialAccountParams sent() =>
      verify(() => fake.link(captureAny())).captured.single
          as LinkSocialAccountParams;

  test('init: the provider is read, but the email starts empty and is '
      'editable', () async {
    fake.session.set(pendingNeedsLink(provider: SocialProvider.apple));
    await ready();

    expect(cubit.state.provider, SocialProvider.apple);
    expect(cubit.state.email.value, isEmpty);
    expect(cubit.state.emailLocked, isFalse);
  });

  test('the button needs both fields', () async {
    await ready();
    expect(cubit.state.canSubmit, isFalse);

    cubit.emailChanged('layla@work.com');
    expect(cubit.state.canSubmit, isFalse);

    cubit.passwordChanged('pw');
    expect(cubit.state.canSubmit, isTrue);

    cubit.emailChanged('  ');
    expect(cubit.state.canSubmit, isFalse);
  });

  test('links with the typed email and password', () async {
    await ready();
    cubit
      ..emailChanged(' Layla@Work.COM ')
      ..passwordChanged(' pass word ');

    await cubit.submit();

    expect(
      sent(),
      const LinkSocialAccountParams(
        password: ' pass word ',
        email: 'layla@work.com',
      ),
    );
    expect(cubit.state.exit, LinkExit.signedIn);
    expect(cubit.state.session, sampleSession);
  });

  test('an email that is not one is caught on the device: nothing is sent, '
      'the error shows', () async {
    await ready();
    cubit
      ..emailChanged('not-an-email')
      ..passwordChanged('pw');
    expect(cubit.state.emailError, isNull, reason: 'not shown until left');

    await cubit.submit();

    verifyNever(() => fake.link(any()));
    expect(cubit.state.emailError, EmailInputError.invalid);
    expect(cubit.state.status, FormzSubmissionStatus.initial);
  });

  test('the error shows once the field is left', () async {
    await ready();
    cubit
      ..emailChanged('nope')
      ..fieldLeft(LinkField.email);

    expect(cubit.state.emailError, EmailInputError.invalid);
  });

  test('a wrong pair keeps the typed email and clears the password, and '
      'counts toward the wait', () async {
    fake.linkWith(const LinkWrongPassword());
    await ready();
    cubit
      ..emailChanged('layla@work.com')
      ..passwordChanged('pw');
    fake.waitFor(30);

    await cubit.submit();

    expect(cubit.state.email.value, 'layla@work.com');
    expect(cubit.state.password.value, isEmpty);
    expect(cubit.state.wrongPassword, isTrue);
    expect(cubit.state.waitRemaining, const Duration(seconds: 30));
  });

  test('Forgot password? hands over the typed email', () async {
    await ready();
    cubit.emailChanged('layla@work.com');

    await cubit.forgotPassword();

    expect(cubit.state.exit, LinkExit.forgotPassword);
    expect(cubit.state.email.value, 'layla@work.com');
  });

  test(
    'asking the provider again keeps the typed email and sends again',
    () async {
      fake.linkWith(const LinkRefused());
      await ready();
      cubit
        ..emailChanged('layla@work.com')
        ..passwordChanged('pw');
      await cubit.submit();
      clearInteractions(fake.link);
      fake.session.set(pendingNeedsLink());
      when(
        () => fake.signIn(any()),
      ).thenAnswer((_) async => const ProviderNeedsLink());
      fake.linkWith(const LinkWrongPassword());

      await cubit.continueWithProvider();

      expect(sent().email, 'layla@work.com');
      expect(cubit.state.email.value, 'layla@work.com');
    },
  );
}
