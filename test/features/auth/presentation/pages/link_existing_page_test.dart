import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/link_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_existing_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_bloc_setup.dart';
import '../../link_account_test_setup.dart';
import 'auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

/// Link your existing account (A.23) as its route builds it, over the fake
/// use cases (spec 009 T042). The password's states are covered with Link
/// account's page: both are the same view.
void main() {
  late FakeLinkAccount fake;
  late AuthBloc auth;
  late MockConnectivityCubit connectivity;
  late int closes;
  late List<String> resets;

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
  });

  Widget page() {
    auth = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(auth.close);
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        BlocProvider<LinkExistingCubit>(
          create: (_) {
            final cubit = fake.existingCubit();
            unawaited(cubit.init());
            return cubit;
          },
        ),
      ],
      child: LinkExistingPage(
        onClose: () => closes++,
        onForgotPassword: resets.add,
        onCompleteAccount: () {},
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

  Future<void> fill(WidgetTester tester, AppLocalizations l10n) async {
    await tester.enterText(input(l10n.authEmailLabel), ' Layla@Work.com ');
    await tester.enterText(input(l10n.authPasswordLabel), ' pass word ');
    await tester.pump();
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('LinkExistingPage (${lang.languageCode})', () {
      testWidgets('A.23: both logos, its own title and body, an empty '
          'editable email, the password, a button that is off until both '
          'are filled, Forgot password? and Cancel; no overflow at '
          '360 × 640 × 1.3', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.linkExistingTitle), findsOneWidget);
        expect(find.text(l10n.linkExistingBody('Google')), findsOneWidget);
        expect(
          find.bySemanticsLabel(l10n.linkAccountLogosLabel('Google')),
          findsOneWidget,
        );
        expect(
          tester.widget<AppTextField>(field(l10n.authEmailLabel)).locked,
          isFalse,
        );
        expect(
          tester.widget<TextField>(input(l10n.authEmailLabel)).controller?.text,
          isEmpty,
        );
        expect(find.text(l10n.signInForgotPassword), findsOneWidget);
        expect(find.text(l10n.actionCancel), findsOneWidget);
        expect(tester.widget<AppButton>(linkButton(l10n)).onPressed, isNull);

        await tester.enterText(input(l10n.authEmailLabel), 'a@b.co');
        await tester.pump();
        expect(tester.widget<AppButton>(linkButton(l10n)).onPressed, isNull);

        await tester.enterText(input(l10n.authPasswordLabel), 'pw');
        await tester.pump();
        expect(
          tester.widget<AppButton>(linkButton(l10n)).onPressed,
          isNotNull,
        );
      });

      testWidgets('Apple: the body names Apple', (tester) async {
        fake.session.set(pendingNeedsLink(provider: SocialProvider.apple));
        await pumpAuthPage(tester, page(), locale: lang);

        expect(find.text(l10n.linkExistingBody('Apple')), findsOneWidget);
      });

      testWidgets('links with the typed email and password and signs the '
          'student in', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await tester.ensureVisible(linkButton(l10n));
        await tester.tap(linkButton(l10n));
        await tester.pumpAndSettle();

        final params =
            verify(() => fake.link(captureAny())).captured.single
                as LinkSocialAccountParams;
        expect(params.password, ' pass word ');
        expect(params.email, 'layla@work.com');
        expect(auth.state, isA<Authenticated>());
      });

      testWidgets('an email that is not one: the message shows and nothing '
          'is sent', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n.authEmailLabel), 'nope');
        await tester.enterText(input(l10n.authPasswordLabel), 'pw');
        await tester.pump();

        await tester.ensureVisible(linkButton(l10n));
        await tester.tap(linkButton(l10n));
        await tester.pumpAndSettle();

        expect(find.text(l10n.errorEmailInvalid), findsOneWidget);
        verifyNever(() => fake.link(any()));
      });

      testWidgets('a wrong pair: the message under the password, the '
          'typed email kept, the password cleared', (tester) async {
        fake.linkWith(const LinkWrongPassword());
        await pumpAuthPage(tester, page(), locale: lang);
        await fill(tester, l10n);

        await tester.ensureVisible(linkButton(l10n));
        await tester.tap(linkButton(l10n));
        await tester.pumpAndSettle();

        expect(find.text(l10n.linkAccountWrongPassword), findsOneWidget);
        expect(
          tester.widget<TextField>(input(l10n.authEmailLabel)).controller?.text,
          ' Layla@Work.com ',
        );
        expect(
          tester
              .widget<TextField>(input(l10n.authPasswordLabel))
              .controller
              ?.text,
          isEmpty,
        );
      });

      testWidgets('Cancel locks the form while the page hands over, and '
          'the untouched email shows no error', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.ensureVisible(find.text(l10n.actionCancel));
        await tester.tap(find.text(l10n.actionCancel));
        await tester.pumpAndSettle();

        expect(closes, 1);
        expect(
          tester.widget<TextField>(input(l10n.authEmailLabel)).enabled,
          isFalse,
        );
        expect(find.text(l10n.errorEmailEmpty), findsNothing);
      });

      testWidgets('a focused email that is left says it is empty', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.ensureVisible(input(l10n.authEmailLabel));
        await tester.tap(input(l10n.authEmailLabel));
        await tester.pumpAndSettle();
        expect(find.text(l10n.errorEmailEmpty), findsNothing);
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();

        expect(find.text(l10n.errorEmailEmpty), findsOneWidget);
      });

      testWidgets('Forgot password? opens the reset with the typed '
          'email', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n.authEmailLabel), 'layla@work.com');
        await tester.pump();

        await tester.ensureVisible(find.text(l10n.signInForgotPassword));
        await tester.tap(find.text(l10n.signInForgotPassword));
        await tester.pumpAndSettle();

        expect(resets, ['layla@work.com']);
        expect(fake.session.peek(), isNull);
      });

      testWidgets('Cancel closes, signed out of the provider', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.ensureVisible(find.text(l10n.actionCancel));
        await tester.tap(find.text(l10n.actionCancel));
        await tester.pumpAndSettle();

        expect(closes, 1);
        expect(fake.session.peek(), isNull);
        expect(fake.service.signOutCalls, 1);
      });

      testWidgets('offline: the bar shows and the button is off', (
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
        await fill(tester, l10n);

        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(tester.widget<AppButton>(linkButton(l10n)).onPressed, isNull);
      });

      testWidgets('PTS 3: every control is labelled and at least 48 × 48', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await expectAccessibleTargets(tester);
      });
    });
  }
}
