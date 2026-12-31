import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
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
import '../../sign_in_test_setup.dart';
import 'auth_page_harness.dart';
import 'social_page_stub.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

void main() {
  late FakeSignIn fake;
  late AuthBloc auth;
  late MockLocaleCubit locale;
  late MockConnectivityCubit connectivity;
  late int backs;
  late int forgots;
  String? forgotEmail;
  late int creates;
  late MockSocialSignInCubit social;
  late List<SocialPendingStep> pending;

  setUpAll(() => registerFallbackValue(AppLanguage.en));

  setUp(() {
    fake = FakeSignIn();
    locale = MockLocaleCubit();
    whenListen(
      locale,
      const Stream<LocaleState>.empty(),
      initialState: const LocaleState(),
    );
    when(() => locale.setLanguage(any())).thenAnswer((_) async {});
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    backs = forgots = creates = 0;
    social = stubSocialCubit();
    pending = [];
    forgotEmail = null;
  });

  /// Sign in as its route builds it, over the fake use cases.
  ///
  /// The session bloc is made here, inside the test's fake-async zone:
  /// made in `setUp`, its state changes (its sign-in handler waits on the
  /// returning-student check) would land only on the real event loop.
  Widget page({
    bool isRoot = true,
    SignInBanner? banner,
    String? prefill,
    LocaleCubit? localeCubit,
    String? returnTo,
  }) {
    auth = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(auth.close);
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<LocaleCubit>.value(value: localeCubit ?? locale),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        BlocProvider<SocialSignInCubit>.value(value: social),
        BlocProvider<SignInCubit>(
          create: (_) {
            final cubit = fake.cubit();
            unawaited(cubit.init(banner: banner, prefillEmail: prefill));
            return cubit;
          },
        ),
      ],
      child: SignInPage(
        isRoot: isRoot,
        onBack: () => backs++,
        onForgotPassword: (email) {
          forgots++;
          forgotEmail = email;
        },
        onCreateAccount: () => creates++,
        onContinueAsGuest: () {},
        onSocialPending: (step) async => pending.add(step),
        returnTo: returnTo,
      ),
    );
  }

  Finder field(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (w) => w is AppTextField || w is AppPasswordField,
    ),
  );
  Finder input(String label) =>
      find.descendant(of: field(label), matching: find.byType(TextField));
  Finder submitButton(AppLocalizations l10n) => find.ancestor(
    of: find.text(l10n.signInButton),
    matching: find.byType(AppButton),
  );

  Future<void> fill(WidgetTester tester, AppLocalizations l10n) async {
    await tester.enterText(input(l10n.authEmailLabel), 'Student@Example.com');
    await tester.enterText(input(l10n.authPasswordLabel), ' Pa55 word ');
  }

  // The page scrolls under the top bar, so a label above the scroll
  // view's top is hidden even though it is on screen.
  void expectLabelShown(WidgetTester tester, String label) {
    final top = tester.getRect(find.byType(AuthTopBar)).bottom;
    final rect = tester.getRect(find.text(label));
    expect(
      rect.top >= top - 0.5,
      isTrue,
      reason: '$label at $rect is under the top bar (bottom $top)',
    );
  }

  String textOf(WidgetTester tester, Finder input) =>
      tester.widget<TextField>(input).controller?.text ?? '';

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('SignInPage (${lang.languageCode})', () {
      testWidgets('PTS 1: no overflow at 360 × 640 × 1.3, and with the '
          'keyboard up the focused field and the button stay on screen', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);
        expect(tester.takeException(), isNull);

        setKeyboard(tester, open: true);
        await tester.tap(input(l10n.authEmailLabel));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectVisible(tester, input(l10n.authEmailLabel));
        // No room here for the Email label as well; see the test below.
        expectVisible(tester, submitButton(l10n));

        // "Next" moves on to the password (PTS 4).
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        final password = tester.widget<TextField>(
          input(l10n.authPasswordLabel),
        );
        expect(password.focusNode?.hasFocus, isTrue);
        expectVisible(tester, input(l10n.authPasswordLabel));
        expectLabelShown(tester, l10n.authPasswordLabel);
        expectVisible(tester, submitButton(l10n));
      });

      testWidgets('with room, the focused field keeps its label in view', (
        tester,
      ) async {
        setKeyboard(tester, open: true);
        await tester.pumpApp(
          page(),
          locale: lang,
          textScale: authLargeTextScale,
        );

        await tester.tap(input(l10n.authEmailLabel));
        await tester.pumpAndSettle();
        expectLabelShown(tester, l10n.authEmailLabel);
        expectVisible(tester, input(l10n.authEmailLabel));
        expectVisible(tester, submitButton(l10n));

        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        expectLabelShown(tester, l10n.authPasswordLabel);
        expectVisible(tester, input(l10n.authPasswordLabel));
        expectVisible(tester, submitButton(l10n));
      });

      testWidgets('after an error, the password field keeps its label in '
          'view above the keyboard', (tester) async {
        when(
          () => fake.connectivity(any()),
        ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);
        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();
        expect(find.text(l10n.errorNetwork), findsOneWidget);

        setKeyboard(tester, open: true);
        await tester.tap(input(l10n.authPasswordLabel));
        await tester.pumpAndSettle();
        expectVisible(tester, input(l10n.authPasswordLabel));
        expectVisible(tester, submitButton(l10n));
        expectLabelShown(tester, l10n.authPasswordLabel);
      });

      testWidgets('focusing a field whose label is under the top bar brings '
          'the label back', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang, keyboard: true);
        // Scroll until the password label is 10 under the top bar, with
        // its input still in view: the device check's state.
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;
        final top = tester.getRect(find.byType(AuthTopBar)).bottom;
        final label = tester.getRect(find.text(l10n.authPasswordLabel));
        position.jumpTo(position.pixels + label.top - top + 10);
        await tester.pump();
        expect(
          tester.getRect(find.text(l10n.authPasswordLabel)).top,
          lessThan(top),
        );

        await tester.tap(input(l10n.authPasswordLabel));
        await tester.pumpAndSettle();
        expectLabelShown(tester, l10n.authPasswordLabel);
        expectVisible(tester, input(l10n.authPasswordLabel));
        expectVisible(tester, submitButton(l10n));
      });

      testWidgets('PTS 1: the keyboard opening after focus still reveals '
          'the button', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.tap(input(l10n.authPasswordLabel));
        await tester.pumpAndSettle();

        setKeyboard(tester, open: true);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectVisible(tester, input(l10n.authPasswordLabel));
        expectLabelShown(tester, l10n.authPasswordLabel);
        expectVisible(tester, submitButton(l10n));
      });

      testWidgets('PTS 2: loading shows the spinner and a second tap sends '
          'nothing', (tester) async {
        final reply = Completer<Either<Failure, SignInOutcome>>();
        when(() => fake.signIn(any())).thenAnswer((_) => reply.future);
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await tester.tap(submitButton(l10n));
        await tester.pump();
        final button = tester.widget<AppButton>(
          find.byWidgetPredicate((w) => w is AppButton && w.isLoading),
        );
        expect(button.isLoading, isTrue);
        await tester.tap(find.byWidget(button), warnIfMissed: false);
        await tester.pump();
        verify(() => fake.signIn(any())).called(1);

        reply.complete(const Left(Failure.timeout()));
        await tester.pumpAndSettle();
      });

      testWidgets('PTS 2: an error keeps the values and shows one message', (
        tester,
      ) async {
        when(
          () => fake.signIn(any()),
        ).thenAnswer((_) async => const Left(Failure.timeout()));
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();

        expect(find.text(l10n.errorTimeout), findsOneWidget);
        expect(
          textOf(tester, input(l10n.authEmailLabel)),
          'Student@Example.com',
        );
        expect(textOf(tester, input(l10n.authPasswordLabel)), ' Pa55 word ');
      });

      testWidgets('PTS 2: offline shows the banner and the message, and '
          'sends nothing', (tester) async {
        whenListen(
          connectivity,
          const Stream<ConnectivityState>.empty(),
          initialState: const ConnectivityState(
            status: ConnectivityStatus.offline,
          ),
        );
        when(
          () => fake.connectivity(any()),
        ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();

        // A.22: the sign-in's own wording, in place of the shared bar.
        expect(find.byType(OfflineBanner), findsNothing);
        expect(find.text(l10n.socialOffline), findsOneWidget);
        expect(find.text(l10n.errorNetwork), findsOneWidget);
        verifyNever(() => fake.signIn(any()));
        expect(textOf(tester, input(l10n.authPasswordLabel)), ' Pa55 word ');
      });

      testWidgets('a wrong password shows one message and empties the '
          'password (FR-013)', (tester) async {
        when(
          () => fake.signIn(any()),
        ).thenAnswer((_) async => const Right(InvalidCredentials()));
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();

        expect(find.text(l10n.signInInvalidCredentials), findsOneWidget);
        expect(textOf(tester, input(l10n.authPasswordLabel)), isEmpty);
        expect(
          textOf(tester, input(l10n.authEmailLabel)),
          'Student@Example.com',
        );
        // The cleared field doesn't add a second message.
        expect(find.text(l10n.errorPasswordEmpty), findsNothing);
      });

      testWidgets('empty fields show their messages and send nothing', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();

        expect(find.text(l10n.errorEmailEmpty), findsOneWidget);
        expect(find.text(l10n.errorPasswordEmpty), findsOneWidget);
        verifyNever(() => fake.signIn(any()));
      });

      testWidgets('"done" on the password submits (PTS 4), and success '
          'signs the student in', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        verify(() => fake.signIn(any())).called(1);
        expect(
          auth.state,
          const AuthState.authenticated(student: sampleStudent),
        );
      });

      testWidgets('the wait disables the button and announces the '
          'countdown in Western digits', (tester) async {
        when(() => fake.attempts(any())).thenAnswer(
          (_) async => Right(
            SignInAttempts(
              waitUntil: DateTime.now().add(const Duration(seconds: 12)),
            ),
          ),
        );
        await pumpAuthPage(tester, page(), locale: lang, settle: false);
        await tester.pump();

        final label = find.textContaining(RegExp('1[12]'));
        expect(label, findsOneWidget);
        final button = tester.widget<AppButton>(
          find.ancestor(of: label, matching: find.byType(AppButton)),
        );
        expect(button.onPressed, isNull);
        final live = find.ancestor(
          of: find.byWidget(button),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.liveRegion ?? false),
          ),
        );
        expect(live, findsOneWidget);

        // Unmounts the page, so its ticker doesn't outlive the test.
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets('root: the language pill and no back; it switches the '
          'language', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        expect(find.byType(AppLanguagePill), findsOneWidget);
        expect(find.bySemanticsLabel(l10n.actionBack), findsNothing);
        await tester.tap(find.byType(AppLanguagePill));
        verify(() => locale.setLanguage(AppLanguage.ar)).called(1);
      });

      testWidgets('pushed: back and no pill', (tester) async {
        await pumpAuthPage(tester, page(isRoot: false), locale: lang);

        expect(find.byType(AppLanguagePill), findsNothing);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        expect(backs, 1);
      });

      testWidgets('the expired banner shows', (tester) async {
        await pumpAuthPage(
          tester,
          page(banner: SignInBanner.expired),
          locale: lang,
        );

        expect(find.byType(AppBanner), findsOneWidget);
        expect(
          find.textContaining(l10n.signInExpiredBannerBody, findRichText: true),
          findsOneWidget,
        );
        expect(textOf(tester, input(l10n.authEmailLabel)), isEmpty);
      });

      testWidgets('after "created but not signed in", the note and the '
          'email are there', (tester) async {
        await pumpAuthPage(
          tester,
          page(
            banner: SignInBanner.accountCreated,
            prefill: 'student+003@example.com',
          ),
          locale: lang,
        );

        expect(
          find.textContaining(
            l10n.signInAccountCreatedBanner,
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(
          textOf(tester, input(l10n.authEmailLabel)),
          'student+003@example.com',
        );
      });

      testWidgets('after "reset but not signed in", the note and the email '
          'are there (004 FR-019)', (tester) async {
        await pumpAuthPage(
          tester,
          page(
            banner: SignInBanner.passwordUpdated,
            prefill: 'student@example.com',
          ),
          locale: lang,
        );

        expect(
          find.descendant(
            of: find.byType(AppBanner),
            matching: find.textContaining(
              l10n.signInPasswordUpdatedBanner,
              findRichText: true,
            ),
          ),
          findsOneWidget,
        );
        expect(
          textOf(tester, input(l10n.authEmailLabel)),
          'student@example.com',
        );
      });

      testWidgets('the links open Forgot password, with the email typed so '
          'far, and Create account', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n.authEmailLabel), 'Student@Ex');

        await tester.tap(find.text(l10n.signInForgotPassword));
        // As typed: the reset flow trims and lower-cases it when it sends.
        expect(forgotEmail, 'Student@Ex');
        await tester.ensureVisible(find.text(l10n.signInCreateAccountLink));
        await tester.tap(find.text(l10n.signInCreateAccountLink));
        expect((forgots, creates), (1, 1));
      });

      testWidgets('PTS 3: labelled 48 × 48 controls, read top to bottom', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(isRoot: false), locale: lang);

        await expectAccessibleTargets(tester);
        final order = [
          find.bySemanticsLabel(l10n.actionBack),
          find.text(l10n.signInTitle),
          input(l10n.authEmailLabel),
          input(l10n.authPasswordLabel),
          find.text(l10n.signInForgotPassword),
          submitButton(l10n),
        ];
        for (var i = 1; i < order.length; i++) {
          expect(
            tester.getRect(order[i - 1]).top,
            lessThan(tester.getRect(order[i]).top),
            reason: 'item $i',
          );
        }
      });
    });
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('SignInPage, Google and Apple (${lang.languageCode})', () {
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
        String? returnTo,
        bool settle = true,
      }) async {
        social = stubSocialCubit(
          state: state,
          available: available,
          later: later,
        );
        await pumpAuthPage(
          tester,
          page(returnTo: returnTo),
          locale: lang,
          settle: settle,
        );
      }

      Finder textField(String label) => input(label);

      testWidgets('Apple above Google under the "or" line, both below Sign '
          'in, and the link to Create account at the bottom (A.5)', (
        tester,
      ) async {
        await pumpWith(tester, const SocialSignInState.idle());

        final apple = find.text(l10n.socialContinueWith('Apple'));
        final google = find.text(l10n.socialContinueWith('Google'));
        expect(apple, findsOneWidget);
        expect(google, findsOneWidget);
        final order = [
          submitButton(l10n),
          find.text(l10n.authOrDivider),
          apple,
          google,
          find.text(l10n.signInNewHere),
          find.text(l10n.authContinueAsGuest),
        ];
        for (var i = 1; i < order.length; i++) {
          await tester.ensureVisible(order[i]);
          expect(
            tester.getRect(order[i - 1]).top,
            lessThan(tester.getRect(order[i]).top),
            reason: 'item $i',
          );
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('a provider sign-in that is cancelled leaves the '
          'untouched form with no field error', (tester) async {
        final states = StreamController<SocialSignInState>();
        addTearDown(() => unawaited(states.close()));
        whenListen(
          social,
          states.stream,
          initialState: const SocialSignInState.idle(),
        );
        await pumpAuthPage(tester, page(), locale: lang);

        states.add(
          const SocialSignInState.inProgress(SocialProvider.google),
        );
        // The button spins, so the screen never settles while locked.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          tester.widget<TextField>(input(l10n.authEmailLabel)).enabled,
          isFalse,
        );
        states.add(const SocialSignInState.idle());
        await tester.pumpAndSettle();

        for (final message in [
          l10n.errorEmailEmpty,
          l10n.errorPasswordEmpty,
        ]) {
          expect(find.text(message), findsNothing, reason: message);
        }

        // A field that is focused and then left still says so.
        await tester.ensureVisible(input(l10n.authEmailLabel));
        await tester.tap(input(l10n.authEmailLabel));
        await tester.pumpAndSettle();
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        expect(find.text(l10n.errorEmailEmpty), findsOneWidget);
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

      testWidgets("a tap starts that provider with the guest's from", (
        tester,
      ) async {
        await pumpWith(
          tester,
          const SocialSignInState.idle(),
          returnTo: '/explore/programme/42/apply?university=7',
        );

        await tester.tap(find.text(l10n.socialContinueWith('Apple')));
        await tester.tap(find.text(l10n.socialContinueWith('Google')));

        verify(
          () => social.signIn(
            SocialProvider.apple,
            returnTo: '/explore/programme/42/apply?university=7',
          ),
        ).called(1);
        verify(
          () => social.signIn(
            SocialProvider.google,
            returnTo: '/explore/programme/42/apply?university=7',
          ),
        ).called(1);
      });

      testWidgets('A.16: the tapped button spins and everything else is '
          'disabled, with nothing to leave by', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.inProgress(SocialProvider.apple),
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(provider(tester, SocialProvider.apple).isLoading, isTrue);
        expect(provider(tester, SocialProvider.google).isLoading, isFalse);
        expect(provider(tester, SocialProvider.google).onPressed, isNull);
        expect(
          tester.widget<TextField>(textField(l10n.authEmailLabel)).enabled,
          isFalse,
        );
        expect(
          tester.widget<TextField>(textField(l10n.authPasswordLabel)).enabled,
          isFalse,
        );
        expect(
          tester.widget<AppButton>(submitButton(l10n)).onPressed,
          isNull,
        );
        expect(
          tester
              .widget<AppButton>(
                find.widgetWithText(AppButton, l10n.authContinueAsGuest),
              )
              .onPressed,
          isNull,
        );
        await tester.tap(find.text(l10n.signInForgotPassword));
        await tester.tap(
          find.text(l10n.signInCreateAccountLink),
          warnIfMissed: false,
        );
        expect((forgots, creates), (0, 0));
        expect(tester.takeException(), isNull);
      });

      testWidgets('while the password is being sent the provider buttons '
          'are disabled', (tester) async {
        final gate = Completer<Either<Failure, SignInOutcome>>();
        when(() => fake.signIn(any())).thenAnswer((_) => gate.future);
        await pumpWith(tester, const SocialSignInState.idle());
        await fill(tester, l10n);
        await tester.tap(submitButton(l10n));
        await tester.pump();

        expect(provider(tester, SocialProvider.apple).onPressed, isNull);
        expect(provider(tester, SocialProvider.google).onPressed, isNull);
        gate.complete(const Right(InvalidCredentials()));
        await tester.pumpAndSettle();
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
        testWidgets('A.21, $name: the error banner under the title, buttons '
            'enabled to try again', (tester) async {
          await pumpWith(tester, state);

          final banner = find.ancestor(
            of: find.text(text),
            matching: find.byType(AppBanner),
          );
          expect(banner, findsOneWidget);
          expect(
            tester.getRect(banner).top,
            greaterThan(tester.getRect(find.text(l10n.signInSubtitle)).top),
          );
          expect(
            tester.getRect(banner).bottom,
            lessThan(tester.getRect(input(l10n.authEmailLabel)).top),
          );
          expect(provider(tester, SocialProvider.google).onPressed, isNotNull);
          expect(find.byType(OfflineBanner), findsNothing);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('A.22: offline found before a tap disables the buttons '
          'under the offline bar', (tester) async {
        await pumpWith(tester, const SocialSignInState.disabled());

        expect(find.text(l10n.socialOffline), findsOneWidget);
        expect(provider(tester, SocialProvider.apple).onPressed, isNull);
        expect(provider(tester, SocialProvider.google).onPressed, isNull);
      });

      testWidgets('A.22: a request that could not be sent shows the bar and '
          'keeps the buttons enabled', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.error(
            SocialSignInError.offline,
            provider: SocialProvider.google,
          ),
        );

        expect(find.text(l10n.socialOffline), findsOneWidget);
        expect(find.text(l10n.socialFailed('Google')), findsNothing);
        expect(provider(tester, SocialProvider.google).onPressed, isNotNull);
      });

      testWidgets('a phone with no network disables the buttons before any '
          'tap, and coming back online frees a disabled cubit', (
        tester,
      ) async {
        final status = StreamController<ConnectivityState>();
        addTearDown(status.close);
        whenListen(
          connectivity,
          status.stream,
          initialState: const ConnectivityState(
            status: ConnectivityStatus.offline,
          ),
        );
        await pumpWith(tester, const SocialSignInState.disabled());
        expect(find.text(l10n.socialOffline), findsOneWidget);
        expect(provider(tester, SocialProvider.apple).onPressed, isNull);

        status.add(const ConnectivityState());
        await tester.pumpAndSettle();

        verify(() => social.reset()).called(1);
      });

      testWidgets('done reports the session to AuthBloc, which signs the '
          'student in', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.inProgress(SocialProvider.apple),
          later: [SocialSignInState.done(sampleSession)],
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(auth.state.isSignedIn, isTrue);
        // The screen stays locked while the router leaves it.
        expect(provider(tester, SocialProvider.google).onPressed, isNull);
      });

      testWidgets('a sign-in that needs more opens its screen, and the '
          'buttons are free again when the student is back', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.inProgress(SocialProvider.google),
          later: [
            const SocialSignInState.pending(SocialPendingStep.linkAccount),
          ],
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(pending, [SocialPendingStep.linkAccount]);
        verify(() => social.reset()).called(1);
      });

      testWidgets('PTS 1: no overflow at 360 × 640 × 1.3 in any state', (
        tester,
      ) async {
        for (final state in [
          const SocialSignInState.idle(),
          const SocialSignInState.disabled(),
          const SocialSignInState.error(
            SocialSignInError.otherAccountExists,
            provider: SocialProvider.google,
            otherMethod: SocialProvider.apple,
          ),
          const SocialSignInState.error(
            SocialSignInError.studentsOnly,
            provider: SocialProvider.apple,
          ),
        ]) {
          await pumpWith(tester, state);
          expect(tester.takeException(), isNull, reason: '$state');
          await tester.ensureVisible(find.text(l10n.authContinueAsGuest));
          await tester.pumpAndSettle();
          expectVisible(tester, find.text(l10n.authContinueAsGuest));
        }
      });

      testWidgets('PTS 3: labelled 48 × 48 controls with the buttons', (
        tester,
      ) async {
        await pumpWith(tester, const SocialSignInState.idle());
        await expectAccessibleTargets(tester);
      });
    });
  }

  testWidgets('switching the language keeps what was typed (FR-032)', (
    tester,
  ) async {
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
    tester.view
      ..physicalSize = authSmallPhone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // The app's wiring in small: MaterialApp follows LocaleCubit, and the
    // page stays mounted across the change.
    final home = page(localeCubit: realLocale);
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
    final en = AppLocalizationsEn();
    await tester.enterText(input(en.authEmailLabel), 'student@example.com');
    await tester.enterText(input(en.authPasswordLabel), 'Pa55word');

    await tester.tap(find.byType(AppLanguagePill));
    await tester.pumpAndSettle();

    final ar = AppLocalizationsAr();
    expect(find.text(ar.signInTitle), findsOneWidget);
    expect(textOf(tester, input(ar.authEmailLabel)), 'student@example.com');
    expect(textOf(tester, input(ar.authPasswordLabel)), 'Pa55word');
    expect(
      Directionality.of(tester.element(find.byType(SignInPage))),
      TextDirection.rtl,
    );
  });
}
