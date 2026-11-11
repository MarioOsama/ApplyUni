import 'package:apply_uni_app/features/apply/presentation/bloc/full_name_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FullNameInput (FR-012)', () {
    test('101 characters are accepted, 102 are too long', () {
      expect(FullNameInput.dirty('a' * 101).error, isNull);
      expect(
        FullNameInput.dirty('a' * 102).error,
        FullNameInputError.tooLong,
      );
    });

    test('the length is counted after trimming', () {
      expect(FullNameInput.dirty('  ${'a' * 101}  ').error, isNull);
    });

    test('empty and spaces only are empty', () {
      expect(const FullNameInput.dirty().error, FullNameInputError.empty);
      expect(
        const FullNameInput.dirty('   ').error,
        FullNameInputError.empty,
      );
    });

    test('any script: Arabic, hyphens and apostrophes', () {
      expect(const FullNameInput.dirty('ليلى السيد').error, isNull);
      expect(const FullNameInput.dirty("Layla Al-Sayed O'Brien").error, isNull);
    });

    test('trimmed drops the outer spaces only', () {
      expect(
        const FullNameInput.dirty('  Layla  Al-Sayed ').trimmed,
        'Layla  Al-Sayed',
      );
    });

    test('an untouched name is pure, an edited one dirty', () {
      expect(const FullNameInput.pure('Layla').isPure, isTrue);
      expect(const FullNameInput.dirty('Layla').isPure, isFalse);
    });

    test('toString names no value (FR-033)', () {
      expect(
        const FullNameInput.dirty('Layla').toString(),
        isNot(contains('Layla')),
      );
    });
  });
}
