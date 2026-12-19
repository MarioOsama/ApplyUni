import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/storage/preferences_service_impl.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_preferences_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/mocks.dart';

void main() {
  const failuresKey = PreferencesServiceImpl.signInFailuresKey;
  const waitKey = PreferencesServiceImpl.signInWaitUntilKey;
  const guestKey = PreferencesServiceImpl.guestModeKey;

  final start = DateTime.utc(2026, 10, 26, 12);
  late DateTime now;
  late SharedPreferences prefs;
  late MockAppLogger logger;
  late AuthPreferencesRepositoryImpl repository;

  Future<void> build(Map<String, Object> initial) async {
    SharedPreferences.setMockInitialValues(initial);
    prefs = await SharedPreferences.getInstance();
    repository = AuthPreferencesRepositoryImpl(
      local: AuthLocalDataSource(
        MockSecureStorageService(),
        PreferencesServiceImpl(prefs),
      ),
      logger: logger,
      now: () => now,
    );
  }

  setUp(() async {
    now = start;
    logger = MockAppLogger();
    await build({});
  });

  group('recordFailure', () {
    test('1 to 4 failures count up, with no wait', () async {
      for (var i = 1; i < SignInAttempts.maxFailures; i++) {
        expect(
          await repository.recordFailure(now),
          SignInAttempts(failures: i),
        );
        expect(prefs.getInt(failuresKey), i);
      }
      expect(prefs.getInt(waitKey), isNull);
    });

    test('the 5th starts a 30 s wait and resets the count', () async {
      await build({failuresKey: 4});

      final attempts = await repository.recordFailure(now);

      final until = start.add(const Duration(seconds: 30));
      expect(attempts, SignInAttempts(waitUntil: until));
      expect(prefs.getInt(failuresKey), 0);
      expect(prefs.getInt(waitKey), until.millisecondsSinceEpoch);
      expect(attempts.isWaiting(now), isTrue);
    });

    test('a failed write still returns the new count', () async {
      final local = MockAuthLocalDataSource();
      when(local.readSignInFailures).thenAnswer((_) async => 1);
      when(
        () => local.writeSignInFailures(any()),
      ).thenThrow(const CacheException());
      when(() => logger.warning(any())).thenReturn(null);
      repository = AuthPreferencesRepositoryImpl(
        local: local,
        logger: logger,
        now: () => now,
      );

      expect(
        await repository.recordFailure(now),
        const SignInAttempts(failures: 2),
      );
      verify(() => logger.warning(any(that: contains('CacheException'))));
    });
  });

  group('readAttempts', () {
    test('nothing stored → none', () async {
      expect(await repository.readAttempts(), SignInAttempts.none);
    });

    test('a wait still running is kept', () async {
      final until = start.add(const Duration(seconds: 10));
      await build({
        failuresKey: 0,
        waitKey: until.millisecondsSinceEpoch,
      });

      final attempts = await repository.readAttempts();

      expect(attempts.waitUntil, until);
      expect(attempts.remaining(now), const Duration(seconds: 10));
      expect(prefs.getInt(waitKey), until.millisecondsSinceEpoch);
    });

    test('a wait that has ended is cleared', () async {
      await build({waitKey: start.millisecondsSinceEpoch});
      now = start.add(const Duration(milliseconds: 1));

      expect(await repository.readAttempts(), SignInAttempts.none);
      expect(prefs.containsKey(waitKey), isFalse);
    });

    test('the count is read back', () async {
      await build({failuresKey: 3});
      expect(
        await repository.readAttempts(),
        const SignInAttempts(failures: 3),
      );
    });
  });

  test('clearAttempts resets the count and the wait', () async {
    await build({failuresKey: 3, waitKey: 1});

    await repository.clearAttempts();

    expect(prefs.getInt(failuresKey), 0);
    expect(prefs.containsKey(waitKey), isFalse);
  });

  test('continueAsGuest and leaveGuestMode set guest_mode', () async {
    await repository.continueAsGuest();
    expect(prefs.getBool(guestKey), isTrue);

    await repository.leaveGuestMode();
    expect(prefs.getBool(guestKey), isFalse);
  });

  test('markOnboardingSeen sets onboarding_seen', () async {
    await repository.markOnboardingSeen();
    expect(prefs.getBool(PreferencesServiceImpl.onboardingSeenKey), isTrue);
  });

  test('a failed write never throws and logs the type only', () async {
    final local = MockAuthLocalDataSource();
    when(
      () => local.setGuestMode(value: any(named: 'value')),
    ).thenThrow(const CacheException());
    when(local.markOnboardingSeen).thenThrow(const CacheException());
    when(
      () => local.writeSignInFailures(any()),
    ).thenThrow(const CacheException());
    when(() => logger.warning(any())).thenReturn(null);
    repository = AuthPreferencesRepositoryImpl(
      local: local,
      logger: logger,
      now: () => now,
    );

    await repository.continueAsGuest();
    await repository.leaveGuestMode();
    await repository.markOnboardingSeen();
    await repository.clearAttempts();

    verify(
      () => logger.warning(any(that: contains('CacheException'))),
    ).called(4);
  });

  group('change-password attempts (spec 004, FR-024a)', () {
    const changeFailuresKey = PreferencesServiceImpl.changePasswordFailuresKey;
    const changeWaitKey = PreferencesServiceImpl.changePasswordWaitUntilKey;

    test('1 to 4 failures count up, with no wait', () async {
      for (var i = 1; i < ChangePasswordAttempts.maxFailures; i++) {
        expect(
          await repository.recordChangeFailure(now),
          ChangePasswordAttempts(failures: i),
        );
        expect(prefs.getInt(changeFailuresKey), i);
      }
      expect(prefs.getInt(changeWaitKey), isNull);
    });

    test('the 5th starts a 30 s wait and resets the count', () async {
      await build({changeFailuresKey: 4});

      final attempts = await repository.recordChangeFailure(now);

      final until = start.add(const Duration(seconds: 30));
      expect(attempts, ChangePasswordAttempts(waitUntil: until));
      expect(prefs.getInt(changeFailuresKey), 0);
      expect(prefs.getInt(changeWaitKey), until.millisecondsSinceEpoch);
      expect(attempts.isWaiting(now), isTrue);
    });

    test('never touches the sign-in count', () async {
      await build({failuresKey: 2, waitKey: 1});

      await repository.recordChangeFailure(now);
      await repository.clearChangeAttempts();

      expect(prefs.getInt(failuresKey), 2);
      expect(prefs.getInt(waitKey), 1);
    });

    test('the sign-in count never touches it', () async {
      await build({changeFailuresKey: 3});

      await repository.recordFailure(now);
      await repository.clearAttempts();

      expect(prefs.getInt(changeFailuresKey), 3);
    });

    test('readChangeAttempts: nothing stored → none', () async {
      expect(
        await repository.readChangeAttempts(),
        ChangePasswordAttempts.none,
      );
    });

    test('readChangeAttempts: a wait still running is kept', () async {
      final until = start.add(const Duration(seconds: 10));
      await build({changeWaitKey: until.millisecondsSinceEpoch});

      final attempts = await repository.readChangeAttempts();

      expect(attempts.remaining(now), const Duration(seconds: 10));
      expect(prefs.getInt(changeWaitKey), until.millisecondsSinceEpoch);
    });

    test('readChangeAttempts: a wait that has ended is cleared', () async {
      await build({changeWaitKey: start.millisecondsSinceEpoch});
      now = start.add(const Duration(milliseconds: 1));

      expect(
        await repository.readChangeAttempts(),
        ChangePasswordAttempts.none,
      );
      expect(prefs.containsKey(changeWaitKey), isFalse);
    });

    test('readChangeAttempts: the count is read back', () async {
      await build({changeFailuresKey: 3});
      expect(
        await repository.readChangeAttempts(),
        const ChangePasswordAttempts(failures: 3),
      );
    });

    test('clearChangeAttempts resets the count and the wait', () async {
      await build({changeFailuresKey: 3, changeWaitKey: 1});

      await repository.clearChangeAttempts();

      expect(prefs.getInt(changeFailuresKey), 0);
      expect(prefs.containsKey(changeWaitKey), isFalse);
    });

    test('failed writes never throw and log the type only', () async {
      final local = MockAuthLocalDataSource();
      when(local.readChangePasswordFailures).thenAnswer((_) async => 4);
      when(
        () => local.writeChangePasswordFailures(any()),
      ).thenThrow(const CacheException());
      when(
        () => local.writeChangePasswordWaitUntil(any()),
      ).thenThrow(const CacheException());
      when(() => logger.warning(any())).thenReturn(null);
      repository = AuthPreferencesRepositoryImpl(
        local: local,
        logger: logger,
        now: () => now,
      );

      final attempts = await repository.recordChangeFailure(now);
      await repository.clearChangeAttempts();

      expect(attempts.isWaiting(now), isTrue);
      verify(
        () => logger.warning(any(that: contains('CacheException'))),
      ).called(2);
    });
  });
}
