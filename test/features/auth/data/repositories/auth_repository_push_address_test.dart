import 'dart:async';
import 'dart:convert';

import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/fake_push_address_source.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';

/// Sign-in and the push address (spec 008 T037, R7, PR §5): the login carries
/// the address when it is ready within 3 s, and the address is marked as in
/// use only after a sign-in the server accepted.
void main() {
  late AuthApiHarness api;
  late MockAuthLocalDataSource local;
  late MockAppLogger logger;
  late FakePushAddressSource source;
  late AuthRepositoryImpl repository;
  late List<String> logged;

  setUpAll(() => registerFallbackValue(sampleSession));

  setUp(() {
    api = AuthApiHarness();
    local = MockAuthLocalDataSource();
    logger = MockAppLogger();
    logged = [];
    source = FakePushAddressSource();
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
      pushAddressSource: source,
    );
  });

  tearDown(() => api.dispose());

  Map<String, Object?> loginBody() {
    final index = api.adapter.requests.indexWhere(
      (r) => r.path == ApiEndpoints.authLogin,
    );
    expect(index, isNot(-1), reason: 'no login was sent');
    return jsonDecode(utf8.decode(api.adapter.requestBodies[index]))
        as Map<String, Object?>;
  }

  group('signIn', () {
    test('an address that is ready goes with the login, and is marked after '
        'the 200', () async {
      api.adapter.enqueue(authFakeResponse('login_success_200'));

      final result = await repository.signIn(sampleSignIn);

      expect(result.getRight().toNullable(), isA<SignedIn>());
      expect(loginBody()['deviceToken'], fakePushAddress);
      expect(source.events, ['address', 'mark']);
      // The deadline asked of the source is the 3 s of SC-006.
      expect(source.timeouts, [const Duration(seconds: 3)]);
    });

    test(
      'no address: the login goes without the key, nothing is marked',
      () async {
        source.address = null;
        api.adapter.enqueue(authFakeResponse('login_success_200'));

        final result = await repository.signIn(sampleSignIn);

        expect(result.getRight().toNullable(), isA<SignedIn>());
        expect(loginBody().containsKey('deviceToken'), isFalse);
        expect(source.events, ['address']);
      },
    );

    test('an empty address is none', () async {
      source.address = '';
      api.adapter.enqueue(authFakeResponse('login_success_200'));

      await repository.signIn(sampleSignIn);

      expect(loginBody().containsKey('deviceToken'), isFalse);
      expect(source.events, ['address']);
    });

    for (final name in [
      'login_wrong_password_400',
      'login_invalid_credentials_400',
      'login_validation_400',
    ]) {
      test('$name: the address was sent, but nothing is marked', () async {
        api.adapter.enqueue(authFakeResponse(name));

        await repository.signIn(sampleSignIn);

        expect(loginBody()['deviceToken'], fakePushAddress);
        expect(source.events, ['address']);
      });
    }

    test('a 429 and a 500 mark nothing either', () async {
      api.adapter
        ..enqueue(const FakeResponse(statusCode: 429))
        ..enqueue(const FakeResponse(statusCode: 500));

      await repository.signIn(sampleSignIn);
      await repository.signIn(sampleSignIn);

      expect(source.events, ['address', 'address']);
    });

    test('a source that throws: the sign-in goes without an address and the '
        'type is logged, never the address', () async {
      source.error = const FormatException('push down $fakePushAddress');
      api.adapter.enqueue(authFakeResponse('login_success_200'));

      final result = await repository.signIn(sampleSignIn);

      expect(result.getRight().toNullable(), isA<SignedIn>());
      expect(loginBody().containsKey('deviceToken'), isFalse);
      expect(logged, contains(contains('FormatException')));
      for (final line in logged) {
        expect(line, isNot(contains('secret')));
      }
    });

    test('a mark that throws does not fail the sign-in', () async {
      source.markError = Exception('prefs');
      api.adapter.enqueue(authFakeResponse('login_success_200'));

      final result = await repository.signIn(sampleSignIn);

      expect(result.getRight().toNullable(), isA<SignedIn>());
      expect(logged, contains(contains('Marking the push address failed')));
    });

    test('the mark comes right after the 200, even if the session can not '
        'be saved (the server holds the address)', () async {
      when(() => local.saveSession(any())).thenThrow(Exception('disk'));
      api.adapter.enqueue(authFakeResponse('login_success_200'));

      final result = await repository.signIn(sampleSignIn);

      expect(result.isLeft(), isTrue);
      expect(source.events, ['address', 'mark']);
    });

    test(
      'without a source the login has no address and nothing breaks',
      () async {
        repository = AuthRepositoryImpl(
          remote: AuthRemoteDataSource(api.client),
          local: local,
          sessionExpiredNotifier: api.sessionExpired,
          logger: logger,
          now: () => DateTime.utc(2026, 10, 27),
        );
        api.adapter.enqueue(authFakeResponse('login_success_200'));

        await repository.signIn(sampleSignIn);

        expect(loginBody().containsKey('deviceToken'), isFalse);
      },
    );

    // testWidgets: the pumps move a fake clock, so the 3 s costs no real time.
    testWidgets('a source that never answers: the login goes at 3 s, without '
        'an address', (tester) async {
      source.hang = true;
      api.adapter.enqueue(authFakeResponse('login_success_200'));
      SignInOutcome? outcome;
      unawaited(
        repository.signIn(sampleSignIn).then((r) => outcome = r.toNullable()),
      );

      await tester.pump(const Duration(milliseconds: 2900));
      expect(api.adapter.requests, isEmpty);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();

      expect(outcome, isA<SignedIn>());
      expect(loginBody().containsKey('deviceToken'), isFalse);
      expect(source.events, ['address']);
    });

    testWidgets('a source that ignores the deadline still costs at most '
        '3 s', (tester) async {
      source.delay = const Duration(seconds: 10);
      api.adapter.enqueue(authFakeResponse('login_success_200'));
      SignInOutcome? outcome;
      unawaited(
        repository.signIn(sampleSignIn).then((r) => outcome = r.toNullable()),
      );

      await tester.pump(const Duration(milliseconds: 3100));
      await tester.pump();

      expect(outcome, isA<SignedIn>());
      expect(loginBody().containsKey('deviceToken'), isFalse);
      expect(source.events, ['address']);
      // Let the source's own timer end.
      await tester.pump(const Duration(seconds: 8));
    });

    testWidgets('an address that comes in time (1 s) is sent', (tester) async {
      source.delay = const Duration(seconds: 1);
      api.adapter.enqueue(authFakeResponse('login_success_200'));
      SignInOutcome? outcome;
      unawaited(
        repository.signIn(sampleSignIn).then((r) => outcome = r.toNullable()),
      );

      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pump();

      expect(outcome, isA<SignedIn>());
      expect(loginBody()['deviceToken'], fakePushAddress);
      expect(source.events, ['address', 'mark']);
    });
  });

  group('createAccount', () {
    test('the account is created without an address, and the sign-in that '
        'follows carries it and marks it', () async {
      api.adapter
        ..onPath(
          ApiEndpoints.authCreate,
          authFakeResponse('create_success_200'),
        )
        ..onPath(ApiEndpoints.authLogin, authFakeResponse('login_success_200'));

      final result = await repository.createAccount(sampleCreateAccount);

      expect(result.getRight().toNullable(), isA<AccountCreated>());
      final createIndex = api.adapter.requests.indexWhere(
        (r) => r.path == ApiEndpoints.authCreate,
      );
      final createBody =
          jsonDecode(utf8.decode(api.adapter.requestBodies[createIndex]))
              as Map<String, Object?>;
      expect(createBody.containsKey('deviceToken'), isFalse);
      expect(loginBody()['deviceToken'], fakePushAddress);
      expect(source.events, ['address', 'mark']);
    });

    test('a failed create asks for no address', () async {
      api.adapter.enqueue(authFakeResponse('create_email_taken_400'));

      await repository.createAccount(sampleCreateAccount);

      expect(source.events, isEmpty);
    });
  });
}
