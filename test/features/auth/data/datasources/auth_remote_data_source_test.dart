import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/request_extras.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/models/change_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/forgot_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/reset_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/verify_otp_request_model.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';

/// Collects every log line the stack writes.
class _Recorder extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);

  String get text => lines.join('\n');
}

void main() {
  // Storage is empty: sign-out clears it before it calls logout.
  late AuthApiHarness api;
  late FakeHttpClientAdapter adapter;
  late AuthRemoteDataSource remote;

  final login = LoginRequestModel.fromParams(sampleSignIn);
  final create = CreateAccountRequestModel.fromParams(sampleCreateAccount);

  setUp(() {
    api = AuthApiHarness();
    adapter = api.adapter;
    remote = AuthRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  Object? sentBody() => jsonDecode(utf8.decode(adapter.requestBodies.single));

  group('login', () {
    test('login_success_200 → the parsed reply', () async {
      adapter.enqueue(authFakeResponse('login_success_200'));

      final reply = await remote.login(login);

      expect(reply.token, fixtureToken);
      expect(reply.user.id, sampleUserId);
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, ApiEndpoints.authLogin);
      expect(request.headers.containsKey('Authorization'), isFalse);
      expect(sentBody(), login.toJson());
    });

    test('prod_login_success_200 (prod, 2026-12-22) → the parsed reply, with '
        'hasPassword', () async {
      adapter.enqueue(authFakeResponse('prod_login_success_200'));

      final reply = await remote.login(login);

      expect(reply.token, isNotEmpty);
      expect(reply.hasPassword, isTrue);
      expect(reply.user.email, 'student@example.com');
      expect(adapter.requests.single.path, ApiEndpoints.authLogin);
    });

    for (final name in [
      'login_invalid_credentials_400',
      'login_wrong_password_400',
    ]) {
      test('$name → ServerException(400) with the message', () async {
        adapter.enqueue(authFakeResponse(name));

        await expectLater(
          remote.login(login),
          throwsA(
            isA<ServerException>()
                .having((e) => e.statusCode, 'statusCode', 400)
                .having((e) => e.message, 'message', isNotNull),
          ),
        );
      });
    }

    test('login_validation_400 → ValidationException(Email, Password)', () {
      adapter.enqueue(authFakeResponse('login_validation_400'));

      return expectLater(
        remote.login(login),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.fieldErrors.keys,
            'fields',
            unorderedEquals(['Email', 'Password']),
          ),
        ),
      );
    });

    test('a 429 → ServerException(429)', () {
      adapter.enqueue(const FakeResponse(statusCode: 429));

      return expectLater(
        remote.login(login),
        throwsA(isA<ServerException>().having((e) => e.statusCode, 's', 429)),
      );
    });
  });

  group('create', () {
    test('create_success_200 → the parsed reply', () async {
      adapter.enqueue(authFakeResponse('create_success_200'));

      final reply = await remote.create(create);

      expect(reply.id, sampleUserId);
      expect(adapter.requests.single.path, ApiEndpoints.authCreate);
      expect(sentBody(), create.toJson());
    });

    test('prod_create_success_200 (prod, 2026-12-22) → the parsed reply, no '
        'session', () async {
      adapter.enqueue(authFakeResponse('prod_create_success_200'));

      final reply = await remote.create(create);

      expect(reply.id, '00000000-0000-0000-0000-000000000000');
      expect(reply.email, 'student@example.com');
      expect(adapter.requests.single.path, ApiEndpoints.authCreate);
    });

    test('create_email_taken_400 → ServerException(400) with the message', () {
      adapter.enqueue(authFakeResponse('create_email_taken_400'));

      return expectLater(
        remote.create(create),
        throwsA(
          isA<ServerException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having(
                (e) => e.message,
                'message',
                'User with this email already exists.',
              ),
        ),
      );
    });

    test('create_validation_400 → ValidationException with its 5 keys', () {
      adapter.enqueue(authFakeResponse('create_validation_400'));

      return expectLater(
        remote.create(create),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.fieldErrors.keys,
            'fields',
            unorderedEquals([
              'Email',
              'LastName',
              'Password',
              'UserName',
              'FirstName',
            ]),
          ),
        ),
      );
    });

    test('a 200 whose data is not an object → ParseException', () {
      adapter.enqueue(
        FakeResponse.json(const {'success': true, 'message': '', 'data': 1}),
      );

      return expectLater(
        remote.create(create),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('receive timeout (P15-14, approved 2026-12-12)', () {
    test('login waits 60 s for the reply', () async {
      adapter.enqueue(authFakeResponse('login_success_200'));

      await remote.login(login);

      expect(
        adapter.requests.single.receiveTimeout,
        AuthRemoteDataSource.authWriteReceiveTimeout,
      );
      expect(
        AuthRemoteDataSource.authWriteReceiveTimeout,
        const Duration(seconds: 60),
      );
    });

    test('create waits 60 s for the reply', () async {
      adapter.enqueue(authFakeResponse('create_success_200'));

      await remote.create(create);

      expect(
        adapter.requests.single.receiveTimeout,
        AuthRemoteDataSource.authWriteReceiveTimeout,
      );
    });
  });

  group('logout', () {
    for (final name in ['logout_with_token_302', 'logout_no_token_302']) {
      test('$name → UnknownException', () {
        adapter.enqueue(authFakeResponse(name));

        return expectLater(
          remote.logout('the.old.token', null),
          throwsA(isA<UnknownException>()),
        );
      });
    }

    test(
      'sends the given token and the JSON string "" with no address',
      () async {
        adapter.enqueue(FakeResponse.json(null));

        await remote.logout('the.old.token', null);

        final request = adapter.requests.single;
        expect(request.path, ApiEndpoints.authLogout);
        expect(request.headers['Authorization'], 'Bearer the.old.token');
        expect(utf8.decode(adapter.requestBodies.single), '""');
      },
    );

    test('the push address is the body, as a bare JSON string', () async {
      adapter.enqueue(FakeResponse.json(null));

      await remote.logout('the.old.token', 'fcm:address-1');

      expect(utf8.decode(adapter.requestBodies.single), '"fcm:address-1"');
    });

    test('the body is marked never to be logged (R8)', () async {
      adapter.enqueue(FakeResponse.json(null));

      await remote.logout('the.old.token', 'fcm:address-1');

      expect(adapter.requests.single.extra[RequestExtras.logBody], isFalse);
    });

    test('the reply is ignored: the 302 of logout_device_token_body_302 '
        'is only an UnknownException', () {
      adapter.enqueue(authFakeResponse('logout_device_token_body_302'));

      return expectLater(
        remote.logout('the.old.token', 'fcm:address-1'),
        throwsA(isA<UnknownException>()),
      );
    });
  });

  group('the logout body is never logged (spec 008 R8)', () {
    const address = 'fcm-address-AAAA:BBBB-secret-CCCC';

    test('with request logging on, the line says <hidden>, whatever the '
        'push address is', () async {
      final recorder = _Recorder();
      final logger = AppLogger(redactor: const Redactor(), output: recorder);
      final logging = AuthApiHarness(logger: logger);
      addTearDown(logging.dispose);
      logging.adapter.enqueue(authFakeResponse('logout_device_token_body_302'));

      await expectLater(
        AuthRemoteDataSource(logging.client).logout('the.old.token', address),
        throwsA(isA<UnknownException>()),
      );

      expect(recorder.text, contains(ApiEndpoints.authLogout));
      expect(recorder.text, contains('body: <hidden>'));
      expect(recorder.text, isNot(contains(address)));
      expect(recorder.text, isNot(contains('the.old.token')));
    });
  });

  group('spec 004 recovery endpoints (contracts/recovery-api.md)', () {
    const email = 'student@example.com';
    const code = '000000';
    final forgot = ForgotPasswordRequestModel.fromParams(
      const RequestCodeParams(email: email),
    );
    final verify = VerifyOtpRequestModel.fromParams(
      const VerifyCodeParams(email: email, code: code),
    );
    final reset = ResetPasswordRequestModel.fromParams(
      const ResetPasswordParams(
        email: email,
        code: code,
        newPassword: 'N3w-Pa55word',
      ),
    );
    final change = ChangePasswordRequestModel.fromParams(
      const ChangePasswordParams(
        currentPassword: 'Old-Pa55word',
        newPassword: 'N3w-Pa55word',
      ),
    );

    // Each endpoint: its call, path, body, a success fixture and a 400.
    final cases =
        <
          ({
            String name,
            String path,
            Future<void> Function() call,
            Map<String, dynamic> body,
            String success,
            String rejected,
          })
        >[
          (
            name: 'forgotPassword',
            path: ApiEndpoints.authForgotPassword,
            call: () => remote.forgotPassword(forgot),
            body: forgot.toJson(),
            success: 'forgot_success_200',
            rejected: 'forgot_too_soon_400',
          ),
          (
            name: 'verifyOtp',
            path: ApiEndpoints.authVerifyOtp,
            call: () => remote.verifyOtp(verify),
            body: verify.toJson(),
            success: 'verify_success_200',
            rejected: 'verify_invalid_code_400',
          ),
          (
            name: 'resetPassword',
            path: ApiEndpoints.authResetPassword,
            call: () => remote.resetPassword(reset),
            body: reset.toJson(),
            success: 'reset_success_200',
            rejected: 'reset_expired_code_400',
          ),
          (
            name: 'changePassword',
            path: ApiEndpoints.authChangePassword,
            call: () => remote.changePassword(change),
            body: change.toJson(),
            success: 'change_success_200',
            rejected: 'change_wrong_current_400',
          ),
        ];

    for (final c in cases) {
      group(c.name, () {
        test(
          '${c.success} completes: POST to its path with its body',
          () async {
            adapter.enqueue(authFakeResponse(c.success));

            await c.call();

            final request = adapter.requests.single;
            expect(request.method, 'POST');
            expect(request.path, c.path);
            expect(sentBody(), c.body);
          },
        );

        test('${c.rejected} → ServerException(400) with the message', () {
          adapter.enqueue(authFakeResponse(c.rejected));
          final body = authFixtureBody(c.rejected)! as Map<String, Object?>;

          return expectLater(
            c.call(),
            throwsA(
              isA<ServerException>()
                  .having((e) => e.statusCode, 'statusCode', 400)
                  .having((e) => e.message, 'message', body['message']),
            ),
          );
        });

        test('a 200 whose data is not true → ParseException', () {
          adapter.enqueue(
            FakeResponse.json(const {
              'success': true,
              'message': '',
              'data': false,
            }),
          );

          return expectLater(c.call(), throwsA(isA<ParseException>()));
        });

        if (c.path == ApiEndpoints.authForgotPassword) {
          test('waits 90 s for the reply (research R4)', () async {
            adapter.enqueue(authFakeResponse(c.success));

            await c.call();

            expect(
              adapter.requests.single.receiveTimeout,
              const Duration(seconds: 90),
            );
          });
        } else {
          test('keeps the 30 s default reply wait', () async {
            adapter.enqueue(authFakeResponse(c.success));

            await c.call();

            expect(
              adapter.requests.single.receiveTimeout,
              const Duration(seconds: 30),
            );
          });
        }
      });
    }

    test('forgot_unknown_email_200 completes like a known email', () {
      adapter.enqueue(authFakeResponse('forgot_unknown_email_200'));

      return expectLater(remote.forgotPassword(forgot), completes);
    });

    final validation = <(String, Future<void> Function(), List<String>)>[
      ('forgot_validation_400', () => remote.forgotPassword(forgot), ['Email']),
      (
        'verify_validation_400',
        () => remote.verifyOtp(verify),
        ['Email', 'Otp'],
      ),
      (
        'reset_validation_400',
        () => remote.resetPassword(reset),
        ['Email', 'Otp', 'NewPassword', 'ConfirmPassword'],
      ),
      (
        'change_validation_400',
        () => remote.changePassword(change),
        ['CurrentPassword', 'NewPassword', 'ConfirmPassword'],
      ),
      (
        'change_confirm_mismatch_400',
        () => remote.changePassword(change),
        ['ConfirmPassword'],
      ),
    ];
    for (final (name, call, fields) in validation) {
      test('$name → ValidationException($fields)', () {
        adapter.enqueue(authFakeResponse(name));

        return expectLater(
          call(),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.fieldErrors.keys,
              'fields',
              unorderedEquals(fields),
            ),
          ),
        );
      });
    }

    test('change_no_token_401 → UnauthorizedException', () {
      adapter.enqueue(authFakeResponse('change_no_token_401'));

      return expectLater(
        remote.changePassword(change),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });
}
