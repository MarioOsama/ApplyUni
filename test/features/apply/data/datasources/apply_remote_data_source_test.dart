import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// The real API stack over a scripted adapter (no real network, rule 9).
import '../../../auth/auth_api_harness.dart';
import '../../apply_fixtures.dart';

const _request = ApplyRequestModel(
  fullName: 'Devcheck Tester',
  phone: '+201012345678',
  programId: '29',
  programName: 'Diploma in Accounting',
  universityIds: [1, 5],
);

void main() {
  late AuthApiHarness api;
  late ApplyRemoteDataSource remote;

  setUp(() {
    api = AuthApiHarness();
    // A signed-in student: the call carries the session's token.
    when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
    remote = ApplyRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  test('apply_success_200: POST Application/apply with the JSON body and the '
      'token; the reply parses', () async {
    api.adapter.enqueue(applyResponse('apply_success_200'));

    final reply = await remote.submit(_request);

    expect(reply.id, '7324ca38-8512-4a58-963c-6a779ad0940a');
    expect(reply.universityIds, [1, 5]);
    final sent = api.adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, ApiEndpoints.applicationApply);
    expect(sent.headers['Authorization'], 'Bearer token');
    final body = sent.data is String
        ? jsonDecode(sent.data as String)
        : sent.data;
    expect(body, _request.toJson());
  });

  test('apply_updated_200 parses too', () async {
    api.adapter.enqueue(applyResponse('apply_updated_200'));
    final reply = await remote.submit(_request);
    expect(reply.universityIds, [5, 6]);
  });

  for (final name in [
    'apply_empty_body_400',
    'apply_no_universities_400',
    'apply_blank_name_400',
  ]) {
    test('$name → ValidationException with the server keys', () {
      api.adapter.enqueue(applyResponse(name));
      return expectLater(
        remote.submit(_request),
        throwsA(isA<ValidationException>()),
      );
    });
  }

  test('apply_unknown_university_400 → ServerException(400) with its '
      'message', () {
    api.adapter.enqueue(applyResponse('apply_unknown_university_400'));
    return expectLater(
      remote.submit(_request),
      throwsA(
        isA<ServerException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having(
              (e) => e.message,
              'message',
              'One or more selected universities were not found.',
            ),
      ),
    );
  });

  test('apply_country_code_500 → ServerException(500)', () {
    api.adapter.enqueue(applyResponse('apply_country_code_500'));
    return expectLater(
      remote.submit(_request),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500),
      ),
    );
  });

  test(
    'apply_no_token_401 → UnauthorizedException, and the session ends',
    () async {
      api.adapter.enqueue(applyResponse('apply_no_token_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));
      await expectLater(
        remote.submit(_request),
        throwsA(isA<UnauthorizedException>()),
      );
      await expired;
    },
  );

  group('getPastApplications (research R8)', () {
    test(
      'mine_one_200: GET Application/mine with the token; one record',
      () async {
        api.adapter.enqueue(applyResponse('mine_one_200'));

        final records = await remote.getPastApplications();

        expect(records.single.programId, '29');
        expect(records.single.uniId, '1,5');
        final sent = api.adapter.requests.single;
        expect(sent.method, 'GET');
        expect(sent.path, ApiEndpoints.applicationMine);
        expect(sent.headers['Authorization'], 'Bearer token');
      },
    );

    test(
      'mine_list_PROVISIONAL (PROVISIONAL list shape): two records',
      () async {
        api.adapter.enqueue(applyResponse('mine_list_PROVISIONAL'));
        expect(await remote.getPastApplications(), hasLength(2));
      },
    );

    test('mine_none_400 "No application yet." → an empty list', () async {
      api.adapter.enqueue(applyResponse('mine_none_400'));
      expect(await remote.getPastApplications(), isEmpty);
    });

    test('another 400 stays a ServerException', () {
      api.adapter.enqueue(applyResponse('apply_unknown_university_400'));
      return expectLater(
        remote.getPastApplications(),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 400),
        ),
      );
    });

    test('500 stays a ServerException', () {
      api.adapter.enqueue(applyResponse('apply_country_code_500'));
      return expectLater(
        remote.getPastApplications(),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 500),
        ),
      );
    });

    test('401 → UnauthorizedException', () {
      api.adapter.enqueue(applyResponse('apply_no_token_401'));
      return expectLater(
        remote.getPastApplications(),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });
}
