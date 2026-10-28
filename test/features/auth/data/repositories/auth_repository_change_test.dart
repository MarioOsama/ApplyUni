import 'dart:convert';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';

/// Change password (spec 004 T017), with every `change_*` fixture through
/// the real API stack.
void main() {
  const currentPassword = 'Old-Pa55word';
  const newPassword = 'N3w-Pa55word';
  const params = ChangePasswordParams(
    currentPassword: currentPassword,
    newPassword: newPassword,
  );
  const token = 'stored.token.sig';

  late AuthApiHarness api;
  late MockAppLogger logger;
  late AuthRepositoryImpl repository;
  late List<String> logged;

  setUp(() {
    api = AuthApiHarness();
    // Signed in: the auth interceptor sends this token.
    when(api.secureStorage.readToken).thenAnswer((_) async => token);
    logger = MockAppLogger();
    logged = [];
    when(() => logger.warning(any())).thenAnswer(
      (i) => logged.add(i.positionalArguments.single as String),
    );
    repository = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(api.client),
      local: MockAuthLocalDataSource(),
      sessionExpiredNotifier: api.sessionExpired,
      logger: logger,
      now: () => DateTime.utc(2026, 10, 28),
    );
  });

  tearDown(() {
    for (final line in logged) {
      expect(line, isNot(contains('Pa55')), reason: line);
      expect(line, isNot(contains(token)), reason: line);
    }
    return api.dispose();
  });

  void enqueue(String name) => api.adapter.enqueue(authFakeResponse(name));

  Future<Either<Failure, ChangePasswordOutcome>> change() =>
      repository.changePassword(params);

  test('change_success_200 → PasswordChanged; the body and the token are '
      'sent', () async {
    enqueue('change_success_200');

    expect(
      await change(),
      const Right<Failure, ChangePasswordOutcome>(PasswordChanged()),
    );
    final request = api.adapter.requests.single;
    expect(request.path, ApiEndpoints.authChangePassword);
    expect(request.headers['Authorization'], 'Bearer $token');
    expect(jsonDecode(utf8.decode(api.adapter.requestBodies.single)), {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'confirmPassword': newPassword,
    });
  });

  test('change_wrong_current_400 → WrongCurrentPassword, and no expiry '
      '(FR-031)', () async {
    enqueue('change_wrong_current_400');

    expect(
      await change(),
      const Right<Failure, ChangePasswordOutcome>(WrongCurrentPassword()),
    );
    expect(api.sessionExpired.isExpired, isFalse);
  });

  test('change_weak_password_400 → Failure.validation(NewPassword)', () async {
    enqueue('change_weak_password_400');
    final body =
        authFixtureBody('change_weak_password_400')! as Map<String, Object?>;

    expect(
      await change(),
      Left<Failure, ChangePasswordOutcome>(
        Failure.validation(
          fieldErrors: {
            'NewPassword': [body['message']! as String],
          },
        ),
      ),
    );
  });

  test(
    'change_confirm_mismatch_400 → Failure.validation(ConfirmPassword)',
    () async {
      enqueue('change_confirm_mismatch_400');

      expect(
        (await change()).getLeft().toNullable(),
        isA<ValidationFailure>().having(
          (f) => f.fieldErrors.keys,
          'fields',
          ['ConfirmPassword'],
        ),
      );
    },
  );

  test('change_validation_400 → Failure.validation with its 3 keys', () async {
    enqueue('change_validation_400');

    expect(
      (await change()).getLeft().toNullable(),
      isA<ValidationFailure>().having(
        (f) => f.fieldErrors.keys,
        'fields',
        unorderedEquals(['CurrentPassword', 'NewPassword', 'ConfirmPassword']),
      ),
    );
  });

  test('change_no_token_401 → Failure.unauthorized, and the interceptor '
      'signals the expiry (FR-026)', () async {
    enqueue('change_no_token_401');

    expect(
      await change(),
      const Left<Failure, ChangePasswordOutcome>(Failure.unauthorized()),
    );
    await pumpEventQueue();
    expect(api.sessionExpired.isExpired, isTrue);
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
      (await change()).getLeft().toNullable(),
      isA<ServerFailure>().having((f) => f.statusCode, 'status', 400),
    );
  });

  test('offline → Failure.network, nothing sent', () async {
    when(
      api.connectivity.currentStatus,
    ).thenAnswer((_) async => ConnectivityStatus.offline);

    expect(
      await change(),
      const Left<Failure, ChangePasswordOutcome>(Failure.network()),
    );
    expect(api.adapter.requests, isEmpty);
  });

  test('a timeout → Failure.timeout', () async {
    api.adapter.enqueue(
      const FakeResponse(throwType: DioExceptionType.receiveTimeout),
    );

    expect(
      await change(),
      const Left<Failure, ChangePasswordOutcome>(Failure.timeout()),
    );
  });

  for (final status in [429, 500]) {
    test('a $status → Failure.server($status)', () async {
      api.adapter.enqueue(FakeResponse(statusCode: status));

      expect(
        await change(),
        Left<Failure, ChangePasswordOutcome>(
          Failure.server(statusCode: status),
        ),
      );
    });
  }
}
