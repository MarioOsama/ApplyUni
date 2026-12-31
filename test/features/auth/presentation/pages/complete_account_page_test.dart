import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/complete_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/complete_account_page.dart';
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
import '../../complete_account_test_setup.dart';
import 'auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

void main() {
  late FakeCompleteAccount fake;
  late AuthBloc auth;
  late MockConnectivityCubit connectivity;
  late int closes;
  late int links;
  late int linkExistings;
  late List<Uri> opened;

  setUp(() {
    fake = FakeCompleteAccount();
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    closes = 0;
    links = 0;
    linkExistings = 0;
    opened = [];
  });

  /// Complete your account as its route builds it, over the fake use cases.
  ///
  /// The session bloc is made here, inside the test's fake-async zone.
  Widget page() {
    auth = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(auth.close);
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        BlocProvider<CompleteAccountCubit>(
          create: (_) {
            final cubit = fake.cubit();
            unawaited(cubit.init());
            return cubit;
          },
        ),
      ],
      child: CompleteAccountPage(
        onClose: () => closes++,
        onLink: () => links++,
        onLinkExisting: () => linkExistings++,
        openLink: (url) async {
          opened.add(url);
          return true;
        },
      ),
    );
  }

  Finder field(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (w) => w is AppTextField || w is AppPhoneField,
    ),
  );
  Finder input(String label) =>
      find.descendant(of: field(label), matching: find.byType(TextField));
  Finder continueButton(AppLocalizations l10n) => find.ancestor(
    of: find.text(l10n.completeAccountContinue),
    matching: find.byType(AppButton),
  );
  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(input(label)).controller?.text ?? '';

  Future<void> tapContinue(WidgetTester tester, AppLocalizations l10n) async {
    await tester.ensureVisible(continueButton(l10n));
    await tester.tap(continueButton(l10n));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('CompleteAccountPage (${lang.languageCode})', () {
      testWidgets('A.17: the Google pill, prefilled names, the locked '
          'email with its note, an empty phone on +20, Continue, the '
          'consent and the two links, with no overflow at 360 × 640 × '
          '1.3', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        expect(tester.takeException(), isNull);
        expect(
          find.text(l10n.completeAccountSignedInWith('Google')),
          findsOneWidget,
        );
        expect(find.text(l10n.completeAccountTitle), findsOneWidget);
        expect(find.text(l10n.completeAccountBody), findsOneWidget);
        expect(textOf(tester, l10n.signUpFirstNameLabel), 'Layla');
        expect(textOf(tester, l10n.signUpLastNameLabel), 'Al-Sayed');
        expect(textOf(tester, l10n.authEmailLabel), 'layla.alsayed@gmail.com');
        expect(
          tester.widget<AppTextField>(field(l10n.authEmailLabel)).locked,
          isTrue,
        );
        expect(
          find.text(l10n.completeAccountEmailNote('Google')),
          findsOneWidget,
        );
        expect(textOf(tester, l10n.signUpPhoneLabel), isEmpty);
        expect(find.textContaining('+20'), findsOneWidget);
        expect(continueButton(l10n), findsOneWidget);
        expect(find.byType(ConsentLine), findsOneWidget);
        expect(find.text(l10n.completeAccountNotYou), findsOneWidget);
        expect(find.text(l10n.completeAccountUseAnother), findsOneWidget);
        expect(find.text(l10n.completeAccountHaveAccount), findsOneWidget);
        expect(find.text(l10n.completeAccountLinkInstead), findsOneWidget);
      });

      testWidgets('A.18: Apple with no name and a relay email: empty '
          'required names, the email locked as it is with the relay '
          'note', (tester) async {
        fake.session.set(
          pendingNeedsAccount(
            provider: SocialProvider.apple,
            hints: const ProviderHints(
              email: 'x7k2q9mt4p@privaterelay.appleid.com',
            ),
          ),
        );
        await pumpAuthPage(tester, page(), locale: lang);

        expect(tester.takeException(), isNull);
        expect(
          find.text(l10n.completeAccountSignedInWith('Apple')),
          findsOneWidget,
        );
        expect(textOf(tester, l10n.signUpFirstNameLabel), isEmpty);
        expect(
          textOf(tester, l10n.authEmailLabel),
          'x7k2q9mt4p@privaterelay.appleid.com',
        );
        expect(find.text(l10n.completeAccountRelayNote), findsOneWidget);
        expect(find.text(l10n.completeAccountEmailNote('Apple')), findsNothing);

        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');
        await tapContinue(tester, l10n);

        expect(find.text(l10n.errorNameEmpty), findsNWidgets(2));
        verifyNever(() => fake.complete(any()));
        expect(
          tester
              .widget<TextField>(input(l10n.signUpFirstNameLabel))
              .focusNode
              ?.hasFocus,
          isTrue,
        );
      });

      testWidgets('long values: a 60-character name and a 64-character '
          'relay email do not overflow', (tester) async {
        final longName = List.filled(30, 'عبد').join(' ').substring(0, 60);
        fake.session.set(
          pendingNeedsAccount(
            provider: SocialProvider.apple,
            hints: ProviderHints(
              firstName: longName,
              lastName: longName,
              email: '${'a' * 64}@privaterelay.appleid.com',
            ),
          ),
        );
        await pumpAuthPage(tester, page(), locale: lang);

        expect(tester.takeException(), isNull);
      });

      testWidgets('no email from the provider: an editable required '
          'email field (FR-017)', (tester) async {
        fake.session.set(
          pendingNeedsAccount(
            hints: const ProviderHints(firstName: 'Layla', lastName: 'S'),
          ),
        );
        await pumpAuthPage(tester, page(), locale: lang);

        expect(
          tester.widget<AppTextField>(field(l10n.authEmailLabel)).locked,
          isFalse,
        );
        expect(
          find.text(l10n.completeAccountEmailNote('Google')),
          findsNothing,
        );

        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');
        await tapContinue(tester, l10n);

        expect(find.text(l10n.errorEmailEmpty), findsOneWidget);
        verifyNever(() => fake.complete(any()));

        await tester.enterText(input(l10n.authEmailLabel), 'Layla@Example.com');
        await tapContinue(tester, l10n);

        final params =
            verify(() => fake.complete(captureAny())).captured.single
                as CompleteSocialAccountParams;
        expect(params.email, 'layla@example.com');
      });

      testWidgets('an invalid phone shows the message and sends nothing; '
          'a valid one creates the account and reports it as new', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.enterText(input(l10n.signUpPhoneLabel), '12');
        await tapContinue(tester, l10n);

        expect(find.text(l10n.errorPhoneInvalid), findsOneWidget);
        verifyNever(() => fake.complete(any()));

        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');
        await tapContinue(tester, l10n);

        verify(() => fake.complete(any())).called(1);
        expect(
          auth.state,
          const AuthState.authenticated(
            student: sampleStudent,
            isNewAccount: true,
          ),
        );
      });

      testWidgets('while the account is created Continue shows its '
          'spinner, the fields are off and back is ignored', (tester) async {
        final gate = Completer<Either<Failure, CompleteAccountOutcome>>();
        when(() => fake.complete(any())).thenAnswer((_) => gate.future);
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');

        await tester.ensureVisible(continueButton(l10n));
        await tester.tap(continueButton(l10n));
        await tester.pump();

        expect(
          tester.widget<AppButton>(continueButton(l10n)).isLoading,
          isTrue,
        );
        expect(
          tester.widget<AppTextField>(field(l10n.signUpFirstNameLabel)).enabled,
          isFalse,
        );
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.pump();
        expect(closes, 0);
        verify(() => fake.complete(any())).called(1);

        gate.complete(Right(AccountCompleted(sampleSession)));
        await tester.pumpAndSettle();
        expect(auth.state, isA<Authenticated>());
      });

      testWidgets('phone taken: the number\'s field says so with "Link it '
          'instead", the rest is kept, and the link opens Link your '
          'existing account', (tester) async {
        fake.completeWith(const CompletePhoneTaken());
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');

        await tapContinue(tester, l10n);

        expect(find.text(l10n.completeAccountPhoneTaken), findsOneWidget);
        expect(textOf(tester, l10n.signUpFirstNameLabel), 'Layla');
        expect(textOf(tester, l10n.signUpPhoneLabel), '1001234567');
        // The under-the-field link and the footer's both say it.
        expect(find.text(l10n.completeAccountLinkInstead), findsNWidgets(2));

        await tester.tap(find.text(l10n.completeAccountLinkInstead).first);
        await tester.pumpAndSettle();

        expect(linkExistings, 1);
        expect(links, 0);
        expect(
          fake.session.peek()!.outcome,
          const PendingNeedsLink('layla.alsayed@gmail.com'),
        );
      });

      testWidgets('the footer\'s "Link it instead" opens Link your '
          'existing account without a failed attempt', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tapText(tester, l10n.completeAccountLinkInstead);

        expect(linkExistings, 1);
        verifyNever(() => fake.complete(any()));
      });

      testWidgets('email taken: opens Link account', (tester) async {
        fake.completeWith(const CompleteEmailTaken());
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');

        await tapContinue(tester, l10n);

        expect(links, 1);
        expect(linkExistings, 0);
        expect(auth.state, isA<Unauthenticated>());
      });

      testWidgets('a general failure shows its message above the button '
          'and keeps the form', (tester) async {
        fake.completeFails(const Failure.server(statusCode: 500));
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');

        await tapContinue(tester, l10n);

        expect(find.text(l10n.errorServer), findsOneWidget);
        expect(textOf(tester, l10n.signUpPhoneLabel), '1001234567');
        expect(continueButton(l10n), findsOneWidget);
      });

      testWidgets('expired token: the message, the fields kept and the '
          "provider's own button, which asks again and then sends the "
          'form', (tester) async {
        fake.completeWith(const CompleteRefused());
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');
        await tapContinue(tester, l10n);

        expect(find.text(l10n.socialExpired('Google')), findsOneWidget);
        expect(continueButton(l10n), findsNothing);
        expect(find.text(l10n.socialContinueWith('Google')), findsOneWidget);
        expect(textOf(tester, l10n.signUpPhoneLabel), '1001234567');

        fake.completeWith(AccountCompleted(sampleSession));
        when(() => fake.signIn(any())).thenAnswer((_) async {
          fake.session.set(pendingNeedsAccount());
          return const ProviderNeedsAccount();
        });
        await tapText(tester, l10n.socialContinueWith('Google'));

        verify(() => fake.complete(any())).called(2);
        expect(auth.state, isA<Authenticated>());
      });

      testWidgets('a cancelled "Use another account" leaves the untouched '
          'phone with no error', (tester) async {
        final chooser = Completer<ProviderSignInResult>();
        when(() => fake.signIn(any())).thenAnswer((_) => chooser.future);
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.ensureVisible(find.text(l10n.completeAccountUseAnother));
        await tester.tap(find.text(l10n.completeAccountUseAnother));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          tester.widget<TextField>(input(l10n.signUpPhoneLabel)).enabled,
          isFalse,
        );
        chooser.complete(const ProviderCancelled());
        await tester.pumpAndSettle();

        expect(find.text(l10n.errorPhoneEmpty), findsNothing);

        // A field that is focused and then left still says so.
        await tester.ensureVisible(input(l10n.signUpPhoneLabel));
        await tester.tap(input(l10n.signUpPhoneLabel));
        await tester.pumpAndSettle();
        await tester.ensureVisible(input(l10n.signUpFirstNameLabel));
        await tester.tap(input(l10n.signUpFirstNameLabel));
        await tester.pumpAndSettle();
        expect(find.text(l10n.errorPhoneEmpty), findsOneWidget);
      });

      testWidgets('"Use another account" opens the provider\'s chooser '
          'and fills the form from the new account', (tester) async {
        when(() => fake.signIn(any())).thenAnswer((_) async {
          fake.session.set(
            pendingNeedsAccount(
              hints: const ProviderHints(
                firstName: 'Omar',
                lastName: 'Hassan',
                email: 'omar@gmail.com',
              ),
            ),
          );
          return const ProviderNeedsAccount();
        });
        await pumpAuthPage(tester, page(), locale: lang);

        await tapText(tester, l10n.completeAccountUseAnother);

        expect(textOf(tester, l10n.signUpFirstNameLabel), 'Omar');
        expect(textOf(tester, l10n.authEmailLabel), 'omar@gmail.com');
        final params =
            verify(() => fake.signIn(captureAny())).captured.single
                as SocialSignInParams;
        expect(params.chooseAnother, isTrue);
      });

      testWidgets('a failure of the provider shows its message and keeps '
          'the form', (tester) async {
        when(() => fake.signIn(any())).thenAnswer(
          (_) async => const ProviderFailed(SocialSignInFailure.unavailable),
        );
        await pumpAuthPage(tester, page(), locale: lang);

        await tapText(tester, l10n.completeAccountUseAnother);

        expect(find.text(l10n.socialFailed('Google')), findsOneWidget);
        expect(textOf(tester, l10n.signUpFirstNameLabel), 'Layla');
      });

      testWidgets('back signs out of the provider, drops the pending '
          'sign-in and closes', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.pumpAndSettle();

        expect(closes, 1);
        expect(fake.session.peek(), isNull);
        expect(fake.service.signOutCalls, 1);
      });

      testWidgets('the system back does the same when the page is pushed', (
        tester,
      ) async {
        final complete = page();
        await tester.pumpApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => complete),
              ),
              child: const Text('open'),
            ),
          ),
          locale: lang,
          size: authSmallPhone,
          textScale: authLargeTextScale,
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(closes, 1);
        expect(fake.session.peek(), isNull);
        expect(fake.service.signOutCalls, 1);
      });

      testWidgets('offline: the bar shows, Continue and the provider links '
          'are off and nothing is sent', (tester) async {
        whenListen(
          connectivity,
          const Stream<ConnectivityState>.empty(),
          initialState: const ConnectivityState(
            status: ConnectivityStatus.offline,
          ),
        );
        await pumpAuthPage(tester, page(), locale: lang);

        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(find.text(l10n.offlineBanner), findsOneWidget);
        expect(
          tester.widget<AppButton>(continueButton(l10n)).onPressed,
          isNull,
        );

        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');
        await tester.ensureVisible(find.text(l10n.completeAccountUseAnother));
        await tester.tap(find.text(l10n.completeAccountUseAnother));
        await tester.pump();

        verifyNever(() => fake.complete(any()));
        verifyNever(() => fake.signIn(any()));
      });

      testWidgets('Terms and Privacy open the pages', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tapText(tester, l10n.signUpConsentTerms);
        await tapText(tester, l10n.signUpConsentPrivacy);

        expect(opened, [AppLinks.terms, AppLinks.privacyPolicy]);
      });

      testWidgets('PTS 3: every control is labelled and at least '
          '${AppSizes.minTapTarget} tall', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await expectAccessibleTargets(tester);
      });

      testWidgets('the pill and the locked email have screen reader '
          'labels', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpAuthPage(tester, page(), locale: lang);

        expect(
          find.bySemanticsLabel(l10n.completeAccountSignedInWith('Google')),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(RegExp(l10n.authEmailLabel)),
          findsWidgets,
        );
        handle.dispose();
      });
    });
  }
}
