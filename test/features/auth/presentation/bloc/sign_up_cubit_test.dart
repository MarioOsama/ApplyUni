import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/name_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/phone_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../auth_fixtures.dart';
import '../../auth_samples.dart';
import '../../sign_up_test_setup.dart';

void main() {
  late FakeSignUp fake;
  late SignUpCubit cubit;

  setUp(() {
    fake = FakeSignUp();
    cubit = fake.cubit();
  });

  tearDown(() => cubit.close());

  /// Fills every field with valid values.
  void fillValid({String email = 'layla@example.com'}) {
    cubit
      ..firstNameChanged('  Layla ')
      ..lastNameChanged(' Al-Sayed ')
      ..emailChanged(email)
      ..phoneChanged('010 1234 5678')
      ..passwordChanged(' Secret 1 ');
  }

  CountryOption country(String iso) =>
      sampleCatalog.byIso(iso) ?? fail('no $iso in the sample catalog');

  CreateAccountParams sentParams() =>
      switch (verify(() => fake.createAccount(captureAny())).captured) {
        [final CreateAccountParams params] => params,
        final other => fail('expected one request, got $other'),
      };

  group('init', () {
    test('starts on Egypt before and after the list loads', () async {
      expect(cubit.state.country.iso, 'EG');
      expect(cubit.state.country.dialCodeLabel, '+20');
      await cubit.init();
      expect(cubit.state.catalog, sampleCatalog);
      expect(cubit.state.country, sampleCatalog.defaultCountry);
    });

    test('a list that fails to load keeps +20 and no catalog', () async {
      when(
        () => fake.countries(any()),
      ).thenAnswer((_) async => const Left(Failure.cache()));
      await cubit.init();
      expect(cubit.state.catalog, isNull);
      expect(cubit.state.country.iso, 'EG');
    });
  });

  group('messages', () {
    test('show only once a field is left or after a submit (FR-008)', () {
      cubit.firstNameChanged('');
      expect(cubit.state.firstName.error, NameInputError.empty);
      expect(cubit.state.firstNameError, isNull);

      cubit.fieldLeft(SignUpField.firstName);
      expect(cubit.state.firstNameError, NameInputError.empty);
      expect(cubit.state.emailError, isNull);
    });

    test('a submit shows every message and names the first invalid '
        'field', () async {
      cubit
        ..firstNameChanged('Layla')
        ..lastNameChanged('');
      await cubit.submit();
      expect(cubit.state.touched, SignUpField.values.toSet());
      expect(cubit.state.lastNameError, NameInputError.empty);
      expect(cubit.state.emailError, EmailInputError.empty);
      expect(cubit.state.phoneError, PhoneInputError.empty);
      expect(cubit.state.passwordError, NewPasswordInputError.tooShort);
      expect(cubit.state.firstInvalidField, SignUpField.lastName);
      verifyNever(() => fake.createAccount(any()));
    });
  });

  group('country', () {
    test('selecting a country checks the number again', () async {
      await cubit.init();
      cubit
        ..phoneChanged('050 123 4567')
        ..selectCountry(country('AE'));
      expect(cubit.state.country.iso, 'AE');
      expect(cubit.state.phone.value.iso, 'AE');
      expect(cubit.state.phone.e164, '+971501234567');

      cubit.phoneChanged('+20 10 1234 5678');
      expect(cubit.state.phone.isValid, isFalse);
      cubit.selectCountry(sampleCatalog.defaultCountry);
      expect(cubit.state.phone.isValid, isTrue);
    });

    test('an untouched number stays untouched', () async {
      await cubit.init();
      cubit.selectCountry(country('JO'));
      expect(cubit.state.phone.isPure, isTrue);
      expect(cubit.state.phoneError, isNull);
    });
  });

  group('submit', () {
    test('sends trimmed names, the normalised email, E.164 and the '
        'password as typed', () async {
      fillValid(email: '  Layla@Example.COM ');
      await cubit.submit();

      expect(
        sentParams(),
        const CreateAccountParams(
          firstName: 'Layla',
          lastName: 'Al-Sayed',
          email: 'layla@example.com',
          phoneE164: '+201012345678',
          password: ' Secret 1 ',
        ),
      );
    });

    test('succeeds with the session', () async {
      fillValid();
      await cubit.submit();
      expect(cubit.state.status, FormzSubmissionStatus.success);
      expect(cubit.state.session, sampleSession);
      expect(cubit.state.createdEmail, isNull);
    });

    test('10 rapid submits send one request (SC-006)', () async {
      final reply = Completer<Either<Failure, CreateAccountOutcome>>();
      when(() => fake.createAccount(any())).thenAnswer((_) => reply.future);
      fillValid();

      final calls = [for (var i = 0; i < 10; i++) cubit.submit()];
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, FormzSubmissionStatus.inProgress);
      reply.complete(Right(AccountCreated(sampleSession)));
      await Future.wait(calls);

      verify(() => fake.createAccount(any())).called(1);
      // And none after the account exists.
      await cubit.submit();
      verifyNever(() => fake.createAccount(any()));
    });

    test('offline sends nothing and says so', () async {
      when(
        () => fake.connectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));
      fillValid();
      await cubit.submit();
      expect(cubit.state.generalError, SignUpError.offline);
      expect(cubit.state.status, FormzSubmissionStatus.failure);
      verifyNever(() => fake.createAccount(any()));
    });

    test('an unreadable connectivity still sends', () async {
      when(
        () => fake.connectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      fillValid();
      await cubit.submit();
      verify(() => fake.createAccount(any())).called(1);
    });

    test('an email with an account sets emailTaken; editing it clears '
        'it', () async {
      when(
        () => fake.createAccount(any()),
      ).thenAnswer((_) async => const Right(EmailAlreadyUsed()));
      fillValid();
      await cubit.submit();
      expect(cubit.state.emailTaken, isTrue);
      expect(cubit.state.firstInvalidField, SignUpField.email);
      expect(cubit.state.status, FormzSubmissionStatus.failure);

      cubit.emailChanged('layla2@example.com');
      expect(cubit.state.emailTaken, isFalse);
      expect(cubit.state.status, FormzSubmissionStatus.initial);
    });

    test('created but not signed in keeps the email for Sign in', () async {
      when(() => fake.createAccount(any())).thenAnswer(
        (_) async => const Right(CreatedButSignInFailed('layla@example.com')),
      );
      fillValid();
      await cubit.submit();
      expect(cubit.state.status, FormzSubmissionStatus.success);
      expect(cubit.state.createdEmail, 'layla@example.com');
      expect(cubit.state.session, isNull);
    });

    test("create_validation_400's keys map to the fields", () async {
      final errors = switch (authFixtureBody('create_validation_400')) {
        {'errors': final Map<String, Object?> errors} => {
          for (final MapEntry(:key, :value) in errors.entries)
            key: [
              if (value case final List<Object?> messages)
                for (final message in messages) '$message',
            ],
        },
        _ => fail('create_validation_400 has no errors'),
      };
      when(
        () => fake.createAccount(any()),
      ).thenAnswer((_) async => Left(Failure.validation(fieldErrors: errors)));
      fillValid();
      await cubit.submit();

      expect(cubit.state.serverFieldErrors, {
        SignUpField.firstName,
        SignUpField.lastName,
        SignUpField.email,
        SignUpField.password,
      });
      expect(cubit.state.generalError, isNull);
      expect(cubit.state.firstInvalidField, SignUpField.firstName);

      // Editing a field clears its server error only.
      cubit.firstNameChanged('Laila');
      expect(
        cubit.state.serverFieldErrors,
        isNot(contains(SignUpField.firstName)),
      );
      expect(cubit.state.serverFieldErrors, contains(SignUpField.email));
    });

    test(
      "a password missing one of the server's rules sends nothing",
      () async {
        fillValid();
        cubit.passwordChanged('secret_1');
        await cubit.submit();

        expect(cubit.state.passwordError, NewPasswordInputError.weak);
        expect(cubit.state.firstInvalidField, SignUpField.password);
        expect(cubit.state.password.meets(PasswordRule.upperCase), isFalse);
        expect(cubit.state.password.meets(PasswordRule.digit), isTrue);
        verifyNever(() => fake.createAccount(any()));
      },
    );

    test("the server's password reply marks the password field", () async {
      // What the repository makes of create_password_no_*_400.
      when(() => fake.createAccount(any())).thenAnswer(
        (_) async => const Left(
          Failure.validation(
            fieldErrors: {
              'Password': ["Passwords must have at least one digit ('0'-'9')."],
            },
          ),
        ),
      );
      fillValid();
      await cubit.submit();

      expect(cubit.state.serverFieldErrors, {SignUpField.password});
      expect(cubit.state.generalError, isNull);
      expect(cubit.state.firstInvalidField, SignUpField.password);
    });

    test('a phone key goes to the phone; an unknown key is a general '
        'message', () async {
      when(() => fake.createAccount(any())).thenAnswer(
        (_) async => const Left(
          Failure.validation(
            fieldErrors: {
              'phoneNumber': ['bad'],
              '': ['model'],
            },
          ),
        ),
      );
      fillValid();
      await cubit.submit();
      expect(cubit.state.serverFieldErrors, {SignUpField.phone});
      expect(cubit.state.generalError, SignUpError.rejected);
    });

    test('maps the transport failures', () async {
      final cases = {
        const Failure.network(): SignUpError.offline,
        const Failure.timeout(): SignUpError.timeout,
        const Failure.server(statusCode: 500): SignUpError.server,
        const Failure.unauthorized(): SignUpError.server,
        const Failure.unknown(): SignUpError.unknown,
        const Failure.cache(): SignUpError.unknown,
      };
      for (final MapEntry(key: failure, value: error) in cases.entries) {
        final cubit = fake.cubit();
        when(
          () => fake.createAccount(any()),
        ).thenAnswer((_) async => Left(failure));
        cubit
          ..firstNameChanged('Layla')
          ..lastNameChanged('Al-Sayed')
          ..emailChanged('layla@example.com')
          ..phoneChanged('01012345678')
          ..passwordChanged('Secret_1');
        await cubit.submit();
        expect(cubit.state.generalError, error, reason: '$failure');
        expect(cubit.state.status, FormzSubmissionStatus.failure);
        await cubit.close();
      }
    });
  });

  test('toString hides every value (FR-037)', () async {
    fillValid();
    await cubit.submit();
    final text = cubit.state.toString();
    for (final secret in ['Layla', 'layla@', '1012345678', 'Secret', 'token']) {
      expect(text, isNot(contains(secret)));
    }
    expect(text, contains('status'));
  });
}
