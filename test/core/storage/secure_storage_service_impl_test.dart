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
  final platformError = PlatformException(code: 'keystore');

  setUp(() {
    storage = MockFlutterSecureStorage();
    service = SecureStorageServiceImpl(storage: storage);
  });

  test('keys are auth_token and user_id', () {
    expect(tokenKey, 'auth_token');
    expect(userIdKey, 'user_id');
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

  group('clear', () {
    test('deletes exactly auth_token and user_id', () async {
      when(
        () => storage.delete(key: any(named: 'key')),
      ).thenAnswer((_) async {});

      await service.clear();

      verify(() => storage.delete(key: tokenKey)).called(1);
      verify(() => storage.delete(key: userIdKey)).called(1);
      verifyNever(() => storage.deleteAll());
    });

    test('throws CacheException when a delete fails', () async {
      when(() => storage.delete(key: tokenKey)).thenThrow(platformError);
      when(() => storage.delete(key: userIdKey)).thenAnswer((_) async {});

      await expectLater(
        service.clear(),
        throwsA(
          isA<CacheException>().having((e) => e.cause, 'cause', platformError),
        ),
      );
    });

    test('still deletes user_id when deleting auth_token fails', () async {
      when(() => storage.delete(key: tokenKey)).thenThrow(platformError);
      when(() => storage.delete(key: userIdKey)).thenAnswer((_) async {});

      await expectLater(service.clear(), throwsA(isA<CacheException>()));

      verify(() => storage.delete(key: userIdKey)).called(1);
    });

    test('throws CacheException when only user_id delete fails', () async {
      when(() => storage.delete(key: tokenKey)).thenAnswer((_) async {});
      when(() => storage.delete(key: userIdKey)).thenThrow(platformError);

      await expectLater(service.clear(), throwsA(isA<CacheException>()));

      verify(() => storage.delete(key: tokenKey)).called(1);
    });
  });
}
