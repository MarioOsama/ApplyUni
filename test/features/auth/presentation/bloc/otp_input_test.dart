import 'package:apply_uni_app/features/auth/presentation/bloc/otp_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OtpInput', () {
    test('pure is empty and reports empty', () {
      expect(const OtpInput.pure().error, OtpInputError.empty);
    });

    test('six Western digits are a code', () {
      const input = OtpInput.dirty('481516');
      expect(input.isValid, isTrue);
      expect(input.normalized, '481516');
    });

    test('Arabic-Indic and Persian digits are folded', () {
      for (final typed in ['٤٨١٥١٦', '۴۸۱۵۱۶', '٤8١5١6']) {
        final input = OtpInput.dirty(typed);
        expect(input.isValid, isTrue, reason: typed);
        expect(input.normalized, '481516', reason: typed);
      }
    });

    test('fewer or more than six digits are incomplete', () {
      for (final typed in ['4', '48151', '4815160']) {
        expect(
          OtpInput.dirty(typed).error,
          OtpInputError.incomplete,
          reason: typed,
        );
      }
    });

    test('anything but digits is incomplete', () {
      // The code field drops these before they get here (AppOtpField); the
      // rule still refuses them.
      for (final typed in ['481 516', '481-51', 'abcdef', '48151a']) {
        expect(
          OtpInput.dirty(typed).error,
          OtpInputError.incomplete,
          reason: typed,
        );
      }
    });

    test('an edited empty code is empty', () {
      expect(const OtpInput.dirty().error, OtpInputError.empty);
    });

    test('the length is the server code length', () {
      expect(OtpInput.length, 6);
    });
  });
}
