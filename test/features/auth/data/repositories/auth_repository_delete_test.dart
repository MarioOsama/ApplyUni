import 'dart:convert';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/fake_social_auth_service.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';
import 'known_methods_mock.dart';

class _MockCleaner extends Mock implements UserDataCleaner {}

class _SecretError implements Exception {
  @override
  String toString() => 'student@example.com is signed in';
}

/// A service that breaks its contract and throws from the Firebase deletion.
class _ThrowingDeleteService extends FakeSocialAuthService {
  _ThrowingDeleteService({super.callLog});

  @override
  Future<bool> deleteSignedInUser() async {
    await super.deleteSignedInUser();
    throw _SecretError();
  }
}

/// Account deletion (spec 009 T052, research R10): the request with the
/// bearer token, the cleanup in its order after a 200, and nothing touched
/// on any failure.
void main() {
  late AuthApiHarness api;
  late MockAuthLocalDataSource local;
  late MockAppLogger logger;
  late _MockCleaner cleaner;
  late MockKnownSignInMethodsRepository known;
  late FakeSocialAuthService service;
  late List<String> calls;
  late List<String> logged;

  setUpAll(() => registerFallbackValue(KnownProvider.google));

  setUp(() {
    api = AuthApiHarness();
    local = MockAuthLocalDataSource();
    logger = MockAppLogger();
    cleaner = _MockCleaner();
    known = MockKnownSignInMethodsRepository();
    calls = [];
    logged = [];
    service = FakeSocialAuthService(callLog: calls);
    when(() => logger.warning(any())).thenAnswer(
      (i) => logged.add(i.positionalArguments.single as String),
    );
    when(local.readSession).thenAnswer((_) async => sampleSession);
    when(local.clearEverything).thenAnswer((_) async {
      calls.add('clearEverything@${api.adapter.requests.length}');
    });
    when(cleaner.signedOut).thenAnswer((_) async => calls.add('cleaner'));
    when(() => known.forgetAll(any())).thenAnswer((i) async {
      calls.add('forgetAll:${i.positionalArguments.single}');
      return const Right(unit);
    });
  });

  tearDown(() => api.dispose());

  AuthRepositoryImpl repository({SocialAuthService? socialAuthService}) =>
      AuthRepositoryImpl(
        remote: AuthRemoteDataSource(api.client),
        local: local,
        sessionExpiredNotifier: api.sessionExpired,
        logger: logger,
        now: () => DateTime.utc(2026, 12, 10),
        userDataCleaner: cleaner,
        socialAuthService: socialAuthService ?? service,
        knownMethods: known,
      );

  Map<String, Object?> sentBody() =>
      jsonDecode(utf8.decode(api.adapter.requestBodies.single))
          as Map<String, Object?>;

  void expectNothingTouched() {
    verifyNever(local.clearEverything);
    verifyNever(cleaner.signedOut);
    verifyNever(() => known.forgetAll(any()));
    expect(service.signOutCalls, 0);
    expect(service.revokedCodes, isEmpty);
    expect(service.deleteUserCalls, 0);
  }

  group('a 200', () {
    test('with a password: the request carries the bearer and the password, '
        'then the cleanup runs in order, with no logout', () async {
      api.adapter.enqueue(accountFakeResponse('remove_account_success_200'));

      final result = await repository().deleteAccount(
        const DeleteWithPassword('Pass-word1!'),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountOutcome>(
          DeleteAccountOutcome.deleted,
        ),
      );
      final request = api.adapter.requests.single;
      expect(request.path, ApiEndpoints.authRemoveAccount);
      expect(request.headers['Authorization'], 'Bearer ${sampleSession.token}');
      expect(sentBody(), {'password': 'Pass-word1!'});
      expect(calls, [
        // Nothing was cleared before the server answered.
        'clearEverything@1',
        'cleaner',
        'signOut',
        'forgetAll:$sampleUserId',
      ]);
      expect(
        api.adapter.requests.where((r) => r.path == ApiEndpoints.authLogout),
        isEmpty,
        reason: 'the account no longer exists, so no Auth/logout',
      );
    });

    test('with a Google token: only the token is sent', () async {
      api.adapter.enqueue(accountFakeResponse('remove_account_with_token_200'));

      final result = await repository().deleteAccount(
        const DeleteWithProvider(
          provider: SocialProvider.google,
          idToken: 'fresh-token',
        ),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountOutcome>(
          DeleteAccountOutcome.deleted,
        ),
      );
      expect(sentBody(), {'idToken': 'fresh-token'});
      expect(service.revokedCodes, isEmpty);
      expect(calls, [
        'clearEverything@1',
        'cleaner',
        'deleteSignedInUser',
        'signOut',
        'forgetAll:$sampleUserId',
      ]);
    });

    test('with Apple: the code is withdrawn after the cleaner, then the '
        'Firebase user is deleted, before the provider sign-out', () async {
      api.adapter.enqueue(accountFakeResponse('remove_account_with_token_200'));

      final result = await repository().deleteAccount(
        const DeleteWithProvider(
          provider: SocialProvider.apple,
          idToken: 'fresh-token',
          appleCode: 'apple-code',
        ),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountOutcome>(
          DeleteAccountOutcome.deleted,
        ),
      );
      expect(service.revokedCodes, ['apple-code']);
      expect(calls, [
        'clearEverything@1',
        'cleaner',
        'revokeApple',
        'deleteSignedInUser',
        'signOut',
        'forgetAll:$sampleUserId',
      ]);
    });

    test('password and Apple (AD.5b): the request carries the password only, '
        'and the Apple code is withdrawn', () async {
      api.adapter.enqueue(accountFakeResponse('remove_account_success_200'));

      await repository().deleteAccount(
        const DeleteWithPasswordAndApple(
          password: 'Pass-word1!',
          appleCode: 'apple-code',
        ),
      );

      expect(sentBody(), {'password': 'Pass-word1!'});
      expect(service.revokedCodes, ['apple-code']);
      expect(calls, contains('revokeApple'));
    });

    test('password and Apple: the Firebase user is deleted after the Apple '
        'withdrawal and before the sign-out', () async {
      api.adapter.enqueue(accountFakeResponse('remove_account_success_200'));

      await repository().deleteAccount(
        const DeleteWithPasswordAndApple(
          password: 'Pass-word1!',
          appleCode: 'apple-code',
        ),
      );

      expect(calls, [
        'clearEverything@1',
        'cleaner',
        'revokeApple',
        'deleteSignedInUser',
        'signOut',
        'forgetAll:$sampleUserId',
      ]);
      expect(service.deleteUserCalls, 1);
    });

    test('a provider proof deletes the Firebase user before the provider '
        'sign-out (audit A-150)', () async {
      api.adapter.enqueue(accountFakeResponse('remove_account_with_token_200'));
      final order = <String>[];
      final tracking = _OrderedSocial(order);

      await repository(socialAuthService: tracking).deleteAccount(
        const DeleteWithProvider(
          provider: SocialProvider.google,
          idToken: 'fresh-token',
        ),
      );

      expect(order, ['deleteSignedInUser', 'signOut']);
      expect(logged, isEmpty);
    });

    test('a password-only proof never touches the Firebase user (no session '
        'was opened)', () async {
      api.adapter.enqueue(accountFakeResponse('remove_account_success_200'));

      await repository().deleteAccount(
        const DeleteWithPassword('Pass-word1!'),
      );

      expect(service.deleteUserCalls, 0);
      expect(service.callLog, isNot(contains('deleteSignedInUser')));
      expect(service.signOutCalls, 1);
    });

    test('a failed Firebase user deletion is logged, and the account is still '
        'deleted and signed out', () async {
      service.deleteUserResult = false;
      api.adapter.enqueue(accountFakeResponse('remove_account_with_token_200'));

      final result = await repository().deleteAccount(
        const DeleteWithProvider(
          provider: SocialProvider.google,
          idToken: 'fresh-token',
        ),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountOutcome>(
          DeleteAccountOutcome.deleted,
        ),
      );
      expect(logged, ['Deleting the Firebase user failed']);
      expect(service.signOutCalls, 1);
      expect(calls.last, 'forgetAll:$sampleUserId');
    });

    test('a throwing Firebase user deletion is logged by type only, and the '
        'account is still deleted and signed out', () async {
      final throwing = _ThrowingDeleteService(callLog: calls);
      api.adapter.enqueue(accountFakeResponse('remove_account_with_token_200'));

      final result = await repository(socialAuthService: throwing)
          .deleteAccount(
            const DeleteWithProvider(
              provider: SocialProvider.google,
              idToken: 'fresh-token',
            ),
          );

      expect(
        result,
        const Right<Failure, DeleteAccountOutcome>(
          DeleteAccountOutcome.deleted,
        ),
      );
      expect(logged, ['Deleting the Firebase user failed: _SecretError']);
      expect(logged.join(), isNot(contains('student@example.com')));
      expect(throwing.signOutCalls, 1);
      expect(calls.last, 'forgetAll:$sampleUserId');
    });

    test('a failed withdrawal is logged by type, and the account is still '
        'deleted', () async {
      service.revokeResult = false;
      api.adapter.enqueue(accountFakeResponse('remove_account_with_token_200'));

      final result = await repository().deleteAccount(
        const DeleteWithProvider(
          provider: SocialProvider.apple,
          idToken: 'fresh-token',
          appleCode: 'apple-code',
        ),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountOutcome>(
          DeleteAccountOutcome.deleted,
        ),
      );
      expect(logged, ["Withdrawing Apple's access failed"]);
      expect(calls.last, 'forgetAll:$sampleUserId');
      expect(logged.join(), isNot(contains('apple-code')));
    });

    test('a failed clear or forget does not undo the deletion; each is logged '
        'by type', () async {
      when(local.clearEverything).thenThrow(const CacheException());
      when(() => known.forgetAll(any())).thenThrow(const CacheException());
      api.adapter.enqueue(accountFakeResponse('remove_account_success_200'));

      final result = await repository().deleteAccount(
        const DeleteWithPassword('Pass-word1!'),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountOutcome>(
          DeleteAccountOutcome.deleted,
        ),
      );
      expect(logged, [
        'Clearing the session on deletion failed: CacheException',
        'Forgetting the sign-in methods failed: CacheException',
      ]);
      verify(cleaner.signedOut).called(1);
    });

    test('no provider service: the cleanup still runs', () async {
      api.adapter.enqueue(accountFakeResponse('remove_account_success_200'));
      final bare = AuthRepositoryImpl(
        remote: AuthRemoteDataSource(api.client),
        local: local,
        sessionExpiredNotifier: api.sessionExpired,
        logger: logger,
        now: () => DateTime.utc(2026, 12, 10),
        userDataCleaner: cleaner,
      );

      final result = await bare.deleteAccount(
        const DeleteWithPassword('Pass-word1!'),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountOutcome>(
          DeleteAccountOutcome.deleted,
        ),
      );
      verify(local.clearEverything).called(1);
    });
  });

  group('a refusal changes nothing', () {
    test('"Incorrect password." is a wrong password, for both password '
        'proofs', () async {
      for (final proof in const <DeleteAccountProof>[
        DeleteWithPassword('nope'),
        DeleteWithPasswordAndApple(password: 'nope', appleCode: 'c'),
      ]) {
        api.adapter.enqueue(
          accountFakeResponse('remove_account_wrong_password_400'),
        );

        final result = await repository().deleteAccount(proof);

        expect(
          result,
          const Right<Failure, DeleteAccountOutcome>(
            DeleteAccountOutcome.wrongPassword,
          ),
        );
      }
      expectNothingTouched();
    });

    test('another 400 to a password is a server failure, never a wrong '
        'password', () async {
      api.adapter.enqueue(
        FakeResponse.json({
          'success': false,
          'message': 'Something else.',
          'data': null,
        }, statusCode: 400),
      );

      final result = await repository().deleteAccount(
        const DeleteWithPassword('x'),
      );

      expect(result.getLeft().toNullable(), isA<ServerFailure>());
      expectNothingTouched();
    });

    // Captured on 2026-12-12 (spec 009 R10): another Google account's token.
    test('a 400 to a token proof is a wrong account (captured)', () async {
      api.adapter.enqueue(
        accountFakeResponse('remove_account_wrong_account_400'),
      );

      final result = await repository().deleteAccount(
        const DeleteWithProvider(
          provider: SocialProvider.google,
          idToken: 'other-accounts-token',
        ),
      );

      expect(
        result,
        const Right<Failure, DeleteAccountOutcome>(
          DeleteAccountOutcome.wrongAccount,
        ),
      );
      expectNothingTouched();
    });

    test('PROVISIONAL: a 5xx to a token proof is a failure, not a wrong '
        'account', () async {
      api.adapter.enqueue(
        FakeResponse.json({
          'success': false,
          'message': 'boom',
          'data': null,
        }, statusCode: 500),
      );

      final result = await repository().deleteAccount(
        const DeleteWithProvider(
          provider: SocialProvider.google,
          idToken: 't',
        ),
      );

      expect(result.getLeft().toNullable(), isA<ServerFailure>());
      expectNothingTouched();
    });
  });

  group('a failure changes nothing', () {
    for (final (label, response, matcher) in <(String, FakeResponse, Matcher)>[
      (
        'a 500',
        FakeResponse.json({
          'success': false,
          'message': 'boom',
          'data': null,
        }, statusCode: 500),
        isA<ServerFailure>(),
      ),
      (
        'no connection',
        const FakeResponse(throwType: DioExceptionType.connectionError),
        isA<NetworkFailure>(),
      ),
      (
        'a timeout',
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
        isA<TimeoutFailure>(),
      ),
      (
        'a 200 that is not "true"',
        FakeResponse.json({'success': true, 'message': 'ok', 'data': 'x'}),
        isA<UnknownFailure>(),
      ),
    ]) {
      test('$label leaves the session and the data alone', () async {
        api.adapter.enqueue(response);

        final result = await repository().deleteAccount(
          const DeleteWithPassword('Pass-word1!'),
        );

        expect(result.getLeft().toNullable(), matcher);
        expectNothingTouched();
      });
    }

    test('a 401 is unauthorized and, with the stored token, signals the '
        'expiry; nothing is cleaned here', () async {
      when(
        api.secureStorage.readToken,
      ).thenAnswer((_) async => sampleSession.token);
      api.adapter.enqueue(accountFakeResponse('remove_account_no_session_401'));
      final expiries = <void>[];
      final listening = api.sessionExpired.stream.listen(expiries.add);
      addTearDown(listening.cancel);

      final result = await repository().deleteAccount(
        const DeleteWithPassword('Pass-word1!'),
      );
      await pumpEventQueue();

      expect(result.getLeft().toNullable(), isA<UnauthorizedFailure>());
      expect(expiries, hasLength(1));
      expectNothingTouched();
    });

    test('no stored session sends nothing and is unauthorized', () async {
      when(local.readSession).thenAnswer((_) async => null);

      final result = await repository().deleteAccount(
        const DeleteWithPassword('Pass-word1!'),
      );

      expect(result.getLeft().toNullable(), isA<UnauthorizedFailure>());
      expect(api.adapter.requests, isEmpty);
      expectNothingTouched();
    });

    test('an unreadable session sends nothing and logs the type', () async {
      when(local.readSession).thenThrow(const CacheException());

      final result = await repository().deleteAccount(
        const DeleteWithPassword('Pass-word1!'),
      );

      expect(result.isLeft(), isTrue);
      expect(api.adapter.requests, isEmpty);
      expect(
        logged.single,
        'Reading the session to delete failed: CacheException',
      );
    });
  });

  test('nothing secret reaches the log on a refusal or a failure', () async {
    api.adapter
      ..enqueue(accountFakeResponse('remove_account_wrong_password_400'))
      ..enqueue(
        FakeResponse.json({
          'success': false,
          'message': 'boom',
          'data': null,
        }, statusCode: 500),
      );

    await repository().deleteAccount(const DeleteWithPassword('Zq-secret-pw'));
    await repository().deleteAccount(const DeleteWithPassword('Zq-secret-pw'));

    expect(logged.join(), isNot(contains('Zq-secret-pw')));
    expect(logged.join(), isNot(contains(sampleSession.token)));
  });
}

/// A service that records the order of its Firebase calls in [order].
class _OrderedSocial extends FakeSocialAuthService {
  _OrderedSocial(this.order);

  final List<String> order;

  @override
  Future<bool> deleteSignedInUser() async {
    order.add('deleteSignedInUser');
    return super.deleteSignedInUser();
  }

  @override
  Future<void> signOut() async {
    order.add('signOut');
    await super.signOut();
  }
}
