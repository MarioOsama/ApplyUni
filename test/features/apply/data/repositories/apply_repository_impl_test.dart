import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:apply_uni_app/features/apply/data/repositories/apply_repository_impl.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/mocks.dart';
import '../../../auth/auth_api_harness.dart';
import '../../apply_fixtures.dart';

class _MockRemote extends Mock implements ApplyRemoteDataSource {}

class _FakeRequest extends Fake implements ApplyRequestModel {}

final ApplyParams _params = ApplyParams(
  fullName: 'Devcheck Tester',
  phoneE164: '+201012345678',
  departmentId: 1,
  countryCode: 'EG',
  items: const [
    ApplyItem(programmeId: 29, universityId: 1),
    ApplyItem(programmeId: 272, universityId: 7),
  ],
);

void main() {
  setUpAll(() => registerFallbackValue(_FakeRequest()));

  group('over the captured replies (research R16)', () {
    late AuthApiHarness api;
    late ApplyRepositoryImpl repository;
    late MockAppLogger logger;

    setUp(() {
      api = AuthApiHarness();
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      logger = MockAppLogger();
      repository = ApplyRepositoryImpl(
        remote: ApplyRemoteDataSource(api.client),
        logger: logger,
      );
    });

    tearDown(() => api.dispose());

    Future<Either<Failure, ApplyOutcome>> reply(String name) {
      api.adapter.enqueue(applyResponse(name));
      return repository.submit(_params);
    }

    test('apply_success_200 → ApplicationSent with the id and the '
        'universities', () async {
      expect(
        await reply('apply_success_200'),
        Right<Failure, ApplyOutcome>(
          ApplicationSent(applicationId: 6, universityIds: const [1, 7]),
        ),
      );
    });

    test('apply_duplicate_200 → ApplicationSent, a new id', () async {
      expect(
        await reply('apply_duplicate_200'),
        Right<Failure, ApplyOutcome>(
          ApplicationSent(applicationId: 8, universityIds: const [1, 7]),
        ),
      );
    });

    for (final name in [
      'apply_unknown_university_400',
      'apply_unknown_programme_400',
    ]) {
      test('$name → UniversitiesGone', () async {
        expect(
          await reply(name),
          const Right<Failure, ApplyOutcome>(UniversitiesGone()),
        );
      });
    }

    test('apply_blank_name_400 → ValidationFailure keyed fullName', () async {
      expect(
        await reply('apply_blank_name_400'),
        const Left<Failure, ApplyOutcome>(
          ValidationFailure(
            fieldErrors: {
              'fullName': ['Full name is required.'],
            },
          ),
        ),
      );
    });

    for (final name in ['apply_empty_items_400', 'apply_old_body_400']) {
      test('$name → ValidationFailure keyed universities', () async {
        expect(
          await reply(name),
          const Left<Failure, ApplyOutcome>(
            ValidationFailure(
              fieldErrors: {
                'universities': [
                  'Select at least one program and university.',
                ],
              },
            ),
          ),
        );
      });
    }

    const serverMessages = {
      'apply_mismatch_400':
          'Invalid items: (programId 272, universityId 1): '
          'program does not belong to this university.',
      'apply_mixed_department_400':
          'Invalid items: (programId 1784, universityId 19): '
          'program does not belong to department 6.',
    };
    for (final MapEntry(key: name, value: message) in serverMessages.entries) {
      test('$name → ServerFailure(400), kept as a failure', () async {
        expect(
          await reply(name),
          Left<Failure, ApplyOutcome>(
            ServerFailure(statusCode: 400, message: message),
          ),
        );
      });
    }

    test('apply_country_code_400 → ValidationFailure keyed country', () async {
      expect(
        await reply('apply_country_code_400'),
        const Left<Failure, ApplyOutcome>(
          ValidationFailure(
            fieldErrors: {
              'country': ["Unknown country code 'EG'."],
            },
          ),
        ),
      );
    });

    test('the unknown-country message is matched by its prefix, in any '
        'case', () async {
      api.adapter.enqueue(
        FakeResponse.json(
          {
            'success': false,
            'message': "UNKNOWN COUNTRY CODE 'XX'.",
            'data': null,
          },
          statusCode: 400,
        ),
      );
      final failure = (await repository.submit(_params)).getLeft().toNullable();
      expect(failure, isA<ValidationFailure>());
      expect((failure! as ValidationFailure).fieldErrors.keys, ['country']);
    });

    test('apply_country_code_200 → ApplicationSent', () async {
      expect(
        await reply('apply_country_code_200'),
        Right<Failure, ApplyOutcome>(
          ApplicationSent(applicationId: 17, universityIds: const [1]),
        ),
      );
    });

    test('the "Invalid items" rule needs the whole reason: other reasons '
        'are failures', () async {
      api.adapter.enqueue(
        FakeResponse.json(
          {
            'success': false,
            'message':
                'Invalid items: (programId 1, universityId 2): university '
                'not found. Try later.',
            'data': null,
          },
          statusCode: 400,
        ),
      );
      final result = await repository.submit(_params);
      expect(result.getLeft().toNullable(), isA<ServerFailure>());
    });

    test('a 400 problem+json keeps its ValidationFailure, keys '
        'lower-camel', () async {
      api.adapter.enqueue(
        const FakeResponse(
          statusCode: 400,
          headers: {
            'content-type': ['application/problem+json; charset=utf-8'],
          },
          body:
              '{"errors":{"FullName":["Required"],"Phone":["Bad"]},'
              '"traceId":"t"}',
        ),
      );
      final failure = (await repository.submit(_params)).getLeft().toNullable();
      expect(failure, isA<ValidationFailure>());
      expect((failure! as ValidationFailure).fieldErrors.keys.toSet(), {
        'fullName',
        'phone',
      });
    });

    test('500 → ServerFailure(500)', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 500));
      expect(
        await repository.submit(_params),
        const Left<Failure, ApplyOutcome>(ServerFailure(statusCode: 500)),
      );
    });

    test('401 → UnauthorizedFailure', () async {
      expect(
        await reply('apply_no_token_401'),
        const Left<Failure, ApplyOutcome>(UnauthorizedFailure()),
      );
    });

    test('offline at the request → NetworkFailure, nothing reaches the '
        'server', () async {
      when(
        api.connectivity.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.offline);
      expect(
        await repository.submit(_params),
        const Left<Failure, ApplyOutcome>(NetworkFailure()),
      );
      expect(api.adapter.requests, isEmpty);
    });

    test('only the exception type and status are logged (FR-033)', () async {
      await reply('apply_blank_name_400');
      await reply('apply_unknown_university_400');
      final logged = verify(
        () => logger.warning(captureAny()),
      ).captured.join();
      expect(logged, contains('ServerException(400)'));
      expect(logged, isNot(contains('Devcheck')));
      expect(logged, isNot(contains('1012345678')));
      expect(logged, isNot(contains('Full name')));
      expect(logged, isNot(contains('99999')));
    });
  });

  group('getPastApplications over the captured replies (research R16)', () {
    late AuthApiHarness api;
    late ApplyRepositoryImpl repository;
    late MockAppLogger logger;

    setUp(() {
      api = AuthApiHarness();
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      logger = MockAppLogger();
      repository = ApplyRepositoryImpl(
        remote: ApplyRemoteDataSource(api.client),
        logger: logger,
      );
    });

    tearDown(() => api.dispose());

    Future<List<PastApplication>> read(String name) async {
      api.adapter.enqueue(applyResponse(name));
      final result = await repository.getPastApplications();
      return result.getRight().toNullable()!; // A Left fails the test.
    }

    test('mine_empty_200 → Right []', () async {
      expect(await read('mine_empty_200'), isEmpty);
    });

    test('mine_one_200 → one PastApplication with its two items', () async {
      expect(
        await read('mine_one_200'),
        [
          PastApplication(
            id: 6,
            items: const [
              PastApplicationItem(
                programmeId: 29,
                programmeName: 'Diploma in Accounting',
                universityId: 1,
              ),
              PastApplicationItem(
                programmeId: 272,
                programmeName: 'Diploma in Accounting',
                universityId: 7,
              ),
            ],
          ),
        ],
      );
    });

    test('mine_three_200 → three, newest first', () async {
      final list = await read('mine_three_200');
      expect(list.map((e) => e.id), [8, 7, 6]);
      expect(
        list.map((e) => [for (final i in e.items) i.universityId]),
        [
          [1, 7],
          [3, 11],
          [1, 7],
        ],
      );
    });

    test('500 → ServerFailure(500); 401 → UnauthorizedFailure', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 500));
      expect(
        await repository.getPastApplications(),
        const Left<Failure, List<PastApplication>>(
          ServerFailure(statusCode: 500),
        ),
      );
      api.adapter.enqueue(applyResponse('apply_no_token_401'));
      expect(
        await repository.getPastApplications(),
        const Left<Failure, List<PastApplication>>(UnauthorizedFailure()),
      );
    });

    test('a 400 is a failure (no more "No application yet.")', () async {
      api.adapter.enqueue(applyResponse('apply_blank_name_400'));
      final result = await repository.getPastApplications();
      expect(result.getLeft().toNullable(), isA<ServerFailure>());
    });

    test('a 200 without applications → a failure, not a crash', () async {
      api.adapter.enqueue(applyResponse('apply_success_200'));
      final result = await repository.getPastApplications();
      expect(result.isLeft(), isTrue);
    });

    test('nothing personal is logged (FR-033)', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 500));
      await repository.getPastApplications();
      final logged = verify(
        () => logger.warning(captureAny()),
      ).captured.join();
      expect(logged, isNot(contains('Devcheck')));
    });
  });

  group('the other failures', () {
    late _MockRemote remote;
    late ApplyRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = ApplyRepositoryImpl(
        remote: remote,
        logger: MockAppLogger(),
      );
    });

    final cases = <Object, Failure>{
      const TimeoutException(): const Failure.timeout(),
      const NetworkException(): const Failure.network(),
      const ParseException(): const Failure.unknown(),
      const RequestCancelledException(): const Failure.unknown(),
      StateError('bug'): const Failure.unknown(),
      const ServerException(400, 'Something else'): const Failure.server(
        statusCode: 400,
        message: 'Something else',
      ),
    };
    for (final MapEntry(key: thrown, value: failure) in cases.entries) {
      test('$thrown → $failure', () async {
        when(() => remote.submit(any())).thenThrow(thrown);
        expect(
          await repository.submit(_params),
          Left<Failure, ApplyOutcome>(failure),
        );
      });
    }
  });

  group('getPastApplications: the other failures', () {
    late _MockRemote remote;
    late ApplyRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = ApplyRepositoryImpl(
        remote: remote,
        logger: MockAppLogger(),
      );
    });

    final cases = <Object, Failure>{
      const TimeoutException(): const Failure.timeout(),
      const NetworkException(): const Failure.network(),
      const ParseException(): const Failure.unknown(),
      const RequestCancelledException(): const Failure.unknown(),
      StateError('bug'): const Failure.unknown(),
    };
    for (final MapEntry(key: thrown, value: failure) in cases.entries) {
      test('$thrown → $failure', () async {
        when(() => remote.getPastApplications()).thenThrow(thrown);
        expect(
          await repository.getPastApplications(),
          Left<Failure, List<PastApplication>>(failure),
        );
      });
    }
  });
}
