import 'package:apply_uni_app/features/contact/presentation/bloc/contact_message_input.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_name_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ContactNameInput (trimmed, 1 to 100)', () {
    test('100 characters are valid, 101 are too long', () {
      expect(ContactNameInput.dirty('a' * 100).error, isNull);
      expect(
        ContactNameInput.dirty('a' * 101).error,
        ContactNameInputError.tooLong,
      );
    });

    test('the limit counts the trimmed text', () {
      expect(ContactNameInput.dirty('  ${'a' * 100}  ').error, isNull);
      expect(
        ContactNameInput.dirty(' ${'a' * 101} ').error,
        ContactNameInputError.tooLong,
      );
    });

    test('empty and whitespace only are empty', () {
      expect(const ContactNameInput.dirty().error, ContactNameInputError.empty);
      expect(
        const ContactNameInput.dirty('   ').error,
        ContactNameInputError.empty,
      );
      expect(
        const ContactNameInput.dirty('\n\t').error,
        ContactNameInputError.empty,
      );
    });

    test('any script is valid, and trimmed drops the outer spaces', () {
      expect(const ContactNameInput.dirty('ليلى السيد').error, isNull);
      expect(const ContactNameInput.dirty("O'Brien-Al Sayed").error, isNull);
      expect(const ContactNameInput.dirty('  Layla ').trimmed, 'Layla');
    });

    test('toString hides the name', () {
      expect(
        '${const ContactNameInput.dirty('Layla')}',
        isNot(contains('Layla')),
      );
    });
  });

  group('ContactMessageInput (trimmed, 1 to 500)', () {
    test('500 characters are valid, 501 are too long', () {
      expect(ContactMessageInput.dirty('a' * 500).error, isNull);
      expect(
        ContactMessageInput.dirty('a' * 501).error,
        ContactMessageInputError.tooLong,
      );
    });

    test('the limit counts the trimmed text', () {
      expect(ContactMessageInput.dirty('${'a' * 500}\n  ').error, isNull);
      expect(
        ContactMessageInput.dirty(' ${'a' * 501}').error,
        ContactMessageInputError.tooLong,
      );
    });

    test('empty, spaces and line breaks only are empty', () {
      expect(
        const ContactMessageInput.dirty().error,
        ContactMessageInputError.empty,
      );
      expect(
        const ContactMessageInput.dirty('  \n \t ').error,
        ContactMessageInputError.empty,
      );
    });

    test('a pure value is validated too, so Send can rely on it', () {
      expect(const ContactMessageInput.pure().isNotValid, isTrue);
      expect(const ContactMessageInput.pure('hi').isValid, isTrue);
    });

    test('trimmed drops the outer spaces and keeps the inside', () {
      expect(const ContactMessageInput.dirty('  a\n b  ').trimmed, 'a\n b');
    });

    test('toString hides the message', () {
      expect(
        '${const ContactMessageInput.dirty('secret words')}',
        isNot(contains('secret')),
      );
    });
  });
}
