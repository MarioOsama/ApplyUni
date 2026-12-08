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

  test('003 keys are onboarding_seen, guest_mode and the attempt keys', () {
    expect(PreferencesServiceImpl.onboardingSeenKey, 'onboarding_seen');
    expect(PreferencesServiceImpl.guestModeKey, 'guest_mode');
    expect(PreferencesServiceImpl.signInFailuresKey, 'sign_in_failures');
    expect(PreferencesServiceImpl.signInWaitUntilKey, 'sign_in_wait_until');
  });

  group('onboarding seen', () {
    const key = PreferencesServiceImpl.onboardingSeenKey;

    test('defaults to false, and to false for a wrong type', () async {
      expect(await (await serviceWith({})).isOnboardingSeen(), isFalse);
      expect(await (await serviceWith({key: 1})).isOnboardingSeen(), isFalse);
    });

    test('markOnboardingSeen stores true under onboarding_seen', () async {
      final service = await serviceWith({});

      await service.markOnboardingSeen();

      expect(await service.isOnboardingSeen(), isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(key), isTrue);
    });
  });

  group('guest mode', () {
    const key = PreferencesServiceImpl.guestModeKey;

    test('defaults to false, and to false for a wrong type', () async {
      expect(await (await serviceWith({})).isGuestMode(), isFalse);
      expect(await (await serviceWith({key: 'yes'})).isGuestMode(), isFalse);
    });

    test('setGuestMode turns it on and off', () async {
      final service = await serviceWith({});

      await service.setGuestMode(value: true);
      expect(await service.isGuestMode(), isTrue);

      await service.setGuestMode(value: false);
      expect(await service.isGuestMode(), isFalse);
    });
  });

  group('notification flags (spec 008)', () {
    const prePrompt = PreferencesServiceImpl.notificationsPrePromptShownKey;
    const askedBefore = PreferencesServiceImpl.notificationsAskedBeforeKey;
    const inUse = PreferencesServiceImpl.pushAddressInUseKey;
    const cancelOwed = PreferencesServiceImpl.pushCancelOwedKey;

    test('keys are the DM §6 names', () {
      expect(prePrompt, 'notifications.prePromptShown');
      expect(askedBefore, 'notifications.askedBefore');
      expect(inUse, 'notifications.addressInUse');
      expect(cancelOwed, 'notifications.cancelOwed');
    });

    test('all four default to false, and to false for a wrong type', () async {
      final empty = await serviceWith({});
      expect(await empty.isNotificationsPrePromptShown(), isFalse);
      expect(await empty.isNotificationsAskedBefore(), isFalse);
      expect(await empty.isPushAddressInUse(), isFalse);
      expect(await empty.isPushCancelOwed(), isFalse);

      final wrong = await serviceWith({
        prePrompt: 'yes',
        askedBefore: 1,
        inUse: 'true',
        cancelOwed: 'true',
      });
      expect(await wrong.isNotificationsPrePromptShown(), isFalse);
      expect(await wrong.isNotificationsAskedBefore(), isFalse);
      expect(await wrong.isPushAddressInUse(), isFalse);
      expect(await wrong.isPushCancelOwed(), isFalse);
    });

    test('the two mark methods store true under their keys', () async {
      final service = await serviceWith({});

      await service.markNotificationsPrePromptShown();
      await service.markNotificationsAskedBefore();

      expect(await service.isNotificationsPrePromptShown(), isTrue);
      expect(await service.isNotificationsAskedBefore(), isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(prePrompt), isTrue);
      expect(prefs.getBool(askedBefore), isTrue);
    });

    test(
      'clearNotificationsPrePromptShown makes the sheet due again',
      () async {
        final service = await serviceWith({prePrompt: true});
        expect(await service.isNotificationsPrePromptShown(), isTrue);

        await service.clearNotificationsPrePromptShown();

        expect(await service.isNotificationsPrePromptShown(), isFalse);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey(prePrompt), isFalse);
        // Nothing else is touched.
        await service.markNotificationsAskedBefore();
        await service.clearNotificationsPrePromptShown();
        expect(await service.isNotificationsAskedBefore(), isTrue);
      },
    );

    test('setPushAddressInUse turns the flag on and off', () async {
      final service = await serviceWith({});

      await service.setPushAddressInUse(value: true);
      expect(await service.isPushAddressInUse(), isTrue);

      await service.setPushAddressInUse(value: false);
      expect(await service.isPushAddressInUse(), isFalse);
    });

    test('setPushCancelOwed turns the flag on and off, apart from the '
        'in-use flag', () async {
      final service = await serviceWith({});

      await service.setPushCancelOwed(value: true);
      expect(await service.isPushCancelOwed(), isTrue);
      expect(await service.isPushAddressInUse(), isFalse);

      await service.setPushCancelOwed(value: false);
      expect(await service.isPushCancelOwed(), isFalse);
    });

    test('a store that refuses the write throws CacheException', () async {
      final prefs = _MockSharedPreferences();
      final service = PreferencesServiceImpl(prefs);
      when(() => prefs.setBool(any(), any())).thenAnswer((_) async => false);

      for (final write in <Future<void> Function()>[
        service.markNotificationsPrePromptShown,
        service.markNotificationsAskedBefore,
        () => service.setPushAddressInUse(value: true),
        () => service.setPushCancelOwed(value: true),
      ]) {
        await expectLater(write(), throwsA(isA<CacheException>()));
      }
    });
  });

  group('sign-in attempts', () {
    const failuresKey = PreferencesServiceImpl.signInFailuresKey;
    const waitKey = PreferencesServiceImpl.signInWaitUntilKey;

    test('failures default to 0, and to 0 for a wrong type', () async {
      expect(await (await serviceWith({})).readSignInFailures(), 0);
      expect(
        await (await serviceWith({failuresKey: '3'})).readSignInFailures(),
        0,
      );
    });

    test('writeSignInFailures stores the count', () async {
      final service = await serviceWith({});

      await service.writeSignInFailures(4);

      expect(await service.readSignInFailures(), 4);
    });

    test('wait end defaults to null, and to null for a wrong type', () async {
      expect(await (await serviceWith({})).readSignInWaitUntil(), isNull);
      expect(
        await (await serviceWith({waitKey: true})).readSignInWaitUntil(),
        isNull,
      );
    });

    test('writeSignInWaitUntil stores the end, and null removes it', () async {
      final service = await serviceWith({});

      await service.writeSignInWaitUntil(1700000000000);
      expect(await service.readSignInWaitUntil(), 1700000000000);

      await service.writeSignInWaitUntil(null);
      expect(await service.readSignInWaitUntil(), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(waitKey), isFalse);
    });

    test('leaves the language and first-launch keys untouched', () async {
      final service = await serviceWith({
        languageKey: 'ar',
        firstLaunchKey: true,
      });

      await service.writeSignInFailures(1);
      await service.writeSignInWaitUntil(null);
      await service.setGuestMode(value: true);
      await service.markOnboardingSeen();

      expect(await service.readLanguageCode(), 'ar');
      expect(await service.isFirstLaunchDone(), isTrue);
    });
  });

  group('change-password attempts (spec 004)', () {
    const failuresKey = PreferencesServiceImpl.changePasswordFailuresKey;
    const waitKey = PreferencesServiceImpl.changePasswordWaitUntilKey;

    test(
      'keys are change_password_failures and change_password_wait_until',
      () {
        expect(failuresKey, 'change_password_failures');
        expect(waitKey, 'change_password_wait_until');
      },
    );

    test('failures default to 0, and to 0 for a wrong type', () async {
      expect(await (await serviceWith({})).readChangePasswordFailures(), 0);
      expect(
        await (await serviceWith({
          failuresKey: '3',
        })).readChangePasswordFailures(),
        0,
      );
    });

    test('writeChangePasswordFailures stores the count', () async {
      final service = await serviceWith({});

      await service.writeChangePasswordFailures(4);

      expect(await service.readChangePasswordFailures(), 4);
    });

    test('wait end defaults to null, and to null for a wrong type', () async {
      expect(
        await (await serviceWith({})).readChangePasswordWaitUntil(),
        isNull,
      );
      expect(
        await (await serviceWith({
          waitKey: true,
        })).readChangePasswordWaitUntil(),
        isNull,
      );
    });

    test(
      'writeChangePasswordWaitUntil stores the end, and null removes it',
      () async {
        final service = await serviceWith({});

        await service.writeChangePasswordWaitUntil(1700000000000);
        expect(await service.readChangePasswordWaitUntil(), 1700000000000);

        await service.writeChangePasswordWaitUntil(null);
        expect(await service.readChangePasswordWaitUntil(), isNull);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey(waitKey), isFalse);
      },
    );

    test('is separate from the sign-in count', () async {
      final service = await serviceWith({
        PreferencesServiceImpl.signInFailuresKey: 2,
        PreferencesServiceImpl.signInWaitUntilKey: 1700000000000,
      });

      await service.writeChangePasswordFailures(4);
      await service.writeChangePasswordWaitUntil(null);

      expect(await service.readSignInFailures(), 2);
      expect(await service.readSignInWaitUntil(), 1700000000000);
      expect(await service.readChangePasswordFailures(), 4);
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

    test('003 writes throw CacheException when the store refuses', () async {
      when(() => prefs.setBool(any(), any())).thenAnswer((_) async => false);
      when(() => prefs.setInt(any(), any())).thenAnswer((_) async => false);
      when(() => prefs.remove(any())).thenAnswer((_) async => false);

      for (final write in <Future<void> Function()>[
        service.markOnboardingSeen,
        () => service.setGuestMode(value: true),
        () => service.writeSignInFailures(1),
        () => service.writeSignInWaitUntil(1),
        () => service.writeSignInWaitUntil(null),
        () => service.writeChangePasswordFailures(1),
        () => service.writeChangePasswordWaitUntil(1),
        () => service.writeChangePasswordWaitUntil(null),
      ]) {
        await expectLater(write(), throwsA(isA<CacheException>()));
      }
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
