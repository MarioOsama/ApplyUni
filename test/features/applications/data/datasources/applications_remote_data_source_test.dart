import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/applications/data/datasources/applications_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// The real API stack over a scripted adapter (no real network, rule 9).
import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../auth/auth_api_harness.dart';
import '../../applications_fixtures.dart';

void main() {
  late AuthApiHarness api;
  late ApplicationsRemoteDataSource remote;

  setUp(() {
    api = AuthApiHarness();
    // A signed-in student: every call carries the session's token.
    when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
    remote = ApplicationsRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  group('getMine', () {
    test('mine_empty_200: GET Application/mine with the token; no '
        'applications', () async {
      api.adapter.enqueue(applicationsResponse('mine_empty_200'));

      final mine = await remote.getMine();

      expect(mine.applications, isEmpty);
      final sent = api.adapter.requests.single;
      expect(sent.method, 'GET');
      expect(sent.path, ApiEndpoints.applicationMine);
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test('mine_one_200: one application', () async {
      api.adapter.enqueue(applicationsResponse('mine_one_200'));
      final mine = await remote.getMine();
      expect(mine.applications, hasLength(1));
      expect(mine.toEntity().single.id, 25);
    });

    test(
      'prod_mine_empty_200 and prod_mine_one_200 (prod, 2026-12-22)',
      () async {
        api.adapter
          ..enqueue(applicationsResponse('prod_mine_empty_200'))
          ..enqueue(applicationsResponse('prod_mine_one_200'));
        expect((await remote.getMine()).applications, isEmpty);
        final mine = await remote.getMine();
        expect(mine.toEntity().single.id, 1);
        expect(mine.toEntity().single.universities, hasLength(2));
      },
    );

    test('mine_three_200: three applications, newest first', () async {
      api.adapter.enqueue(applicationsResponse('mine_three_200'));
      final mine = await remote.getMine();
      expect(mine.toEntity().map((a) => a.id), [8, 7, 6]);
    });

    // application_no_token_401 was captured on Application/{id}; the same
    // bare 401 is what the server answers without a session on any
    // authenticated endpoint, so it stands in for `mine`.
    test('a 401 → UnauthorizedException, and the session ends', () async {
      api.adapter.enqueue(applicationsResponse('application_no_token_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));
      await expectLater(
        remote.getMine(),
        throwsA(isA<UnauthorizedException>()),
      );
      await expired;
    });

    test('a connection error → NetworkException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(remote.getMine(), throwsA(isA<NetworkException>()));
    });

    test('a receive timeout → TimeoutException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );
      await expectLater(remote.getMine(), throwsA(isA<TimeoutException>()));
    });

    test(
      'a body that is not the applications object → ParseException',
      () async {
        api.adapter.enqueue(
          FakeResponse.json({'success': true, 'message': '', 'data': 'nope'}),
        );
        await expectLater(remote.getMine(), throwsA(isA<ParseException>()));
      },
    );
  });

  group('getApplication', () {
    test('application_by_id_200: GET Application/25 with the token; one '
        'application', () async {
      api.adapter.enqueue(applicationsResponse('application_by_id_200'));

      final application = await remote.getApplication(25);

      expect(application.applicationId, 25);
      expect(application.department.id, 1);
      expect(application.items, hasLength(1));
      final sent = api.adapter.requests.single;
      expect(sent.method, 'GET');
      expect(sent.path, '/api/Application/25');
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test(
      'prod_application_by_id_200 (prod, 2026-12-22): GET Application/1',
      () async {
        api.adapter.enqueue(applicationsResponse('prod_application_by_id_200'));
        final application = await remote.getApplication(1);
        expect(application.applicationId, 1);
        expect(application.items, hasLength(2));
        expect(api.adapter.requests.single.path, '/api/Application/1');
      },
    );

    test('application_by_id_404 → ServerException(404)', () async {
      api.adapter.enqueue(applicationsResponse('application_by_id_404'));
      await expectLater(
        remote.getApplication(99999999),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 404),
        ),
      );
    });

    test('a 401 → UnauthorizedException', () async {
      api.adapter.enqueue(applicationsResponse('application_no_token_401'));
      await expectLater(
        remote.getApplication(25),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('a connection error → NetworkException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(
        remote.getApplication(25),
        throwsA(isA<NetworkException>()),
      );
    });

    test('a body that is not an application object → ParseException', () async {
      api.adapter.enqueue(
        FakeResponse.json({'success': true, 'message': '', 'data': 'nope'}),
      );
      await expectLater(
        remote.getApplication(25),
        throwsA(isA<ParseException>()),
      );
    });
  });
}
