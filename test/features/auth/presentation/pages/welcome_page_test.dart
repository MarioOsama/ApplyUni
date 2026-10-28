import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/onboarding_dots.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/welcome_picture.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import 'auth_page_harness.dart';

/// Welcome (T068, A.1).
void main() {
  late List<String> taps;
  late MockLocaleCubit locale;

  setUp(() {
    taps = [];
    locale = MockLocaleCubit();
    whenListen(
      locale,
      const Stream<LocaleState>.empty(),
      initialState: const LocaleState(),
    );
    when(() => locale.setLanguage(any())).thenAnswer((_) async {});
  });

  setUpAll(() => registerFallbackValue(AppLanguage.en));

  Widget page() => BlocProvider<LocaleCubit>.value(
    value: locale,
    child: WelcomePage(
      onStart: () => taps.add('start'),
      onHaveAccount: () => taps.add('have account'),
    ),
  );

  Finder button(String label) => find.widgetWithText(AppButton, label);

  for (final lang in authLocales) {
    final l10n = lookupAppLocalizations(lang);
    group('WelcomePage (${lang.languageCode})', () {
      testWidgets('the logo, the pill naming the other language, the '
          'picture, the pitch, step 1 of 3 and both buttons', (tester) async {
        await tester.pumpApp(page(), locale: lang);

        expect(find.bySemanticsLabel(l10n.appTitle), findsOneWidget);
        final pill = tester.widget<AppLanguagePill>(
          find.byType(AppLanguagePill),
        );
        expect(
          pill.label,
          lang.languageCode == 'ar'
              ? l10n.languageEnglish
              : l10n.languageArabic,
        );
        expect(find.byType(WelcomePicture), findsOneWidget);
        expect(find.text(l10n.welcomeLocation), findsOneWidget);
        expect(find.text(l10n.welcomeTitle), findsOneWidget);
        expect(find.text(l10n.welcomeBody), findsOneWidget);
        final dots = tester.widget<OnboardingDots>(
          find.byType(OnboardingDots),
        );
        expect((dots.step, dots.total), (1, 3));
        expect(find.bySemanticsLabel(l10n.stepOfTotal(1, 3)), findsOneWidget);
        expect(button(l10n.welcomeStart), findsOneWidget);
        expect(button(l10n.welcomeHaveAccount), findsOneWidget);
        // No back control: Welcome is the first screen.
        expect(find.byType(BackButton), findsNothing);
      });

      testWidgets('at the design size it fits with no scrolling, the '
          'picture taking the spare height', (tester) async {
        await tester.pumpApp(page(), locale: lang);

        final scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable),
        );
        expect(scrollable.position.maxScrollExtent, 0);
        expectVisible(tester, button(l10n.welcomeHaveAccount));
        // Taller than its own minimum: the circle plus the chip's room.
        expect(
          tester.getSize(find.byType(WelcomePicture)).height,
          greaterThan(168 + 60),
        );
      });

      testWidgets('PTS 1: no overflow at 360 × 640 × 1.3; the page scrolls '
          'to both buttons', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        expect(tester.takeException(), isNull);

        for (final label in [l10n.welcomeStart, l10n.welcomeHaveAccount]) {
          await tester.ensureVisible(button(label));
          await tester.pumpAndSettle();
          expectVisible(tester, button(label));
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('PTS 3: labelled 48 × 48 targets, and the reading order '
          'runs top to bottom', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await expectAccessibleTargets(tester);

        final order = [
          find.byType(AppLanguagePill),
          find.text(l10n.welcomeTitle),
          find.text(l10n.welcomeBody),
          find.byType(OnboardingDots),
          button(l10n.welcomeStart),
          button(l10n.welcomeHaveAccount),
        ];
        for (var i = 1; i < order.length; i++) {
          expect(
            tester.getRect(order[i - 1]).top,
            lessThan(tester.getRect(order[i]).top),
            reason: 'item $i',
          );
        }
      });

      testWidgets('the logo and the location chip sit at the start side, '
          'the pill at the end', (tester) async {
        await tester.pumpApp(page(), locale: lang);
        final rtl = lang.languageCode == 'ar';
        final logo = tester.getRect(find.bySemanticsLabel(l10n.appTitle));
        final pill = tester.getRect(find.byType(AppLanguagePill));
        final chip = tester.getRect(find.text(l10n.welcomeLocation));
        final picture = tester.getRect(find.byType(WelcomePicture));

        expect(rtl ? logo.left > pill.left : logo.left < pill.left, isTrue);
        expect(
          rtl ? chip.right > picture.center.dx : chip.left < picture.center.dx,
          isTrue,
        );
      });

      testWidgets('"Start exploring" and "I already have an account" call '
          'their callbacks', (tester) async {
        await tester.pumpApp(page(), locale: lang);

        await tester.tap(button(l10n.welcomeStart));
        await tester.tap(button(l10n.welcomeHaveAccount));

        expect(taps, ['start', 'have account']);
      });

      testWidgets('the pill asks for the other language', (tester) async {
        whenListen(
          locale,
          const Stream<LocaleState>.empty(),
          initialState: LocaleState(
            language: lang.languageCode == 'ar'
                ? AppLanguage.ar
                : AppLanguage.en,
          ),
        );
        await tester.pumpApp(page(), locale: lang);

        await tester.tap(find.byType(AppLanguagePill));

        verify(
          () => locale.setLanguage(
            lang.languageCode == 'ar' ? AppLanguage.en : AppLanguage.ar,
          ),
        ).called(1);
      });
    });
  }

  testWidgets('the pill switches the app to Arabic at once, flips the '
      'direction and saves the choice (US7 #2, FR-032)', (tester) async {
    registerFallbackValue(<Locale>[]);
    final resolve = MockResolveInitialLanguageUseCase();
    when(() => resolve(any())).thenAnswer((_) async => AppLanguage.en);
    final save = MockSetLanguageUseCase();
    when(() => save(any())).thenAnswer((_) async => right(unit));
    final realLocale = LocaleCubit(
      resolveInitialLanguage: resolve,
      setLanguage: save,
      logger: MockAppLogger(),
    );
    addTearDown(realLocale.close);
    await realLocale.init(const []);

    // The app's wiring in small: MaterialApp follows LocaleCubit.
    final home = BlocProvider<LocaleCubit>.value(
      value: realLocale,
      child: WelcomePage(onStart: () {}, onHaveAccount: () {}),
    );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        minTextAdapt: true,
        builder: (_, _) => BlocBuilder<LocaleCubit, LocaleState>(
          bloc: realLocale,
          builder: (_, state) => MaterialApp(
            theme: AppTheme.light(state.language.locale),
            locale: state.language.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: home,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final en = lookupAppLocalizations(const Locale('en'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(find.text(en.welcomeTitle), findsOneWidget);

    await tester.tap(find.byType(AppLanguagePill));
    await tester.pumpAndSettle();

    expect(find.text(ar.welcomeTitle), findsOneWidget);
    expect(
      tester.widget<AppLanguagePill>(find.byType(AppLanguagePill)).label,
      ar.languageEnglish,
    );
    expect(
      Directionality.of(tester.element(find.byType(WelcomePicture))),
      TextDirection.rtl,
    );
    verify(() => save(AppLanguage.ar)).called(1);
  });
}
