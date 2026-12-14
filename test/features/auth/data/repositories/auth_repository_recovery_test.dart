import 'dart:convert';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/models/login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';
import 'known_methods_mock.dart';

/// The session the fixture's sign-in reply gives.
Session fixtureSession() {
  final body = authFixtureBody('login_success_200')! as Map<String, dynamic>;
  return LoginResponseModel.fromJson(
    body['data']! as Map<String, dynamic>,
  ).toEntity();
}

/// Request a code, check it and reset (spec 004 T016), with every
/// forgot / verify / reset fixture through the real API stack.
void main() {
  const email = 'student@example.com';
  const code = '000000';
  const newPassword = 'N3w-Pa55word';
  const requestParams = RequestCodeParams(email: email);
  const verifyParams = VerifyCodeParams(email: email, code: code);
  const resetParams = ResetPasswordParams(
    email: email,
    code: code,
    newPassword: newPassword,
  );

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
    void record(Invocation i) =>
        logged.add(i.positionalArguments.single as String);
    when(() => logger.warning(any())).thenAnswer(record);
    when(() => logger.info(any())).thenAnswer(record);
    when(() => local.saveSession(any())).thenAnswer((_) async {});
    when(local.clearSession).thenAnswer((_) async {});
    repository = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(api.client),
      local: local,
      sessionExpiredNotifier: api.sessionExpired,
      logger: logger,
      now: () => DateTime.utc(2026, 10, 28),
    );
  });

  tearDown(() {
    // FR-032: nothing personal in any line logged by any test here.
    for (final line in logged) {
      for (final secret in ['example.com', code, 'Pa55', fixtureToken]) {
        expect(line, isNot(contains(secret)), reason: line);
      }
    }
    return api.dispose();
  });

  void enqueue(String name) => api.adapter.enqueue(authFakeResponse(name));

  /// Failures every endpoint maps the same way (contracts/recovery-api.md
  /// §2, last rows).
  void transportFailures<T>(Future<Either<Failure, T>> Function() call) {
    test('offline → Failure.network, nothing sent', () async {
      when(
        api.connectivity.currentStatus,
      ).thenAnswer((_) async => ConnectivityStatus.offline);

      expect(await call(), Left<Failure, T>(const Failure.network()));
      expect(api.adapter.requests, isEmpty);
    });

    test('a 500 → Failure.server(500)', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 500));

      expect(
        await call(),
        Left<Failure, T>(const Failure.server(statusCode: 500)),
      );
    });

    test('a 429 stays Failure.server(429) (FR-034)', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 429));

      expect(
        await call(),
        Left<Failure, T>(const Failure.server(statusCode: 429)),
      );
    });
  }

  group('requestResetCode', () {
    for (final name in ['forgot_success_200', 'forgot_unknown_email_200']) {
      test('$name → CodeSent', () async {
        enqueue(name);

        expect(
          await repository.requestResetCode(requestParams),
          const Right<Failure, RequestCodeOutcome>(CodeSent()),
        );
        expect(
          api.adapter.requests.single.path,
          ApiEndpoints.authForgotPassword,
        );
      });
    }

    test('forgot_too_soon_400 → ResendTooSoon(60)', () async {
      enqueue('forgot_too_soon_400');

      expect(
        await repository.requestResetCode(requestParams),
        const Right<Failure, RequestCodeOutcome>(ResendTooSoon(60)),
      );
    });

    test('no reply within 90 s → CodeSentUnconfirmed (research R4)', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );

      expect(
        await repository.requestResetCode(requestParams),
        const Right<Failure, RequestCodeOutcome>(CodeSentUnconfirmed()),
      );
    });

    // The request may never have reached the server (Maro, 2026-10-28).
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
    ]) {
      test('a ${type.name} → Failure.timeout, not treated as sent', () async {
        api.adapter.enqueue(FakeResponse(throwType: type));

        expect(
          await repository.requestResetCode(requestParams),
          const Left<Failure, RequestCodeOutcome>(Failure.timeout()),
        );
      });
    }

    test('forgot_validation_400 → Failure.validation(Email)', () async {
      enqueue('forgot_validation_400');

      final result = await repository.requestResetCode(requestParams);

      expect(
        result.getLeft().toNullable(),
        isA<ValidationFailure>().having(
          (f) => f.fieldErrors.keys,
          'fields',
          ['Email'],
        ),
      );
    });

    test('another 400 wrapper → Failure.server(400)', () async {
      api.adapter.enqueue(
        FakeResponse.json(const {
          'success': false,
          'message': 'Something else',
          'data': null,
        }, statusCode: 400),
      );

      expect(
        (await repository.requestResetCode(
          requestParams,
        )).getLeft().toNullable(),
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 400),
      );
    });

    transportFailures(() => repository.requestResetCode(requestParams));
  });

  group('verifyResetCode', () {
    final cases = <String, VerifyCodeOutcome>{
      'verify_success_200': const CodeAccepted(),
      'verify_invalid_code_400': const CodeInvalid(),
      'verify_expired_code_400': const CodeExpired(),
      'verify_too_many_attempts_400': const CodeAttemptsExceeded(),
    };
    for (final MapEntry(key: name, value: outcome) in cases.entries) {
      test('$name → $outcome', () async {
        enqueue(name);

        expect(
          await repository.verifyResetCode(verifyParams),
          Right<Failure, VerifyCodeOutcome>(outcome),
        );
      });
    }

    test('sends the email and the code to verify-otp', () async {
      enqueue('verify_success_200');

      await repository.verifyResetCode(verifyParams);

      expect(api.adapter.requests.single.path, ApiEndpoints.authVerifyOtp);
      expect(
        jsonDecode(utf8.decode(api.adapter.requestBodies.single)),
        {'email': email, 'otp': code},
      );
    });

    test('verify_validation_400 → Failure.validation(Email, Otp)', () async {
      enqueue('verify_validation_400');

      expect(
        (await repository.verifyResetCode(verifyParams)).getLeft().toNullable(),
        isA<ValidationFailure>().having(
          (f) => f.fieldErrors.keys,
          'fields',
          unorderedEquals(['Email', 'Otp']),
        ),
      );
    });

    transportFailures(() => repository.verifyResetCode(verifyParams));
  });

  group('resetPassword', () {
    test('reset 200 then login 200 → PasswordResetAndSignedIn, session '
        'saved', () async {
      enqueue('reset_success_200');
      enqueue('login_success_200');

      final result = await repository.resetPassword(resetParams);

      final session = fixtureSession();
      expect(
        result,
        Right<Failure, ResetPasswordOutcome>(PasswordResetAndSignedIn(session)),
      );
      verify(() => local.saveSession(session)).called(1);
      expect(api.adapter.requests.map((r) => r.path), [
        ApiEndpoints.authResetPassword,
        ApiEndpoints.authLogin,
      ]);
      // The sign-in uses the new password, exactly as typed.
      final login =
          jsonDecode(utf8.decode(api.adapter.requestBodies.last))
              as Map<String, Object?>;
      expect(login['email'], email);
      expect(login['password'], newPassword);
    });

    test('the saved session re-arms the expiry latch, as a sign-in '
        'does', () async {
      enqueue('reset_success_200');
      enqueue('login_success_200');
      api.sessionExpired.notifyExpired();

      await repository.resetPassword(resetParams);

      expect(api.sessionExpired.isExpired, isFalse);
    });

    for (final name in [
      'login_invalid_credentials_400',
      'login_validation_400',
    ]) {
      test('reset 200 then $name → PasswordResetButSignInFailed, never a '
          'failure (FR-019)', () async {
        enqueue('reset_success_200');
        enqueue(name);

        expect(
          await repository.resetPassword(resetParams),
          const Right<Failure, ResetPasswordOutcome>(
            PasswordResetButSignInFailed(email),
          ),
        );
        verifyNever(() => local.saveSession(any()));
      });
    }

    test('reset 200 then offline → PasswordResetButSignInFailed', () async {
      enqueue('reset_success_200');
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );

      expect(
        await repository.resetPassword(resetParams),
        const Right<Failure, ResetPasswordOutcome>(
          PasswordResetButSignInFailed(email),
        ),
      );
    });

    test('reset 200, login 200, then a failed save → '
        'PasswordResetButSignInFailed, nothing half saved', () async {
      enqueue('reset_success_200');
      enqueue('login_success_200');
      when(() => local.saveSession(any())).thenThrow(Exception('disk'));

      expect(
        await repository.resetPassword(resetParams),
        const Right<Failure, ResetPasswordOutcome>(
          PasswordResetButSignInFailed(email),
        ),
      );
      verify(local.clearSession).called(1);
    });

    group("the phone's record of the account's sign-in methods (spec 009 "
        'R4)', () {
      late MockKnownSignInMethodsRepository known;
      late AuthRepositoryImpl withRecord;

      setUp(() {
        known = MockKnownSignInMethodsRepository();
        when(() => known.forgetAll(any())).thenAnswer((_) async {
          return const Right(unit);
        });
        withRecord = AuthRepositoryImpl(
          remote: AuthRemoteDataSource(api.client),
          local: local,
          sessionExpiredNotifier: api.sessionExpired,
          logger: logger,
          now: () => DateTime.utc(2026, 10, 28),
          knownMethods: known,
        );
      });

      test('a reset that signs in forgets every provider of that account, '
          'after the session is saved', () async {
        enqueue('reset_success_200');
        enqueue('login_success_200');

        final result = await withRecord.resetPassword(resetParams);

        final session = fixtureSession();
        expect(
          result.getRight().toNullable(),
          PasswordResetAndSignedIn(session),
        );
        verifyInOrder([
          () => local.saveSession(session),
          () => known.forgetAll(session.userId),
        ]);
      });

      test('a record that cannot be written does not fail the reset', () async {
        when(() => known.forgetAll(any())).thenAnswer(
          (_) async => const Left(Failure.cache()),
        );
        enqueue('reset_success_200');
        enqueue('login_success_200');

        final result = await withRecord.resetPassword(resetParams);

        expect(result.getRight().toNullable(), isA<PasswordResetAndSignedIn>());
      });

      test('a reset whose sign-in failed has no account to forget', () async {
        enqueue('reset_success_200');
        enqueue('login_invalid_credentials_400');

        await withRecord.resetPassword(resetParams);

        verifyNever(() => known.forgetAll(any()));
      });

      test('a rejected code forgets nothing', () async {
        enqueue('reset_invalid_code_400');

        await withRecord.resetPassword(resetParams);

        verifyNever(() => known.forgetAll(any()));
      });
    });

    final rejections = <String, VerifyCodeOutcome>{
      'reset_invalid_code_400': const CodeInvalid(),
      'reset_expired_code_400': const CodeExpired(),
    };
    for (final MapEntry(key: name, value: reason) in rejections.entries) {
      test('$name → ResetCodeRejected($reason), no sign-in', () async {
        enqueue(name);

        expect(
          await repository.resetPassword(resetParams),
          Right<Failure, ResetPasswordOutcome>(ResetCodeRejected(reason)),
        );
        expect(api.adapter.requests, hasLength(1));
      });
    }

    test('"Too many attempts" on reset → ResetCodeRejected with '
        'CodeAttemptsExceeded', () async {
      enqueue('verify_too_many_attempts_400');

      expect(
        await repository.resetPassword(resetParams),
        const Right<Failure, ResetPasswordOutcome>(
          ResetCodeRejected(CodeAttemptsExceeded()),
        ),
      );
    });

    test('reset_weak_password_400 → Failure.validation(NewPassword)', () async {
      enqueue('reset_weak_password_400');
      final body =
          authFixtureBody('reset_weak_password_400')! as Map<String, Object?>;

      expect(
        await repository.resetPassword(resetParams),
        Left<Failure, ResetPasswordOutcome>(
          Failure.validation(
            fieldErrors: {
              'NewPassword': [body['message']! as String],
            },
          ),
        ),
      );
      expect(api.adapter.requests, hasLength(1));
    });

    test('reset_validation_400 → Failure.validation with its 4 keys', () async {
      enqueue('reset_validation_400');

      expect(
        (await repository.resetPassword(resetParams)).getLeft().toNullable(),
        isA<ValidationFailure>().having(
          (f) => f.fieldErrors.keys,
          'fields',
          unorderedEquals(['Email', 'Otp', 'NewPassword', 'ConfirmPassword']),
        ),
      );
    });

    test('a timeout → Failure.timeout, no sign-in', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );

      expect(
        await repository.resetPassword(resetParams),
        const Left<Failure, ResetPasswordOutcome>(Failure.timeout()),
      );
      expect(api.adapter.requests, hasLength(1));
    });

    transportFailures(() => repository.resetPassword(resetParams));
  });
}
