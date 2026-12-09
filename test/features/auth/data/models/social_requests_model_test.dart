import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/remove_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_link_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_request_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_samples.dart';

// Fake values only: nothing here is a real token or account.
const String _idToken = 'fake-id-token-sentinel';
const String _push = 'fake-push-address';
const String _password = ' Pa55 word ';
const String _email = 'student@example.com';

void main() {
  group('SocialLoginRequestModel', () {
    test('sends idToken alone when there is no push address', () {
      const model = SocialLoginRequestModel(idToken: _idToken);

      expect(model.toJson(), {'idToken': _idToken});
      expect(model.toJson().containsKey('deviceToken'), isFalse);
    });

    test('sends deviceToken when a push address is ready', () {
      const model = SocialLoginRequestModel(
        idToken: _idToken,
        deviceToken: _push,
      );

      expect(model.toJson(), {'idToken': _idToken, 'deviceToken': _push});
    });

    test('toString hides the token and the address', () {
      const model = SocialLoginRequestModel(
        idToken: _idToken,
        deviceToken: _push,
      );

      expect(model.toString(), isNot(contains(_idToken)));
      expect(model.toString(), isNot(contains(_push)));
    });
  });

  group('SocialLinkRequestModel', () {
    test('sends idToken and password; nulls are left out', () {
      const model = SocialLinkRequestModel(
        idToken: _idToken,
        password: _password,
      );

      expect(model.toJson(), {'idToken': _idToken, 'password': _password});
      expect(model.toJson().containsKey('email'), isFalse);
      expect(model.toJson().containsKey('deviceToken'), isFalse);
    });

    test('sends email (A.23) and deviceToken when given', () {
      const model = SocialLinkRequestModel(
        idToken: _idToken,
        password: _password,
        email: _email,
        deviceToken: _push,
      );

      expect(model.toJson().keys.toSet(), {
        'idToken',
        'password',
        'email',
        'deviceToken',
      });
      expect(model.toJson()['email'], _email);
    });

    test('toString hides every value', () {
      const model = SocialLinkRequestModel(
        idToken: _idToken,
        password: _password,
        email: _email,
        deviceToken: _push,
      );

      for (final value in [_idToken, 'Pa55', 'example.com', _push]) {
        expect(model.toString(), isNot(contains(value)), reason: value);
      }
    });
  });

  group('RemoveAccountRequestModel', () {
    test('the password variant has exactly one key', () {
      const model = RemoveAccountRequestModel.password(_password);

      expect(model.toJson(), {'password': _password});
    });

    test('the token variant has exactly one key', () {
      const model = RemoveAccountRequestModel.idToken(_idToken);

      expect(model.toJson(), {'idToken': _idToken});
    });

    test('toString hides both', () {
      for (final model in const [
        RemoveAccountRequestModel.password(_password),
        RemoveAccountRequestModel.idToken(_idToken),
      ]) {
        expect(model.toString(), isNot(contains('Pa55')));
        expect(model.toString(), isNot(contains(_idToken)));
      }
    });
  });

  group('CreateAccountRequestModel with a provider token (spec 009)', () {
    CreateAccountRequestModel withToken({String? deviceToken}) =>
        CreateAccountRequestModel.withIdToken(
          email: 'student+003@example.com',
          firstName: 'Test',
          lastName: 'Student',
          phoneNumber: '+201000000000',
          idToken: _idToken,
          deviceToken: deviceToken,
        );

    test('sends idToken and no password key', () {
      final json = withToken().toJson();

      expect(json.keys.toSet(), {
        'email',
        'userName',
        'firstName',
        'lastName',
        'phoneNumber',
        'userType',
        'idToken',
      });
      expect(json['idToken'], _idToken);
      expect(json['userType'], 2);
      expect(json['userName'], json['email']);
    });

    test('adds deviceToken only when given', () {
      expect(withToken().toJson().containsKey('deviceToken'), isFalse);
      expect(withToken(deviceToken: _push).toJson()['deviceToken'], _push);
    });

    test('a password account still sends its password and no idToken', () {
      final json = CreateAccountRequestModel.fromParams(
        sampleCreateAccount,
      ).toJson();

      expect(json['password'], _password);
      expect(json.containsKey('idToken'), isFalse);
      expect(json.containsKey('deviceToken'), isFalse);
    });

    test('asserts password xor idToken', () {
      expect(
        () => CreateAccountRequestModel(
          email: _email,
          userName: _email,
          firstName: 'Test',
          lastName: 'Student',
          phoneNumber: '+201000000000',
          password: _password,
          idToken: _idToken,
        ),
        throwsAssertionError,
      );
      expect(
        () => CreateAccountRequestModel(
          email: _email,
          userName: _email,
          firstName: 'Test',
          lastName: 'Student',
          phoneNumber: '+201000000000',
        ),
        throwsAssertionError,
      );
    });

    test('toString hides the token and the address', () {
      final text = withToken(deviceToken: _push).toString();

      expect(text, isNot(contains(_idToken)));
      expect(text, isNot(contains(_push)));
      expect(text, isNot(contains('example.com')));
    });
  });
}
