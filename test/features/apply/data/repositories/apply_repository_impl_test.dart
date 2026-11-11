import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:apply_uni_app/features/apply/data/repositories/apply_repository_impl.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../auth/auth_api_harness.dart';
import '../../apply_fixtures.dart';

class _MockRemote extends Mock implements ApplyRemoteDataSource {}

class _FakeRequest extends Fake implements ApplyRequestModel {}

final ApplyParams _params = ApplyParams(
  fullName: 'Devcheck Tester',
  phoneE164: '+201012345678',
  programmeId: 29,
  programmeName: 'Diploma in Accounting',
  universityIds: const [1, 5],
);

void main() {
  setUpAll(() => registerFallbackValue(_FakeRequest()));

  group('over the captured replies (research R7)', () {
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

    test('200 → ApplicationSent with the id and the universities', () async {
      expect(
        await reply('apply_success_200'),
        Right<Failure, ApplyOutcome>(
          ApplicationSent(
            applicationId: '7324ca38-8512-4a58-963c-6a779ad0940a',
            universityIds: const [1, 5],
          ),
        ),
      );
    });

    test('200 "updated" → ApplicationSent the same way', () async {
      final result = await reply('apply_updated_200');
      expect(result.getRight().toNullable(), isA<ApplicationSent>());
    });

    test('problem details → ValidationFailure keyed as the app names the '
        'fields', () async {
      final result = await reply('apply_empty_body_400');
      final failure = result.getLeft().toNullable();
      expect(failure, isA<ValidationFailure>());
      expect((failure! as ValidationFailure).fieldErrors.keys.toSet(), {
        'fullName',
        'phone',
        'universityIds',
      });
    });

    test('a blank name → only fullName', () async {
      final result = await reply('apply_blank_name_400');
      expect(
        (result.getLeft().toNullable()! as ValidationFailure).fieldErrors.keys,
        ['fullName'],
      );
    });

    test('no universities → only universityIds', () async {
      final result = await reply('apply_no_universities_400');
      expect(
        (result.getLeft().toNullable()! as ValidationFailure).fieldErrors.keys,
        ['universityIds'],
      );
    });

    test('400 "One or more selected universities were not found." → '
        'UniversitiesGone', () async {
      expect(
        await reply('apply_unknown_university_400'),
        const Right<Failure, ApplyOutcome>(UniversitiesGone()),
      );
    });

    test('500 → ServerFailure(500)', () async {
      expect(
        await reply('apply_country_code_500'),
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

    test('nothing personal is logged (FR-033)', () async {
      await reply('apply_country_code_500');
      final logged = verify(
        () => logger.warning(captureAny()),
      ).captured.join();
      expect(logged, isNot(contains('Devcheck')));
      expect(logged, isNot(contains('1012345678')));
    });
  });

  group('getPastApplications over the captured replies (research R8)', () {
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

    test('400 "No application yet." → Right []', () async {
      expect(await read('mine_none_400'), isEmpty);
    });

    test('one object → one PastApplication', () async {
      expect(
        await read('mine_one_200'),
        [
          PastApplication(
            id: '7324ca38-8512-4a58-963c-6a779ad0940a',
            programmeId: 29,
            programmeName: 'Diploma in Accounting',
            universityIds: const [1, 5],
          ),
        ],
      );
    });

    test('mine_list_PROVISIONAL (PROVISIONAL list shape) → two', () async {
      final list = await read('mine_list_PROVISIONAL');
      expect(list.map((e) => e.universityIds), [
        [1, 5],
        [5, 6],
      ]);
    });

    test('500 → ServerFailure(500); 401 → UnauthorizedFailure', () async {
      api.adapter.enqueue(applyResponse('apply_country_code_500'));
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

    test('another 400 stays a failure', () async {
      api.adapter.enqueue(applyResponse('apply_unknown_university_400'));
      final result = await repository.getPastApplications();
      expect(result.getLeft().toNullable(), isA<ServerFailure>());
    });

    test('nothing personal is logged (FR-033)', () async {
      api.adapter.enqueue(applyResponse('apply_country_code_500'));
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
