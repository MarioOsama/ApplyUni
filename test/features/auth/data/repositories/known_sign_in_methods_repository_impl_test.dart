import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service_impl.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/data/datasources/student_marker.dart';
import 'package:apply_uni_app/features/auth/data/repositories/known_sign_in_methods_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

const _anna = '00000000-0000-0000-0000-0000000000a1';
const _omar = '00000000-0000-0000-0000-0000000000b2';

void main() {
  late MockSecureStorageService secure;
  late MockAppLogger logger;
  late String? stored;
  late KnownSignInMethodsRepositoryImpl repository;

  setUp(() {
    secure = MockSecureStorageService();
    logger = MockAppLogger();
    stored = null;
    when(secure.readKnownSignInMethods).thenAnswer((_) async => stored);
    when(() => secure.writeKnownSignInMethods(any())).thenAnswer((i) async {
      stored = i.positionalArguments.single as String;
    });
    repository = KnownSignInMethodsRepositoryImpl(
      local: AuthLocalDataSource(secure, MockPreferencesService()),
      logger: logger,
    );
  });

  Future<Set<KnownProvider>> read(String userId) async =>
      (await repository.read(userId)).getOrElse((_) => throw StateError('x'));

  group('add, forget and read', () {
    test('nothing is known at first', () async {
      expect(await read(_anna), isEmpty);
    });

    test('add then read', () async {
      await repository.add(_anna, KnownProvider.google);

      expect(await read(_anna), {KnownProvider.google});
    });

    test('adding twice keeps one entry; a second provider is added', () async {
      await repository.add(_anna, KnownProvider.google);
      await repository.add(_anna, KnownProvider.google);
      await repository.add(_anna, KnownProvider.apple);

      expect(await read(_anna), {KnownProvider.google, KnownProvider.apple});
    });

    test('forget removes only that provider', () async {
      await repository.add(_anna, KnownProvider.google);
      await repository.add(_anna, KnownProvider.apple);

      await repository.forget(_anna, KnownProvider.google);

      expect(await read(_anna), {KnownProvider.apple});
    });

    test('forgetAll removes the account and drops its entry', () async {
      await repository.add(_anna, KnownProvider.google);
      await repository.add(_anna, KnownProvider.apple);

      await repository.forgetAll(_anna);

      expect(await read(_anna), isEmpty);
      expect(jsonDecode(stored!), isEmpty);
    });

    test('forgetting what is not there is fine', () async {
      expect(
        await repository.forget(_anna, KnownProvider.apple),
        const Right<Failure, Unit>(unit),
      );
      expect(await repository.forgetAll(_anna), isA<Right<Failure, Unit>>());
    });
  });

  group('accounts', () {
    test('two accounts are kept apart', () async {
      await repository.add(_anna, KnownProvider.google);
      await repository.add(_omar, KnownProvider.apple);

      expect(await read(_anna), {KnownProvider.google});
      expect(await read(_omar), {KnownProvider.apple});

      await repository.forgetAll(_anna);

      expect(await read(_anna), isEmpty);
      expect(await read(_omar), {KnownProvider.apple});
    });

    test('the record holds a fingerprint and provider ids only', () async {
      await repository.add(_anna, KnownProvider.google);

      expect(jsonDecode(stored!), {
        studentMarker(_anna): ['google.com'],
      });
      expect(stored, isNot(contains(_anna)));
    });

    test('an empty user id stores and reads nothing', () async {
      expect(
        await repository.add('', KnownProvider.google),
        const Right<Failure, Unit>(unit),
      );

      expect(stored, isNull);
      expect(await read(''), isEmpty);
    });

    test('quick changes in a row all land', () async {
      await Future.wait([
        repository.add(_anna, KnownProvider.google),
        repository.add(_omar, KnownProvider.apple),
        repository.add(_anna, KnownProvider.apple),
      ]);

      expect(await read(_anna), {KnownProvider.google, KnownProvider.apple});
      expect(await read(_omar), {KnownProvider.apple});
    });
  });

  group('a bad record', () {
    test(
      'corrupt JSON reads as empty and the next write replaces it',
      () async {
        stored = '{not json';

        expect(await read(_anna), isEmpty);

        await repository.add(_anna, KnownProvider.apple);

        expect(await read(_anna), {KnownProvider.apple});
      },
    );

    test('JSON of another shape reads as empty', () async {
      stored = '["google.com"]';
      expect(await read(_anna), isEmpty);

      stored = jsonEncode({studentMarker(_anna): 'google.com'});
      expect(await read(_anna), isEmpty);
    });

    test('unknown provider ids are skipped on read, kept on write', () async {
      stored = jsonEncode({
        studentMarker(_anna): ['facebook.com', 'google.com'],
      });

      expect(await read(_anna), {KnownProvider.google});

      await repository.add(_anna, KnownProvider.apple);

      expect(
        (jsonDecode(stored!) as Map<String, Object?>)[studentMarker(_anna)],
        ['apple.com', 'facebook.com', 'google.com'],
      );
    });
  });

  group('failures', () {
    test('a rejected write is a CacheFailure and never throws', () async {
      when(
        () => secure.writeKnownSignInMethods(any()),
      ).thenThrow(const CacheException());

      expect(
        await repository.add(_anna, KnownProvider.google),
        const Left<Failure, Unit>(Failure.cache()),
      );
      verify(() => logger.warning(any())).called(1);
    });

    test('a failed write does not block the next change', () async {
      when(
        () => secure.writeKnownSignInMethods(any()),
      ).thenThrow(const CacheException());
      await repository.add(_anna, KnownProvider.google);
      when(() => secure.writeKnownSignInMethods(any())).thenAnswer((i) async {
        stored = i.positionalArguments.single as String;
      });

      await repository.add(_anna, KnownProvider.apple);

      expect(await read(_anna), {KnownProvider.apple});
    });

    test('a throwing read is an empty set', () async {
      when(secure.readKnownSignInMethods).thenThrow(const CacheException());

      expect(await read(_anna), isEmpty);
    });

    test('logs the error type, never the user id', () async {
      when(
        () => secure.writeKnownSignInMethods(any()),
      ).thenThrow(const CacheException());

      await repository.add(_anna, KnownProvider.google);

      final message =
          verify(() => logger.warning(captureAny())).captured.single as String;
      expect(message, contains('CacheException'));
      expect(message, isNot(contains(_anna)));
    });
  });

  test('survives the session clears: the real service deletes only its own '
      'session keys', () async {
    // A real SecureStorageServiceImpl over a map-backed plugin, so clear()
    // and clearAll() run their real deletes.
    final plugin = MockFlutterSecureStorage();
    final values = <String, String>{'auth_token': 't', 'user_id': 'u'};
    when(() => plugin.read(key: any(named: 'key'))).thenAnswer(
      (i) async => values[i.namedArguments[#key] as String],
    );
    when(
      () => plugin.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((i) async {
      values[i.namedArguments[#key] as String] =
          i.namedArguments[#value] as String;
    });
    when(() => plugin.delete(key: any(named: 'key'))).thenAnswer((i) async {
      values.remove(i.namedArguments[#key] as String);
    });
    final real = KnownSignInMethodsRepositoryImpl(
      local: AuthLocalDataSource(
        SecureStorageServiceImpl(storage: plugin),
        MockPreferencesService(),
      ),
      logger: logger,
    );
    await real.add(_anna, KnownProvider.google);
    final service = SecureStorageServiceImpl(storage: plugin);

    await service.clear();
    expect(values.keys, ['known_sign_in_methods']);
    await service.clearAll();

    expect(values.keys, ['known_sign_in_methods']);
    expect(
      (await real.read(_anna)).getOrElse((_) => const {}),
      {KnownProvider.google},
    );
  });

  group('KnownProvider', () {
    test('ids round-trip and unknown ids are null', () {
      expect(KnownProvider.google.providerId, 'google.com');
      expect(KnownProvider.apple.providerId, 'apple.com');
      expect(KnownProvider.fromProviderId('apple.com'), KnownProvider.apple);
      expect(KnownProvider.fromProviderId('password'), isNull);
    });
  });
}
