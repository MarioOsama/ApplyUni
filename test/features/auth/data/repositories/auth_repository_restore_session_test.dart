import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/datasources/student_marker.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';

/// The launch's clock: well before the fixture's expiry (2100).
final DateTime _now = DateTime.utc(2026, 10, 27, 12);

/// A token whose only claim is `exp` at [expiry], unsigned.
String _tokenExpiring(DateTime expiry) {
  final payload = base64Url
      .encode(
        utf8.encode(
          jsonEncode({'exp': expiry.millisecondsSinceEpoch ~/ 1000}),
        ),
      )
      .replaceAll('=', '');
  return 'eyJhbGciOiJIUzI1NiJ9.$payload.sig';
}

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
    when(local.clearSession).thenAnswer((_) async {});
    when(() => local.writeExpiredMarker(any())).thenAnswer((_) async {});
    when(local.isGuestMode).thenAnswer((_) async => false);
    when(local.readExpiredMarker).thenAnswer((_) async => null);
    when(local.isOnboardingSeen).thenAnswer((_) async => false);
    when(local.isFirstLaunchDone).thenAnswer((_) async => true);
    when(local.clearEverything).thenAnswer((_) async {});
  });

  tearDown(() => api.dispose());

  AuthRepositoryImpl repositoryOver(AuthLocalDataSource local) =>
      AuthRepositoryImpl(
        remote: AuthRemoteDataSource(api.client),
        local: local,
        sessionExpiredNotifier: api.sessionExpired,
        logger: logger,
        now: () => _now,
      );

  Future<LaunchState> restore() => repositoryOver(local).restoreSession();

  void storedSession(Session? session) =>
      when(local.readSession).thenAnswer((_) async => session);

  group('no session', () {
    setUp(() => storedSession(null));

    test('guest mode → GuestAtLaunch', () async {
      when(local.isGuestMode).thenAnswer((_) async => true);
      expect(await restore(), const GuestAtLaunch());
    });

    test('an expired-student marker → onboarding seen', () async {
      when(local.readExpiredMarker).thenAnswer((_) async => 'marker');
      expect(await restore(), const SignedOutAtLaunch(onboardingSeen: true));
    });

    test('onboarding_seen is passed on', () async {
      expect(await restore(), const SignedOutAtLaunch(onboardingSeen: false));
      when(local.isOnboardingSeen).thenAnswer((_) async => true);
      expect(await restore(), const SignedOutAtLaunch(onboardingSeen: true));
    });

    test('what an unreadable token left behind is cleared (US3 #4)', () async {
      await restore();
      verify(local.clearSession).called(1);
      verifyNever(() => local.writeExpiredMarker(any()));
    });

    test('a failed clear still starts signed out', () async {
      when(local.clearSession).thenThrow(const CacheException());
      when(local.isOnboardingSeen).thenAnswer((_) async => true);
      expect(await restore(), const SignedOutAtLaunch(onboardingSeen: true));
    });
  });

  group('a stored session', () {
    test('valid → SignedInAtLaunch, nothing cleared', () async {
      storedSession(sampleSession);
      expect(await restore(), SignedInAtLaunch(sampleSession));
      verifyNever(local.clearSession);
    });

    test('no expiry anywhere counts as valid (FR-021)', () async {
      const session = Session(
        token: 'not.a-jwt.sig',
        userId: sampleUserId,
        expiresAt: null,
        student: sampleStudent,
      );
      storedSession(session);
      expect(await restore(), const SignedInAtLaunch(session));
    });

    test('expired by expiresAt → cleared, the marker written, '
        'ExpiredAtLaunch', () async {
      storedSession(
        Session(
          token: fixtureToken,
          userId: sampleUserId,
          expiresAt: _now,
          student: sampleStudent,
        ),
      );
      expect(await restore(), const ExpiredAtLaunch());
      verifyInOrder([
        local.clearSession,
        () => local.writeExpiredMarker(studentMarker(sampleUserId)),
      ]);
    });

    test("no expiresAt falls back to the token's exp", () async {
      final past = _now.subtract(const Duration(seconds: 1));
      storedSession(
        Session(
          token: _tokenExpiring(past),
          userId: sampleUserId,
          expiresAt: null,
          student: sampleStudent,
        ),
      );
      expect(await restore(), const ExpiredAtLaunch());

      final future = _now.add(const Duration(minutes: 1));
      storedSession(
        Session(
          token: _tokenExpiring(future),
          userId: sampleUserId,
          expiresAt: null,
          student: sampleStudent,
        ),
      );
      expect(await restore(), isA<SignedInAtLaunch>());
    });

    test('expired with no user id → no marker', () async {
      storedSession(
        Session(
          token: fixtureToken,
          userId: '',
          expiresAt: _now,
          student: Student.empty,
        ),
      );
      expect(await restore(), const ExpiredAtLaunch());
      verifyNever(() => local.writeExpiredMarker(any()));
    });

    for (final (what, failing) in [
      ('the clear', () => when(local.clearSession)),
      ('the marker', () => when(() => local.writeExpiredMarker(any()))),
    ]) {
      test('expired, and $what fails → cleared, signed out, logged by '
          'type', () async {
        storedSession(
          Session(
            token: fixtureToken,
            userId: sampleUserId,
            expiresAt: _now,
            student: sampleStudent,
          ),
        );
        failing().thenThrow(const CacheException());

        expect(
          await restore(),
          const SignedOutAtLaunch(onboardingSeen: true),
        );
        verify(local.clearSession).called(greaterThanOrEqualTo(1));
        expect(
          logged,
          contains('Restoring the session failed: CacheException'),
        );
        for (final line in logged) {
          expect(line, isNot(contains(sampleUserId)));
          expect(line, isNot(contains('example.com')));
        }
      });
    }
  });

  group('the first launch of an install', () {
    test('wipes the secure store before reading it, so a session left by '
        'a previous install is not restored', () async {
      // The keychain an uninstall left behind, until the wipe.
      Session? stored = sampleSession;
      storedSession(null);
      when(local.readSession).thenAnswer((_) async => stored);
      when(local.clearEverything).thenAnswer((_) async => stored = null);
      when(local.isFirstLaunchDone).thenAnswer((_) async => false);

      expect(await restore(), const SignedOutAtLaunch(onboardingSeen: false));
      verifyInOrder([local.clearEverything, local.readSession]);
    });

    test('a later launch wipes nothing', () async {
      storedSession(sampleSession);
      expect(await restore(), SignedInAtLaunch(sampleSession));
      verifyNever(local.clearEverything);
    });

    test('a failed wipe starts signed out', () async {
      storedSession(sampleSession);
      when(local.isFirstLaunchDone).thenAnswer((_) async => false);
      when(local.clearEverything).thenThrow(const CacheException());

      expect(await restore(), const SignedOutAtLaunch(onboardingSeen: false));
      verify(local.clearSession).called(1);
      expect(logged, ['Restoring the session failed: CacheException']);
    });
  });

  group('over the real stores', () {
    late MockSecureStorageService secure;
    late MockPreferencesService preferences;

    setUp(() {
      secure = MockSecureStorageService();
      preferences = MockPreferencesService();
      when(secure.readUserId).thenAnswer((_) async => sampleUserId);
      when(secure.clear).thenAnswer((_) async {});
      when(preferences.isFirstLaunchDone).thenAnswer((_) async => true);
      when(
        () => secure.writeExpiredStudentMarker(any()),
      ).thenAnswer((_) async {});
    });

    Future<LaunchState> restoreStored({
      required String token,
      required String? details,
    }) {
      when(secure.readToken).thenAnswer((_) async => token);
      when(secure.readSessionDetails).thenAnswer((_) async => details);
      return repositoryOver(
        AuthLocalDataSource(secure, preferences),
      ).restoreSession();
    }

    test('corrupt session_details with a readable token is still a '
        "session, timed by the token's exp", () async {
      final launch = await restoreStored(
        token: fixtureToken,
        details: '{"firstName": "Test", ',
      );
      expect(
        launch,
        SignedInAtLaunch(
          Session(
            token: fixtureToken,
            userId: sampleUserId,
            expiresAt: sampleExpiresAt,
            // Only the id, from the token (spec 006).
            student: const Student(
              firstName: '',
              lastName: '',
              email: '',
              userId: sampleUserId,
            ),
          ),
        ),
      );
      verifyNever(secure.clear);
    });

    test('corrupt session_details and an expired token → expired', () async {
      final launch = await restoreStored(
        token: _tokenExpiring(_now.subtract(const Duration(days: 1))),
        details: '[]',
      );
      expect(launch, const ExpiredAtLaunch());
      verify(secure.clear).called(1);
      verify(
        () => secure.writeExpiredStudentMarker(studentMarker(sampleUserId)),
      ).called(1);
    });
  });
}
