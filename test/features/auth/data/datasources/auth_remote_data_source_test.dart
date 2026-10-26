import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_request_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';

void main() {
  // Storage is empty: sign-out clears it before it calls logout.
  late AuthApiHarness api;
  late FakeHttpClientAdapter adapter;
  late AuthRemoteDataSource remote;

  final login = LoginRequestModel.fromParams(sampleSignIn);
  final create = CreateAccountRequestModel.fromParams(sampleCreateAccount);

  setUp(() {
    api = AuthApiHarness();
    adapter = api.adapter;
    remote = AuthRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  Object? sentBody() => jsonDecode(utf8.decode(adapter.requestBodies.single));

  group('login', () {
    test('login_success_200 → the parsed reply', () async {
      adapter.enqueue(authFakeResponse('login_success_200'));

      final reply = await remote.login(login);

      expect(reply.token, fixtureToken);
      expect(reply.user.id, sampleUserId);
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, ApiEndpoints.authLogin);
      expect(request.headers.containsKey('Authorization'), isFalse);
      expect(sentBody(), login.toJson());
    });

    for (final name in [
      'login_invalid_credentials_400',
      'login_wrong_password_400',
    ]) {
      test('$name → ServerException(400) with the message', () async {
        adapter.enqueue(authFakeResponse(name));

        await expectLater(
          remote.login(login),
          throwsA(
            isA<ServerException>()
                .having((e) => e.statusCode, 'statusCode', 400)
                .having((e) => e.message, 'message', isNotNull),
          ),
        );
      });
    }

    test('login_validation_400 → ValidationException(Email, Password)', () {
      adapter.enqueue(authFakeResponse('login_validation_400'));

      return expectLater(
        remote.login(login),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.fieldErrors.keys,
            'fields',
            unorderedEquals(['Email', 'Password']),
          ),
        ),
      );
    });

    test('a 429 → ServerException(429)', () {
      adapter.enqueue(const FakeResponse(statusCode: 429));

      return expectLater(
        remote.login(login),
        throwsA(isA<ServerException>().having((e) => e.statusCode, 's', 429)),
      );
    });
  });

  group('create', () {
    test('create_success_200 → the parsed reply', () async {
      adapter.enqueue(authFakeResponse('create_success_200'));

      final reply = await remote.create(create);

      expect(reply.id, sampleUserId);
      expect(adapter.requests.single.path, ApiEndpoints.authCreate);
      expect(sentBody(), create.toJson());
    });

    test('create_email_taken_400 → ServerException(400) with the message', () {
      adapter.enqueue(authFakeResponse('create_email_taken_400'));

      return expectLater(
        remote.create(create),
        throwsA(
          isA<ServerException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having(
                (e) => e.message,
                'message',
                'User with this email already exists.',
              ),
        ),
      );
    });

    test('create_validation_400 → ValidationException with its 5 keys', () {
      adapter.enqueue(authFakeResponse('create_validation_400'));

      return expectLater(
        remote.create(create),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.fieldErrors.keys,
            'fields',
            unorderedEquals([
              'Email',
              'LastName',
              'Password',
              'UserName',
              'FirstName',
            ]),
          ),
        ),
      );
    });

    test('a 200 whose data is not an object → ParseException', () {
      adapter.enqueue(
        FakeResponse.json(const {'success': true, 'message': '', 'data': 1}),
      );

      return expectLater(
        remote.create(create),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('logout', () {
    for (final name in ['logout_with_token_302', 'logout_no_token_302']) {
      test('$name → UnknownException', () {
        adapter.enqueue(authFakeResponse(name));

        return expectLater(
          remote.logout('the.old.token'),
          throwsA(isA<UnknownException>()),
        );
      });
    }

    test('sends the given token and the JSON string ""', () async {
      adapter.enqueue(FakeResponse.json(null));

      await remote.logout('the.old.token');

      final request = adapter.requests.single;
      expect(request.path, ApiEndpoints.authLogout);
      expect(request.headers['Authorization'], 'Bearer the.old.token');
      expect(utf8.decode(adapter.requestBodies.single), '""');
    });
  });
}
