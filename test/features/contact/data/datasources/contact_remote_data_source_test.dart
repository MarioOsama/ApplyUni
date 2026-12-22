import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/request_extras.dart';
import 'package:apply_uni_app/features/contact/data/datasources/contact_remote_data_source.dart';
import 'package:apply_uni_app/features/contact/data/models/contact_request_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/fixture.dart';
import '../../../auth/auth_api_harness.dart';
import '../../contact_fixtures.dart';

const _request = ContactRequestModel(
  name: 'Layla Al-Sayed',
  phone: '+201001234567',
  message: 'Hello',
);

void main() {
  late AuthApiHarness api;
  late ContactRemoteDataSource remote;

  setUp(() {
    api = AuthApiHarness();
    remote = ContactRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  test("the endpoint is not public, so a session's token is sent", () {
    expect(ApiEndpoints.isPublic(ApiEndpoints.contactUs), isFalse);
  });

  test('the body is {name, phone, message} and nothing else', () {
    expect(_request.toJson(), {
      'name': 'Layla Al-Sayed',
      'phone': '+201001234567',
      'message': 'Hello',
    });
  });

  test('the request model hides its values from toString', () {
    expect('$_request', isNot(contains('Layla')));
    expect('$_request', isNot(contains('1234567')));
    expect('$_request', isNot(contains('Hello')));
  });

  group('with a session', () {
    setUp(
      () => when(api.secureStorage.readToken).thenAnswer((_) async => 'jwt'),
    );

    test('POSTs the body with the token and finishes', () async {
      api.adapter.enqueue(contactResponse('contact_success_200'));

      await remote.send(_request);

      final sent = api.adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, ApiEndpoints.contactUs);
      expect(sent.headers['Authorization'], 'Bearer jwt');
      expect(jsonDecode(utf8.decode(api.adapter.requestBodies.single)), {
        'name': 'Layla Al-Sayed',
        'phone': '+201001234567',
        'message': 'Hello',
      });
    });

    test('prod_contact_success_200 (prod, 2026-12-22): data true, the same '
        'reply as dev', () async {
      expect(
        fixture('contact/prod_contact_success_200.json'),
        fixture('contact/contact_success_200.json'),
      );
      api.adapter.enqueue(contactResponse('prod_contact_success_200'));

      await remote.send(_request);

      expect(api.adapter.requests.single.path, ApiEndpoints.contactUs);
    });

    test('the body is marked never to be logged', () async {
      api.adapter.enqueue(contactResponse('contact_success_200'));

      await remote.send(_request);

      expect(api.adapter.requests.single.extra[RequestExtras.logBody], isFalse);
    });

    test('a 200 whose data is not true is a ParseException', () async {
      api.adapter.enqueue(
        FakeResponse.json({'success': true, 'message': 'x', 'data': null}),
      );
      await expectLater(remote.send(_request), throwsA(isA<ParseException>()));
    });

    test('a 401 with a session is an UnauthorizedException, and the session '
        'ends', () async {
      api.adapter.enqueue(contactResponse('contact_no_session_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));

      await expectLater(
        remote.send(_request),
        throwsA(isA<UnauthorizedException>()),
      );
      await expired;
    });

    test('a 500 is a ServerException', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 500));
      await expectLater(
        remote.send(_request),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 500),
        ),
      );
    });

    test('a connection error is a NetworkException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(
        remote.send(_request),
        throwsA(isA<NetworkException>()),
      );
    });

    test('a receive timeout is a TimeoutException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );
      await expectLater(
        remote.send(_request),
        throwsA(isA<TimeoutException>()),
      );
    });
  });

  group('as a guest', () {
    test('no Authorization header goes out, the 401 is Unauthorized, and '
        'the session-expired flow stays quiet', () async {
      // The store holds no token: a guest.
      api.adapter.enqueue(contactResponse('contact_no_session_401'));
      var expiries = 0;
      final subscription = api.sessionExpired.stream.listen((_) => expiries++);
      addTearDown(subscription.cancel);

      await expectLater(
        remote.send(_request),
        throwsA(isA<UnauthorizedException>()),
      );
      await Future<void>.delayed(Duration.zero);

      final sent = api.adapter.requests.single;
      expect(
        sent.headers.keys.map((key) => key.toLowerCase()),
        isNot(contains('authorization')),
      );
      expect(expiries, 0);
    });
  });
}
