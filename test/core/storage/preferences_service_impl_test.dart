import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/storage/preferences_service_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  const languageKey = PreferencesServiceImpl.languageCodeKey;
  const firstLaunchKey = PreferencesServiceImpl.firstLaunchDoneKey;

  Future<PreferencesServiceImpl> serviceWith(
    Map<String, Object> initialValues,
  ) async {
    SharedPreferences.setMockInitialValues(initialValues);
    return PreferencesServiceImpl(await SharedPreferences.getInstance());
  }

  test('keys are app_language and first_launch_done', () {
    expect(languageKey, 'app_language');
    expect(firstLaunchKey, 'first_launch_done');
  });

  group('language code', () {
    test('readLanguageCode returns null when nothing is stored', () async {
      final service = await serviceWith({});

      expect(await service.readLanguageCode(), isNull);
    });

    test('readLanguageCode returns the stored value', () async {
      final service = await serviceWith({languageKey: 'ar'});

      expect(await service.readLanguageCode(), 'ar');
    });

    test('writeLanguageCode stores under app_language', () async {
      final service = await serviceWith({});

      await service.writeLanguageCode('ar');

      expect(await service.readLanguageCode(), 'ar');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(languageKey), 'ar');
    });

    test('readLanguageCode returns null for a wrong-typed value', () async {
      final service = await serviceWith({languageKey: 42});

      expect(await service.readLanguageCode(), isNull);
    });
  });

  group('first launch', () {
    test('isFirstLaunchDone defaults to false', () async {
      final service = await serviceWith({});

      expect(await service.isFirstLaunchDone(), isFalse);
    });

    test('markFirstLaunchDone stores true under first_launch_done', () async {
      final service = await serviceWith({});

      await service.markFirstLaunchDone();

      expect(await service.isFirstLaunchDone(), isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(firstLaunchKey), isTrue);
    });

    test('isFirstLaunchDone returns false for a wrong-typed value', () async {
      final service = await serviceWith({firstLaunchKey: 'yes'});

      expect(await service.isFirstLaunchDone(), isFalse);
    });
  });

  group('write errors', () {
    late _MockSharedPreferences prefs;
    late PreferencesServiceImpl service;
    final platformError = PlatformException(code: 'io');

    setUp(() {
      prefs = _MockSharedPreferences();
      service = PreferencesServiceImpl(prefs);
    });

    test('writeLanguageCode throws CacheException when set fails', () async {
      when(
        () => prefs.setString(languageKey, 'en'),
      ).thenAnswer((_) async => false);

      await expectLater(
        service.writeLanguageCode('en'),
        throwsA(isA<CacheException>()),
      );
    });

    test('writeLanguageCode throws CacheException when set throws', () async {
      when(() => prefs.setString(languageKey, 'en')).thenThrow(platformError);

      await expectLater(
        service.writeLanguageCode('en'),
        throwsA(
          isA<CacheException>().having((e) => e.cause, 'cause', platformError),
        ),
      );
    });

    test('markFirstLaunchDone throws CacheException when set fails', () async {
      when(
        () => prefs.setBool(firstLaunchKey, true),
      ).thenAnswer((_) async => false);

      await expectLater(
        service.markFirstLaunchDone(),
        throwsA(isA<CacheException>()),
      );
    });

    test('markFirstLaunchDone throws CacheException when set throws', () async {
      when(() => prefs.setBool(firstLaunchKey, true)).thenThrow(platformError);

      await expectLater(
        service.markFirstLaunchDone(),
        throwsA(
          isA<CacheException>().having((e) => e.cause, 'cause', platformError),
        ),
      );
    });
  });
}
