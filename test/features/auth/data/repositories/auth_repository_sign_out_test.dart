import 'dart:async';
import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/fake_push_address_source.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';

/// A logout that never answers, for SC-004.
class _HangingRemote extends Mock implements AuthRemoteDataSource {}

class _MockCleaner extends Mock implements UserDataCleaner {}

class _ThrowingSource extends FakePushAddressSource {
  @override
  String? currentAddress() => throw StateError('x');
}

/// Sign-out (T057, research R5, FR-024): the device is cleared first and
/// always; the logout is sent after, and nothing waits for it.
void main() {
  late AuthApiHarness api;
  late MockAuthLocalDataSource local;
  late MockAppLogger logger;
  late List<String> logged;

  setUp(() {
    api = AuthApiHarness();
    local = MockAuthLocalDataSource();
    logger = MockAppLogger();
    logged = [];
    when(() => logger.warning(any())).thenAnswer(
      (i) => logged.add(i.positionalArguments.single as String),
    );
    when(local.readSession).thenAnswer((_) async => sampleSession);
    when(local.clearEverything).thenAnswer((_) async {});
  });

  tearDown(() => api.dispose());

  AuthRepositoryImpl repository({
    AuthRemoteDataSource? remote,
    UserDataCleaner? cleaner,
    FakePushAddressSource? pushAddressSource,
  }) => AuthRepositoryImpl(
    remote: remote ?? AuthRemoteDataSource(api.client),
    local: local,
    sessionExpiredNotifier: api.sessionExpired,
    logger: logger,
    now: () => DateTime.utc(2026, 10, 27),
    userDataCleaner: cleaner,
    pushAddressSource: pushAddressSource,
  );

  void expectNoSecretLogged() {
    for (final line in logged) {
      expect(line, isNot(contains(sampleSession.token)));
      expect(line, isNot(contains(sampleUserId)));
    }
  }

  test('clears everything, then sends logout with the old token; the 302 '
      'is ignored', () async {
    final requestsAtClear = <int>[];
    when(local.clearEverything).thenAnswer((_) async {
      requestsAtClear.add(api.adapter.requests.length);
    });
    api.adapter.enqueue(authFakeResponse('logout_with_token_302'));
    final expiries = <void>[];
    final listening = api.sessionExpired.stream.listen(expiries.add);
    addTearDown(listening.cancel);

    await repository().signOut();
    await pumpEventQueue();

    // clearAll, so the expired-student marker goes too.
    verify(local.clearEverything).called(1);
    verifyNever(local.clearSession);
    expect(requestsAtClear, [0], reason: 'nothing sent before the clear');
    final request = api.adapter.requests.single;
    expect(request.path, ApiEndpoints.authLogout);
    expect(request.headers['Authorization'], 'Bearer ${sampleSession.token}');
    expect(expiries, isEmpty, reason: 'a sign-out is never an expiry');
    expect(logged, ['The logout request failed: UnknownException']);
    expectNoSecretLogged();
  });

  test('offline: the device is still signed out, with no error', () async {
    api.adapter.enqueue(
      const FakeResponse(throwType: DioExceptionType.connectionError),
    );

    await expectLater(repository().signOut(), completes);
    await pumpEventQueue();

    verify(local.clearEverything).called(1);
    expect(logged.single, startsWith('The logout request failed: '));
    expectNoSecretLogged();
  });

  test('a logout that never answers: signOut returns within 1 s (SC-004)', () {
    final remote = _HangingRemote();
    final never = Completer<void>();
    when(() => remote.logout(any(), any())).thenAnswer((_) => never.future);

    return repository(remote: remote).signOut().timeout(
      const Duration(seconds: 1),
      onTimeout: () => fail('signOut waited for the logout'),
    );
  });

  test('a failed clear is logged by type, and logout is still sent', () async {
    when(local.clearEverything).thenThrow(const CacheException());
    api.adapter.enqueue(authFakeResponse('logout_with_token_302'));

    await expectLater(repository().signOut(), completes);
    await pumpEventQueue();

    expect(api.adapter.requests, hasLength(1));
    expect(
      logged.first,
      'Clearing the session on sign-out failed: CacheException',
    );
    expectNoSecretLogged();
  });

  test('no stored session: clears, and sends nothing', () async {
    when(local.readSession).thenAnswer((_) async => null);

    await repository().signOut();
    await pumpEventQueue();

    verify(local.clearEverything).called(1);
    expect(api.adapter.requests, isEmpty);
    expect(logged, isEmpty);
  });

  test('an unreadable session: clears, and sends nothing', () async {
    when(local.readSession).thenThrow(const CacheException());

    await expectLater(repository().signOut(), completes);
    await pumpEventQueue();

    verify(local.clearEverything).called(1);
    expect(api.adapter.requests, isEmpty);
    expect(logged, [
      'Reading the session to sign out failed: CacheException',
    ]);
  });

  group("other features' per-student data (spec 006, research R5)", () {
    late _MockCleaner cleaner;

    setUp(() {
      cleaner = _MockCleaner();
      when(cleaner.signedOut).thenAnswer((_) async {});
      api.adapter.enqueue(authFakeResponse('logout_with_token_302'));
    });

    test('is dropped after the device is cleared, before logout', () async {
      final requestsAtClean = <int>[];
      when(cleaner.signedOut).thenAnswer((_) async {
        requestsAtClean.add(api.adapter.requests.length);
      });

      await repository(cleaner: cleaner).signOut();
      await pumpEventQueue();

      verifyInOrder([local.clearEverything, cleaner.signedOut]);
      verifyNever(cleaner.sessionExpired);
      expect(requestsAtClean, [0]);
      expect(api.adapter.requests, hasLength(1));
    });

    test('is dropped even when clearing the device fails', () async {
      when(local.clearEverything).thenThrow(const CacheException());

      await expectLater(repository(cleaner: cleaner).signOut(), completes);

      verify(cleaner.signedOut).called(1);
    });
  });

  // Spec 008 T040, R7 and R8: the address is read before anything is
  // cleared, then the cleaner (which starts the cancel), then the logout.
  group('the push address (spec 008 T040)', () {
    late FakePushAddressSource source;
    late List<String> order;
    late _MockCleaner cleaner;

    setUp(() {
      source = FakePushAddressSource();
      order = [];
      cleaner = _MockCleaner();
      when(local.readSession).thenAnswer((_) async {
        order.add('readSession');
        return sampleSession;
      });
      when(local.clearEverything).thenAnswer((_) async {
        order.add('clear');
      });
      when(cleaner.signedOut).thenAnswer((_) async {
        // What the notifications scope does: it starts the cancel, which
        // empties the address held in memory.
        order.add('cleaner');
        source.address = null;
      });
    });

    String logoutBody() => utf8.decode(api.adapter.requestBodies.single);

    test('reads the token and the address before it clears; the cleaner '
        'runs before the logout, whose body is the address', () async {
      api.adapter.enqueue(authFakeResponse('logout_device_token_body_302'));
      source.events.clear();

      await repository(
        cleaner: cleaner,
        pushAddressSource: source,
      ).signOut();
      await pumpEventQueue();

      expect(order, ['readSession', 'clear', 'cleaner']);
      expect(
        source.events,
        ['current'],
        reason: 'read once, and before the clear',
      );
      expect(jsonDecode(logoutBody()), fakePushAddress);
      final request = api.adapter.requests.single;
      expect(request.path, ApiEndpoints.authLogout);
      expect(request.headers['Authorization'], 'Bearer ${sampleSession.token}');
      expectNoSecretLogged();
    });

    test('the address is read before the clear, not after', () async {
      api.adapter.enqueue(authFakeResponse('logout_device_token_body_302'));
      when(local.clearEverything).thenAnswer((_) async {
        order.add('clear');
        // Had the address been read now it would be gone.
        source.address = null;
      });

      await repository(pushAddressSource: source).signOut();
      await pumpEventQueue();

      expect(jsonDecode(logoutBody()), fakePushAddress);
    });

    test('no address in memory: the body is the empty string', () async {
      source.address = null;
      api.adapter.enqueue(authFakeResponse('logout_with_token_302'));

      await repository(pushAddressSource: source).signOut();
      await pumpEventQueue();

      expect(logoutBody(), '""');
    });

    test('no push source at all: the body is the empty string', () async {
      api.adapter.enqueue(authFakeResponse('logout_with_token_302'));

      await repository().signOut();
      await pumpEventQueue();

      expect(logoutBody(), '""');
    });

    test('offline: sign-out completes, the address is not logged', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );

      await expectLater(
        repository(cleaner: cleaner, pushAddressSource: source).signOut(),
        completes,
      );
      await pumpEventQueue();

      verify(local.clearEverything).called(1);
      verify(cleaner.signedOut).called(1);
      expect(logged.single, startsWith('The logout request failed: '));
      expect(logged.join(), isNot(contains(fakePushAddress)));
    });

    test(
      'no stored session: nothing is sent, the cleaner still runs',
      () async {
        when(local.readSession).thenAnswer((_) async => null);

        await repository(cleaner: cleaner, pushAddressSource: source).signOut();
        await pumpEventQueue();

        verify(cleaner.signedOut).called(1);
        expect(api.adapter.requests, isEmpty);
      },
    );

    test(
      'a source that throws reads as no address, and is logged by type',
      () async {
        final throwing = _ThrowingSource();
        api.adapter.enqueue(authFakeResponse('logout_with_token_302'));

        await repository(pushAddressSource: throwing).signOut();
        await pumpEventQueue();

        expect(logoutBody(), '""');
        expect(logged.first, 'Reading the push address failed: StateError');
      },
    );
  });
}
