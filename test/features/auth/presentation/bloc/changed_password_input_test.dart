import 'package:apply_uni_app/features/auth/presentation/bloc/changed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const current = 'Old-pa55';

  ChangedPasswordInput typed(String value) =>
      ChangedPasswordInput.dirty(current: current, value: value);

  group('ChangedPasswordInput', () {
    test('pure is empty and too short', () {
      const input = ChangedPasswordInput.pure(current: current);
      expect(input.isPure, isTrue);
      expect(input.error, ChangedPasswordInputError.tooShort);
    });

    test('a strong password different from the current one is valid', () {
      expect(typed('New-pa55').isValid, isTrue);
    });

    test("the registration rules apply (spec 003's NewPasswordInput)", () {
      expect(typed('Ab1!').error, ChangedPasswordInputError.tooShort);
      expect(typed('abcdef1!').error, ChangedPasswordInputError.weak);
      expect(typed('Abcdefg!').error, ChangedPasswordInputError.weak);
      expect(
        typed('Aa1!${'x' * NewPasswordInput.maxLength}').error,
        ChangedPasswordInputError.tooLong,
      );
    });

    test('the current password is refused (FR-022)', () {
      expect(typed(current).error, ChangedPasswordInputError.sameAsCurrent);
    });

    test('a broken rule wins over sameAsCurrent', () {
      const weak = ChangedPasswordInput.dirty(current: 'abc', value: 'abc');
      expect(weak.error, ChangedPasswordInputError.tooShort);
    });

    test('spaces and case make a different password', () {
      for (final value in [' $current', '$current ', current.toLowerCase()]) {
        expect(
          typed(value).error,
          isNot(ChangedPasswordInputError.sameAsCurrent),
          reason: '"$value"',
        );
      }
    });

    test('meets reports each rule for the checklist', () {
      final input = typed('Pa5');
      expect(input.meets(PasswordRule.upperCase), isTrue);
      expect(input.meets(PasswordRule.digit), isTrue);
      expect(input.meets(PasswordRule.length), isFalse);
      expect(input.meets(PasswordRule.symbol), isFalse);
    });

    group('against', () {
      test('re-checks an edited password against a new current one', () {
        final changed = typed('New-pa55').against('New-pa55');
        expect(changed.isPure, isFalse);
        expect(changed.value, 'New-pa55');
        expect(changed.error, ChangedPasswordInputError.sameAsCurrent);
        expect(changed.against(current).isValid, isTrue);
      });

      test('keeps an untouched password pure', () {
        const input = ChangedPasswordInput.pure(current: current);
        final changed = input.against('Other-1!');
        expect(changed.isPure, isTrue);
        expect(changed.current, 'Other-1!');
      });
    });

    test('equality includes the current password', () {
      expect(typed('New-pa55'), typed('New-pa55'));
      expect(
        typed('New-pa55'),
        isNot(
          const ChangedPasswordInput.dirty(current: 'x', value: 'New-pa55'),
        ),
      );
      expect(typed('New-pa55').hashCode, typed('New-pa55').hashCode);
    });
  });
}
