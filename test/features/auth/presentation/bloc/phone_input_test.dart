import 'package:apply_uni_app/features/auth/presentation/bloc/phone_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PhoneInput', () {
    PhoneInput phone(String digits, {String iso = 'EG'}) =>
        PhoneInput.dirty(PhoneValue(iso: iso, digits: digits));

    test('pure starts on Egypt with no digits', () {
      const input = PhoneInput.pure();
      expect(input.value, const PhoneValue());
      expect(input.value.iso, 'EG');
      expect(input.value.digits, '');
    });

    test('is empty when blank', () {
      expect(phone('').error, PhoneInputError.empty);
      expect(phone('  ').error, PhoneInputError.empty);
    });

    test('a valid Egyptian number has its E.164 form', () {
      final input = phone('010 1234 5678');
      expect(input.isValid, isTrue);
      expect(input.e164, '+201012345678');
      expect(phone('٠١٠١٢٣٤٥٦٧٨').e164, '+201012345678');
    });

    test('letters and short numbers are invalid', () {
      expect(phone('abc').error, PhoneInputError.invalid);
      expect(phone('10123').error, PhoneInputError.invalid);
      expect(phone('10123').e164, isNull);
    });

    test('more than 15 digits with the code is too long, not invalid', () {
      expect(phone('0101234567890123456').error, PhoneInputError.tooLong);
    });

    test('the country decides', () {
      expect(phone('+971 50 123 4567').isValid, isFalse);
      expect(phone('+971 50 123 4567', iso: 'AE').e164, '+971501234567');
    });

    test('toString hides the number', () {
      expect(
        const PhoneValue(digits: '01012345678').toString(),
        isNot(contains('0101')),
      );
    });
  });
}
