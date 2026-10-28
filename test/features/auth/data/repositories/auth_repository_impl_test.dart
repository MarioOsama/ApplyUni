import 'dart:convert';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/models/login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';

/// The session the fixture's sign-in reply gives.
Session fixtureSession() {
  final body = authFixtureBody('login_success_200')! as Map<String, dynamic>;
  return LoginResponseModel.fromJson(
    body['data']! as Map<String, dynamic>,
  ).toEntity();
}

/// A 400 wrapper with [message], as the server sends for rejections.
FakeResponse rejected(String message) => FakeResponse.json(
  {'success': false, 'message': message, 'data': null},
  statusCode: 400,
);

void main() {
  late AuthApiHarness api;
  late MockAuthLocalDataSource local;
  late MockAppLogger logger;
  late AuthRepositoryImpl repository;
  late List<String> logged;

  setUpAll(() => registerFallbackValue(sampleSession));

  setUp(() {
    api = AuthApiHarness();
    local = MockAuthLocalDataSource();
    logger = MockAppLogger();
    logged = [];
    when(() => logger.warning(any())).thenAnswer(
      (i) => logged.add(i.positionalArguments.single as String),
    );
    when(() => local.saveSession(any())).thenAnswer((_) async {});
    when(local.clearSession).thenAnswer((_) async {});
    repository = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(api.client),
      local: local,
      sessionExpiredNotifier: api.sessionExpired,
      logger: logger,
      now: () => DateTime.utc(2026, 10, 27),
    );
  });

  tearDown(() => api.dispose());

  List<Object?> sentBodies() => [
    for (final bytes in api.adapter.requestBodies)
      jsonDecode(utf8.decode(bytes)),
  ];

  void expectNothingPersonalLogged() {
    for (final line in logged) {
      expect(line, isNot(contains('example.com')));
      expect(line, isNot(contains('Pa55')));
      expect(line, isNot(contains(fixtureToken)));
    }
  }

  group('signIn', () {
    test('200 → saves the session, re-arms the latch, SignedIn', () async {
      api.sessionExpired.notifyExpired();
      api.adapter.enqueue(authFakeResponse('login_success_200'));

      final result = await repository.signIn(sampleSignIn);

      final session = fixtureSession();
      expect(result, Right<Failure, SignInOutcome>(SignedIn(session)));
      verify(() => local.saveSession(session)).called(1);
      expect(api.sessionExpired.isExpired, isFalse);
      expect(sentBodies().single, {
        'email': 'student@example.com',
        'password': ' Pa55 word ',
        'deviceToken': null,
      });
    });

    // SC-009: an unknown email and a wrong password look the same.
    for (final name in [
      'login_wrong_password_400',
      'login_invalid_credentials_400',
    ]) {
      test('$name → InvalidCredentials, nothing saved', () async {
        api.adapter.enqueue(authFakeResponse(name));

        expect(
          await repository.signIn(sampleSignIn),
          const Right<Failure, SignInOutcome>(InvalidCredentials()),
        );
        verifyNever(() => local.saveSession(any()));
      });
    }

    test('any other 400 wrapper → InvalidCredentials too', () async {
      api.adapter.enqueue(rejected('Something else'));

      expect(
        await repository.signIn(sampleSignIn),
        const Right<Failure, SignInOutcome>(InvalidCredentials()),
      );
    });

    test('a 429 (synthetic, no lockout was seen) → TooManyAttempts', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 429));

      expect(
        await repository.signIn(sampleSignIn),
        const Right<Failure, SignInOutcome>(TooManyAttempts()),
      );
    });

    test('login_validation_400 → ValidationFailure with its keys', () async {
      api.adapter.enqueue(authFakeResponse('login_validation_400'));

      final result = await repository.signIn(sampleSignIn);

      final failure = result.getLeft().toNullable();
      expect(failure, isA<ValidationFailure>());
      expect(
        (failure! as ValidationFailure).fieldErrors.keys,
        unorderedEquals(['Email', 'Password']),
      );
    });

    test('offline → NetworkFailure, nothing sent', () async {
      when(
        api.connectivity.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.offline);

      expect(
        await repository.signIn(sampleSignIn),
        const Left<Failure, SignInOutcome>(Failure.network()),
      );
      expect(api.adapter.requests, isEmpty);
    });

    test('a timeout → TimeoutFailure', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );

      expect(
        await repository.signIn(sampleSignIn),
        const Left<Failure, SignInOutcome>(Failure.timeout()),
      );
    });

    test('a 500 → ServerFailure(500)', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 500));

      expect(
        await repository.signIn(sampleSignIn),
        const Left<Failure, SignInOutcome>(Failure.server(statusCode: 500)),
      );
    });

    test('a redirect → UnknownFailure', () async {
      api.adapter.enqueue(authFakeResponse('logout_no_token_302'));

      expect(
        await repository.signIn(sampleSignIn),
        const Left<Failure, SignInOutcome>(Failure.unknown()),
      );
    });

    test('a failed save → CacheFailure, the partial session is cleared, '
        'the latch stays set', () async {
      api.sessionExpired.notifyExpired();
      api.adapter.enqueue(authFakeResponse('login_success_200'));
      when(
        () => local.saveSession(any()),
      ).thenThrow(const CacheException());

      expect(
        await repository.signIn(sampleSignIn),
        const Left<Failure, SignInOutcome>(Failure.cache()),
      );
      verify(local.clearSession).called(1);
      expect(api.sessionExpired.isExpired, isTrue);
      expectNothingPersonalLogged();
    });

    test('a failed save and a failed clear → still CacheFailure', () async {
      api.adapter.enqueue(authFakeResponse('login_success_200'));
      when(
        () => local.saveSession(any()),
      ).thenThrow(const CacheException());
      when(local.clearSession).thenThrow(const CacheException());

      expect(
        await repository.signIn(sampleSignIn),
        const Left<Failure, SignInOutcome>(Failure.cache()),
      );
      expectNothingPersonalLogged();
    });
  });

  group('createAccount', () {
    test('create 200 then login 200 → AccountCreated, saved once', () async {
      api.adapter.enqueueAll([
        authFakeResponse('create_success_200'),
        authFakeResponse('login_success_200'),
      ]);

      final result = await repository.createAccount(sampleCreateAccount);

      final session = fixtureSession();
      expect(
        result,
        Right<Failure, CreateAccountOutcome>(AccountCreated(session)),
      );
      verify(() => local.saveSession(session)).called(1);
      expect(
        api.adapter.requests.map((r) => r.path),
        [ApiEndpoints.authCreate, ApiEndpoints.authLogin],
      );
      expect(sentBodies(), [
        {
          'email': 'student+003@example.com',
          'userName': 'student+003@example.com',
          'firstName': 'Test',
          'lastName': 'Student',
          'password': ' Pa55 word ',
          'phoneNumber': '+201000000000',
          'userType': 2,
        },
        {
          'email': 'student+003@example.com',
          'password': ' Pa55 word ',
          'deviceToken': null,
        },
      ]);
    });

    test('create_email_taken_400 → EmailAlreadyUsed, no sign-in', () async {
      api.adapter.enqueue(authFakeResponse('create_email_taken_400'));

      expect(
        await repository.createAccount(sampleCreateAccount),
        const Right<Failure, CreateAccountOutcome>(EmailAlreadyUsed()),
      );
      expect(api.adapter.requests, hasLength(1));
    });

    for (final message in [
      'A user with this name already exists',
      'EMAIL ALREADY EXISTS',
    ]) {
      test('"$message" → EmailAlreadyUsed', () async {
        api.adapter.enqueue(rejected(message));

        expect(
          await repository.createAccount(sampleCreateAccount),
          const Right<Failure, CreateAccountOutcome>(EmailAlreadyUsed()),
        );
      });
    }

    for (final message in ['Phone already exists', 'Email is invalid']) {
      test('"$message" → ServerFailure(400)', () async {
        api.adapter.enqueue(rejected(message));

        expect(
          await repository.createAccount(sampleCreateAccount),
          Left<Failure, CreateAccountOutcome>(
            Failure.server(statusCode: 400, message: message),
          ),
        );
      });
    }

    for (final rule in ['symbol', 'digit', 'upper', 'lower']) {
      final name = 'create_password_no_${rule}_400';
      test('$name → ValidationFailure on Password, no sign-in', () async {
        api.adapter.enqueue(authFakeResponse(name));

        final failure = (await repository.createAccount(
          sampleCreateAccount,
        )).getLeft().toNullable();

        expect(failure, isA<ValidationFailure>());
        if (failure case ValidationFailure(:final fieldErrors)) {
          expect(fieldErrors.keys, ['Password']);
          expect(fieldErrors['Password'], hasLength(1));
        }
        expect(api.adapter.requests, hasLength(1));
      });
    }

    test('a 400 wrapper with no message → ServerFailure(400)', () async {
      api.adapter.enqueue(rejected(''));

      expect(
        await repository.createAccount(sampleCreateAccount),
        const Left<Failure, CreateAccountOutcome>(
          Failure.server(statusCode: 400),
        ),
      );
    });

    test('create_validation_400 → ValidationFailure with the 5 keys', () async {
      api.adapter.enqueue(authFakeResponse('create_validation_400'));

      final failure = (await repository.createAccount(
        sampleCreateAccount,
      )).getLeft().toNullable();

      expect(
        (failure! as ValidationFailure).fieldErrors.keys,
        unorderedEquals([
          'Email',
          'LastName',
          'Password',
          'UserName',
          'FirstName',
        ]),
      );
    });

    test('offline → NetworkFailure', () async {
      when(
        api.connectivity.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.offline);

      expect(
        await repository.createAccount(sampleCreateAccount),
        const Left<Failure, CreateAccountOutcome>(Failure.network()),
      );
    });

    test('a 503 → ServerFailure(503)', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 503));

      expect(
        await repository.createAccount(sampleCreateAccount),
        const Left<Failure, CreateAccountOutcome>(
          Failure.server(statusCode: 503),
        ),
      );
    });

    for (final MapEntry(key: label, value: second) in {
      'a wrong password': authFakeResponse('login_wrong_password_400'),
      'a timeout': const FakeResponse(
        throwType: DioExceptionType.connectionTimeout,
      ),
      'a 500': const FakeResponse(statusCode: 500),
    }.entries) {
      test('created, then the sign-in fails with $label → '
          'CreatedButSignInFailed(email)', () async {
        api.adapter.enqueueAll([
          authFakeResponse('create_success_200'),
          second,
        ]);

        expect(
          await repository.createAccount(sampleCreateAccount),
          const Right<Failure, CreateAccountOutcome>(
            CreatedButSignInFailed('student+003@example.com'),
          ),
        );
        verifyNever(() => local.saveSession(any()));
        expectNothingPersonalLogged();
      });
    }

    test(
      'created, signed in, the save fails → CreatedButSignInFailed',
      () async {
        api.adapter.enqueueAll([
          authFakeResponse('create_success_200'),
          authFakeResponse('login_success_200'),
        ]);
        when(
          () => local.saveSession(any()),
        ).thenThrow(const CacheException());

        expect(
          await repository.createAccount(sampleCreateAccount),
          const Right<Failure, CreateAccountOutcome>(
            CreatedButSignInFailed('student+003@example.com'),
          ),
        );
        verify(local.clearSession).called(1);
        expectNothingPersonalLogged();
      },
    );
  });

  group('currentStudent', () {
    test('the stored session → its student', () async {
      when(local.readSession).thenAnswer((_) async => sampleSession);
      expect(await repository.currentStudent(), sampleStudent);
    });

    test('no session → null', () async {
      when(local.readSession).thenAnswer((_) async => null);
      expect(await repository.currentStudent(), isNull);
    });
  });
}
