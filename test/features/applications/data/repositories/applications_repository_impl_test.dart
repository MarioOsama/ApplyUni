import 'dart:async' show Completer, unawaited;

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/features/applications/data/datasources/applications_remote_data_source.dart';
import 'package:apply_uni_app/features/applications/data/models/application_department_model.dart';
import 'package:apply_uni_app/features/applications/data/models/application_item_model.dart';
import 'package:apply_uni_app/features/applications/data/models/application_model.dart';
import 'package:apply_uni_app/features/applications/data/models/my_applications_model.dart';
import 'package:apply_uni_app/features/applications/data/repositories/applications_repository_impl.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/mocks.dart';
import '../../../auth/auth_api_harness.dart';
import '../../applications_fixtures.dart';

class _MockRemote extends Mock implements ApplicationsRemoteDataSource {}

const _secret = 'Secret Programme';

MyApplicationsModel _model({
  List<int> ids = const [2, 1],
  String createdDate = '2026-11-25T13:24:46.7764799',
}) => MyApplicationsModel(
  applications: [
    for (final id in ids)
      ApplicationModel(
        applicationId: id,
        department: const ApplicationDepartmentModel(id: 1),
        createdDate: createdDate,
        items: [
          const ApplicationItemModel(
            programId: 29,
            universityId: 1,
            programName: _secret,
          ),
        ],
      ),
  ],
);

List<ApplicationSummary> _list(
  Either<Failure, List<ApplicationSummary>> result,
) => result.getOrElse((_) => throw StateError('expected a list'));

Failure _failure(Either<Failure, List<ApplicationSummary>> result) =>
    result.match((failure) => failure, (_) => fail('expected Left'));

ApplicationModel _application({
  int id = 25,
  String createdDate = '2026-11-25T13:24:46.7764799',
}) => ApplicationModel(
  applicationId: id,
  department: const ApplicationDepartmentModel(id: 1),
  createdDate: createdDate,
  items: [
    const ApplicationItemModel(
      programId: 29,
      universityId: 1,
      programName: _secret,
    ),
  ],
);

Failure _lookupFailure(Either<Failure, ApplicationLookup> result) =>
    result.match((failure) => failure, (_) => fail('expected Left'));

void main() {
  late _MockRemote remote;
  late MockAppLogger logger;
  late ApplicationsChangedNotifier notifier;
  late ApplicationsRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    logger = MockAppLogger();
    notifier = ApplicationsChangedNotifier();
    repository = ApplicationsRepositoryImpl(
      remote: remote,
      notifier: notifier,
      logger: logger,
    );
  });

  tearDown(() async {
    await repository.dispose();
    await notifier.dispose();
  });

  group('getApplications', () {
    test("maps the reply to summaries, in the server's order", () async {
      when(remote.getMine).thenAnswer((_) async => _model());

      final applications = _list(await repository.getApplications());

      expect(applications.map((a) => a.id), [2, 1]);
      expect(applications.first.programmeName, _secret);
      verify(remote.getMine).called(1);
    });

    test('a second plain read comes from memory', () async {
      when(remote.getMine).thenAnswer((_) async => _model());

      await repository.getApplications();
      final again = await repository.getApplications();

      expect(_list(again), hasLength(2));
      verify(remote.getMine).called(1);
    });

    test('refresh asks the server again and keeps the new copy', () async {
      var calls = 0;
      when(remote.getMine).thenAnswer((_) async {
        calls++;
        return calls == 1 ? _model() : _model(ids: [3, 2, 1]);
      });

      await repository.getApplications();
      final refreshed = await repository.getApplications(refresh: true);
      final cached = await repository.getApplications();

      expect(_list(refreshed), hasLength(3));
      expect(_list(cached), hasLength(3));
      verify(remote.getMine).called(2);
    });

    test('an empty reply is an empty list, and is kept', () async {
      when(remote.getMine).thenAnswer((_) async => const MyApplicationsModel());
      expect(_list(await repository.getApplications()), isEmpty);
      expect(_list(await repository.getApplications()), isEmpty);
      verify(remote.getMine).called(1);
    });

    test('plain reads at the same time share one request', () async {
      final reply = Completer<MyApplicationsModel>();
      when(remote.getMine).thenAnswer((_) => reply.future);

      final first = repository.getApplications();
      final second = repository.getApplications();
      reply.complete(_model());

      expect(_list(await first), _list(await second));
      verify(remote.getMine).called(1);
    });

    test('a failed load is not kept: the next read asks again', () async {
      when(remote.getMine).thenThrow(const NetworkException());
      expect(await repository.getApplications(), isA<Left<Failure, Object>>());

      when(remote.getMine).thenAnswer((_) async => _model());
      expect(_list(await repository.getApplications()), hasLength(2));
      verify(remote.getMine).called(2);
    });

    test('a failed refresh keeps the copy in memory', () async {
      when(remote.getMine).thenAnswer((_) async => _model());
      await repository.getApplications();

      when(remote.getMine).thenThrow(const NetworkException());
      expect(
        await repository.getApplications(refresh: true),
        const Left<Failure, List<ApplicationSummary>>(Failure.network()),
      );

      expect(_list(await repository.getApplications()), hasLength(2));
    });

    test('the list handed out can not be changed', () async {
      when(remote.getMine).thenAnswer((_) async => _model());
      final applications = _list(await repository.getApplications());
      expect(applications.removeLast, throwsUnsupportedError);
    });
  });

  group('getApplication', () {
    test('200 → found, with the application as its summary', () async {
      when(() => remote.getApplication(25)).thenAnswer(
        (_) async => _application(),
      );

      final result = await repository.getApplication(25);

      final lookup = result.getOrElse((_) => fail('expected Right'));
      expect(lookup, isA<ApplicationFound>());
      final summary = (lookup as ApplicationFound).details.summary;
      expect(summary.id, 25);
      expect(summary.departmentId, 1);
      expect(summary.sentOn, DateTime(2026, 11, 25));
      expect(summary.programmeName, _secret);
      expect(summary.universities, hasLength(1));
      expect(lookup.details, isA<ApplicationDetails>());
    });

    test(
      '404 → Right(ApplicationNotFound), whatever the message says',
      () async {
        when(() => remote.getApplication(any())).thenThrow(
          const ServerException(404, 'a message in another wording'),
        );

        expect(
          await repository.getApplication(99999999),
          const Right<Failure, ApplicationLookup>(ApplicationNotFound()),
        );
        verifyNever(() => logger.warning(any()));
      },
    );

    test('500 → ServerFailure with its status', () async {
      when(() => remote.getApplication(any())).thenThrow(
        const ServerException(500, null),
      );
      final failure = _lookupFailure(await repository.getApplication(25));
      expect(failure, isA<ServerFailure>());
      expect((failure as ServerFailure).statusCode, 500);
    });

    test('offline → NetworkFailure', () async {
      when(() => remote.getApplication(any())).thenThrow(
        const NetworkException(),
      );
      expect(
        _lookupFailure(await repository.getApplication(25)),
        isA<NetworkFailure>(),
      );
    });

    test('401 → UnauthorizedFailure', () async {
      when(() => remote.getApplication(any())).thenThrow(
        const UnauthorizedException(),
      );
      expect(
        _lookupFailure(await repository.getApplication(25)),
        isA<UnauthorizedFailure>(),
      );
    });

    test('an application with no readable date → UnknownFailure', () async {
      when(() => remote.getApplication(any())).thenAnswer(
        (_) async => _application(createdDate: 'x'),
      );
      expect(
        _lookupFailure(await repository.getApplication(25)),
        isA<UnknownFailure>(),
      );
    });

    test('any other error → UnknownFailure, never a throw', () async {
      when(() => remote.getApplication(any())).thenThrow(StateError('boom'));
      expect(
        _lookupFailure(await repository.getApplication(25)),
        isA<UnknownFailure>(),
      );
    });

    test('the log line names the exception type and no name', () async {
      when(() => remote.getApplication(any())).thenThrow(
        const ServerException(500, 'Secret message'),
      );
      await repository.getApplication(25);
      final lines = verify(() => logger.warning(captureAny())).captured;
      expect(lines, ['Application failed: ServerException']);
    });

    test('is not cached: each call asks the server', () async {
      when(() => remote.getApplication(25)).thenAnswer(
        (_) async => _application(),
      );
      await repository.getApplication(25);
      await repository.getApplication(25);
      verify(() => remote.getApplication(25)).called(2);
    });

    test('leaves the list copy alone: no list request, no stale mark, and '
        'the copy survives', () async {
      when(remote.getMine).thenAnswer((_) async => _model());
      await repository.getApplications();
      when(() => remote.getApplication(any())).thenThrow(
        const NetworkException(),
      );
      await repository.getApplication(25);
      when(() => remote.getApplication(25)).thenAnswer(
        (_) async => _application(),
      );
      await repository.getApplication(25);

      expect(_list(await repository.getApplications()), hasLength(2));
      verify(remote.getMine).called(1);
    });

    test('over the captured replies: 200 → found, 404 → not found', () async {
      final api = AuthApiHarness();
      addTearDown(api.dispose);
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      final real = ApplicationsRepositoryImpl(
        remote: ApplicationsRemoteDataSource(api.client),
        notifier: notifier,
        logger: logger,
      );
      addTearDown(real.dispose);

      api.adapter.enqueue(applicationsResponse('application_by_id_200'));
      final found = await real.getApplication(25);
      expect(
        (found.getOrElse((_) => fail('expected Right')) as ApplicationFound)
            .details
            .summary
            .id,
        25,
      );

      api.adapter.enqueue(applicationsResponse('application_by_id_404'));
      expect(
        await real.getApplication(99999999),
        const Right<Failure, ApplicationLookup>(ApplicationNotFound()),
      );
    });
  });

  group('failure mapping', () {
    Future<Failure> failureOf(Object error) async {
      when(remote.getMine).thenThrow(error);
      return _failure(await repository.getApplications());
    }

    test('401 → UnauthorizedFailure', () async {
      expect(
        await failureOf(const UnauthorizedException()),
        isA<UnauthorizedFailure>(),
      );
    });

    test('a server error → ServerFailure with its status', () async {
      final failure = await failureOf(const ServerException(500, null));
      expect(failure, isA<ServerFailure>());
      expect((failure as ServerFailure).statusCode, 500);
    });

    test('offline → NetworkFailure', () async {
      expect(await failureOf(const NetworkException()), isA<NetworkFailure>());
    });

    test('timeout → TimeoutFailure', () async {
      expect(await failureOf(const TimeoutException()), isA<TimeoutFailure>());
    });

    test('a parse error → UnknownFailure', () async {
      expect(await failureOf(const ParseException()), isA<UnknownFailure>());
    });

    test('an application with no readable date → UnknownFailure', () async {
      when(remote.getMine).thenAnswer((_) async => _model(createdDate: 'x'));
      expect(
        _failure(await repository.getApplications()),
        isA<UnknownFailure>(),
      );
    });

    test(
      'a cancel or any other error → UnknownFailure, never a throw',
      () async {
        expect(
          await failureOf(const RequestCancelledException()),
          isA<UnknownFailure>(),
        );
        expect(await failureOf(StateError('boom')), isA<UnknownFailure>());
      },
    );

    test('the log line names the exception type and no name', () async {
      when(remote.getMine).thenThrow(const NetworkException());
      await repository.getApplications();
      final lines = verify(() => logger.warning(captureAny())).captured;
      expect(lines, ['Applications failed: NetworkException']);
    });
  });

  group('over the captured replies', () {
    late AuthApiHarness api;
    late ApplicationsRepositoryImpl real;

    setUp(() {
      api = AuthApiHarness();
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      real = ApplicationsRepositoryImpl(
        remote: ApplicationsRemoteDataSource(api.client),
        notifier: notifier,
        logger: logger,
      );
    });

    tearDown(() async {
      await real.dispose();
      await api.dispose();
    });

    test('mine_three_200 → three summaries', () async {
      api.adapter.enqueue(applicationsResponse('mine_three_200'));
      expect(_list(await real.getApplications()).map((a) => a.id), [8, 7, 6]);
    });

    test('mine_empty_200 → an empty list', () async {
      api.adapter.enqueue(applicationsResponse('mine_empty_200'));
      expect(_list(await real.getApplications()), isEmpty);
    });

    test('a 401 → UnauthorizedFailure', () async {
      api.adapter.enqueue(applicationsResponse('application_no_token_401'));
      expect(
        await real.getApplications(),
        const Left<Failure, List<ApplicationSummary>>(Failure.unauthorized()),
      );
    });

    test('a connection error → NetworkFailure', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      expect(
        await real.getApplications(),
        const Left<Failure, List<ApplicationSummary>>(Failure.network()),
      );
    });
  });

  group('changes and the stale mark', () {
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('the notifier marks the list stale and emits on changes', () async {
      when(remote.getMine).thenAnswer((_) async => _model());
      await repository.getApplications();
      var emitted = 0;
      final sub = repository.changes.listen((_) => emitted++);

      notifier.notify();
      await settle();

      expect(emitted, 1);
      await repository.getApplications();
      verify(remote.getMine).called(2);
      await sub.cancel();
    });

    test(
      'the copy is marked stale before the listeners hear about it',
      () async {
        when(remote.getMine).thenAnswer((_) async => _model());
        await repository.getApplications();
        var calls = 0;
        final sub = repository.changes.listen((_) {
          // A listener that reads at once must not be served the old copy.
          unawaited(repository.getApplications().then((_) => calls++));
        });

        notifier.notify();
        await settle();
        await settle();

        expect(calls, 1);
        verify(remote.getMine).called(2);
        await sub.cancel();
      },
    );

    test('markStale alone makes the next plain read ask again', () async {
      when(remote.getMine).thenAnswer((_) async => _model());
      await repository.getApplications();

      repository.markStale();
      await repository.getApplications();
      // Fresh again after that read.
      await repository.getApplications();

      verify(remote.getMine).called(2);
    });

    test('an answer to a request begun before the send does not clear the '
        'stale mark', () async {
      final slow = Completer<MyApplicationsModel>();
      when(remote.getMine).thenAnswer((_) => slow.future);
      final pending = repository.getApplications();

      notifier.notify(); // a send lands while the read is in flight
      await settle();
      slow.complete(_model(ids: [1]));
      await pending;

      when(remote.getMine).thenAnswer((_) async => _model(ids: [2, 1]));
      final next = _list(await repository.getApplications());
      expect(next.map((a) => a.id), [2, 1], reason: 'asked again');
      verify(remote.getMine).called(2);
    });

    test(
      'a plain read after the send does not share the older request',
      () async {
        final slow = Completer<MyApplicationsModel>();
        when(remote.getMine).thenAnswer((_) => slow.future);
        final first = repository.getApplications();

        notifier.notify();
        await settle();
        when(remote.getMine).thenAnswer((_) async => _model(ids: [2, 1]));
        final second = await repository.getApplications();

        expect(_list(second).map((a) => a.id), [2, 1]);
        slow.complete(_model(ids: [1]));
        await first;
        // The newer answer is the one kept.
        expect(_list(await repository.getApplications()).map((a) => a.id), [
          2,
          1,
        ]);
        verify(remote.getMine).called(2);
      },
    );

    test('changes is a broadcast stream', () {
      expect(repository.changes.isBroadcast, isTrue);
    });

    test('dispose stops listening to the notifier', () async {
      when(remote.getMine).thenAnswer((_) async => _model());
      await repository.getApplications();
      await repository.dispose();

      notifier.notify();
      await settle();
      await repository.getApplications();

      verify(remote.getMine).called(1);
    });
  });

  group('UserDataScope', () {
    Future<void> loadOnce() async {
      when(remote.getMine).thenAnswer((_) async => _model());
      await repository.getApplications();
    }

    test('sign-out clears the copy', () async {
      await loadOnce();
      await repository.onSignedOut();
      await repository.getApplications();
      verify(remote.getMine).called(2);
    });

    test('session expiry clears the copy', () async {
      await loadOnce();
      await repository.onSessionExpired();
      await repository.getApplications();
      verify(remote.getMine).called(2);
    });

    test('clearing never emits on changes (no reload after the student '
        'left)', () async {
      await loadOnce();
      var emitted = 0;
      final sub = repository.changes.listen((_) => emitted++);

      await repository.onSignedOut();
      await repository.onSessionExpired();
      await Future<void>.delayed(Duration.zero);

      expect(emitted, 0);
      await sub.cancel();
    });

    for (final event in ['sign-out', 'expiry']) {
      test('an answer to a request made before $event is dropped', () async {
        final reply = Completer<MyApplicationsModel>();
        when(remote.getMine).thenAnswer((_) => reply.future);
        final pending = repository.getApplications();

        await (event == 'sign-out'
            ? repository.onSignedOut()
            : repository.onSessionExpired());
        reply.complete(_model(ids: [99]));
        await pending;

        when(remote.getMine).thenAnswer((_) async => _model(ids: [1]));
        final next = _list(await repository.getApplications());
        expect(next.map((a) => a.id), [1], reason: 'asked again, not stale');
        verify(remote.getMine).called(2);
      });
    }
  });
}
