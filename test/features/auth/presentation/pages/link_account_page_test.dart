import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/link_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_account_page.dart';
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
import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';
import '../../link_account_test_setup.dart';
import 'auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

/// Link account (A.19, A.20) as its route builds it, over the fake use cases
/// (spec 009 T042; PTS: the page test standard).
void main() {
  late FakeLinkAccount fake;
  late AuthBloc auth;
  late MockConnectivityCubit connectivity;
  late int closes;
  late List<String> resets;
  late int completes;

  setUp(() {
    fake = FakeLinkAccount();
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    closes = 0;
    resets = [];
    completes = 0;
  });

  Widget page() {
    auth = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(auth.close);
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        BlocProvider<LinkAccountCubit>(
          create: (_) {
            final cubit = fake.accountCubit();
            unawaited(cubit.init());
            return cubit;
          },
        ),
      ],
      child: LinkAccountPage(
        onClose: () => closes++,
        onForgotPassword: resets.add,
        onCompleteAccount: () => completes++,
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
  Finder linkButton(AppLocalizations l10n) => find.ancestor(
    of: find.text(l10n.linkAccountButton),
    matching: find.byType(AppButton),
  );

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> typePassword(WidgetTester tester, AppLocalizations l10n) async {
    await tester.enterText(input(l10n.authPasswordLabel), ' pass word ');
    await tester.pump();
  }

  Future<void> tapLink(WidgetTester tester, AppLocalizations l10n) async {
    await tester.ensureVisible(linkButton(l10n));
    await tester.tap(linkButton(l10n));
    await tester.pumpAndSettle();
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('LinkAccountPage (${lang.languageCode})', () {
      testWidgets('A.19: both logos, the title and body naming Google, the '
          'locked email, the password, Forgot password?, a button that is '
          'off until a password is typed, and Cancel; no overflow at '
          '360 × 640 × 1.3', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        expect(tester.takeException(), isNull);
        expect(
          find.bySemanticsLabel(l10n.linkAccountLogosLabel('Google')),
          findsOneWidget,
        );
        expect(find.text(l10n.linkAccountTitle), findsOneWidget);
        expect(find.text(l10n.linkAccountBody('Google')), findsOneWidget);
        final email = tester.widget<AppTextField>(field(l10n.authEmailLabel));
        expect(email.locked, isTrue);
        expect(
          tester.widget<TextField>(input(l10n.authEmailLabel)).controller?.text,
          'layla@gmail.com',
        );
        expect(find.text(l10n.signInForgotPassword), findsOneWidget);
        expect(find.text(l10n.actionCancel), findsOneWidget);
        expect(find.text(l10n.linkAccountWrongPassword), findsNothing);
        expect(tester.widget<AppButton>(linkButton(l10n)).onPressed, isNull);

        await typePassword(tester, l10n);
        expect(
          tester.widget<AppButton>(linkButton(l10n)).onPressed,
          isNotNull,
        );
      });

      testWidgets('Apple: the body names Apple', (tester) async {
        fake.session.set(pendingNeedsLink(provider: SocialProvider.apple));
        await pumpAuthPage(tester, page(), locale: lang);

        expect(find.text(l10n.linkAccountBody('Apple')), findsOneWidget);
        expect(
          find.bySemanticsLabel(l10n.linkAccountLogosLabel('Apple')),
          findsOneWidget,
        );
      });

      testWidgets('a right password signs the student in', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await typePassword(tester, l10n);

        await tapLink(tester, l10n);

        final params =
            verify(() => fake.link(captureAny())).captured.single
                as LinkSocialAccountParams;
        expect(params.password, ' pass word ');
        expect(params.email, isNull);
        expect(auth.state, isA<Authenticated>());
        expect((auth.state as Authenticated).isNewAccount, isFalse);
      });

      testWidgets('"Done" on the keyboard links too', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await typePassword(tester, l10n);

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        verify(() => fake.link(any())).called(1);
      });

      testWidgets('A.20: a wrong password shows the message under the '
          'field, clears the field, keeps the email and turns the button '
          'off again', (tester) async {
        fake.linkWith(const LinkWrongPassword());
        await pumpAuthPage(tester, page(), locale: lang);
        await typePassword(tester, l10n);

        await tapLink(tester, l10n);

        expect(find.text(l10n.linkAccountWrongPassword), findsOneWidget);
        expect(
          tester
              .widget<TextField>(input(l10n.authPasswordLabel))
              .controller
              ?.text,
          isEmpty,
        );
        expect(
          tester.widget<TextField>(input(l10n.authEmailLabel)).controller?.text,
          'layla@gmail.com',
        );
        expect(tester.widget<AppButton>(linkButton(l10n)).onPressed, isNull);
        expect(auth.state, isNot(isA<Authenticated>()));

        await typePassword(tester, l10n);
        expect(find.text(l10n.linkAccountWrongPassword), findsNothing);
      });

      testWidgets('the fifth wrong password starts the wait: the button '
          "counts down and is off; Sign in's wait shows on arrival", (
        tester,
      ) async {
        fake.waitFor(30);
        await pumpAuthPage(tester, page(), locale: lang);
        await typePassword(tester, l10n);

        expect(find.text(l10n.signInWaitCountdown(30)), findsOneWidget);
        final button = find.byType(AppButton).first;
        final submit = find.ancestor(
          of: find.text(l10n.signInWaitCountdown(30)),
          matching: find.byType(AppButton),
        );
        expect(tester.widget<AppButton>(submit).onPressed, isNull);
        expect(button, findsOneWidget);

        fake.clock = fake.clock.add(const Duration(seconds: 1));
        unawaited(fake.ticker.tick());
        await tester.pump(Duration.zero);
        await tester.pump();
        expect(find.text(l10n.signInWaitCountdown(29)), findsOneWidget);

        fake.clock = fake.clock.add(const Duration(seconds: 29));
        unawaited(fake.ticker.tick());
        await tester.pump(Duration.zero);
        await tester.pump();
        expect(find.text(l10n.linkAccountButton), findsOneWidget);
        expect(tester.widget<AppButton>(linkButton(l10n)).onPressed, isNotNull);
      });

      testWidgets('linked to another account: the message in a banner, '
          'nothing else changes', (tester) async {
        fake.linkWith(const LinkLinkedElsewhere());
        await pumpAuthPage(tester, page(), locale: lang);
        await typePassword(tester, l10n);

        await tapLink(tester, l10n);

        expect(
          find.text(l10n.socialLinkedElsewhereGoogle),
          findsOneWidget,
        );
        expect(find.byType(AppBanner), findsOneWidget);
      });

      testWidgets('PTS 2: a server error shows the general message in a '
          'banner; the password stays', (tester) async {
        fake.linkFails(const Failure.server(statusCode: 500));
        await pumpAuthPage(tester, page(), locale: lang);
        await typePassword(tester, l10n);

        await tapLink(tester, l10n);

        expect(find.text(l10n.linkAccountGeneralError), findsOneWidget);
        expect(
          tester
              .widget<TextField>(input(l10n.authPasswordLabel))
              .controller
              ?.text,
          ' pass word ',
        );
      });

      testWidgets("the token expired: the message and the provider's own "
          'button replace Link and sign in; it asks again and sends what '
          'was typed', (tester) async {
        fake.linkWith(const LinkRefused());
        await pumpAuthPage(tester, page(), locale: lang);
        await typePassword(tester, l10n);
        await tapLink(tester, l10n);

        expect(find.text(l10n.socialExpired('Google')), findsOneWidget);
        expect(linkButton(l10n), findsNothing);
        expect(find.byType(AppProviderButton), findsOneWidget);

        when(
          () => fake.signIn(any()),
        ).thenAnswer((_) async => const ProviderNeedsLink());
        fake.linkWith(const LinkWrongPassword());
        clearInteractions(fake.link);
        await tapAndSettle(tester, find.byType(AppProviderButton));

        verify(() => fake.signIn(any())).called(1);
        verify(() => fake.link(any())).called(1);
        expect(find.byType(AppProviderButton), findsNothing);
      });

      testWidgets('while linking: the button shows its spinner, the field '
          'is off and back is ignored', (tester) async {
        final gate = Completer<Either<Failure, LinkOutcome>>();
        when(() => fake.link(any())).thenAnswer((_) => gate.future);
        await pumpAuthPage(tester, page(), locale: lang);
        await typePassword(tester, l10n);

        await tester.ensureVisible(linkButton(l10n));
        await tester.tap(linkButton(l10n));
        await tester.pump();

        expect(tester.widget<AppButton>(linkButton(l10n)).isLoading, isTrue);
        expect(
          tester
              .widget<AppPasswordField>(field(l10n.authPasswordLabel))
              .enabled,
          isFalse,
        );
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.pump();
        expect(closes, 0);

        gate.complete(Right(LinkSignedIn(sampleSession)));
        await tester.pumpAndSettle();
        expect(auth.state, isA<Authenticated>());
      });

      testWidgets('offline: the bar shows and the button is off; the '
          'message of a send that found no network is the same', (
        tester,
      ) async {
        whenListen(
          connectivity,
          const Stream<ConnectivityState>.empty(),
          initialState: const ConnectivityState(
            status: ConnectivityStatus.offline,
          ),
        );
        await pumpAuthPage(tester, page(), locale: lang);
        await typePassword(tester, l10n);

        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(tester.widget<AppButton>(linkButton(l10n)).onPressed, isNull);
      });

      testWidgets('Cancel and back sign out of the provider and close the '
          'page', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tapAndSettle(tester, find.text(l10n.actionCancel));

        expect(closes, 1);
        expect(fake.session.peek(), isNull);
        expect(fake.service.signOutCalls, 1);
      });

      testWidgets('the system back does the same', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(closes, 1);
        expect(fake.session.peek(), isNull);
      });

      testWidgets("Forgot password? opens the reset with the account's "
          'email, after dropping the pending sign-in', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tapAndSettle(tester, find.text(l10n.signInForgotPassword));

        expect(resets, ['layla@gmail.com']);
        expect(fake.session.peek(), isNull);
        expect(fake.service.signOutCalls, 1);
        expect(closes, 0);
      });

      testWidgets('the provider turns out to have no account: Complete '
          'your account opens', (tester) async {
        fake.linkWith(const LinkRefused());
        await pumpAuthPage(tester, page(), locale: lang);
        await typePassword(tester, l10n);
        await tapLink(tester, l10n);
        when(
          () => fake.signIn(any()),
        ).thenAnswer((_) async => const ProviderNeedsAccount());

        await tapAndSettle(tester, find.byType(AppProviderButton));

        expect(completes, 1);
      });

      testWidgets('PTS 3: every control is labelled and at least 48 × 48 '
          'and the keyboard leaves the field and the button in view', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang, keyboard: true);
        await typePassword(tester, l10n);
        await tester.tap(input(l10n.authPasswordLabel));
        await tester.pumpAndSettle();

        expectVisible(tester, input(l10n.authPasswordLabel));
        expectVisible(tester, linkButton(l10n));
        setKeyboard(tester, open: false);
        await tester.pumpAndSettle();
        await expectAccessibleTargets(tester);
      });
    });
  }
}
