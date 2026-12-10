import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

const _password = 'Zq-Pass-sentinel-Kw';
const _token = 'Zq-idtoken-sentinel-Kw';
const _code = 'Zq-apple-code-sentinel-Kw';

void main() {
  group('DeleteAccountProof', () {
    final proofs = <DeleteAccountProof>[
      const DeleteWithPassword(_password),
      const DeleteWithProvider(
        provider: SocialProvider.apple,
        idToken: _token,
        appleCode: _code,
      ),
      const DeleteWithPasswordAndApple(password: _password, appleCode: _code),
    ];

    test('toString hides the password, the token and the code', () {
      for (final proof in proofs) {
        final text = '$proof';
        expect(text, isNot(contains(_password)));
        expect(text, isNot(contains(_token)));
        expect(text, isNot(contains(_code)));
      }
    });

    test('a provider proof names only the provider', () {
      expect(proofs[1].toString(), contains('apple.com'));
    });

    test('equal values are equal', () {
      expect(
        const DeleteWithPassword(_password),
        const DeleteWithPassword(_password),
      );
      expect(
        const DeleteWithPassword(_password),
        isNot(const DeleteWithPassword('other')),
      );
      expect(
        const DeleteWithProvider(provider: SocialProvider.google, idToken: 'a'),
        isNot(
          const DeleteWithProvider(
            provider: SocialProvider.google,
            idToken: 'b',
          ),
        ),
      );
    });
  });

  group('DeleteAccountParams', () {
    test('toString hides the password', () {
      expect(
        const DeleteAccountParams.password(_password).toString(),
        isNot(contains(_password)),
      );
      expect(
        const DeleteAccountParams.passwordAndApple(_password).toString(),
        isNot(contains(_password)),
      );
    });

    test('each constructor sets its method, password and provider', () {
      const password = DeleteAccountParams.password('p');
      expect(password.method, DeleteAccountMethod.password);
      expect(password.provider, isNull);

      const both = DeleteAccountParams.passwordAndApple('p');
      expect(both.method, DeleteAccountMethod.passwordAndApple);
      expect(both.provider, SocialProvider.apple);
      expect(both.password, 'p');

      const provider = DeleteAccountParams.provider(SocialProvider.google);
      expect(provider.method, DeleteAccountMethod.provider);
      expect(provider.password, isNull);
    });
  });

  group('DeleteAccountResult', () {
    test('results compare by value', () {
      expect(const DeleteAccountDone(), const DeleteAccountDone());
      expect(
        const DeleteAccountProviderFailed(SocialSignInFailure.network),
        const DeleteAccountProviderFailed(SocialSignInFailure.network),
      );
      expect(
        const DeleteAccountProviderFailed(SocialSignInFailure.network),
        isNot(const DeleteAccountProviderFailed(SocialSignInFailure.unknown)),
      );
    });
  });
}
