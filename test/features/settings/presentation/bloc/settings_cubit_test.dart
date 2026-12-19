import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockLocaleCubit locale;
  late MockGetAppVersionUseCase getVersion;
  late MockGetNotificationPermissionUseCase getPermission;
  late MockOpenNotificationSettingsUseCase openSettings;

  setUp(() {
    locale = MockLocaleCubit();
    when(() => locale.setLanguage(any())).thenAnswer((_) async {});
    getVersion = MockGetAppVersionUseCase();
    when(() => getVersion(any())).thenAnswer((_) async => right('1.0.0 (12)'));
    getPermission = MockGetNotificationPermissionUseCase();
    when(
      () => getPermission(any()),
    ).thenAnswer((_) async => right(NotificationPermission.granted));
    openSettings = MockOpenNotificationSettingsUseCase();
    when(() => openSettings(any())).thenAnswer((_) async => right(unit));
  });

  setUpAll(() {
    registerFallbackValue(AppLanguage.en);
    registerFallbackValue(const NoParams());
  });

  /// The cubit as a signed-in student's tab builds it.
  SettingsCubit signedIn({Uri? ratePage}) => SettingsCubit(
    localeCubit: locale,
    getAppVersion: getVersion,
    getNotificationPermission: getPermission,
    openNotificationSettings: openSettings,
    ratePage: ratePage,
  );

  /// The cubit as a guest's tab builds it: no notification use cases.
  SettingsCubit guest() =>
      SettingsCubit(localeCubit: locale, getAppVersion: getVersion);

  void localeIs(AppLanguage language, {Stream<LocaleState>? changes}) {
    whenListen(
      locale,
      changes ?? const Stream<LocaleState>.empty(),
      initialState: LocaleState(language: language),
    );
  }

  test('starts on the language the app shows', () async {
    localeIs(AppLanguage.ar);
    final cubit = signedIn();
    addTearDown(cubit.close);

    expect(cubit.state, const SettingsState(language: AppLanguage.ar));
  });

  blocTest<SettingsCubit, SettingsState>(
    'follows the app language when it changes (no matter who changed it)',
    setUp: () => localeIs(
      AppLanguage.en,
      changes: Stream.value(const LocaleState(language: AppLanguage.ar)),
    ),
    build: signedIn,
    expect: () => [const SettingsState(language: AppLanguage.ar)],
  );

  blocTest<SettingsCubit, SettingsState>(
    'picking the other language asks the app to switch and save it',
    setUp: () => localeIs(AppLanguage.en),
    build: signedIn,
    act: (cubit) => cubit.selectLanguage(AppLanguage.ar),
    verify: (_) => verify(() => locale.setLanguage(AppLanguage.ar)).called(1),
  );

  blocTest<SettingsCubit, SettingsState>(
    'picking the current language changes nothing (R15)',
    setUp: () => localeIs(AppLanguage.ar),
    build: signedIn,
    act: (cubit) => cubit.selectLanguage(AppLanguage.ar),
    expect: () => <SettingsState>[],
    verify: (_) => verifyNever(() => locale.setLanguage(any())),
  );

  group('notifications (R13)', () {
    blocTest<SettingsCubit, SettingsState>(
      'granted reads as On',
      setUp: () => localeIs(AppLanguage.en),
      build: signedIn,
      act: (cubit) => cubit.refreshNotifications(),
      expect: () => [
        const SettingsState(language: AppLanguage.en, notificationsOn: true),
      ],
    );

    for (final permission in NotificationPermission.values.where(
      (p) => p != NotificationPermission.granted,
    )) {
      blocTest<SettingsCubit, SettingsState>(
        '${permission.name} reads as Off',
        setUp: () {
          localeIs(AppLanguage.en);
          when(
            () => getPermission(any()),
          ).thenAnswer((_) async => right(permission));
        },
        build: signedIn,
        act: (cubit) => cubit.refreshNotifications(),
        expect: () => [
          const SettingsState(
            language: AppLanguage.en,
            notificationsOn: false,
          ),
        ],
      );
    }

    blocTest<SettingsCubit, SettingsState>(
      'reading again after a change in the phone settings flips the row',
      setUp: () => localeIs(AppLanguage.en),
      build: signedIn,
      act: (cubit) async {
        when(
          () => getPermission(any()),
        ).thenAnswer(
          (_) async => right(NotificationPermission.deniedSettingsOnly),
        );
        await cubit.refreshNotifications();
        when(
          () => getPermission(any()),
        ).thenAnswer((_) async => right(NotificationPermission.granted));
        await cubit.refreshNotifications();
      },
      expect: () => [
        const SettingsState(language: AppLanguage.en, notificationsOn: false),
        const SettingsState(language: AppLanguage.en, notificationsOn: true),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'a read that fails leaves the row as it was',
      setUp: () {
        localeIs(AppLanguage.en);
        when(
          () => getPermission(any()),
        ).thenAnswer((_) async => left(const Failure.unknown()));
      },
      build: signedIn,
      act: (cubit) => cubit.refreshNotifications(),
      expect: () => <SettingsState>[],
    );

    blocTest<SettingsCubit, SettingsState>(
      "a guest's cubit never reads the phone's permission",
      setUp: () => localeIs(AppLanguage.en),
      build: guest,
      act: (cubit) => cubit.refreshNotifications(),
      expect: () => <SettingsState>[],
      verify: (_) => verifyNever(() => getPermission(any())),
    );

    blocTest<SettingsCubit, SettingsState>(
      "a tap opens the phone's notification settings",
      setUp: () => localeIs(AppLanguage.en),
      build: signedIn,
      act: (cubit) => cubit.openNotificationSettings(),
      expect: () => <SettingsState>[],
      verify: (_) => verify(() => openSettings(any())).called(1),
    );

    test('a read that ends after the cubit closed changes nothing', () async {
      localeIs(AppLanguage.en);
      final cubit = signedIn();
      final late = Completer<Either<Failure, NotificationPermission>>();
      when(() => getPermission(any())).thenAnswer((_) => late.future);

      final reading = cubit.refreshNotifications();
      await cubit.close();
      late.complete(right(NotificationPermission.granted));

      await expectLater(reading, completes);
      expect(cubit.state.notificationsOn, isNull);
    });
  });

  group('version (R14)', () {
    blocTest<SettingsCubit, SettingsState>(
      'reads "version (build)" once',
      setUp: () => localeIs(AppLanguage.en),
      build: signedIn,
      act: (cubit) async {
        await cubit.loadVersion();
        await cubit.loadVersion();
      },
      expect: () => [
        const SettingsState(language: AppLanguage.en, version: '1.0.0 (12)'),
      ],
      verify: (_) => verify(() => getVersion(any())).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'a guest reads it too',
      setUp: () => localeIs(AppLanguage.en),
      build: guest,
      act: (cubit) => cubit.loadVersion(),
      expect: () => [
        const SettingsState(language: AppLanguage.en, version: '1.0.0 (12)'),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'a phone that cannot answer leaves the version empty',
      setUp: () {
        localeIs(AppLanguage.en);
        when(
          () => getVersion(any()),
        ).thenAnswer((_) async => left(const Failure.unknown()));
      },
      build: signedIn,
      act: (cubit) => cubit.loadVersion(),
      expect: () => <SettingsState>[],
    );
  });

  test('Rate: the store page is what the app layer passed, or none', () {
    localeIs(AppLanguage.en);
    final page = Uri.parse('https://example.com/store');

    final withPage = signedIn(ratePage: page);
    final without = signedIn();
    addTearDown(withPage.close);
    addTearDown(without.close);

    expect(withPage.ratePage, page);
    expect(without.ratePage, isNull);
  });

  test('closing ends the subscription to the app language', () async {
    localeIs(AppLanguage.en);
    final cubit = signedIn();

    await cubit.close();

    expect(cubit.isClosed, isTrue);
  });
}
