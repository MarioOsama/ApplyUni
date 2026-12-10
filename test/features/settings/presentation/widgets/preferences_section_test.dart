// The Language row of the Preferences section with the language sheet
// (spec 009 T057, US6, ST.3): switch to Arabic and back, right to left, the
// row's label and value, and the page test standard's small phone.
import 'package:apply_uni_app/app/router/language_picker.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/preferences_section.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

void main() {
  late LocaleCubit localeCubit;
  late MockSetLanguageUseCase setLanguage;

  setUpAll(() => registerFallbackValue(AppLanguage.en));

  /// The section as the Profile tab composes it, in an app whose locale
  /// follows a real [LocaleCubit] and whose Language row opens the shared
  /// sheet through a [SettingsCubit].
  Future<void> pumpSection(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.en,
    Size size = const Size(402, 874),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    setLanguage = MockSetLanguageUseCase();
    when(() => setLanguage(any())).thenAnswer((_) async => right(unit));
    final resolveInitialLanguage = MockResolveInitialLanguageUseCase();
    when(
      () => resolveInitialLanguage(any()),
    ).thenAnswer((_) async => language);
    localeCubit = LocaleCubit(
      resolveInitialLanguage: resolveInitialLanguage,
      setLanguage: setLanguage,
      logger: MockAppLogger(),
    );
    addTearDown(localeCubit.close);
    await localeCubit.init([language.locale]);

    await tester.pumpWidget(
      BlocProvider<LocaleCubit>.value(
        value: localeCubit,
        child: ScreenUtilInit(
          designSize: const Size(402, 874),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, _) => BlocBuilder<LocaleCubit, LocaleState>(
            builder: (_, state) => MaterialApp(
              theme: AppTheme.light(state.language.locale),
              locale: state.language.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                // Safe: MaterialApp passes its Navigator as the child.
                child: child!,
              ),
              home: BlocProvider<SettingsCubit>(
                create: (context) =>
                    SettingsCubit(localeCubit: context.read<LocaleCubit>()),
                child: Scaffold(
                  body: Builder(
                    builder: (context) => PreferencesSection(
                      language: appLanguageName(
                        context,
                        context.select<SettingsCubit, AppLanguage>(
                          (cubit) => cubit.state.language,
                        ),
                      ),
                      onLanguage: () => pickAppLanguage(context),
                      notificationsOn: true,
                      onNotifications: () {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder languageRow() => find.byWidgetPredicate(
    (w) =>
        w is AppListRow &&
        w.leading is AppRowIconLeading &&
        (w.leading as AppRowIconLeading).icon == AppIcons.globe,
  );

  String rowValue(WidgetTester tester) =>
      (tester.widget<AppListRow>(languageRow()).trailing as AppRowValueTrailing)
          .value;

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(languageRow());
    await tester.pumpAndSettle();
    expect(find.byType(AppOptionCardSheet<AppLanguage>), findsOneWidget);
  }

  Finder card(String label) => find.descendant(
    of: find.byType(AppOptionCardSheet<AppLanguage>),
    matching: find.text(label),
  );

  testWidgets('the Language row reads "Language" with the current language '
      'in its own name', (tester) async {
    await pumpSection(tester);

    expect(
      tester.widget<AppListRow>(languageRow()).title,
      _en.languageRowLabel,
    );
    expect(rowValue(tester), ltr(_en.languageEnglish));
  });

  testWidgets('switching to العربية flips the screen to Arabic, right to '
      'left, closes the sheet, saves it, and the row shows the new '
      'language', (tester) async {
    await pumpSection(tester);
    await openSheet(tester);

    await tester.tap(card(_en.languageArabic));
    await tester.pumpAndSettle();

    expect(find.byType(AppOptionCardSheet<AppLanguage>), findsNothing);
    expect(localeCubit.state.language, AppLanguage.ar);
    verify(() => setLanguage(AppLanguage.ar)).called(1);
    expect(
      tester.widget<AppListRow>(languageRow()).title,
      _ar.languageRowLabel,
    );
    expect(rowValue(tester), _ar.languageArabic);
    expect(find.text(_ar.settingsSectionPreferences), findsOneWidget);
    expect(
      Directionality.of(tester.element(languageRow())),
      TextDirection.rtl,
    );

    // And back to English the same way.
    await openSheet(tester);
    await tester.tap(card(ltr(_ar.languageEnglish)));
    await tester.pumpAndSettle();
    expect(localeCubit.state.language, AppLanguage.en);
    expect(rowValue(tester), ltr(_en.languageEnglish));
    expect(
      Directionality.of(tester.element(languageRow())),
      TextDirection.ltr,
    );
  });

  testWidgets('picking the current language just closes the sheet (R15)', (
    tester,
  ) async {
    await pumpSection(tester);
    await openSheet(tester);

    await tester.tap(card(ltr(_en.languageEnglish)));
    await tester.pumpAndSettle();

    expect(find.byType(AppOptionCardSheet<AppLanguage>), findsNothing);
    verifyNever(() => setLanguage(any()));
    expect(localeCubit.state.language, AppLanguage.en);
  });

  for (final language in AppLanguage.values) {
    testWidgets('${language.name}: the sheet and the row fit 360 × 640 at '
        'text scale 1.3 without overflow', (tester) async {
      await pumpSection(
        tester,
        language: language,
        size: const Size(360, 640),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);

      await openSheet(tester);
      expect(tester.takeException(), isNull);
      final l10n = language == AppLanguage.en ? _en : _ar;
      expect(find.text(l10n.settingsLanguageSheetNote), findsOneWidget);
    });
  }
}
