import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_draft_store.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_message_input.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_name_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../auth/sign_up_test_setup.dart';
import '../../contact_test_setup.dart';

void main() {
  late FakeContact fake;
  late ContactCubit cubit;

  setUp(() => fake = FakeContact());

  tearDown(() => cubit.close());

  /// The cubit after `init`.
  Future<ContactCubit> ready() async {
    cubit = fake.cubit();
    await cubit.init();
    return cubit;
  }

  /// A guest's form with the three fields filled in.
  Future<void> fill() async {
    await ready();
    cubit
      ..nameChanged('  Omar Hassan ')
      ..phoneChanged('100 123 4567')
      ..messageChanged('  Hello there ');
  }

  ContactMessage sent() =>
      verify(() => fake.send(captureAny())).captured.single as ContactMessage;

  group('init (CT.1, CT.2)', () {
    test('a guest starts empty on +20 with the country list', () async {
      await ready();

      final state = cubit.state;
      expect(state.name.value, isEmpty);
      expect(state.phone.value.digits, isEmpty);
      expect(state.message.value, isEmpty);
      expect(state.country.dialCode, '20');
      expect(state.catalog, sampleCatalog);
      expect(state.prefilled, isFalse);
      expect(state.isFilled, isFalse);
      expect(state.touched, isEmpty);
    });

    test("a student's name and phone are filled in, editable, untouched "
        'and say where they came from', () async {
      fake.student = contactStudent;
      await ready();

      final state = cubit.state;
      expect(state.name.value, 'Layla Al-Sayed');
      expect(state.phone.value.iso, 'EG');
      expect(state.phone.value.digits, '1001234567');
      expect(state.country.dialCode, '20');
      expect(state.prefilled, isTrue);
      expect(state.message.value, isEmpty);
      expect(state.isFilled, isFalse, reason: 'the message is still empty');
      expect(state.touched, isEmpty);
      expect(state.nameError, isNull, reason: 'no message before an edit');

      cubit.nameChanged('Layla');
      expect(cubit.state.name.value, 'Layla');
    });

    test('a phone of another country is split by its code', () async {
      fake.student = contactStudent.withPhone('+962791234567');
      await ready();

      expect(cubit.state.phone.value.iso, 'JO');
      expect(cubit.state.phone.value.digits, '791234567');
      expect(cubit.state.country.iso, 'JO');
      expect(cubit.state.country, sampleCatalog.byIso('JO'));
    });

    for (final unknown in <String?>[null, '', '+20']) {
      test('an unknown phone ($unknown) stays empty, the name is still '
          'filled in', () async {
        fake.student = contactStudent.withPhone(unknown);
        await ready();

        expect(cubit.state.phone.value.digits, isEmpty);
        expect(cubit.state.name.value, 'Layla Al-Sayed');
        expect(cubit.state.prefilled, isTrue);
      });
    }

    test('a student with neither a name nor a phone has nothing to say '
        'about the profile', () async {
      fake.student = const Student(firstName: '', lastName: '', email: 'a@b.c');
      await ready();

      expect(cubit.state.prefilled, isFalse);
      expect(cubit.state.name.value, isEmpty);
    });

    test('a country list that fails to load leaves +20', () async {
      when(
        () => fake.countries(any()),
      ).thenAnswer((_) async => const Left(Failure.cache()));
      await ready();

      expect(cubit.state.catalog, isNull);
      expect(cubit.state.country.dialCode, '20');
    });
  });

  group('Send waits for the three fields (FR-050)', () {
    test('each missing field keeps it off', () async {
      await ready();
      expect(cubit.state.isFilled, isFalse);
      cubit.nameChanged('Omar');
      expect(cubit.state.isFilled, isFalse);
      cubit.phoneChanged('100');
      expect(cubit.state.isFilled, isFalse);
      cubit.messageChanged('Hi');
      expect(cubit.state.isFilled, isTrue);
      cubit.phoneChanged('');
      expect(cubit.state.isFilled, isFalse);
    });

    test('a message of spaces counts as filled: Send then says what is '
        'wrong (CT.3)', () async {
      await fill();
      cubit.messageChanged('   ');

      expect(cubit.state.isFilled, isTrue);
      await cubit.submit();

      verifyNever(() => fake.send(any()));
      expect(cubit.state.messageError, ContactMessageInputError.empty);
    });
  });

  group('submit', () {
    test('a phone too short for its country: every message shows, '
        'nothing is sent, the first invalid field is named (CT.3)', () async {
      await ready();
      cubit
        ..nameChanged('Omar')
        ..phoneChanged('100 12')
        ..messageChanged('Hi');

      await cubit.submit();

      verifyNever(() => fake.send(any()));
      expect(cubit.state.touched, ContactField.values.toSet());
      expect(cubit.state.phoneError, PhoneInputError.invalid);
      expect(cubit.state.nameError, isNull);
      expect(cubit.state.messageError, isNull);
      expect(cubit.state.firstInvalidField, ContactField.phone);
      expect(cubit.state.status, FormzSubmissionStatus.initial);
    });

    test('a name over 100 characters is too long', () async {
      await fill();
      cubit.nameChanged('a' * 101);

      await cubit.submit();

      verifyNever(() => fake.send(any()));
      expect(cubit.state.nameError, ContactNameInputError.tooLong);
      expect(cubit.state.firstInvalidField, ContactField.name);
    });

    test('a valid form sends the trimmed values with the phone in E.164, '
        'and CT.5 follows', () async {
      await fill();

      await cubit.submit();

      final message = sent();
      expect(message.name, 'Omar Hassan');
      expect(message.phoneE164, '+201001234567');
      expect(message.message, 'Hello there');
      expect(cubit.state.status, FormzSubmissionStatus.success);
      expect(cubit.state.sent?.firstName, 'Omar');
      // As the application's review writes it (spec 006), not CT.5's sample.
      expect(cubit.state.sent?.phone, '+20 10 01234567');
      expect(
        cubit.state.message.value,
        isEmpty,
        reason: 'the words are not kept once sent',
      );
    });

    test('the first name is the first word of the name', () async {
      await fill();
      cubit.nameChanged('  ليلى   السيد ');

      await cubit.submit();

      expect(cubit.state.sent?.firstName, 'ليلى');
    });

    test(
      'busy locks the form: a second tap sends nothing more (CT.4)',
      () async {
        await fill();
        final reply = Completer<Either<Failure, ContactOutcome>>();
        when(() => fake.send(any())).thenAnswer((_) => reply.future);

        final first = cubit.submit();
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.isBusy, isTrue);
        await cubit.submit();
        verify(() => fake.send(any())).called(1);

        reply.complete(const Right(ContactOutcome.sent));
        await first;
        expect(cubit.state.status, FormzSubmissionStatus.success);
      },
    );

    test('offline sends nothing and keeps the text (CT.6 banner)', () async {
      await fill();
      when(
        () => fake.connectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));

      await cubit.submit();

      verifyNever(() => fake.send(any()));
      expect(cubit.state.failed, isTrue);
      expect(cubit.state.name.value, '  Omar Hassan ');
      expect(cubit.state.message.value, '  Hello there ');
    });

    test('an unreadable connectivity status lets the request decide', () async {
      await fill();
      when(
        () => fake.connectivity(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));

      await cubit.submit();

      verify(() => fake.send(any())).called(1);
      expect(cubit.state.status, FormzSubmissionStatus.success);
    });

    for (final failure in <Failure>[
      const Failure.network(),
      const Failure.timeout(),
      const Failure.server(statusCode: 500),
      const Failure.unknown(),
    ]) {
      test('${failure.runtimeType} keeps every field and shows CT.6; an '
          'edit clears it and Send works again', () async {
        await fill();
        fake.failWith(failure);

        await cubit.submit();

        expect(cubit.state.failed, isTrue);
        expect(cubit.state.isBusy, isFalse);
        expect(cubit.state.name.value, '  Omar Hassan ');
        expect(cubit.state.phone.value.digits, '100 123 4567');
        expect(cubit.state.message.value, '  Hello there ');
        expect(cubit.state.needsAccount, isFalse);

        cubit.messageChanged('Hello again');
        expect(cubit.state.failed, isFalse);

        fake.answerWith(ContactOutcome.sent);
        await cubit.submit();
        expect(cubit.state.status, FormzSubmissionStatus.success);
      });
    }

    test('a guest the server refuses sees CT.9 with the text kept, and no '
        'failure banner (FR-052a)', () async {
      await fill();
      fake.answerWith(ContactOutcome.needsAccount);

      await cubit.submit();

      expect(cubit.state.needsAccount, isTrue);
      expect(cubit.state.failed, isFalse);
      expect(cubit.state.isBusy, isFalse);
      expect(cubit.state.sent, isNull);
      expect(cubit.state.name.value, '  Omar Hassan ');
      expect(cubit.state.phone.value.digits, '100 123 4567');
      expect(cubit.state.message.value, '  Hello there ');
    });

    test("a signed-in 401 shows nothing: 003's expiry flow takes over and "
        'the text stays', () async {
      await fill();
      fake.failWith(const Failure.unauthorized());

      await cubit.submit();

      expect(cubit.state.failed, isFalse);
      expect(cubit.state.needsAccount, isFalse);
      expect(cubit.state.isBusy, isFalse);
      expect(cubit.state.message.value, '  Hello there ');
    });

    test('a closed cubit ignores a late reply', () async {
      await fill();
      final reply = Completer<Either<Failure, ContactOutcome>>();
      when(() => fake.send(any())).thenAnswer((_) => reply.future);

      final pending = cubit.submit();
      await Future<void>.delayed(Duration.zero);
      await cubit.close();
      reply.complete(const Right(ContactOutcome.sent));

      await pending;
    });
  });

  group('sessionStarted (a guest signs in from CT.9)', () {
    test('the text typed stays, CT.9 goes, an empty phone is filled from '
        'the profile', () async {
      await ready();
      cubit
        ..nameChanged('Omar Hassan')
        ..messageChanged('Hello there');
      fake.answerWith(ContactOutcome.needsAccount);
      cubit.phoneChanged('100 123 4567');
      await cubit.submit();
      expect(cubit.state.needsAccount, isTrue);
      cubit.phoneChanged('');

      fake.student = contactStudent;
      await cubit.sessionStarted();

      expect(cubit.state.needsAccount, isFalse);
      expect(cubit.state.name.value, 'Omar Hassan', reason: 'typed, kept');
      expect(cubit.state.message.value, 'Hello there');
      expect(cubit.state.phone.value.digits, '1001234567');
      expect(cubit.state.prefilled, isTrue);
    });

    test('an empty name is filled from the profile too', () async {
      await ready();
      cubit.messageChanged('Hello there');

      fake.student = contactStudent;
      await cubit.sessionStarted();

      expect(cubit.state.name.value, 'Layla Al-Sayed');
      expect(cubit.state.phone.value.digits, '1001234567');
      expect(cubit.state.message.value, 'Hello there');
    });

    test('with no student the form just leaves CT.9', () async {
      await fill();
      fake.answerWith(ContactOutcome.needsAccount);
      await cubit.submit();

      await cubit.sessionStarted();

      expect(cubit.state.needsAccount, isFalse);
      expect(cubit.state.prefilled, isFalse);
      expect(cubit.state.name.value, '  Omar Hassan ');
    });

    test('after a send it changes nothing', () async {
      await fill();
      await cubit.submit();
      final before = cubit.state;

      fake.student = contactStudent;
      await cubit.sessionStarted();

      expect(cubit.state, before);
    });
  });

  group("the phone's country", () {
    test(
      'switching it checks the number again against the new country',
      () async {
        await ready();
        cubit
          ..nameChanged('Omar')
          ..messageChanged('Hi')
          ..phoneChanged('791234567');
        expect(cubit.state.phone.isValid, isFalse, reason: 'not an Egyptian');

        cubit.selectCountry(sampleCatalog.byIso('JO')!);

        expect(cubit.state.phone.value.iso, 'JO');
        expect(cubit.state.phone.isValid, isTrue);
        expect(cubit.state.phone.e164, '+962791234567');
      },
    );

    test(
      'a prefilled phone stays untouched when its country changes',
      () async {
        fake.student = contactStudent;
        await ready();

        cubit.selectCountry(sampleCatalog.byIso('JO')!);

        expect(cubit.state.phone.isPure, isTrue);
      },
    );

    test('the same country does nothing', () async {
      await ready();
      final before = cubit.state;
      cubit.selectCountry(before.country);
      expect(cubit.state, before);
    });
  });

  test("fieldLeft shows that field's message from then on", () async {
    await ready();
    cubit.nameChanged('   ');
    expect(cubit.state.nameError, isNull);

    cubit.fieldLeft(ContactField.name);

    expect(cubit.state.nameError, ContactNameInputError.empty);
    expect(cubit.state.phoneError, isNull);
  });

  group('the text across a sign-in that replaces the form (FR-052a)', () {
    test('keepForSignIn leaves the typed text for the next form, which '
        'restores it once and fills only the empty fields', () async {
      await fill();
      cubit
        ..phoneChanged('')
        ..keepForSignIn();
      await cubit.close();
      fake.student = contactStudent;

      final next = await ready();

      expect(next.state.name.value, '  Omar Hassan ');
      expect(next.state.message.value, '  Hello there ');
      // The phone was empty: the profile's fills it.
      expect(next.state.phone.value.digits, '1001234567');
      expect(next.state.prefilled, isTrue);
      // Taken once: a third form starts empty.
      await next.close();
      final third = await ready();
      expect(third.state.message.value, isEmpty);
    });

    test('a typed phone and its country stay over the profile', () async {
      await ready();
      cubit
        ..nameChanged('Omar')
        ..selectCountry(sampleCatalog.byIso('JO')!)
        ..phoneChanged('791234567')
        ..messageChanged('Hi')
        ..keepForSignIn();
      await cubit.close();
      fake.student = contactStudent;

      final next = await ready();

      expect(next.state.phone.value.iso, 'JO');
      expect(next.state.phone.value.digits, '791234567');
      expect(next.state.country.iso, 'JO');
      expect(next.state.name.value, 'Omar');
    });

    test('discardKept drops it, and so does an old draft', () async {
      await fill();
      cubit
        ..keepForSignIn()
        ..discardKept();
      expect((await ready()).state.message.value, isEmpty);

      var now = DateTime(2026, 12, 10, 10);
      final store = ContactDraftStore(now: () => now)
        ..keep(
          const ContactDraft(
            name: 'a',
            countryIso: 'EG',
            phoneDigits: '1',
            message: 'b',
          ),
        );
      now = now.add(ContactDraftStore.lifetime + const Duration(seconds: 1));
      expect(store.take(), isNull);
    });

    test('nothing is kept after the message was sent', () async {
      await fill();
      await cubit.submit();
      cubit.keepForSignIn();
      await cubit.close();

      expect((await ready()).state.name.value, isEmpty);
    });

    test('the draft prints no value', () {
      const draft = ContactDraft(
        name: 'Omar',
        countryIso: 'EG',
        phoneDigits: '1001234567',
        message: 'Hello',
      );
      expect('$draft', isNot(contains('Omar')));
      expect('$draft', isNot(contains('1001234567')));
    });
  });

  test('the state and the cubit print no value', () async {
    await fill();
    expect('${cubit.state}', isNot(contains('Omar')));
    expect('${cubit.state}', isNot(contains('Hello')));
    expect('${cubit.state}', isNot(contains('1234567')));
    await cubit.submit();
    expect('${cubit.state}', isNot(contains('Omar')));
    expect('${cubit.state.sent}', isNot(contains('Omar')));
  });
}
