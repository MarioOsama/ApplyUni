import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/datasources/student_marker.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_samples.dart';

class _MockCleaner extends Mock implements UserDataCleaner {}

/// Expiry during use (T052, research R7): the marker, the clear, and
/// whether a new sign-in is the same student.
void main() {
  late AuthApiHarness api;
  late MockAuthLocalDataSource local;
  late List<String> logged;
  late AuthRepositoryImpl repository;
  late _MockCleaner cleaner;

  setUp(() {
    api = AuthApiHarness();
    local = MockAuthLocalDataSource();
    final logger = MockAppLogger();
    logged = [];
    when(() => logger.warning(any())).thenAnswer(
      (i) => logged.add(i.positionalArguments.single as String),
    );
    when(local.readSession).thenAnswer((_) async => sampleSession);
    when(local.clearSession).thenAnswer((_) async {});
    when(() => local.writeExpiredMarker(any())).thenAnswer((_) async {});
    when(local.deleteExpiredMarker).thenAnswer((_) async {});
    cleaner = _MockCleaner();
    when(cleaner.sessionExpired).thenAnswer((_) async {});
    repository = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(api.client),
      local: local,
      sessionExpiredNotifier: api.sessionExpired,
      logger: logger,
      now: () => DateTime.utc(2026, 10, 27),
      userDataCleaner: cleaner,
    );
  });

  tearDown(() => api.dispose());

  void expectNothingPersonalLogged() {
    for (final line in logged) {
      expect(line, isNot(contains(sampleUserId)));
      expect(line, isNot(contains(studentMarker(sampleUserId))));
    }
  }

  group('expireSession', () {
    test('writes the marker, then clears the session', () async {
      await repository.expireSession();
      verifyInOrder([
        () => local.writeExpiredMarker(studentMarker(sampleUserId)),
        local.clearSession,
      ]);
      verifyNever(local.clearEverything);
    });

    test('with no stored user id, only clears', () async {
      when(local.readSession).thenAnswer((_) async => null);
      await repository.expireSession();
      verifyNever(() => local.writeExpiredMarker(any()));
      verify(local.clearSession).called(1);
    });

    test('a failed marker write still clears, logged by type', () async {
      when(
        () => local.writeExpiredMarker(any()),
      ).thenThrow(const CacheException());
      await repository.expireSession();
      verify(local.clearSession).called(1);
      expect(logged, ['Writing the expiry marker failed: CacheException']);
      expectNothingPersonalLogged();
    });

    test('a failed clear does not throw', () async {
      when(local.clearSession).thenThrow(const CacheException());
      await expectLater(repository.expireSession(), completes);
      expectNothingPersonalLogged();
    });

    test('then other features drop what an expiry ends (spec 006)', () async {
      await repository.expireSession();
      verifyInOrder([local.clearSession, cleaner.sessionExpired]);
      verifyNever(cleaner.signedOut);
    });

    test('the cleaner runs even when the clear fails', () async {
      when(local.clearSession).thenThrow(const CacheException());
      await repository.expireSession();
      verify(cleaner.sessionExpired).called(1);
    });
  });

  test('sessionExpired is the notifier stream', () async {
    final events = <void>[];
    final subscription = repository.sessionExpired.listen(events.add);
    addTearDown(subscription.cancel);
    api.sessionExpired.notifyExpired();
    await pumpEventQueue();
    expect(events, hasLength(1));
  });

  group('isReturningStudent', () {
    test('no marker → true, nothing deleted', () async {
      when(local.readExpiredMarker).thenAnswer((_) async => null);
      expect(await repository.isReturningStudent(sampleSession), isTrue);
      verifyNever(local.deleteExpiredMarker);
    });

    test('the same student → true, and the marker is used up', () async {
      when(
        local.readExpiredMarker,
      ).thenAnswer((_) async => studentMarker(sampleUserId));
      expect(await repository.isReturningStudent(sampleSession), isTrue);
      verify(local.deleteExpiredMarker).called(1);
    });

    test('the user id is compared ignoring case, as the marker is', () async {
      when(
        local.readExpiredMarker,
      ).thenAnswer((_) async => studentMarker(sampleUserId.toUpperCase()));
      expect(await repository.isReturningStudent(sampleSession), isTrue);
    });

    test('another student → false, and the marker is used up', () async {
      when(
        local.readExpiredMarker,
      ).thenAnswer((_) async => studentMarker(sampleUserId));
      final other = Session(
        token: 'other.token.sig',
        userId: '00000000-0000-0000-0000-000000000002',
        expiresAt: sampleExpiresAt,
        student: sampleStudent,
      );
      expect(await repository.isReturningStudent(other), isFalse);
      verify(local.deleteExpiredMarker).called(1);
    });

    test('a failed delete still answers, logged by type', () async {
      when(
        local.readExpiredMarker,
      ).thenAnswer((_) async => studentMarker(sampleUserId));
      when(local.deleteExpiredMarker).thenThrow(const CacheException());
      expect(await repository.isReturningStudent(sampleSession), isTrue);
      expect(logged, ['Deleting the expiry marker failed: CacheException']);
      expectNothingPersonalLogged();
    });
  });
}
