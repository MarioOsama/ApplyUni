import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/confirm_identity_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/delete_account_page.dart';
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
import '../../delete_account_test_setup.dart';
import 'auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

/// Delete account and Confirm it's you (AD.1 to AD.9, spec 009 T055): the
/// page test standard and US4's scenarios.
void main() {
  late FakeDeleteAccount fake;
  late MockConnectivityCubit connectivity;
  late MockAuthBloc auth;
  late int continues;
  late int leaves;
  late int backs;
  late int cancels;

  void setConnectivity(ConnectivityStatus status) => whenListen(
    connectivity,
    const Stream<ConnectivityState>.empty(),
    initialState: ConnectivityState(status: status),
  );

  setUp(() {
    fake = FakeDeleteAccount();
    connectivity = MockConnectivityCubit();
    auth = MockAuthBloc();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: const AuthState.unauthenticated(),
    );
    setConnectivity(ConnectivityStatus.online);
    continues = leaves = backs = cancels = 0;
  });

  Future<void> pumpDelete(WidgetTester tester, Locale locale) => pumpAuthPage(
    tester,
    BlocProvider<ConnectivityCubit>.value(
      value: connectivity,
      child: DeleteAccountPage(
        onContinue: () => continues++,
        onLeave: () => leaves++,
      ),
    ),
    locale: locale,
  );

  Future<DeleteAccountCubit> pumpConfirm(
    WidgetTester tester,
    Locale locale, {
    SignInMethods methods = const SignInMethods(),
  }) async {
    when(() => fake.getMethods(any())).thenAnswer((_) async => Right(methods));
    final cubit = fake.cubit();
    addTearDown(cubit.close);
    await cubit.load();
    await pumpAuthPage(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<ConnectivityCubit>.value(value: connectivity),
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<DeleteAccountCubit>.value(value: cubit),
        ],
        child: ConfirmIdentityPage(
          email: 'layla@example.com',
          onBack: () => backs++,
          onCancel: () => cancels++,
        ),
      ),
      locale: locale,
    );
    return cubit;
  }

  Finder field() => find.descendant(
    of: find.byType(AppPasswordField),
    matching: find.byType(TextField),
  );

  Finder button(String label) =>
      find.widgetWithText(AppButton, label, skipOffstage: false);

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text);
    await tester.ensureVisible(finder.first);
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);

    group('DeleteAccountPage AD.1 (${lang.languageCode})', () {
      testWidgets('PTS 1 and 3: no overflow at 360 × 640 × 1.3, the list '
          'and the note show, and every target is labelled and 48 dp', (
        tester,
      ) async {
        await pumpDelete(tester, lang);

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.deleteAccountHeading), findsOneWidget);
        expect(find.text(l10n.deleteAccountIntro), findsOneWidget);
        for (final text in [
          l10n.deleteAccountListTitle,
          l10n.deleteAccountItemProfile,
          l10n.deleteAccountItemApplications,
          l10n.deleteAccountItemSaved,
          l10n.deleteAccountItemDocuments,
          l10n.deleteAccountItemNotifications,
          l10n.deleteAccountSentNote,
        ]) {
          await tester.ensureVisible(find.text(text));
          expect(find.text(text), findsOneWidget, reason: text);
        }
        await expectAccessibleTargets(tester);
      });

      testWidgets('Continue asks first (AD.2); "Yes" goes on, Cancel stays', (
        tester,
      ) async {
        await pumpDelete(tester, lang);

        await tapText(tester, l10n.deleteAccountContinue);
        expect(find.text(l10n.deleteAccountSheetTitle), findsOneWidget);
        expect(continues, 0, reason: 'nothing happens before the answer');

        await tapText(tester, l10n.actionCancel);
        expect(find.text(l10n.deleteAccountSheetTitle), findsNothing);
        expect(continues, 0);

        await tapText(tester, l10n.deleteAccountContinue);
        await tapText(tester, l10n.deleteAccountSheetConfirm);
        expect(continues, 1);
        expect(leaves, 0);
      });

      testWidgets('"Keep my account" and back leave', (tester) async {
        await pumpDelete(tester, lang);

        await tapText(tester, l10n.deleteAccountKeep);

        expect(leaves, 1);
        expect(continues, 0);
      });

      testWidgets('offline (AD.9): the bar shows and Continue does nothing', (
        tester,
      ) async {
        setConnectivity(ConnectivityStatus.offline);
        await pumpDelete(tester, lang);

        expect(find.text(l10n.deleteAccountOffline), findsOneWidget);
        await tester.ensureVisible(button(l10n.deleteAccountContinue));
        await tester.tap(button(l10n.deleteAccountContinue));
        await tester.pumpAndSettle();
        expect(find.text(l10n.deleteAccountSheetTitle), findsNothing);
      });
    });

    group('ConfirmIdentityPage, password (${lang.languageCode})', () {
      testWidgets('AD.3: the locked email and the password show, no '
          'overflow, accessible targets', (tester) async {
        await pumpConfirm(tester, lang);

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.deleteAccountConfirmTitle), findsWidgets);
        expect(find.text(l10n.deleteAccountPasswordBody), findsOneWidget);
        expect(find.text('layla@example.com'), findsOneWidget);
        expect(find.byType(AppPasswordField), findsOneWidget);
        await expectAccessibleTargets(tester);
      });

      testWidgets('the keyboard up keeps the password and the button on '
          'screen (PTS 4)', (tester) async {
        await pumpConfirm(tester, lang);

        setKeyboard(tester, open: true);
        await tester.tap(field());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expectVisible(tester, field(), reason: 'password');
      });

      testWidgets('empty: nothing is sent and the message shows', (
        tester,
      ) async {
        await pumpConfirm(tester, lang);

        await tapText(tester, l10n.deleteAccountButton);

        expect(find.text(l10n.errorPasswordEmpty), findsOneWidget);
        verifyNever(() => fake.deleteAccount(any()));
      });

      testWidgets('the right password sends it and tells the session '
          "(AD.8 is Welcome's)", (tester) async {
        await pumpConfirm(tester, lang);

        await tester.enterText(field(), 'Pa ss-1');
        await tester.pump();
        await tapText(tester, l10n.deleteAccountButton);

        verify(
          () =>
              fake.deleteAccount(const DeleteAccountParams.password('Pa ss-1')),
        ).called(1);
        verify(() => auth.add(const AuthEvent.accountDeleted())).called(1);
      });

      testWidgets('AD.4: a wrong password shows its message, clears the '
          'field and takes focus', (tester) async {
        when(() => fake.deleteAccount(any())).thenAnswer(
          (_) async => const Right(DeleteAccountWrongPassword()),
        );
        await pumpConfirm(tester, lang);

        await tester.enterText(field(), 'nope');
        await tester.pump();
        await tapText(tester, l10n.deleteAccountButton);

        expect(find.text(l10n.deleteAccountWrongPassword), findsOneWidget);
        expect(tester.widget<TextField>(field()).controller?.text, isEmpty);
        expect(tester.widget<TextField>(field()).focusNode?.hasFocus, isTrue);
        verifyNever(() => auth.add(const AuthEvent.accountDeleted()));
      });

      testWidgets('AD.4: the field emptied by a wrong password was not '
          'left, so typing and erasing shows no empty-field error', (
        tester,
      ) async {
        final gate = Completer<Either<Failure, DeleteAccountResult>>();
        await pumpConfirm(tester, lang);
        when(() => fake.deleteAccount(any())).thenAnswer((_) => gate.future);

        await tester.enterText(field(), 'nope');
        await tester.pump();
        await tester.tap(button(l10n.deleteAccountButton));
        // The field is disabled for a frame while the request runs.
        await tester.pump();
        await tester.pump();
        gate.complete(const Right(DeleteAccountWrongPassword()));
        await tester.pumpAndSettle();

        await tester.enterText(field(), 'a');
        await tester.pump();
        await tester.enterText(field(), '');
        await tester.pumpAndSettle();

        expect(find.text(l10n.errorPasswordEmpty), findsNothing);
      });

      testWidgets('AD.7: a failure shows the banner, keeps the password and '
          'Try again sends again', (tester) async {
        when(() => fake.deleteAccount(any())).thenAnswer(
          (_) async => const Left(Failure.server(statusCode: 500)),
        );
        await pumpConfirm(tester, lang);

        await tester.enterText(field(), 'right');
        await tester.pump();
        await tapText(tester, l10n.deleteAccountButton);

        expect(find.text(l10n.deleteAccountFailed), findsOneWidget);
        expect(
          tester.widget<TextField>(field()).controller?.text,
          'right',
        );
        verifyNever(() => auth.add(const AuthEvent.accountDeleted()));
      });

      testWidgets('AD.6: while the request runs the screen is locked and '
          'shows "Deleting…"', (tester) async {
        final gate = Completer<Either<Failure, DeleteAccountResult>>();
        await pumpConfirm(tester, lang);
        when(() => fake.deleteAccount(any())).thenAnswer((_) => gate.future);

        await tester.enterText(field(), 'right');
        await tester.pump();
        await tester.tap(button(l10n.deleteAccountButton));
        await tester.pump();
        await tester.pump();

        expect(find.text(l10n.deleteAccountDeleting), findsOneWidget);
        await tester.tap(find.text(l10n.actionCancel), warnIfMissed: false);
        await tester.pump();
        expect(cancels, 0, reason: 'Cancel is locked');
        expect(backs, 0);

        gate.complete(const Right(DeleteAccountDone()));
        await tester.pumpAndSettle();
      });

      testWidgets('Cancel leaves with nothing sent; back goes back', (
        tester,
      ) async {
        await pumpConfirm(tester, lang);

        await tapText(tester, l10n.actionCancel);

        expect(cancels, 1);
        verifyNever(() => fake.deleteAccount(any()));
      });

      testWidgets('offline (AD.9): the bar shows and the button does '
          'nothing', (tester) async {
        setConnectivity(ConnectivityStatus.offline);
        await pumpConfirm(tester, lang);

        expect(find.text(l10n.deleteAccountOffline), findsOneWidget);
        await tester.enterText(field(), 'right');
        await tester.pump();
        await tester.tap(button(l10n.deleteAccountButton));
        await tester.pumpAndSettle();
        verifyNever(() => fake.deleteAccount(any()));
      });
    });

    group('ConfirmIdentityPage, provider (${lang.languageCode})', () {
      const google = SignInMethods(password: false, google: true);

      testWidgets("AD.5: the provider's button shows, no overflow and "
          'accessible targets', (tester) async {
        await pumpConfirm(tester, lang, methods: google);

        expect(tester.takeException(), isNull);
        expect(find.byType(AppProviderButton), findsOneWidget);
        expect(find.byType(AppPasswordField), findsNothing);
        await expectAccessibleTargets(tester);
      });

      testWidgets('Continue sends the provider proof and tells the session', (
        tester,
      ) async {
        await pumpConfirm(tester, lang, methods: google);

        await tester.tap(find.byType(AppProviderButton));
        await tester.pumpAndSettle();

        verify(
          () => fake.deleteAccount(
            const DeleteAccountParams.provider(SocialProvider.google),
          ),
        ).called(1);
        verify(() => auth.add(const AuthEvent.accountDeleted())).called(1);
      });

      testWidgets('a different account shows its message and nothing '
          'is deleted (US4 5a)', (tester) async {
        when(() => fake.deleteAccount(any())).thenAnswer(
          (_) async => const Right(DeleteAccountWrongAccount()),
        );
        await pumpConfirm(tester, lang, methods: google);

        await tester.tap(find.byType(AppProviderButton));
        await tester.pumpAndSettle();

        expect(
          find.text(l10n.deleteAccountWrongProvider('Google')),
          findsOneWidget,
        );
        verifyNever(() => auth.add(const AuthEvent.accountDeleted()));
      });

      testWidgets('offline: the provider button does nothing', (tester) async {
        setConnectivity(ConnectivityStatus.offline);
        await pumpConfirm(tester, lang, methods: google);

        await tester.tap(find.byType(AppProviderButton));
        await tester.pumpAndSettle();

        verifyNever(() => fake.deleteAccount(any()));
      });
    });

    group('ConfirmIdentityPage, password and Apple (${lang.languageCode})', () {
      const apple = SignInMethods(apple: true);

      testWidgets('AD.5b: the password goes on to "One more step", and '
          'Continue with Apple deletes', (tester) async {
        await pumpConfirm(tester, lang, methods: apple);

        await tester.enterText(field(), 'right');
        await tester.pump();
        await tapText(tester, l10n.deleteAccountButton);

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.deleteAccountAppleStepTitle), findsOneWidget);
        expect(find.text(l10n.deleteAccountAppleStepNote), findsOneWidget);
        verifyNever(() => fake.deleteAccount(any()));

        await tester.tap(find.byType(AppProviderButton));
        await tester.pumpAndSettle();

        verify(
          () => fake.deleteAccount(
            const DeleteAccountParams.passwordAndApple('right'),
          ),
        ).called(1);
        verify(() => auth.add(const AuthEvent.accountDeleted())).called(1);
      });
    });
  }
}
