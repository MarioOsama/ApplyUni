import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockLocaleCubit locale;

  setUp(() {
    locale = MockLocaleCubit();
    when(() => locale.setLanguage(any())).thenAnswer((_) async {});
  });

  setUpAll(() => registerFallbackValue(AppLanguage.en));

  void localeIs(AppLanguage language, {Stream<LocaleState>? changes}) {
    whenListen(
      locale,
      changes ?? const Stream<LocaleState>.empty(),
      initialState: LocaleState(language: language),
    );
  }

  test('starts on the language the app shows', () async {
    localeIs(AppLanguage.ar);
    final cubit = SettingsCubit(localeCubit: locale);
    addTearDown(cubit.close);

    expect(cubit.state, const SettingsState(language: AppLanguage.ar));
  });

  blocTest<SettingsCubit, SettingsState>(
    'follows the app language when it changes (no matter who changed it)',
    setUp: () => localeIs(
      AppLanguage.en,
      changes: Stream.value(const LocaleState(language: AppLanguage.ar)),
    ),
    build: () => SettingsCubit(localeCubit: locale),
    expect: () => [const SettingsState(language: AppLanguage.ar)],
  );

  blocTest<SettingsCubit, SettingsState>(
    'picking the other language asks the app to switch and save it',
    setUp: () => localeIs(AppLanguage.en),
    build: () => SettingsCubit(localeCubit: locale),
    act: (cubit) => cubit.selectLanguage(AppLanguage.ar),
    verify: (_) => verify(() => locale.setLanguage(AppLanguage.ar)).called(1),
  );

  blocTest<SettingsCubit, SettingsState>(
    'picking the current language changes nothing (R15)',
    setUp: () => localeIs(AppLanguage.ar),
    build: () => SettingsCubit(localeCubit: locale),
    act: (cubit) => cubit.selectLanguage(AppLanguage.ar),
    expect: () => <SettingsState>[],
    verify: (_) => verifyNever(() => locale.setLanguage(any())),
  );

  test('closing ends the subscription to the app language', () async {
    localeIs(AppLanguage.en);
    final cubit = SettingsCubit(localeCubit: locale);

    await cubit.close();

    expect(cubit.isClosed, isTrue);
  });
}
