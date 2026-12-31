import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/step_counter_l10n.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/consent_line.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';
import '../../sign_up_test_setup.dart';
import 'auth_page_harness.dart';
import 'social_page_stub.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

const String _email = 'student+003@example.com';

void main() {
  late FakeSignUp fake;
  late AuthBloc auth;
  late MockLocaleCubit locale;
  late MockConnectivityCubit connectivity;
  late int backs;
  late List<AuthState> signIns;
  late List<Uri> opened;
  late Future<bool> Function() linkResult;
  late MockSocialSignInCubit social;
  late List<SocialPendingStep> pending;

  setUpAll(() => registerFallbackValue(AppLanguage.en));

  setUp(() {
    fake = FakeSignUp();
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
    backs = 0;
    signIns = [];
    opened = [];
    linkResult = () async => true;
    social = stubSocialCubit();
    pending = [];
  });

  /// Create account as its route builds it, over the fake use cases.
  ///
  /// The session bloc is made here, inside the test's fake-async zone:
  /// made in `setUp`, its state changes would reach the page's listener
  /// only on the real event loop, after the test has ended.
  Widget page({bool isRoot = true, int? step, String? returnTo}) {
    auth = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(auth.close);
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<LocaleCubit>.value(value: locale),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        BlocProvider<SocialSignInCubit>.value(value: social),
        BlocProvider<SignUpCubit>(
          create: (_) {
            final cubit = fake.cubit();
            unawaited(cubit.init());
            return cubit;
          },
        ),
      ],
      child: SignUpPage(
        isRoot: isRoot,
        onBack: () => backs++,
        // Records the session state Sign in would open with.
        onSignIn: () => signIns.add(auth.state),
        onContinueAsGuest: () {},
        openLink: (url) {
          opened.add(url);
          return linkResult();
        },
        onSocialPending: (step) async => pending.add(step),
        returnTo: returnTo,
        step: step,
      ),
    );
  }

  Finder field(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (w) => w is AppTextField || w is AppPasswordField || w is AppPhoneField,
    ),
  );
  Finder input(String label) =>
      find.descendant(of: field(label), matching: find.byType(TextField));
  Finder submitButton(AppLocalizations l10n) => find.ancestor(
    of: find.text(l10n.signUpButton),
    matching: find.byType(AppButton),
  );
  bool focused(WidgetTester tester, String label) =>
      tester.widget<TextField>(input(label)).focusNode?.hasFocus ?? false;
  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(input(label)).controller?.text ?? '';

  Future<void> fill(
    WidgetTester tester,
    AppLocalizations l10n, {
    String phone = '1000000000',
  }) async {
    await tester.enterText(input(l10n.signUpFirstNameLabel), ' Test ');
    await tester.enterText(input(l10n.signUpLastNameLabel), 'Student');
    await tester.enterText(input(l10n.authEmailLabel), ' $_email ');
    await tester.enterText(input(l10n.signUpPhoneLabel), phone);
    await tester.enterText(input(l10n.authPasswordLabel), ' Pa55 word ');
  }

  Future<void> submit(WidgetTester tester, AppLocalizations l10n) async {
    await tester.ensureVisible(submitButton(l10n));
    await tester.tap(submitButton(l10n));
    await tester.pumpAndSettle();
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('SignUpPage (${lang.languageCode})', () {
      testWidgets('PTS 1 and 4: no overflow at 360 × 640 × 1.3; with the '
          'keyboard up, "next" walks the fields and keeps each one and the '
          'button on screen', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        expect(tester.takeException(), isNull);

        setKeyboard(tester, open: true);
        await tester.tap(input(l10n.signUpFirstNameLabel));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // At this size the names and the email are too far above the
        // button to share the 340 left by the keyboard, so the field wins
        // (revealAboveKeyboard); the phone and the password fit with it.
        expectVisible(tester, input(l10n.signUpFirstNameLabel));

        // "Next" on the email skips the country code box.
        for (final (label, withButton) in [
          (l10n.signUpLastNameLabel, false),
          (l10n.authEmailLabel, false),
          (l10n.signUpPhoneLabel, true),
          (l10n.authPasswordLabel, true),
        ]) {
          await tester.testTextInput.receiveAction(TextInputAction.next);
          await tester.pumpAndSettle();
          expect(focused(tester, label), isTrue, reason: label);
          expect(tester.takeException(), isNull);
          expectVisible(tester, input(label), reason: label);
          if (withButton) {
            expectVisible(tester, submitButton(l10n), reason: 'with $label');
          }
        }

        // The password's checklist, partly met, fits with them too.
        await tester.enterText(input(l10n.authPasswordLabel), 'abc1');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final finder in [
          input(l10n.authPasswordLabel),
          find.byType(AppChecklist),
          submitButton(l10n),
        ]) {
          expectVisible(tester, finder, reason: '$finder');
        }
      });

      testWidgets('with room, every focused field shares the screen with '
          'the button', (tester) async {
        setKeyboard(tester, open: true);
        await tester.pumpApp(
          page(),
          locale: lang,
          textScale: authLargeTextScale,
        );

        await tester.tap(input(l10n.signUpFirstNameLabel));
        await tester.pumpAndSettle();
        for (final label in [
          l10n.signUpFirstNameLabel,
          l10n.signUpLastNameLabel,
          l10n.authEmailLabel,
          l10n.signUpPhoneLabel,
          l10n.authPasswordLabel,
        ]) {
          expect(focused(tester, label), isTrue, reason: label);
          expectVisible(tester, input(label), reason: label);
          expectVisible(tester, submitButton(l10n), reason: 'with $label');
          await tester.testTextInput.receiveAction(TextInputAction.next);
          await tester.pumpAndSettle();
        }
      });

      testWidgets('PTS 4: "done" on the password submits, and success '
          'reports the new account', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        final sent =
            verify(() => fake.createAccount(captureAny())).captured.single
                as CreateAccountParams;
        expect(
          (sent.firstName, sent.lastName, sent.email, sent.phoneE164),
          ('Test', 'Student', _email, '+201000000000'),
        );
        expect(sent.password, ' Pa55 word ');
        expect(
          auth.state,
          const AuthState.authenticated(
            student: sampleStudent,
            isNewAccount: true,
          ),
        );
      });

      testWidgets('a message shows once its field is left, not while '
          'typing (FR-008)', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.enterText(input(l10n.authEmailLabel), 'not-an-email');
        await tester.pump();
        expect(find.text(l10n.errorEmailInvalid), findsNothing);

        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        expect(find.text(l10n.errorEmailInvalid), findsOneWidget);
        // The fields never visited stay quiet.
        expect(find.text(l10n.errorNameEmpty), findsNothing);
      });

      testWidgets('an empty submit shows every message, sends nothing and '
          'focuses the first name', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await submit(tester, l10n);

        expect(find.text(l10n.errorNameEmpty), findsNWidgets(2));
        expect(find.text(l10n.errorEmailEmpty), findsOneWidget);
        expect(find.text(l10n.errorPhoneEmpty), findsOneWidget);
        expect(find.text(l10n.errorPasswordTooShort), findsOneWidget);
        expect(focused(tester, l10n.signUpFirstNameLabel), isTrue);
        verifyNever(() => fake.createAccount(any()));
      });

      testWidgets("the password's checklist shows once it is entered and "
          'ticks each rule as it is met', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        expect(find.byType(AppChecklist), findsNothing);

        await tester.tap(input(l10n.authPasswordLabel));
        await tester.pumpAndSettle();
        expect(find.byType(AppChecklist), findsOneWidget);
        bool met(String label) => tester
            .widget<AppChecklist>(find.byType(AppChecklist))
            .items
            .firstWhere((item) => item.label == label)
            .met;
        final rules = [
          l10n.passwordRuleLength,
          l10n.passwordRuleUpperCase,
          l10n.passwordRuleLowerCase,
          l10n.passwordRuleDigit,
          l10n.passwordRuleSymbol,
        ];
        expect([for (final rule in rules) met(rule)], everyElement(isFalse));

        await tester.enterText(input(l10n.authPasswordLabel), 'abc1');
        await tester.pump();
        expect(
          [for (final rule in rules) met(rule)],
          [
            false,
            false,
            true,
            true,
            false,
          ],
        );

        await tester.enterText(input(l10n.authPasswordLabel), 'Abc1_x');
        await tester.pump();
        expect([for (final rule in rules) met(rule)], everyElement(isTrue));

        // Leaving the field keeps it: the password has text.
        await tester.tap(input(l10n.authEmailLabel));
        await tester.pumpAndSettle();
        expect(find.byType(AppChecklist), findsOneWidget);
      });

      testWidgets('a password missing a rule says so on submit and sends '
          'nothing', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);
        await tester.enterText(input(l10n.authPasswordLabel), 'abcdef_1');

        await submit(tester, l10n);

        expect(find.text(l10n.errorPasswordWeak), findsOneWidget);
        expect(focused(tester, l10n.authPasswordLabel), isTrue);
        expect(find.byType(AppChecklist), findsOneWidget);
        verifyNever(() => fake.createAccount(any()));
      });

      testWidgets("the server's password reply marks the password", (
        tester,
      ) async {
        when(() => fake.createAccount(any())).thenAnswer(
          (_) async => const Left(
            Failure.validation(
              fieldErrors: {
                'Password': ['Passwords must have at least one digit.'],
              },
            ),
          ),
        );
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await submit(tester, l10n);

        expect(find.text(l10n.errorFieldRejected), findsOneWidget);
        expect(find.textContaining('Passwords must'), findsNothing);
        expect(focused(tester, l10n.authPasswordLabel), isTrue);
      });

      testWidgets('a failed submit focuses the first invalid field', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n, phone: '12');

        await submit(tester, l10n);

        expect(find.text(l10n.errorPhoneInvalid), findsOneWidget);
        expect(focused(tester, l10n.signUpPhoneLabel), isTrue);
        verifyNever(() => fake.createAccount(any()));
      });

      testWidgets('the code is +20 by default, isolated LTR, and the sheet '
          'changes it', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        final code = find.descendant(
          of: find.byType(AppPhoneField),
          matching: find.textContaining('+20'),
        );
        expect(code, findsOneWidget);
        expect(tester.widget<Text>(code).data, ltr('+20'));

        // The box's label is followed by the code it shows.
        await tester.tap(
          find.bySemanticsLabel(
            RegExp('^${RegExp.escape(l10n.selectCountryCodeLabel)}'),
          ),
        );
        await tester.pumpAndSettle();
        final sheet = find.byType(AppCountryCodeSheet<String>);
        expect(sheet, findsOneWidget);
        final jordan = lang.languageCode == 'ar' ? 'الأردن' : 'Jordan';
        await tester.tap(find.text(jordan));
        await tester.pumpAndSettle();

        expect(sheet, findsNothing);
        expect(
          find.descendant(
            of: find.byType(AppPhoneField),
            matching: find.textContaining('+962'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('email taken: the message under the email, focus there, '
          'and its link opens Sign in', (tester) async {
        when(
          () => fake.createAccount(any()),
        ).thenAnswer((_) async => const Right(EmailAlreadyUsed()));
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await submit(tester, l10n);

        expect(find.text(l10n.signUpEmailTaken), findsOneWidget);
        expect(focused(tester, l10n.authEmailLabel), isTrue);
        await tester.ensureVisible(find.text(l10n.signUpEmailTakenAction));
        await tester.tap(find.text(l10n.signUpEmailTakenAction));
        expect(signIns, hasLength(1));

        // Editing the email clears the message.
        await tester.enterText(input(l10n.authEmailLabel), 'new@example.com');
        await tester.pump();
        expect(find.text(l10n.signUpEmailTaken), findsNothing);
      });

      testWidgets('a field the server rejected says so and takes the focus', (
        tester,
      ) async {
        when(() => fake.createAccount(any())).thenAnswer(
          (_) async => const Left(
            Failure.validation(
              fieldErrors: {
                'PhoneNumber': ['raw server text'],
              },
            ),
          ),
        );
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await submit(tester, l10n);

        expect(find.text(l10n.errorFieldRejected), findsOneWidget);
        expect(find.text('raw server text'), findsNothing);
        expect(focused(tester, l10n.signUpPhoneLabel), isTrue);
      });

      testWidgets('created but not signed in: Sign in opens once the '
          'session holds the email', (tester) async {
        when(
          () => fake.createAccount(any()),
        ).thenAnswer((_) async => const Right(CreatedButSignInFailed(_email)));
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await submit(tester, l10n);

        expect(signIns, const [
          AuthState.unauthenticated(
            reason: UnauthReason.accountCreated,
            prefillEmail: _email,
          ),
        ]);
      });

      testWidgets('the consent links open the Terms and the Privacy '
          'Policy', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.ensureVisible(find.text(l10n.signUpConsentPrivacy));
        await tester.tap(find.text(l10n.signUpConsentTerms));
        await tester.tap(find.text(l10n.signUpConsentPrivacy));
        await tester.pumpAndSettle();

        expect(opened, [AppLinks.terms, AppLinks.privacyPolicy]);
        expect(find.text(l10n.linkOpenFailed), findsNothing);
      });

      final failures = <(String, Future<bool> Function())>[
        ('says no', () async => false),
        ('throws', () async => throw Exception('no browser')),
      ];
      for (final (name, result) in failures) {
        testWidgets('a link that $name shows the message and keeps the '
            'values', (tester) async {
          linkResult = result;
          await pumpAuthPage(tester, page(), locale: lang);
          await fill(tester, l10n);

          await tester.ensureVisible(find.text(l10n.signUpConsentTerms));
          await tester.tap(find.text(l10n.signUpConsentTerms));
          await tester.pumpAndSettle();

          expect(find.text(l10n.linkOpenFailed), findsOneWidget);
          expect(tester.takeException(), isNull);
          expect(textOf(tester, l10n.authEmailLabel), ' $_email ');
          expect(textOf(tester, l10n.authPasswordLabel), ' Pa55 word ');
        });
      }

      testWidgets('"3 / 3" shows only with the step, after How it works', (
        tester,
      ) async {
        await pumpAuthPage(
          tester,
          page(isRoot: false, step: SignUpPage.onboardingSteps),
          locale: lang,
        );
        expect(find.text(l10n.stepCounterLtr(3, 3)), findsOneWidget);
        expect(find.byType(AppLanguagePill), findsNothing);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        expect(backs, 1);
      });

      testWidgets('pushed without the step: back and no count', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(isRoot: false), locale: lang);
        expect(find.bySemanticsLabel(l10n.actionBack), findsOneWidget);
        expect(find.text(l10n.stepCounterLtr(3, 3)), findsNothing);
      });

      testWidgets('root: the language pill, no back, and it switches the '
          'language', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        expect(find.bySemanticsLabel(l10n.actionBack), findsNothing);
        await tester.tap(find.byType(AppLanguagePill));
        // The mocked LocaleCubit is always English, so it asks for Arabic.
        verify(() => locale.setLanguage(AppLanguage.ar)).called(1);
      });

      testWidgets('PTS 2: loading shows the spinner; a second tap, back and '
          'Sign in do nothing', (tester) async {
        final reply = Completer<Either<Failure, CreateAccountOutcome>>();
        when(() => fake.createAccount(any())).thenAnswer((_) => reply.future);
        await pumpAuthPage(tester, page(isRoot: false), locale: lang);
        await fill(tester, l10n);

        await tester.ensureVisible(submitButton(l10n));
        await tester.tap(submitButton(l10n));
        await tester.pump();
        final button = tester.widget<AppButton>(
          find.byWidgetPredicate((w) => w is AppButton && w.isLoading),
        );
        await tester.tap(find.byWidget(button), warnIfMissed: false);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.ensureVisible(find.text(l10n.signUpSignInLink));
        await tester.tap(find.text(l10n.signUpSignInLink));
        await tester.pump();
        verify(() => fake.createAccount(any())).called(1);
        expect((backs, signIns.length), (0, 0));

        reply.complete(const Left(Failure.timeout()));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(l10n.signUpSignInLink));
        await tester.tap(find.text(l10n.signUpSignInLink));
        expect(signIns, hasLength(1));
      });

      testWidgets('PTS 2: an error keeps the values and shows one message', (
        tester,
      ) async {
        when(
          () => fake.createAccount(any()),
        ).thenAnswer((_) async => const Left(Failure.timeout()));
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await submit(tester, l10n);

        expect(find.text(l10n.errorTimeout), findsOneWidget);
        expect(textOf(tester, l10n.signUpFirstNameLabel), ' Test ');
        expect(textOf(tester, l10n.signUpPhoneLabel), '1000000000');
        expect(textOf(tester, l10n.authPasswordLabel), ' Pa55 word ');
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

        await submit(tester, l10n);

        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(find.text(l10n.errorNetwork), findsOneWidget);
        verifyNever(() => fake.createAccount(any()));
        expect(textOf(tester, l10n.authEmailLabel), ' $_email ');
      });

      testWidgets('PTS 3: labelled 48 × 48 controls, read top to bottom', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(isRoot: false), locale: lang);

        await expectAccessibleTargets(tester);
        final order = [
          find.bySemanticsLabel(l10n.actionBack),
          find.text(l10n.signUpTitle),
          input(l10n.signUpFirstNameLabel),
          input(l10n.authEmailLabel),
          input(l10n.signUpPhoneLabel),
          input(l10n.authPasswordLabel),
          submitButton(l10n),
          find.text(l10n.signUpConsentTerms),
          find.text(l10n.signUpSignInLink),
        ];
        for (var i = 1; i < order.length; i++) {
          expect(
            tester.getRect(order[i - 1]).top,
            lessThan(tester.getRect(order[i]).top),
            reason: 'item $i',
          );
        }
        // First and last name share a row, and the first one leads.
        final first = tester.getRect(input(l10n.signUpFirstNameLabel));
        final last = tester.getRect(input(l10n.signUpLastNameLabel));
        expect(first.top, last.top);
        final rtl = lang.languageCode == 'ar';
        expect(rtl ? first.left > last.left : first.left < last.left, isTrue);
      });
    });
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('SignUpPage, Google and Apple (${lang.languageCode})', () {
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

      testWidgets('"Sign up with" Apple above Google, under the "or" line '
          'and the button, above the consent line (A.3)', (tester) async {
        await pumpWith(tester, const SocialSignInState.idle());

        final order = [
          submitButton(l10n),
          find.text(l10n.authOrDivider),
          find.text(l10n.socialSignUpWith('Apple')),
          find.text(l10n.socialSignUpWith('Google')),
          find.byType(ConsentLine),
          find.text(l10n.signUpHaveAccount),
          find.text(l10n.signUpNotReady),
        ];
        for (var i = 1; i < order.length; i++) {
          await tester.ensureVisible(order[i]);
          expect(
            tester.getRect(order[i - 1]).top,
            lessThan(tester.getRect(order[i]).top),
            reason: 'item $i',
          );
        }
        expect(find.text(l10n.socialContinueWith('Apple')), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Android offers Google alone', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.idle(),
          available: const [SocialProvider.google],
        );

        expect(find.text(l10n.socialSignUpWith('Google')), findsOneWidget);
        expect(find.text(l10n.socialSignUpWith('Apple')), findsNothing);
      });

      testWidgets("a tap starts the provider with the guest's from", (
        tester,
      ) async {
        await pumpWith(
          tester,
          const SocialSignInState.idle(),
          returnTo: '/explore/programme/42/apply?university=7',
        );
        await tester.ensureVisible(find.text(l10n.socialSignUpWith('Google')));

        await tester.tap(find.text(l10n.socialSignUpWith('Google')));

        verify(
          () => social.signIn(
            SocialProvider.google,
            returnTo: '/explore/programme/42/apply?university=7',
          ),
        ).called(1);
      });

      testWidgets('A.16: the tapped button spins; the fields, the button '
          'and the links are disabled', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.inProgress(SocialProvider.google),
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(provider(tester, SocialProvider.google).isLoading, isTrue);
        expect(provider(tester, SocialProvider.apple).onPressed, isNull);
        for (final label in [
          l10n.signUpFirstNameLabel,
          l10n.signUpLastNameLabel,
          l10n.authEmailLabel,
          l10n.signUpPhoneLabel,
          l10n.authPasswordLabel,
        ]) {
          expect(
            tester.widget<TextField>(input(label)).enabled,
            isFalse,
            reason: label,
          );
        }
        expect(tester.widget<AppButton>(submitButton(l10n)).onPressed, isNull);
        await tester.ensureVisible(find.text(l10n.signUpSignInLink));
        await tester.tap(find.text(l10n.signUpSignInLink));
        await tester.tap(
          find.widgetWithText(AppButton, l10n.authContinueAsGuest),
        );
        expect(signIns, isEmpty);
        expect(tester.takeException(), isNull);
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
        testWidgets('A.21, $name: the error banner under the title', (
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
            lessThan(tester.getRect(input(l10n.signUpFirstNameLabel)).top),
          );
          expect(provider(tester, SocialProvider.google).onPressed, isNotNull);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('A.22: offline found before a tap shows the sign-in '
          'offline bar and disables the buttons', (tester) async {
        await pumpWith(tester, const SocialSignInState.disabled());

        expect(find.text(l10n.socialOffline), findsOneWidget);
        expect(find.byType(OfflineBanner), findsNothing);
        expect(provider(tester, SocialProvider.apple).onPressed, isNull);
      });

      testWidgets('a phone with no network keeps the shared offline bar and '
          'disables the buttons', (tester) async {
        whenListen(
          connectivity,
          const Stream<ConnectivityState>.empty(),
          initialState: const ConnectivityState(
            status: ConnectivityStatus.offline,
          ),
        );
        await pumpWith(tester, const SocialSignInState.idle());

        expect(find.text(l10n.offlineBanner), findsOneWidget);
        expect(find.text(l10n.socialOffline), findsNothing);
        expect(provider(tester, SocialProvider.apple).onPressed, isNull);
        expect(provider(tester, SocialProvider.google).onPressed, isNull);
      });

      testWidgets('done signs the student in as a plain sign-in, not as a '
          'new account', (tester) async {
        await pumpWith(
          tester,
          const SocialSignInState.inProgress(SocialProvider.apple),
          later: [SocialSignInState.done(sampleSession)],
          settle: false,
        );
        await tester.pump(const Duration(milliseconds: 300));

        final state = auth.state;
        expect(state.isSignedIn, isTrue);
        expect(state is Authenticated && !state.isNewAccount, isTrue);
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
          l10n.errorNameEmpty,
          l10n.errorEmailEmpty,
          l10n.errorPhoneEmpty,
          l10n.errorPasswordTooShort,
        ]) {
          expect(find.text(message), findsNothing, reason: message);
        }

        // A field that is focused and then left still says so.
        await tester.ensureVisible(input(l10n.signUpFirstNameLabel));
        await tester.tap(input(l10n.signUpFirstNameLabel));
        await tester.pumpAndSettle();
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        expect(find.text(l10n.errorNameEmpty), findsOneWidget);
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
        ]) {
          await pumpWith(tester, state);
          expect(tester.takeException(), isNull, reason: '$state');
          await tester.ensureVisible(
            find.widgetWithText(AppButton, l10n.authContinueAsGuest),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$state');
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
}
