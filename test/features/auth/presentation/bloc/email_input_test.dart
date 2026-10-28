import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EmailInput', () {
    test('pure is empty and reports empty', () {
      const input = EmailInput.pure();
      expect(input.value, '');
      expect(input.isPure, isTrue);
      expect(input.error, EmailInputError.empty);
    });

    test('spaces only is empty', () {
      expect(const EmailInput.dirty('   ').error, EmailInputError.empty);
    });

    test('accepts a plain address', () {
      expect(const EmailInput.dirty('student@example.com').isValid, isTrue);
    });

    test('accepts surrounding spaces and capitals, and normalizes them', () {
      const input = EmailInput.dirty('  Student+003@Example.COM ');
      expect(input.isValid, isTrue);
      expect(input.normalized, 'student+003@example.com');
      // The raw value is kept as typed.
      expect(input.value, '  Student+003@Example.COM ');
    });

    for (final bad in [
      'student',
      'student@',
      '@example.com',
      'student@example',
      'stu dent@example.com',
      'a@b@example.com',
    ]) {
      test('rejects "$bad"', () {
        expect(EmailInput.dirty(bad).error, EmailInputError.invalid);
      });
    }

    test('rejects Arabic text', () {
      expect(
        const EmailInput.dirty('طالب@مثال.مصر').error,
        EmailInputError.invalid,
      );
      expect(const EmailInput.dirty('طالب').error, EmailInputError.invalid);
    });

    String ofLength(int length) {
      const domain = '@example.com';
      return '${'a' * (length - domain.length)}$domain';
    }

    test('accepts 254 characters', () {
      final email = ofLength(254);
      expect(email.length, 254);
      expect(EmailInput.dirty(email).isValid, isTrue);
    });

    test('rejects 255 characters as too long', () {
      expect(EmailInput.dirty(ofLength(255)).error, EmailInputError.tooLong);
    });

    test('length is counted after trimming', () {
      expect(EmailInput.dirty('  ${ofLength(254)}  ').isValid, isTrue);
    });
  });
}
