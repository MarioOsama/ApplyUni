import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RequiredPasswordInput', () {
    test('pure is empty and reports empty', () {
      expect(
        const RequiredPasswordInput.pure().error,
        RequiredPasswordInputError.empty,
      );
    });

    test('any character is enough', () {
      expect(const RequiredPasswordInput.dirty('x').isValid, isTrue);
    });

    test('spaces are a password, and are kept', () {
      const input = RequiredPasswordInput.dirty(' Pa55 word ');
      expect(input.isValid, isTrue);
      expect(input.value, ' Pa55 word ');
      expect(const RequiredPasswordInput.dirty('   ').isValid, isTrue);
    });
  });
}
