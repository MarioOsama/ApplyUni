import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NewPasswordInput', () {
    test('empty and 5 characters are too short, 6 is enough', () {
      expect(
        const NewPasswordInput.dirty().error,
        NewPasswordInputError.tooShort,
      );
      expect(
        const NewPasswordInput.dirty('Ab1_c').error,
        NewPasswordInputError.tooShort,
      );
      // The 6-character password the server accepted (P-all_classes_6).
      expect(const NewPasswordInput.dirty('Ab1_cd').isValid, isTrue);
    });

    test('allows 100 characters, not 101', () {
      expect(NewPasswordInput.dirty('Ab1_${'a' * 96}').isValid, isTrue);
      expect(
        NewPasswordInput.dirty('Ab1_${'a' * 97}').error,
        NewPasswordInputError.tooLong,
      );
    });

    test('is never trimmed: spaces count, as symbols', () {
      expect(const NewPasswordInput.dirty(' Pa55 word ').isValid, isTrue);
      expect(const NewPasswordInput.dirty(' Pa55 word ').value, ' Pa55 word ');
    });

    // The four passwords the server rejected (api-samples-2026-10-27).
    for (final (name, password) in [
      ('no symbol', 'Abcdef1gh'),
      ('no digit', 'Abcdef_gh'),
      ('no upper-case letter', 'abcdef_1h'),
      ('no lower-case letter', 'ABCDEF_1H'),
    ]) {
      test('$name is weak', () {
        expect(
          NewPasswordInput.dirty(password).error,
          NewPasswordInputError.weak,
        );
      });
    }
  });

  group('PasswordRule', () {
    test('each rule reads the password as the server does', () {
      const password = 'Ab1_cd';
      for (final rule in PasswordRule.values) {
        expect(rule.isMetBy(password), isTrue, reason: rule.name);
        expect(rule.isMetBy(''), isFalse, reason: rule.name);
      }
    });

    test('only ASCII letters and digits count as letters and digits', () {
      // Eastern Arabic digits and an Arabic letter.
      const arabic = '٠١٢٣ب';
      expect(PasswordRule.digit.isMetBy(arabic), isFalse);
      expect(PasswordRule.upperCase.isMetBy('É'), isFalse);
      expect(PasswordRule.lowerCase.isMetBy('é'), isFalse);
      // So they count as symbols, as Identity counts them.
      expect(PasswordRule.symbol.isMetBy(arabic), isTrue);
      expect(PasswordRule.symbol.isMetBy(' '), isTrue);
      expect(PasswordRule.symbol.isMetBy('Aa1'), isFalse);
    });

    test('meets() reads the input value', () {
      const input = NewPasswordInput.dirty('abc');
      expect(input.meets(PasswordRule.lowerCase), isTrue);
      expect(input.meets(PasswordRule.upperCase), isFalse);
    });
  });
}
