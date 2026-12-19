import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockFlutterSecureStorage storage;
  late SecureStorageServiceImpl service;

  const tokenKey = SecureStorageServiceImpl.tokenKey;
  const userIdKey = SecureStorageServiceImpl.userIdKey;
  const detailsKey = SecureStorageServiceImpl.sessionDetailsKey;
  const markerKey = SecureStorageServiceImpl.expiredStudentMarkerKey;
  const knownKey = SecureStorageServiceImpl.knownSignInMethodsKey;
  final platformError = PlatformException(code: 'keystore');

  setUp(() {
    storage = MockFlutterSecureStorage();
    service = SecureStorageServiceImpl(storage: storage);
  });

  void stubAllDeletes() {
    when(
      () => storage.delete(key: any(named: 'key')),
    ).thenAnswer((_) async {});
  }

  test('keys are auth_token, user_id, session_details and the marker', () {
    expect(tokenKey, 'auth_token');
    expect(userIdKey, 'user_id');
    expect(detailsKey, 'session_details');
    expect(markerKey, 'expired_student_marker');
    expect(knownKey, 'known_sign_in_methods');
  });

  group('known sign-in methods (spec 009)', () {
    test('reads and writes under known_sign_in_methods', () async {
      when(() => storage.read(key: knownKey)).thenAnswer((_) async => '{}');
      when(
        () => storage.write(key: knownKey, value: '{"a":["google.com"]}'),
      ).thenAnswer((_) async {});

      expect(await service.readKnownSignInMethods(), '{}');
      await service.writeKnownSignInMethods('{"a":["google.com"]}');

      verify(
        () => storage.write(key: knownKey, value: '{"a":["google.com"]}'),
      ).called(1);
    });

    test('an unreadable store reads as null', () async {
      when(() => storage.read(key: knownKey)).thenThrow(platformError);

      expect(await service.readKnownSignInMethods(), isNull);
    });

    test('a rejected write throws CacheException', () async {
      when(
        () => storage.write(
          key: knownKey,
          value: any(named: 'value'),
        ),
      ).thenThrow(platformError);

      await expectLater(
        service.writeKnownSignInMethods('{}'),
        throwsA(isA<CacheException>()),
      );
    });

    test('neither clear nor clearAll deletes it', () async {
      stubAllDeletes();

      await service.clear();
      await service.clearAll();

      verifyNever(() => storage.delete(key: knownKey));
    });
  });

  group('token', () {
    test('readToken returns the stored value', () async {
      when(
        () => storage.read(key: tokenKey),
      ).thenAnswer((_) async => 'jwt');

      expect(await service.readToken(), 'jwt');
    });

    test('readToken returns null when nothing is stored', () async {
      when(() => storage.read(key: tokenKey)).thenAnswer((_) async => null);

      expect(await service.readToken(), isNull);
    });

    test('readToken returns null on PlatformException', () async {
      when(() => storage.read(key: tokenKey)).thenThrow(platformError);

      expect(await service.readToken(), isNull);
    });

    test('writeToken writes under auth_token', () async {
      when(
        () => storage.write(key: tokenKey, value: 'jwt'),
      ).thenAnswer((_) async {});

      await service.writeToken('jwt');

      verify(() => storage.write(key: tokenKey, value: 'jwt')).called(1);
    });

    test('writeToken throws CacheException on PlatformException', () async {
      when(
        () => storage.write(key: tokenKey, value: 'jwt'),
      ).thenThrow(platformError);

      await expectLater(
        service.writeToken('jwt'),
        throwsA(
          isA<CacheException>().having((e) => e.cause, 'cause', platformError),
        ),
      );
    });
  });

  group('user id', () {
    test('readUserId returns the stored value', () async {
      when(() => storage.read(key: userIdKey)).thenAnswer((_) async => '42');

      expect(await service.readUserId(), '42');
    });

    test('readUserId returns null on PlatformException', () async {
      when(() => storage.read(key: userIdKey)).thenThrow(platformError);

      expect(await service.readUserId(), isNull);
    });

    test('writeUserId writes under user_id', () async {
      when(
        () => storage.write(key: userIdKey, value: '42'),
      ).thenAnswer((_) async {});

      await service.writeUserId('42');

      verify(() => storage.write(key: userIdKey, value: '42')).called(1);
    });

    test('writeUserId throws CacheException on PlatformException', () async {
      when(
        () => storage.write(key: userIdKey, value: '42'),
      ).thenThrow(platformError);

      await expectLater(
        service.writeUserId('42'),
        throwsA(isA<CacheException>()),
      );
    });
  });

  group('session details', () {
    test('readSessionDetails returns the stored JSON', () async {
      when(
        () => storage.read(key: detailsKey),
      ).thenAnswer((_) async => '{"email":"a@b.c"}');

      expect(await service.readSessionDetails(), '{"email":"a@b.c"}');
    });

    test('readSessionDetails returns null on PlatformException', () async {
      when(() => storage.read(key: detailsKey)).thenThrow(platformError);

      expect(await service.readSessionDetails(), isNull);
    });

    test('writeSessionDetails writes under session_details', () async {
      when(
        () => storage.write(key: detailsKey, value: '{}'),
      ).thenAnswer((_) async {});

      await service.writeSessionDetails('{}');

      verify(() => storage.write(key: detailsKey, value: '{}')).called(1);
    });

    test('writeSessionDetails throws CacheException on failure', () async {
      when(
        () => storage.write(key: detailsKey, value: '{}'),
      ).thenThrow(platformError);

      await expectLater(
        service.writeSessionDetails('{}'),
        throwsA(isA<CacheException>()),
      );
    });
  });

  group('expired student marker', () {
    test('readExpiredStudentMarker returns the stored marker', () async {
      when(
        () => storage.read(key: markerKey),
      ).thenAnswer((_) async => 'cbf29ce484222325');

      expect(await service.readExpiredStudentMarker(), 'cbf29ce484222325');
    });

    test('readExpiredStudentMarker returns null on failure', () async {
      when(() => storage.read(key: markerKey)).thenThrow(platformError);

      expect(await service.readExpiredStudentMarker(), isNull);
    });

    test('writeExpiredStudentMarker writes under the marker key', () async {
      when(
        () => storage.write(key: markerKey, value: 'm'),
      ).thenAnswer((_) async {});

      await service.writeExpiredStudentMarker('m');

      verify(() => storage.write(key: markerKey, value: 'm')).called(1);
    });

    test('writeExpiredStudentMarker throws CacheException on failure', () {
      when(
        () => storage.write(key: markerKey, value: 'm'),
      ).thenThrow(platformError);

      expect(
        service.writeExpiredStudentMarker('m'),
        throwsA(isA<CacheException>()),
      );
    });

    test('deleteExpiredStudentMarker deletes only the marker', () async {
      stubAllDeletes();

      await service.deleteExpiredStudentMarker();

      verify(() => storage.delete(key: markerKey)).called(1);
      verifyNoMoreInteractions(storage);
    });

    test('deleteExpiredStudentMarker throws CacheException on failure', () {
      when(() => storage.delete(key: markerKey)).thenThrow(platformError);

      expect(
        service.deleteExpiredStudentMarker(),
        throwsA(isA<CacheException>()),
      );
    });
  });

  group('clear', () {
    test('deletes the session keys and keeps the marker', () async {
      stubAllDeletes();

      await service.clear();

      verify(() => storage.delete(key: tokenKey)).called(1);
      verify(() => storage.delete(key: userIdKey)).called(1);
      verify(() => storage.delete(key: detailsKey)).called(1);
      verifyNever(() => storage.delete(key: markerKey));
      verifyNever(() => storage.deleteAll());
      verifyNoMoreInteractions(storage);
    });

    test('throws CacheException when a delete fails', () async {
      stubAllDeletes();
      when(() => storage.delete(key: tokenKey)).thenThrow(platformError);

      await expectLater(
        service.clear(),
        throwsA(
          isA<CacheException>().having((e) => e.cause, 'cause', platformError),
        ),
      );
    });

    test('still deletes the rest when deleting auth_token fails', () async {
      stubAllDeletes();
      when(() => storage.delete(key: tokenKey)).thenThrow(platformError);

      await expectLater(service.clear(), throwsA(isA<CacheException>()));

      verify(() => storage.delete(key: userIdKey)).called(1);
      verify(() => storage.delete(key: detailsKey)).called(1);
    });

    test('throws CacheException when only user_id delete fails', () async {
      stubAllDeletes();
      when(() => storage.delete(key: userIdKey)).thenThrow(platformError);

      await expectLater(service.clear(), throwsA(isA<CacheException>()));

      verify(() => storage.delete(key: tokenKey)).called(1);
    });
  });

  group('clearAll', () {
    test('deletes the session keys and the marker, nothing else', () async {
      stubAllDeletes();

      await service.clearAll();

      for (final key in [tokenKey, userIdKey, detailsKey, markerKey]) {
        verify(() => storage.delete(key: key)).called(1);
      }
      verifyNever(() => storage.deleteAll());
      verifyNoMoreInteractions(storage);
    });

    test('attempts every delete, then throws CacheException', () async {
      stubAllDeletes();
      when(() => storage.delete(key: tokenKey)).thenThrow(platformError);

      await expectLater(service.clearAll(), throwsA(isA<CacheException>()));

      verify(() => storage.delete(key: markerKey)).called(1);
    });
  });
}
