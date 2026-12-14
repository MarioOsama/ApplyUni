import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/contact/data/datasources/contact_remote_data_source.dart';
import 'package:apply_uni_app/features/contact/data/models/contact_request_model.dart';
import 'package:apply_uni_app/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/mocks.dart';
import '../../../auth/auth_api_harness.dart';
import '../../contact_fixtures.dart';

class _MockRemote extends Mock implements ContactRemoteDataSource {}

const _message = ContactMessage(
  name: 'Layla Al-Sayed',
  phoneE164: '+201001234567',
  message: 'Hello',
);

void main() {
  setUpAll(
    () => registerFallbackValue(
      const ContactRequestModel(name: '', phone: '', message: ''),
    ),
  );

  group('mapping, over a mocked data source', () {
    late _MockRemote remote;
    late MockSecureStorageService storage;
    late MockAppLogger logger;
    late ContactRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      storage = MockSecureStorageService();
      logger = MockAppLogger();
      repository = ContactRepositoryImpl(
        remote: remote,
        storage: storage,
        logger: logger,
      );
    });

    void signedIn() => when(storage.readToken).thenAnswer((_) async => 'token');

    test("a reply with data true is sent, and the body is the entity's "
        'values', () async {
      signedIn();
      when(() => remote.send(any())).thenAnswer((_) async {});

      final result = await repository.send(_message);

      expect(result, const Right<Failure, ContactOutcome>(ContactOutcome.sent));
      final request =
          verify(() => remote.send(captureAny())).captured.single
              as ContactRequestModel;
      expect(request.toJson(), {
        'name': 'Layla Al-Sayed',
        'phone': '+201001234567',
        'message': 'Hello',
      });
    });

    test('a 401 with no token is needsAccount, not a failure', () async {
      when(storage.readToken).thenAnswer((_) async => null);
      when(() => remote.send(any())).thenThrow(const UnauthorizedException());

      final result = await repository.send(_message);

      expect(
        result,
        const Right<Failure, ContactOutcome>(ContactOutcome.needsAccount),
      );
    });

    test('a 401 with an empty token is needsAccount too', () async {
      when(storage.readToken).thenAnswer((_) async => '');
      when(() => remote.send(any())).thenThrow(const UnauthorizedException());

      final result = await repository.send(_message);

      expect(
        result,
        const Right<Failure, ContactOutcome>(ContactOutcome.needsAccount),
      );
    });

    test("a store that can't be read means no session", () async {
      when(storage.readToken).thenThrow(const CacheException());
      when(() => remote.send(any())).thenThrow(const UnauthorizedException());

      final result = await repository.send(_message);

      expect(
        result,
        const Right<Failure, ContactOutcome>(ContactOutcome.needsAccount),
      );
    });

    test("a 401 with a session is an UnauthorizedFailure (003's expiry "
        'flow), even when the token is gone by the time it is read '
        'again', () async {
      var reads = 0;
      when(
        storage.readToken,
      ).thenAnswer((_) async => reads++ == 0 ? 'a' : null);
      when(() => remote.send(any())).thenThrow(const UnauthorizedException());

      final result = await repository.send(_message);

      expect(
        result,
        const Left<Failure, ContactOutcome>(Failure.unauthorized()),
      );
      expect(reads, 1, reason: 'the session is read once, before the send');
    });

    for (final (label, error, expected) in <(String, Object, Failure)>[
      (
        'a 500',
        const ServerException(500, null),
        const Failure.server(statusCode: 500),
      ),
      ('no connection', const NetworkException(), const Failure.network()),
      ('a timeout', const TimeoutException(), const Failure.timeout()),
      ('an unreadable reply', const ParseException(), const Failure.unknown()),
      ('a cancel', const RequestCancelledException(), const Failure.unknown()),
      ('anything else', StateError('x'), const Failure.unknown()),
    ]) {
      test('$label is a failure, never an outcome, and never thrown', () async {
        signedIn();
        when(() => remote.send(any())).thenThrow(error);

        final result = await repository.send(_message);

        expect(result, Left<Failure, ContactOutcome>(expected));
        verify(() => logger.warning(any())).called(1);
      });
    }

    test('the log line names the error type only', () async {
      signedIn();
      when(() => remote.send(any())).thenThrow(const NetworkException());

      await repository.send(_message);

      final line =
          verify(() => logger.warning(captureAny())).captured.single as String;
      expect(line, contains('NetworkException'));
      expect(line, isNot(contains('Layla')));
      expect(line, isNot(contains('1234567')));
      expect(line, isNot(contains('Hello')));
    });
  });

  group('over the real API stack (no real network)', () {
    late AuthApiHarness api;
    late ContactRepositoryImpl repository;

    setUp(() {
      api = AuthApiHarness();
      repository = ContactRepositoryImpl(
        remote: ContactRemoteDataSource(api.client),
        storage: api.secureStorage,
        logger: MockAppLogger(),
      );
    });

    tearDown(() => api.dispose());

    test('contact_success_200 with a session: sent, with the token', () async {
      when(api.secureStorage.readToken).thenAnswer((_) async => 'jwt');
      api.adapter.enqueue(contactResponse('contact_success_200'));

      final result = await repository.send(_message);

      expect(result, const Right<Failure, ContactOutcome>(ContactOutcome.sent));
      expect(
        api.adapter.requests.single.headers['Authorization'],
        'Bearer jwt',
      );
    });

    test('contact_no_session_401 as a guest: needsAccount, no Authorization '
        'header, and the session-expired flow never starts', () async {
      api.adapter.enqueue(contactResponse('contact_no_session_401'));
      var expiries = 0;
      final subscription = api.sessionExpired.stream.listen((_) => expiries++);
      addTearDown(subscription.cancel);

      final result = await repository.send(_message);
      await Future<void>.delayed(Duration.zero);

      expect(
        result,
        const Right<Failure, ContactOutcome>(ContactOutcome.needsAccount),
      );
      expect(
        api.adapter.requests.single.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('authorization')),
      );
      expect(expiries, 0);
    });

    test('the same 401 with a session: UnauthorizedFailure, and the session '
        'expires', () async {
      when(api.secureStorage.readToken).thenAnswer((_) async => 'jwt');
      api.adapter.enqueue(contactResponse('contact_no_session_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));

      final result = await repository.send(_message);

      expect(
        result,
        const Left<Failure, ContactOutcome>(Failure.unauthorized()),
      );
      await expired;
    });

    test('a dropped connection is a NetworkFailure', () async {
      when(api.secureStorage.readToken).thenAnswer((_) async => 'jwt');
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );

      final result = await repository.send(_message);

      expect(result, const Left<Failure, ContactOutcome>(Failure.network()));
    });
  });
}
