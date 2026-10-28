import 'package:apply_uni_app/features/auth/presentation/bloc/confirmed_password_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ConfirmedPasswordInput', () {
    test('pure is empty and reports empty', () {
      const input = ConfirmedPasswordInput.pure(password: 'Pa55word!');
      expect(input.isPure, isTrue);
      expect(input.error, ConfirmedPasswordInputError.empty);
    });

    test('the same text matches', () {
      const input = ConfirmedPasswordInput.dirty(
        password: 'Pa55word!',
        value: 'Pa55word!',
      );
      expect(input.isValid, isTrue);
    });

    test('a different text is a mismatch', () {
      const input = ConfirmedPasswordInput.dirty(
        password: 'Pa55word!',
        value: 'Pa55word?',
      );
      expect(input.error, ConfirmedPasswordInputError.mismatch);
    });

    test('spaces and case count', () {
      for (final typed in [' Pa55word!', 'Pa55word! ', 'pa55word!']) {
        expect(
          ConfirmedPasswordInput.dirty(
            password: 'Pa55word!',
            value: typed,
          ).error,
          ConfirmedPasswordInputError.mismatch,
          reason: '"$typed"',
        );
      }
    });

    test('an edited empty confirmation is empty, not a mismatch', () {
      expect(
        const ConfirmedPasswordInput.dirty(password: 'Pa55word!').error,
        ConfirmedPasswordInputError.empty,
      );
    });

    group('against', () {
      test('re-checks an edited confirmation against the new password', () {
        const typed = ConfirmedPasswordInput.dirty(
          password: 'Pa55word!',
          value: 'Pa55word!',
        );
        final changed = typed.against('Pa55word?');
        expect(changed.isPure, isFalse);
        expect(changed.value, 'Pa55word!');
        expect(changed.error, ConfirmedPasswordInputError.mismatch);
        expect(changed.against('Pa55word!').isValid, isTrue);
      });

      test('keeps an untouched confirmation untouched', () {
        final changed = const ConfirmedPasswordInput.pure().against('x');
        expect(changed.isPure, isTrue);
        expect(changed.password, 'x');
      });
    });

    test('confirmations of different passwords are not equal', () {
      const a = ConfirmedPasswordInput.dirty(password: 'one', value: 'one');
      const b = ConfirmedPasswordInput.dirty(password: 'two', value: 'one');
      expect(a, isNot(b));
      expect(
        a,
        const ConfirmedPasswordInput.dirty(password: 'one', value: 'one'),
      );
      expect(
        a.hashCode,
        const ConfirmedPasswordInput.dirty(
          password: 'one',
          value: 'one',
        ).hashCode,
      );
    });
  });
}
