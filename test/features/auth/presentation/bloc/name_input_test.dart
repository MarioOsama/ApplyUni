import 'package:apply_uni_app/features/auth/presentation/bloc/name_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NameInput', () {
    test('is empty when blank or only spaces', () {
      expect(const NameInput.dirty().error, NameInputError.empty);
      expect(const NameInput.dirty('   ').error, NameInputError.empty);
    });

    test('accepts names in any script, with hyphens and apostrophes', () {
      for (final name in ['Layla', 'Al-Sayed', "O'Brien", 'ليلى', 'السيد']) {
        expect(NameInput.dirty(name).isValid, isTrue, reason: name);
      }
    });

    test('allows 50 characters after trimming, not 51', () {
      expect(NameInput.dirty('  ${'a' * 50}  ').isValid, isTrue);
      expect(NameInput.dirty('a' * 51).error, NameInputError.tooLong);
      expect(NameInput.dirty('ل' * 51).error, NameInputError.tooLong);
    });

    test('trimmed drops the outer spaces only', () {
      expect(const NameInput.dirty('  Al Sayed ').trimmed, 'Al Sayed');
    });

    test('pure starts empty', () {
      expect(const NameInput.pure().value, '');
      expect(const NameInput.pure().isPure, isTrue);
    });
  });
}
