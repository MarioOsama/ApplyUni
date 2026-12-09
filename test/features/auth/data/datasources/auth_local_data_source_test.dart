import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';

/// An in-memory secure store, so a save can be read back.
class _FakeSecureStore {
  final values = <String, String>{};

  void attach(MockSecureStorageService secure) {
    when(secure.readToken).thenAnswer((_) async => values['token']);
    when(secure.readUserId).thenAnswer((_) async => values['userId']);
    when(
      secure.readSessionDetails,
    ).thenAnswer((_) async => values['details']);
    when(() => secure.writeToken(any())).thenAnswer(
      (i) async => values['token'] = i.positionalArguments.single as String,
    );
    when(() => secure.writeUserId(any())).thenAnswer(
      (i) async => values['userId'] = i.positionalArguments.single as String,
    );
    when(() => secure.writeSessionDetails(any())).thenAnswer(
      (i) async => values['details'] = i.positionalArguments.single as String,
    );
  }
}

void main() {
  late MockSecureStorageService secure;
  late MockPreferencesService preferences;
  late _FakeSecureStore store;
  late AuthLocalDataSource local;

  setUp(() {
    secure = MockSecureStorageService();
    preferences = MockPreferencesService();
    store = _FakeSecureStore()..attach(secure);
    local = AuthLocalDataSource(secure, preferences);
  });

  group('session', () {
    test('round trip: what is saved is read back', () async {
      await local.saveSession(sampleSession);

      expect(await local.readSession(), sampleSession);
      expect(jsonDecode(store.values['details']!), {
        'firstName': 'Test',
        'lastName': 'Student',
        'email': 'student@example.com',
        'phoneNumber': '01000000000',
        'hasPassword': true,
        'expiresAt': '2100-01-02T00:00:00.000Z',
      });
    });

    test('details stored before spec 006 read back with no phone, and the '
        'student gets the stored user id', () async {
      store.values
        ..['token'] = fixtureToken
        ..['userId'] = 'stored-id'
        ..['details'] = jsonEncode({
          'firstName': 'Test',
          'lastName': 'Student',
          'email': 'student@example.com',
          'expiresAt': null,
        });

      final student = (await local.readSession())!.student;

      expect(student.phoneNumber, isNull);
      expect(student.userId, 'stored-id');
      expect(student.firstName, 'Test');
    });

    test('details stored before spec 009 read back with a password', () async {
      store.values
        ..['token'] = fixtureToken
        ..['userId'] = 'stored-id'
        ..['details'] = jsonEncode({
          'firstName': 'Test',
          'lastName': 'Student',
          'email': 'student@example.com',
          'phoneNumber': '01000000000',
          'expiresAt': null,
        });

      expect((await local.readSession())!.student.hasPassword, isTrue);
    });

    test('a student without a password round-trips and is stored', () async {
      final session = Session(
        token: sampleSession.token,
        userId: sampleUserId,
        expiresAt: sampleExpiresAt,
        student: const Student(
          firstName: 'Test',
          lastName: 'Student',
          email: 'student@example.com',
          userId: sampleUserId,
          hasPassword: false,
        ),
      );
      await local.saveSession(session);

      expect(await local.readSession(), session);
      expect(
        (jsonDecode(store.values['details']!)
            as Map<String, Object?>)['hasPassword'],
        isFalse,
      );
    });

    test('a hasPassword that is not a bool reads true', () async {
      store.values
        ..['token'] = fixtureToken
        ..['userId'] = 'stored-id'
        ..['details'] = jsonEncode({
          'firstName': 'Test',
          'lastName': 'Student',
          'email': 'student@example.com',
          'hasPassword': 'no',
          'expiresAt': null,
        });

      expect((await local.readSession())!.student.hasPassword, isTrue);
    });

    test('a student saved with no phone round-trips with none', () async {
      const student = Student(
        firstName: 'Test',
        lastName: 'Student',
        email: 'student@example.com',
        userId: sampleUserId,
      );
      final session = Session(
        token: sampleSession.token,
        userId: sampleUserId,
        expiresAt: sampleExpiresAt,
        student: student,
      );
      await local.saveSession(session);

      expect(await local.readSession(), session);
    });

    test('a session with no known expiry round-trips as null', () async {
      const session = Session(
        token: 't.t.t',
        userId: sampleUserId,
        expiresAt: null,
        student: sampleStudent,
      );
      await local.saveSession(session);

      expect(await local.readSession(), session);
    });

    test('an expiry in another zone is stored as UTC', () async {
      final session = Session(
        token: 't.t.t',
        userId: sampleUserId,
        expiresAt: DateTime.parse('2026-11-02T18:49:08+02:00'),
        student: sampleStudent,
      );
      await local.saveSession(session);

      final details =
          jsonDecode(store.values['details']!) as Map<String, Object?>;
      expect(details['expiresAt'], '2026-11-02T16:49:08.000Z');
    });

    test('no token → null', () async {
      store.values
        ..['userId'] = sampleUserId
        ..['details'] = '{}';
      expect(await local.readSession(), isNull);
    });

    test('an empty token → null', () async {
      store.values['token'] = '';
      expect(await local.readSession(), isNull);
    });

    test('a throwing store → null', () async {
      when(secure.readToken).thenThrow(const CacheException());
      expect(await local.readSession(), isNull);
    });

    for (final MapEntry(key: label, value: details) in {
      'missing': null,
      'not JSON': '{oops',
      'a list': '[1]',
      'a missing name': jsonEncode({
        'lastName': 'Student',
        'email': 'student@example.com',
        'expiresAt': null,
      }),
      'a bad date': jsonEncode({
        'firstName': 'Test',
        'lastName': 'Student',
        'email': 'student@example.com',
        'expiresAt': 'soon',
      }),
      'a numeric date': jsonEncode({
        'firstName': 'Test',
        'lastName': 'Student',
        'email': 'student@example.com',
        'expiresAt': 7,
      }),
    }.entries) {
      test('corrupt details ($label) with a readable token → a session '
          'with an empty student, expiry and id from the token', () async {
        store.values['token'] = fixtureToken;
        if (details != null) store.values['details'] = details;

        final session = await local.readSession();

        expect(session, isNotNull);
        // No details: nothing but the id, which comes from the token.
        expect(
          session!.student,
          const Student(
            firstName: '',
            lastName: '',
            email: '',
            userId: sampleUserId,
          ),
        );
        expect(session.expiresAt, sampleExpiresAt);
        expect(session.userId, sampleUserId);
        expect(session.token, fixtureToken);
      });
    }

    test('a stored user id wins over the token claim', () async {
      store.values
        ..['token'] = fixtureToken
        ..['userId'] = 'stored-id';

      expect((await local.readSession())!.userId, 'stored-id');
    });

    test('an unreadable token and no id → an empty id', () async {
      store.values['token'] = 'opaque';

      final session = await local.readSession();
      expect(session!.userId, isEmpty);
      expect(session.expiresAt, isNull);
    });

    test('a failed write throws CacheException', () {
      when(
        () => secure.writeToken(any()),
      ).thenThrow(const CacheException());

      expect(
        () => local.saveSession(sampleSession),
        throwsA(isA<CacheException>()),
      );
    });
  });

  group('clearing and the marker', () {
    test('clearSession → clear(); clearEverything → clearAll()', () async {
      when(secure.clear).thenAnswer((_) async {});
      when(secure.clearAll).thenAnswer((_) async {});

      await local.clearSession();
      verify(secure.clear).called(1);
      verifyNever(secure.clearAll);

      await local.clearEverything();
      verify(secure.clearAll).called(1);
    });

    test('marker read, write and delete pass through', () async {
      when(
        secure.readExpiredStudentMarker,
      ).thenAnswer((_) async => 'cbf29ce484222325');
      when(
        () => secure.writeExpiredStudentMarker(any()),
      ).thenAnswer((_) async {});
      when(secure.deleteExpiredStudentMarker).thenAnswer((_) async {});

      expect(await local.readExpiredMarker(), 'cbf29ce484222325');
      await local.writeExpiredMarker('af63dc4c8601ec8c');
      await local.deleteExpiredMarker();

      verify(() => secure.writeExpiredStudentMarker('af63dc4c8601ec8c'));
      verify(secure.deleteExpiredStudentMarker).called(1);
    });
  });

  group('preferences', () {
    test('guest mode and onboarding pass through', () async {
      when(preferences.isGuestMode).thenAnswer((_) async => true);
      when(
        () => preferences.setGuestMode(value: any(named: 'value')),
      ).thenAnswer((_) async {});
      when(preferences.isOnboardingSeen).thenAnswer((_) async => true);
      when(preferences.markOnboardingSeen).thenAnswer((_) async {});
      when(preferences.isFirstLaunchDone).thenAnswer((_) async => true);

      expect(await local.isGuestMode(), isTrue);
      await local.setGuestMode(value: false);
      expect(await local.isOnboardingSeen(), isTrue);
      await local.markOnboardingSeen();
      expect(await local.isFirstLaunchDone(), isTrue);

      verify(() => preferences.setGuestMode(value: false)).called(1);
      verify(preferences.markOnboardingSeen).called(1);
    });

    test('failures pass through', () async {
      when(preferences.readSignInFailures).thenAnswer((_) async => 3);
      when(
        () => preferences.writeSignInFailures(any()),
      ).thenAnswer((_) async {});

      expect(await local.readSignInFailures(), 3);
      await local.writeSignInFailures(4);
      verify(() => preferences.writeSignInFailures(4)).called(1);
    });

    test('the wait end is stored as epoch ms, null removes it', () async {
      final until = DateTime.utc(2026, 10, 26, 12, 0, 30);
      when(
        preferences.readSignInWaitUntil,
      ).thenAnswer((_) async => until.millisecondsSinceEpoch);
      when(
        () => preferences.writeSignInWaitUntil(any()),
      ).thenAnswer((_) async {});

      expect(await local.readSignInWaitUntil(), until);
      await local.writeSignInWaitUntil(until);
      await local.writeSignInWaitUntil(null);

      verify(
        () => preferences.writeSignInWaitUntil(until.millisecondsSinceEpoch),
      ).called(1);
      verify(() => preferences.writeSignInWaitUntil(null)).called(1);
    });

    test('no stored wait → null', () async {
      when(preferences.readSignInWaitUntil).thenAnswer((_) async => null);
      expect(await local.readSignInWaitUntil(), isNull);
    });

    test('change-password failures pass through (spec 004)', () async {
      when(
        preferences.readChangePasswordFailures,
      ).thenAnswer((_) async => 3);
      when(
        () => preferences.writeChangePasswordFailures(any()),
      ).thenAnswer((_) async {});

      expect(await local.readChangePasswordFailures(), 3);
      await local.writeChangePasswordFailures(4);
      verify(() => preferences.writeChangePasswordFailures(4)).called(1);
      verifyNever(() => preferences.writeSignInFailures(any()));
    });

    test('the change-password wait end is stored as epoch ms, null removes '
        'it', () async {
      final until = DateTime.utc(2026, 10, 28, 12, 0, 30);
      when(
        preferences.readChangePasswordWaitUntil,
      ).thenAnswer((_) async => until.millisecondsSinceEpoch);
      when(
        () => preferences.writeChangePasswordWaitUntil(any()),
      ).thenAnswer((_) async {});

      expect(await local.readChangePasswordWaitUntil(), until);
      await local.writeChangePasswordWaitUntil(until);
      await local.writeChangePasswordWaitUntil(null);

      verify(
        () => preferences.writeChangePasswordWaitUntil(
          until.millisecondsSinceEpoch,
        ),
      ).called(1);
      verify(() => preferences.writeChangePasswordWaitUntil(null)).called(1);
    });

    test('no stored change-password wait → null', () async {
      when(
        preferences.readChangePasswordWaitUntil,
      ).thenAnswer((_) async => null);
      expect(await local.readChangePasswordWaitUntil(), isNull);
    });
  });
}
