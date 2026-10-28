import 'package:apply_uni_app/core/utils/digits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('digitValue', () {
    test('reads each Western digit', () {
      for (var i = 0; i <= 9; i++) {
        expect(digitValue('$i'.codeUnitAt(0)), i);
      }
    });

    test('reads each Arabic-Indic digit (U+0660–0669)', () {
      for (var i = 0; i <= 9; i++) {
        expect(digitValue(0x0660 + i), i);
      }
    });

    test('reads each Persian digit (U+06F0–06F9)', () {
      for (var i = 0; i <= 9; i++) {
        expect(digitValue(0x06F0 + i), i);
      }
    });

    test('is null for anything else, including the neighbours', () {
      for (final char in ['a', ' ', '-', '+', '/', ':', 'ا']) {
        expect(digitValue(char.codeUnitAt(0)), isNull, reason: char);
      }
      expect(digitValue(0x065F), isNull);
      expect(digitValue(0x066A), isNull); // Arabic percent sign.
      expect(digitValue(0x06EF), isNull);
      expect(digitValue(0x06FA), isNull);
    });
  });

  group('westernDigits', () {
    test('folds Arabic-Indic digits', () {
      expect(westernDigits('٤٨١٥١٦'), '481516');
    });

    test('folds Persian digits', () {
      expect(westernDigits('۴۸۱۵۱۶'), '481516');
    });

    test('keeps Western digits and mixes the sets', () {
      expect(westernDigits('48١5۱6'), '481516');
    });

    test('passes everything that is not a digit through', () {
      expect(westernDigits('Code: ٤٨١-٥١٦!'), 'Code: 481-516!');
      expect(westernDigits('رمز ١٢'), 'رمز 12');
      expect(westernDigits(''), '');
    });
  });
}
