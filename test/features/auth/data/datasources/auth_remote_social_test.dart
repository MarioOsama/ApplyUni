import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/request_extras.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/remove_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_link_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_response_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/fixture.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';

// Fake values only: nothing here is a real token or account.
const String _idToken = 'fake-id-token-sentinel';
const String _push = 'fake-push-address';
const String _password = ' Pa55 word ';
const String _bearer = 'the.session.token';

// Spec 009's provider endpoints, replayed from the captures of 2026-12-09
// (`test/fixtures/api/social/` and `account/`, contracts/account-api.md).
void main() {
  late AuthApiHarness api;
  late FakeHttpClientAdapter adapter;
  late AuthRemoteDataSource remote;

  setUp(() {
    api = AuthApiHarness();
    adapter = api.adapter;
    remote = AuthRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  Map<String, dynamic> sentBody() =>
      jsonDecode(utf8.decode(adapter.requestBodies.single))
          as Map<String, dynamic>;

  Matcher serverError(String message) => throwsA(
    isA<ServerException>()
        .having((e) => e.statusCode, 'statusCode', 400)
        .having((e) => e.message, 'message', message),
  );

  Matcher fieldErrors(List<String> keys) => throwsA(
    isA<ValidationException>().having(
      (e) => e.fieldErrors.keys,
      'fields',
      unorderedEquals(keys),
    ),
  );

  String messageOf(String path) =>
      (fixture(path)['body']! as Map<String, Object?>)['message']! as String;

  group('socialLogin', () {
    const request = SocialLoginRequestModel(
      idToken: _idToken,
      deviceToken: _push,
    );

    final replies = {
      'social_login_logged_in_200': SocialLoginStatus.loggedIn,
      'social_login_registration_required_200':
          SocialLoginStatus.registrationRequired,
      'social_login_link_required_200': SocialLoginStatus.linkRequired,
      'social_login_after_remove_200': SocialLoginStatus.registrationRequired,
    };

    for (final MapEntry(:key, :value) in replies.entries) {
      test('$key → the parsed reply, $value', () async {
        adapter.enqueue(socialFakeResponse(key));

        final reply = await remote.socialLogin(request);

        expect(reply.status, value);
        expect(reply.login != null, value == SocialLoginStatus.loggedIn);
      });
    }

    test('POSTs the token and the address, with no session header', () async {
      adapter.enqueue(socialFakeResponse('social_login_logged_in_200'));

      await remote.socialLogin(request);

      final sent = adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, ApiEndpoints.authSocialLogin);
      expect(sent.headers.containsKey('Authorization'), isFalse);
      expect(sentBody(), {'idToken': _idToken, 'deviceToken': _push});
    });

    test('leaves deviceToken out when there is none', () async {
      adapter.enqueue(socialFakeResponse('social_login_logged_in_200'));

      await remote.socialLogin(
        const SocialLoginRequestModel(idToken: _idToken),
      );

      expect(sentBody(), {'idToken': _idToken});
    });

    test('the body is marked never to be logged (R19)', () async {
      adapter.enqueue(socialFakeResponse('social_login_logged_in_200'));

      await remote.socialLogin(request);

      expect(adapter.requests.single.extra[RequestExtras.logBody], isFalse);
    });

    test('social_login_invalid_token_400 → ServerException(400)', () {
      adapter.enqueue(socialFakeResponse('social_login_invalid_token_400'));

      return expectLater(
        remote.socialLogin(request),
        serverError('Social sign-in failed. Please try again.'),
      );
    });

    test('social_login_validation_400 → ValidationException(IdToken)', () {
      adapter.enqueue(socialFakeResponse('social_login_validation_400'));

      return expectLater(remote.socialLogin(request), fieldErrors(['IdToken']));
    });

    test('a 401 → UnauthorizedException', () {
      adapter.enqueue(accountFakeResponse('remove_account_no_session_401'));

      return expectLater(
        remote.socialLogin(request),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('a 500 → ServerException(500)', () {
      adapter.enqueue(const FakeResponse(statusCode: 500));

      return expectLater(
        remote.socialLogin(request),
        throwsA(isA<ServerException>().having((e) => e.statusCode, 's', 500)),
      );
    });

    test('a 200 whose data is not an object → ParseException', () {
      adapter.enqueue(
        FakeResponse.json(const {'success': true, 'message': '', 'data': 1}),
      );

      return expectLater(
        remote.socialLogin(request),
        throwsA(isA<ParseException>()),
      );
    });

    test('a LoggedIn whose login is malformed → ParseException', () {
      adapter.enqueue(
        FakeResponse.json(const {
          'success': true,
          'message': '',
          'data': {
            'status': 'LoggedIn',
            'provider': 'google.com',
            'login': {'token': 1},
          },
        }),
      );

      return expectLater(
        remote.socialLogin(request),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('socialLink', () {
    const request = SocialLinkRequestModel(
      idToken: _idToken,
      password: _password,
    );

    for (final name in [
      'social_link_logged_in_200',
      'social_link_already_linked_200',
    ]) {
      test('$name → a signed-in reply with hasPassword true', () async {
        adapter.enqueue(socialFakeResponse(name));

        final reply = await remote.socialLink(request);

        expect(reply.status, SocialLoginStatus.loggedIn);
        expect(reply.login!.hasPassword, isTrue);
      });
    }

    test(
      'POSTs idToken and password, with no header without a bearer',
      () async {
        adapter.enqueue(socialFakeResponse('social_link_logged_in_200'));

        await remote.socialLink(request);

        final sent = adapter.requests.single;
        expect(sent.path, ApiEndpoints.authSocialLink);
        expect(sent.headers.containsKey('Authorization'), isFalse);
        expect(sentBody(), {'idToken': _idToken, 'password': _password});
      },
    );

    test('sends the email of A.23 and the address when given', () async {
      adapter.enqueue(socialFakeResponse('social_link_logged_in_200'));

      await remote.socialLink(
        const SocialLinkRequestModel(
          idToken: _idToken,
          password: _password,
          email: 'other@example.com',
          deviceToken: _push,
        ),
      );

      expect(sentBody(), {
        'idToken': _idToken,
        'password': _password,
        'email': 'other@example.com',
        'deviceToken': _push,
      });
    });

    test('Connect sends the given bearer token', () async {
      adapter.enqueue(socialFakeResponse('social_link_logged_in_200'));

      await remote.socialLink(request, bearer: _bearer);

      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer $_bearer',
      );
    });

    test('the body is marked never to be logged (R19)', () async {
      adapter.enqueue(socialFakeResponse('social_link_logged_in_200'));

      await remote.socialLink(request);

      expect(adapter.requests.single.extra[RequestExtras.logBody], isFalse);
    });

    for (final name in [
      'social_link_wrong_password_400',
      'social_link_other_email_400',
      'social_link_linked_elsewhere_400',
      'social_link_invalid_token_400',
    ]) {
      test('$name → ServerException(400) with its message', () {
        adapter.enqueue(socialFakeResponse(name));

        return expectLater(
          remote.socialLink(request),
          serverError(messageOf('social/$name.json')),
        );
      });
    }

    test('social_link_validation_400 → ValidationException', () {
      adapter.enqueue(socialFakeResponse('social_link_validation_400'));

      return expectLater(
        remote.socialLink(request),
        fieldErrors(['IdToken', 'Password']),
      );
    });

    test('a 401 → UnauthorizedException', () {
      adapter.enqueue(accountFakeResponse('remove_account_no_session_401'));

      return expectLater(
        remote.socialLink(request, bearer: _bearer),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });

  group('createWithToken', () {
    final request = CreateAccountRequestModel.withIdToken(
      email: 'student@example.com',
      firstName: 'Test',
      lastName: 'Student',
      phoneNumber: '+201000000000',
      idToken: _idToken,
      deviceToken: _push,
    );

    test('create_with_token_logged_in_200 → signed in, no password', () async {
      adapter.enqueue(socialFakeResponse('create_with_token_logged_in_200'));

      final reply = await remote.createWithToken(request);

      expect(reply.status, SocialLoginStatus.loggedIn);
      expect(reply.login!.hasPassword, isFalse);
      final sent = adapter.requests.single;
      expect(sent.path, ApiEndpoints.authCreate);
      expect(sent.extra[RequestExtras.logBody], isFalse);
      expect(sentBody(), request.toJson());
      expect(sentBody().containsKey('password'), isFalse);
      expect(sentBody()['idToken'], _idToken);
    });

    test('create_with_token_phone_taken_400 → ServerException(400)', () {
      adapter.enqueue(socialFakeResponse('create_with_token_phone_taken_400'));

      return expectLater(
        remote.createWithToken(request),
        serverError('User with this phone number already exists.'),
      );
    });

    test('create keeps its reply and no longer logs its body', () async {
      adapter.enqueue(authFakeResponse('create_success_200'));

      final reply = await remote.create(
        const CreateAccountRequestModel(
          email: 'student@example.com',
          userName: 'student@example.com',
          firstName: 'Test',
          lastName: 'Student',
          phoneNumber: '+201000000000',
          password: _password,
        ),
      );

      expect(reply.id, isNotEmpty);
      expect(adapter.requests.single.extra[RequestExtras.logBody], isFalse);
      expect(sentBody()['password'], _password);
    });
  });

  group('receive timeout (P15-14, approved 2026-12-12)', () {
    const timeout = AuthRemoteDataSource.authWriteReceiveTimeout;

    test('the wait is 60 s', () {
      expect(timeout, const Duration(seconds: 60));
    });

    test('socialLogin waits for it', () async {
      adapter.enqueue(socialFakeResponse('social_login_logged_in_200'));

      await remote.socialLogin(
        const SocialLoginRequestModel(idToken: _idToken),
      );

      expect(adapter.requests.single.receiveTimeout, timeout);
    });

    test('socialLink waits for it, with or without a bearer', () async {
      const request = SocialLinkRequestModel(
        idToken: _idToken,
        password: _password,
      );
      adapter
        ..enqueue(socialFakeResponse('social_link_logged_in_200'))
        ..enqueue(socialFakeResponse('social_link_logged_in_200'));

      await remote.socialLink(request);
      await remote.socialLink(request, bearer: _bearer);

      expect(adapter.requests.map((r) => r.receiveTimeout), [timeout, timeout]);
    });

    test('createWithToken waits for it', () async {
      adapter.enqueue(socialFakeResponse('create_with_token_logged_in_200'));

      await remote.createWithToken(
        CreateAccountRequestModel.withIdToken(
          email: 'student@example.com',
          firstName: 'Test',
          lastName: 'Student',
          phoneNumber: '+201000000000',
          idToken: _idToken,
        ),
      );

      expect(adapter.requests.single.receiveTimeout, timeout);
    });

    test('removeAccount and logout keep the 30 s default', () async {
      adapter
        ..enqueue(accountFakeResponse('remove_account_with_token_200'))
        ..enqueue(authFakeResponse('logout_success_200'));

      await remote.removeAccount(
        const RemoveAccountRequestModel.idToken(_idToken),
        _bearer,
      );
      await remote.logout(_bearer, null);

      expect(adapter.requests.map((r) => r.receiveTimeout), [
        const Duration(seconds: 30),
        const Duration(seconds: 30),
      ]);
    });
  });

  group('removeAccount', () {
    const withToken = RemoveAccountRequestModel.idToken(_idToken);
    const withPassword = RemoveAccountRequestModel.password(_password);

    test('remove_account_with_token_200 completes with one key', () async {
      adapter.enqueue(accountFakeResponse('remove_account_with_token_200'));

      await remote.removeAccount(withToken, _bearer);

      final sent = adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, ApiEndpoints.authRemoveAccount);
      expect(sent.headers['Authorization'], 'Bearer $_bearer');
      expect(sent.extra[RequestExtras.logBody], isFalse);
      expect(sentBody(), {'idToken': _idToken});
    });

    test('remove_account_success_200 completes with the password', () async {
      adapter.enqueue(accountFakeResponse('remove_account_success_200'));

      await remote.removeAccount(withPassword, _bearer);

      expect(sentBody(), {'password': _password});
    });

    test('remove_account_wrong_password_400 → ServerException(400)', () {
      adapter.enqueue(
        accountFakeResponse('remove_account_wrong_password_400'),
      );

      return expectLater(
        remote.removeAccount(withPassword, _bearer),
        serverError('Incorrect password.'),
      );
    });

    test('remove_account_wrong_account_400 → ServerException(400) '
        '(captured)', () {
      adapter.enqueue(
        accountFakeResponse('remove_account_wrong_account_400'),
      );

      return expectLater(
        remote.removeAccount(withToken, _bearer),
        serverError('Please sign in again to confirm the deletion.'),
      );
    });

    test('remove_account_no_session_401 → UnauthorizedException', () {
      adapter.enqueue(accountFakeResponse('remove_account_no_session_401'));

      return expectLater(
        remote.removeAccount(withToken, _bearer),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('a 200 whose data is not true → ParseException', () {
      adapter.enqueue(
        FakeResponse.json(const {
          'success': true,
          'message': 'Account removed successfully',
          'data': false,
        }),
      );

      return expectLater(
        remote.removeAccount(withToken, _bearer),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('logout after spec 009 (auth/logout_success_200)', () {
    test('the 200 reply of 2026-12-09 completes without error', () {
      adapter.enqueue(authFakeResponse('logout_success_200'));

      return expectLater(remote.logout(_bearer, null), completes);
    });

    test('prod_logout_200 (prod, 2026-12-22): the same 200 reply completes '
        'and equals the dev one', () {
      expect(
        authFixture('prod_logout_200'),
        authFixture('logout_success_200'),
      );
      adapter.enqueue(authFakeResponse('prod_logout_200'));

      return expectLater(remote.logout(_bearer, null), completes);
    });
  });
}
