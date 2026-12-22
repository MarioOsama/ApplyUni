import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/request_extras.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// The real API stack over a scripted adapter (no real network, rule 9).
import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../auth/auth_api_harness.dart';
import '../../notifications_fixtures.dart';

void main() {
  late AuthApiHarness api;
  late NotificationsRemoteDataSource remote;

  setUp(() {
    api = AuthApiHarness();
    // A signed-in student: every call carries the session's token.
    when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
    remote = NotificationsRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  Matcher serverError(int status) => throwsA(
    isA<ServerException>().having((e) => e.statusCode, 'statusCode', status),
  );

  group('list', () {
    test('list_empty_200: GET with the token, counted in the log, no '
        'items', () async {
      api.adapter.enqueue(notificationsResponse('list_empty_200'));

      final list = await remote.list();

      expect(list.items, isEmpty);
      expect(list.skipped, 0);
      final sent = api.adapter.requests.single;
      expect(sent.method, 'GET');
      expect(sent.path, ApiEndpoints.notificationsList);
      expect(sent.headers['Authorization'], 'Bearer token');
      expect(sent.extra[RequestExtras.logResponse], 'count');
    });

    test(
      'list_provisional_200 (edge cases): five kept, two skipped',
      () async {
        api.adapter.enqueue(notificationsResponse('list_provisional_200'));

        final list = await remote.list();

        expect(list.items.map((m) => m.id), [101, 102, 103, 104, 105]);
        expect(list.skipped, 2);
      },
    );

    test('list_dev_200 (real capture): both items kept', () async {
      api.adapter.enqueue(notificationsResponse('list_dev_200'));

      final list = await remote.list();

      expect(list.items.map((m) => m.id), [2, 1]);
      expect(list.skipped, 0);
    });

    test(
      'prod_list_200 (prod, 2026-12-22): the Welcome item is kept',
      () async {
        api.adapter.enqueue(notificationsResponse('prod_list_200'));

        final list = await remote.list();

        expect(list.items.map((m) => m.id), [1742393]);
        expect(list.skipped, 0);
      },
    );

    test('list_no_token_401 → UnauthorizedException, and the session '
        'ends', () async {
      api.adapter.enqueue(notificationsResponse('list_no_token_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));

      await expectLater(remote.list(), throwsA(isA<UnauthorizedException>()));
      await expired;
    });

    test('a reply whose data is not a list → ParseException', () async {
      api.adapter.enqueue(
        FakeResponse.json({'success': true, 'message': '', 'data': null}),
      );
      await expectLater(remote.list(), throwsA(isA<ParseException>()));
    });

    test('a 500 → ServerException(500)', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 500));
      await expectLater(remote.list(), serverError(500));
    });

    test('a connection error → NetworkException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(remote.list(), throwsA(isA<NetworkException>()));
    });

    test('a receive timeout → TimeoutException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );
      await expectLater(remote.list(), throwsA(isA<TimeoutException>()));
    });
  });

  group('markRead', () {
    test('read_provisional_200 (PROVISIONAL R3): POST ?id= with the token '
        'and no body; done', () async {
      api.adapter.enqueue(notificationsResponse('read_provisional_200'));

      await remote.markRead(102);

      final sent = api.adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, ApiEndpoints.notificationsRead);
      expect(sent.uri.queryParameters, {'id': '102'});
      expect(sent.headers['Authorization'], 'Bearer token');
      expect(sent.data, isNull);
      expect(api.adapter.requestBodies.single, isEmpty);
      expect(sent.extra[RequestExtras.logResponse], 'count');
    });

    test('prod_read_200 (prod, 2026-12-22): success true and data true is '
        'done; POST ?id= with the token and no body', () async {
      api.adapter.enqueue(notificationsResponse('prod_read_200'));

      await remote.markRead(1742393);

      final sent = api.adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, ApiEndpoints.notificationsRead);
      expect(sent.uri.queryParameters, {'id': '1742393'});
      expect(sent.headers['Authorization'], 'Bearer token');
      expect(api.adapter.requestBodies.single, isEmpty);
    });

    test('an empty 2xx body is done (PROVISIONAL R3)', () async {
      api.adapter.enqueue(const FakeResponse());
      await remote.markRead(1);
    });

    test('a 2xx with success:true and data is done', () async {
      api.adapter.enqueue(
        FakeResponse.json({'success': true, 'message': 'ok', 'data': true}),
      );
      await remote.markRead(1);
    });

    test('a 2xx with success:false → ServerException', () async {
      api.adapter.enqueue(
        FakeResponse.json({'success': false, 'message': 'x', 'data': null}),
      );
      await expectLater(remote.markRead(1), serverError(200));
    });

    test('a 2xx with a body that is not the envelope → ServerException, '
        'so the row rolls back', () async {
      api.adapter.enqueue(FakeResponse.json(<String, Object?>{'ok': 1}));
      await expectLater(remote.markRead(1), serverError(200));
    });

    test('read_not_found_400 → ServerException(400) with the captured '
        'message', () async {
      api.adapter.enqueue(notificationsResponse('read_not_found_400'));
      await expectLater(
        remote.markRead(999999),
        throwsA(
          isA<ServerException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.message, 'message', 'Notification not found'),
        ),
      );
    });

    test('read_no_token_401 → UnauthorizedException', () async {
      api.adapter.enqueue(notificationsResponse('read_no_token_401'));
      await expectLater(
        remote.markRead(1),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('a 500 → ServerException(500)', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 500));
      await expectLater(remote.markRead(1), serverError(500));
    });

    test('a connection error → NetworkException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(remote.markRead(1), throwsA(isA<NetworkException>()));
    });

    test('a receive timeout → TimeoutException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );
      await expectLater(remote.markRead(1), throwsA(isA<TimeoutException>()));
    });
  });
}
