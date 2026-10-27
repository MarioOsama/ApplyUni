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
  });
}
