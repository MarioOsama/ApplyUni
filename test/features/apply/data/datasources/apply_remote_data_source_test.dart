import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// The real API stack over a scripted adapter (no real network, rule 9).
import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../auth/auth_api_harness.dart';
import '../../apply_fixtures.dart';

const _request = ApplyRequestModel(
  fullName: 'Devcheck Tester',
  phone: '+201012345678',
  countryCode: 'EG',
  departmentId: 1,
  items: [
    ApplyRequestItemModel(programId: 29, universityId: 1),
    ApplyRequestItemModel(programId: 272, universityId: 7),
  ],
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

    expect(reply.applicationId, 6);
    expect(reply.universityIds, [1, 7]);
    final sent = api.adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, ApiEndpoints.applicationApply);
    expect(sent.headers['Authorization'], 'Bearer token');
    final body = sent.data is String
        ? jsonDecode(sent.data as String)
        : sent.data;
    expect(body, _request.toJson());
    // The key is always there (research R17).
    expect((body as Map<String, Object?>)['countryCode'], 'EG');
  });

  test('prod_apply_success_200 (prod, 2026-12-22): the reply parses', () async {
    api.adapter.enqueue(applyResponse('prod_apply_success_200'));
    final reply = await remote.submit(_request);
    expect(reply.applicationId, 1);
    expect(reply.universityIds, [1, 32]);
  });

  test('apply_country_code_200: the send with countryCode EG is accepted and '
      'its reply parses', () async {
    api.adapter.enqueue(applyResponse('apply_country_code_200'));
    final reply = await remote.submit(_request);
    expect(reply.applicationId, 17);
    expect(reply.universityIds, [1]);
  });

  test('apply_duplicate_200 parses too: a new application', () async {
    api.adapter.enqueue(applyResponse('apply_duplicate_200'));
    final reply = await remote.submit(_request);
    expect(reply.applicationId, 8);
  });

  const messages = {
    'apply_empty_items_400': 'Select at least one program and university.',
    'apply_old_body_400': 'Select at least one program and university.',
    'apply_blank_name_400': 'Full name is required.',
    'apply_unknown_university_400':
        'Invalid items: (programId 29, universityId 99999): '
        'university not found.',
    'apply_unknown_programme_400':
        'Invalid items: (programId 9999999, universityId 1): '
        'program not found.',
    'apply_mismatch_400':
        'Invalid items: (programId 272, universityId 1): '
        'program does not belong to this university.',
    'apply_mixed_department_400':
        'Invalid items: (programId 1784, universityId 19): '
        'program does not belong to department 6.',
    'apply_country_code_400': "Unknown country code 'EG'.",
  };
  for (final MapEntry(key: name, value: message) in messages.entries) {
    test('$name → ServerException(400) with the server message', () {
      api.adapter.enqueue(applyResponse(name));
      return expectLater(
        remote.submit(_request),
        throwsA(
          isA<ServerException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.message, 'message', message),
        ),
      );
    });
  }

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

  group('getPastApplications (research R16)', () {
    test('mine_one_200: GET Application/mine with the token; one '
        'application', () async {
      api.adapter.enqueue(applyResponse('mine_one_200'));

      final records = await remote.getPastApplications();

      expect(records.single.applicationId, 6);
      expect(records.single.items.map((i) => i.universityId), [1, 7]);
      final sent = api.adapter.requests.single;
      expect(sent.method, 'GET');
      expect(sent.path, ApiEndpoints.applicationMine);
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test('mine_three_200: three applications, newest first', () async {
      api.adapter.enqueue(applyResponse('mine_three_200'));
      final records = await remote.getPastApplications();
      expect(records.map((r) => r.applicationId), [8, 7, 6]);
    });

    test('mine_empty_200: 200 and an empty list, not a failure', () async {
      api.adapter.enqueue(applyResponse('mine_empty_200'));
      expect(await remote.getPastApplications(), isEmpty);
    });

    test('a 400 is a ServerException, whatever its message', () {
      api.adapter.enqueue(applyResponse('apply_blank_name_400'));
      return expectLater(
        remote.getPastApplications(),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 400),
        ),
      );
    });

    test('a 200 without the applications list is a ParseException', () {
      api.adapter.enqueue(applyResponse('apply_success_200'));
      return expectLater(
        remote.getPastApplications(),
        throwsA(isA<ParseException>()),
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

  group('getCountries (research R17)', () {
    test('countries_200: GET Dropdowns/Countries with the token; 239 '
        'countries', () async {
      api.adapter.enqueue(applyResponse('countries_200'));

      final countries = await remote.getCountries();

      expect(countries, hasLength(239));
      expect(countries.first.id, 'AD');
      expect(countries.last.id, 'ZW');
      expect(countries.any((c) => c.id == 'KSA'), isFalse);
      final sent = api.adapter.requests.single;
      expect(sent.method, 'GET');
      expect(sent.path, ApiEndpoints.dropdownCountries);
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test('prod_countries_200 (prod, 2026-12-22): 239 countries', () async {
      api.adapter.enqueue(applyResponse('prod_countries_200'));
      final countries = await remote.getCountries();
      expect(countries, hasLength(239));
      expect(countries.first.id, 'AD');
      expect(countries.last.id, 'ZW');
    });

    test('an empty data is an empty list, not a failure', () async {
      api.adapter.enqueue(
        FakeResponse.json({'success': true, 'message': '', 'data': <Object>[]}),
      );
      expect(await remote.getCountries(), isEmpty);
    });

    test('a data that is not a list is a ParseException', () {
      api.adapter.enqueue(applyResponse('apply_country_code_200'));
      return expectLater(
        remote.getCountries(),
        throwsA(isA<ParseException>()),
      );
    });

    test('401 → UnauthorizedException', () {
      api.adapter.enqueue(applyResponse('apply_no_token_401'));
      return expectLater(
        remote.getCountries(),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });
}
