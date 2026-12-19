import 'package:apply_uni_app/core/utils/phone_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PhoneRules', () {
    const egypt = '+201012345678';

    test('drops Egypt’s leading 0', () {
      expect(PhoneRules.toE164('EG', '010 1234 5678'), egypt);
      expect(PhoneRules.toE164('EG', '1012345678'), egypt);
    });

    test('reads Arabic-Indic and Persian digits', () {
      expect(PhoneRules.toE164('EG', '٠١٠١٢٣٤٥٦٧٨'), egypt);
      expect(PhoneRules.toE164('EG', '۰۱۰۱۲۳۴۵۶۷۸'), egypt);
    });

    test('accepts spaces, dashes, dots and brackets', () {
      expect(PhoneRules.toE164('EG', '(010) 1234-5678'), egypt);
      expect(PhoneRules.toE164('EG', '010.1234.5678'), egypt);
    });

    test('a pasted code is recognised, not doubled', () {
      expect(PhoneRules.toE164('EG', '+20 10 1234 5678'), egypt);
      expect(PhoneRules.toE164('EG', '0020 10 1234 5678'), egypt);
      expect(PhoneRules.toE164('EG', '+٢٠ ١٠ ١٢٣٤ ٥٦٧٨'), egypt);
    });

    test('another country’s pasted code is invalid', () {
      expect(PhoneRules.isValid('EG', '+971 50 123 4567'), isFalse);
      expect(PhoneRules.toE164('EG', '+971 50 123 4567'), isNull);
      expect(PhoneRules.toE164('AE', '+971 50 123 4567'), '+971501234567');
    });

    test('letters and other symbols are invalid', () {
      expect(PhoneRules.isValid('EG', 'abc'), isFalse);
      expect(PhoneRules.isValid('EG', '010a1234567'), isFalse);
      expect(PhoneRules.isValid('EG', '010*12345678'), isFalse);
    });

    test('empty, short and long numbers are invalid', () {
      expect(PhoneRules.isValid('EG', ''), isFalse);
      expect(PhoneRules.isValid('EG', '   '), isFalse);
      expect(PhoneRules.isValid('EG', '10123'), isFalse);
      expect(PhoneRules.isValid('EG', '010123456789012345'), isFalse);
    });

    test('a landline is valid, not only mobiles', () {
      expect(PhoneRules.toE164('EG', '02 2345 6789'), '+20223456789');
    });

    test('works for other countries', () {
      expect(PhoneRules.toE164('AE', '050 123 4567'), '+971501234567');
    });

    test('dial codes come from the metadata', () {
      expect(PhoneRules.dialCodeOf('EG'), '20');
      expect(PhoneRules.dialCodeOf('AE'), '971');
      expect(PhoneRules.dialCodeOf('US'), '1');
    });

    test('counts digits with the country code', () {
      expect(PhoneRules.digitCountWithCode('EG', '010 1234 5678'), 12);
      expect(PhoneRules.digitCountWithCode('EG', '+20 10 1234 5678'), 12);
      // Unreadable: the typed digits plus the code.
      expect(PhoneRules.digitCountWithCode('EG', '12a34'), 6);
      expect(
        PhoneRules.digitCountWithCode('EG', '010123456789012345'),
        greaterThan(15),
      );
    });
    group('splitInternational (spec 006 FR-011)', () {
      test('an account phone as registered: Egypt and the national number', () {
        expect(
          PhoneRules.splitInternational('+201012345678'),
          (iso: 'EG', national: '1012345678'),
        );
      });

      test('a shared code is told apart by the number: +1 Canada, +44 UK', () {
        expect(PhoneRules.splitInternational('+16135550123')?.iso, 'CA');
        expect(PhoneRules.splitInternational('+12025550123')?.iso, 'US');
        expect(PhoneRules.splitInternational('+442079460123')?.iso, 'GB');
      });

      test('spaces are allowed; a number that is too short still splits', () {
        expect(
          PhoneRules.splitInternational(' +20 10 1234 5678 '),
          (iso: 'EG', national: '1012345678'),
        );
        expect(PhoneRules.splitInternational('+2010')?.iso, 'EG');
      });

      test('no "+", letters or no country code: null', () {
        expect(PhoneRules.splitInternational('01012345678'), isNull);
        expect(PhoneRules.splitInternational('+20abc'), isNull);
        expect(PhoneRules.splitInternational('+'), isNull);
        expect(PhoneRules.splitInternational(''), isNull);
      });
    });

    group('display (spec 006, AP.9)', () {
      test('the code, then the number grouped as its country writes it', () {
        expect(PhoneRules.display('EG', '01012345678'), '+20 10 12345678');
        expect(PhoneRules.display('GB', '2079460123'), '+44 20 7946 0123');
      });

      test('a number that is not valid: null', () {
        expect(PhoneRules.display('EG', '12'), isNull);
        expect(PhoneRules.display('EG', ''), isNull);
      });
    });
  });
}
