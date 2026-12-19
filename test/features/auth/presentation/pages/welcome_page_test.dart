import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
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
import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';
import 'auth_page_harness.dart';
import 'social_page_stub.dart';

/// Welcome (T068, A.1).
void main() {
  late List<String> taps;
  late MockLocaleCubit locale;
  late MockConnectivityCubit connectivity;
  late MockSocialSignInCubit social;
  late AuthBloc auth;
  late List<SocialPendingStep> pending;

  setUp(() {
    taps = [];
    pending = [];
    social = stubSocialCubit();
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    locale = MockLocaleCubit();
    whenListen(
      locale,
      const Stream<LocaleState>.empty(),
      initialState: const LocaleState(),
    );
    when(() => locale.setLanguage(any())).thenAnswer((_) async {});
  });

  setUpAll(() => registerFallbackValue(AppLanguage.en));

  /// Welcome as its route builds it; the session bloc is made in the test's
  /// fake-async zone.
  Widget page() {
    auth = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(auth.close);
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<LocaleCubit>.value(value: locale),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        BlocProvider<SocialSignInCubit>.value(value: social),
      ],
      child: WelcomePage(
        onStart: () => taps.add('start'),
        onHaveAccount: () => taps.add('have account'),
        onSocialPending: (step) async => pending.add(step),
      ),
    );
  }

  Finder button(String label) => find.widgetWithText(AppButton, label);
  Finder signInLink(AppLocalizations l10n) => find.text(l10n.signUpSignInLink);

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
        expect(find.text(l10n.welcomeHaveAccount), findsOneWidget);
        expect(signInLink(l10n), findsOneWidget);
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
        expectVisible(tester, signInLink(l10n));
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

        for (final target in [
          button(l10n.welcomeStart),
          find.text(l10n.socialContinueWith('Apple')),
          find.text(l10n.socialContinueWith('Google')),
          signInLink(l10n),
        ]) {
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          expectVisible(tester, target);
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
          find.text(l10n.socialContinueWith('Apple')),
          find.text(l10n.socialContinueWith('Google')),
          find.text(l10n.welcomeHaveAccount),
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
        await tester.tap(signInLink(l10n));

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

  for (final lang in authLocales) {
    final l10n = lookupAppLocalizations(lang);
    group('WelcomePage, Google and Apple (${lang.languageCode})', () {
      AppProviderButton provider(WidgetTester tester, SocialProvider which) =>
          tester.widget<AppProviderButton>(
            find.byWidgetPredicate(
              (w) => w is AppProviderButton && w.provider == which,
            ),
          );

      Future<void> pumpWith(
        WidgetTester tester,
        SocialSignInState state, {
        List<SocialProvider> available = iPhoneProviders,
        List<SocialSignInState> later = const [],
        bool small = false,
        bool settle = true,
      }) async {
        social = stubSocialCubit(
          state: state,
          available: available,
          later: later,
        );
        if (small) {
          await pumpAuthPage(tester, page(), locale: lang, settle: settle);
        } else {
          await tester.pumpApp(page(), locale: lang, settle: settle);
        }
      }

      testWidgets('A.1: Start exploring, then Apple above Google, then the '
          'sign-in line, with no "or" line', (tester) async {
        await pumpWith(tester, const SocialSignInState.idle());

        final order = [
          button(l10n.welcomeStart),
          find.text(l10n.socialContinueWith('Apple')),
          find.text(l10n.socialContinueWith('Google')),
          find.text(l10n.welcomeHaveAccount),
        ];
        for (var i = 1; i < order.length; i++) {
          expect(
            tester.getRect(order[i - 1]).top,
            lessThan(tester.getRect(order[i]).top),
            reason: 'item $i',
          );
        }
        expect(find.text(l10n.authOrDivider), findsNothing);
        final scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable),
        );
        expect(scrollable.position.maxScrollExtent, 0);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Android offers Google alone', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.idle(),
          available: const [SocialProvider.google],
        );

        expect(find.text(l10n.socialContinueWith('Google')), findsOneWidget);
        expect(find.text(l10n.socialContinueWith('Apple')), findsNothing);
      });

      testWidgets('a tap starts that provider, with no return location', (
        tester,
      ) async {
        await pumpWith(tester, const SocialSignInState.idle());

        await tester.tap(find.text(l10n.socialContinueWith('Apple')));

        verify(() => social.signIn(SocialProvider.apple)).called(1);
      });

      testWidgets('A.16: the tapped button spins; every other control is '
          'disabled', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.inProgress(SocialProvider.apple),
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(provider(tester, SocialProvider.apple).isLoading, isTrue);
        expect(provider(tester, SocialProvider.google).onPressed, isNull);
        expect(
          tester.widget<AppButton>(button(l10n.welcomeStart)).onPressed,
          isNull,
        );
        await tester.tap(signInLink(l10n));
        await tester.tap(find.byType(AppLanguagePill));
        expect(taps, isEmpty);
        verifyNever(() => locale.setLanguage(any()));
      });

      for (final (name, state, text) in [
        (
          'refused',
          const SocialSignInState.error(
            SocialSignInError.failed,
            provider: SocialProvider.apple,
          ),
          l10n.socialFailed('Apple'),
        ),
        (
          'students only',
          const SocialSignInState.error(
            SocialSignInError.studentsOnly,
            provider: SocialProvider.google,
          ),
          l10n.socialStudentsOnly,
        ),
        (
          'the other method is known',
          const SocialSignInState.error(
            SocialSignInError.otherAccountExists,
            provider: SocialProvider.google,
            otherMethod: SocialProvider.apple,
          ),
          l10n.socialOtherMethod('Apple'),
        ),
        (
          'the other method is not known',
          const SocialSignInState.error(
            SocialSignInError.otherAccountExists,
            provider: SocialProvider.google,
          ),
          l10n.socialOtherMethodUnknown,
        ),
      ]) {
        testWidgets('A.21, $name: the error banner above the buttons', (
          tester,
        ) async {
          await pumpWith(tester, state);

          final banner = find.ancestor(
            of: find.text(text),
            matching: find.byType(AppBanner),
          );
          expect(banner, findsOneWidget);
          expect(
            tester.getRect(banner).bottom,
            lessThan(tester.getRect(button(l10n.welcomeStart)).top),
          );
          expect(provider(tester, SocialProvider.google).onPressed, isNotNull);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('A.22: offline shows the bar and disables the buttons', (
        tester,
      ) async {
        await pumpWith(tester, const SocialSignInState.disabled());

        expect(find.text(l10n.socialOffline), findsOneWidget);
        expect(provider(tester, SocialProvider.apple).onPressed, isNull);
        expect(provider(tester, SocialProvider.google).onPressed, isNull);
        // Start exploring still works offline: it needs no network.
        expect(
          tester.widget<AppButton>(button(l10n.welcomeStart)).onPressed,
          isNotNull,
        );
      });

      testWidgets('a phone with no network shows the bar and disables the '
          'buttons before any tap', (tester) async {
        whenListen(
          connectivity,
          const Stream<ConnectivityState>.empty(),
          initialState: const ConnectivityState(
            status: ConnectivityStatus.offline,
          ),
        );
        await pumpWith(tester, const SocialSignInState.idle());

        expect(find.text(l10n.socialOffline), findsOneWidget);
        expect(provider(tester, SocialProvider.google).onPressed, isNull);
      });

      testWidgets('done signs the student in', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.inProgress(SocialProvider.google),
          later: [SocialSignInState.done(sampleSession)],
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(auth.state.isSignedIn, isTrue);
      });

      testWidgets('a sign-in that needs more opens its screen, then frees '
          'the buttons', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.inProgress(SocialProvider.apple),
          later: [
            const SocialSignInState.pending(SocialPendingStep.completeAccount),
          ],
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(pending, [SocialPendingStep.completeAccount]);
        verify(() => social.reset()).called(1);
      });

      testWidgets('PTS 1: no overflow at 360 × 640 × 1.3 in any state; the '
          'page scrolls to every control', (tester) async {
        for (final state in [
          const SocialSignInState.idle(),
          const SocialSignInState.disabled(),
          const SocialSignInState.error(
            SocialSignInError.otherAccountExists,
            provider: SocialProvider.google,
            otherMethod: SocialProvider.apple,
          ),
        ]) {
          await pumpWith(tester, state, small: true);
          expect(tester.takeException(), isNull, reason: '$state');
          for (final target in [
            find.text(l10n.socialContinueWith('Google')),
            signInLink(l10n),
          ]) {
            await tester.ensureVisible(target);
            await tester.pumpAndSettle();
            expectVisible(tester, target);
          }
        }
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
    final home = MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>.value(value: realLocale),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        BlocProvider<SocialSignInCubit>.value(value: social),
      ],
      child: WelcomePage(
        onStart: () {},
        onHaveAccount: () {},
        onSocialPending: (_) async {},
      ),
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
