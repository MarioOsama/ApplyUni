import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/change_password_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/change_password_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_ticker.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';
import 'auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

/// Change password (A.15, T039): the page test standard and US4's
/// scenarios.
void main() {
  const current = 'Old-pa55 word';
  const password = 'New-pa55 word!';
  final start = DateTime.utc(2026, 10, 29, 12);
  late MockChangePasswordUseCase changePassword;
  late MockGetChangePasswordAttemptsUseCase getAttempts;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late MockConnectivityCubit connectivity;
  late FakeTicker ticker;
  late DateTime now;
  late ChangePasswordCubit cubit;
  late int done;
  late int backs;
  late int forgots;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const ChangePasswordParams(currentPassword: 'x', newPassword: 'y'),
    );
  });

  setUp(() {
    changePassword = MockChangePasswordUseCase();
    getAttempts = MockGetChangePasswordAttemptsUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    ticker = FakeTicker();
    now = start;
    when(
      () => getAttempts(any()),
    ).thenAnswer((_) async => const Right(ChangePasswordAttempts.none));
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => changePassword(any()),
    ).thenAnswer((_) async => const Right(PasswordChanged()));
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    done = backs = forgots = 0;
  });

  Future<void> pumpPage(
    WidgetTester tester,
    Locale locale, {
    ChangePasswordUseCase? change,
  }) async {
    cubit = ChangePasswordCubit(
      changePassword: change ?? changePassword,
      getAttempts: getAttempts,
      getConnectivity: getConnectivity,
      ticker: ticker,
      now: () => now,
    );
    addTearDown(cubit.close);
    await cubit.init();
    await pumpAuthPage(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<ConnectivityCubit>.value(value: connectivity),
          BlocProvider<ChangePasswordCubit>.value(value: cubit),
        ],
        child: ChangePasswordPage(
          onDone: () => done++,
          onBack: () => backs++,
          onForgotCurrent: () => forgots++,
        ),
      ),
      locale: locale,
    );
  }

  Finder field(int index) => find.descendant(
    of: find.byType(AppPasswordField).at(index),
    matching: find.byType(TextField),
  );

  String textOf(WidgetTester tester, int index) =>
      tester.widget<TextField>(field(index)).controller?.text ?? '';

  bool hasFocus(WidgetTester tester, int index) =>
      tester.widget<TextField>(field(index)).focusNode?.hasFocus ?? false;

  Finder banner(String text) =>
      find.descendant(of: find.byType(AppBanner), matching: find.text(text));

  Future<void> fill(
    WidgetTester tester, {
    String first = current,
    String second = password,
    String third = password,
  }) async {
    await tester.enterText(field(0), first);
    await tester.enterText(field(1), second);
    await tester.enterText(field(2), third);
    await tester.pump();
  }

  Future<void> update(WidgetTester tester) async {
    final button = find.byType(AppButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('ChangePasswordPage (${lang.languageCode})', () {
      testWidgets('PTS 1 and 4: no overflow at 360 × 640 × 1.3; with the '
          'keyboard up the focused field stays on screen, and "next" walks '
          'the three fields to the button', (tester) async {
        await pumpPage(tester, lang);
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.changePasswordTitle), findsOneWidget);
        expect(find.text(l10n.changePasswordStaySignedIn), findsOneWidget);
        expect(find.text(l10n.tabProfile), findsOneWidget);
        expect(find.byType(AppPasswordField), findsNWidgets(3));
        expect(
          find.text(l10n.changePasswordForgotCurrent),
          findsOneWidget,
        );

        setKeyboard(tester, open: true);
        await tester.tap(field(0));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectVisible(tester, field(0), reason: 'field 0');

        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        expect(hasFocus(tester, 1), isTrue);
        expectVisible(tester, field(1), reason: 'field 1');

        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        expect(hasFocus(tester, 2), isTrue);
        expect(tester.takeException(), isNull);
        expectVisible(tester, field(2), reason: 'field 2');
        expectVisible(tester, find.byType(AppButton), reason: 'button');
      });

      testWidgets('the checklist and "Passwords match" follow the new '
          'password (A.15)', (tester) async {
        await pumpPage(tester, lang);
        await fill(tester);
        expect(find.byType(AppChecklist), findsNWidgets(2));
        expect(find.text(l10n.passwordsMatch), findsOneWidget);
        expect(
          find.text(l10n.confirmNewPasswordLabel),
          findsOneWidget,
        );
      });

      testWidgets('empty: nothing is sent, the messages show and the '
          'current password takes focus', (tester) async {
        await pumpPage(tester, lang);
        await update(tester);
        verifyNever(() => changePassword(any()));
        expect(find.text(l10n.errorPasswordEmpty), findsOneWidget);
        expect(find.text(l10n.errorPasswordTooShort), findsOneWidget);
        expect(find.text(l10n.errorConfirmEmpty), findsOneWidget);
        expect(hasFocus(tester, 0), isTrue);
      });

      testWidgets('the current password again is refused before sending '
          '(FR-022)', (tester) async {
        await pumpPage(tester, lang);
        await fill(tester, second: current, third: current);
        await update(tester);
        verifyNever(() => changePassword(any()));
        expect(find.text(l10n.errorPasswordSameAsCurrent), findsOneWidget);
        expect(hasFocus(tester, 1), isTrue);
      });

      testWidgets('PTS 4: "done" on the confirmation sends exactly what '
          'was typed', (tester) async {
        await pumpPage(tester, lang);
        await fill(tester);
        await tester.tap(field(2));
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        verify(
          () => changePassword(
            const ChangePasswordParams(
              currentPassword: current,
              newPassword: password,
            ),
          ),
        ).called(1);
      });

      testWidgets('PTS 2: while sending, the button spins, a second tap, '
          'back and the link do nothing', (tester) async {
        final reply = Completer<Either<Failure, ChangePasswordOutcome>>();
        when(() => changePassword(any())).thenAnswer((_) => reply.future);
        await pumpPage(tester, lang);
        await fill(tester);

        final button = find.byType(AppButton);
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump();
        await tester.pump();
        expect(tester.widget<AppButton>(button).isLoading, isTrue);
        await tester.tap(button, warnIfMissed: false);
        await tester.tap(find.text(l10n.changePasswordForgotCurrent));
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.pump();
        verify(() => changePassword(any())).called(1);
        expect((backs, forgots), (0, 0));
        final pop = tester.widget<PopScope<dynamic>>(
          find.byWidgetPredicate((w) => w is PopScope),
        );
        expect(pop.canPop, isFalse);

        // Released here, in the test's clock, so the cubit can close.
        reply.complete(const Left(Failure.unknown()));
        await tester.pump();
        expect(tester.widget<AppButton>(button).isLoading, isFalse);
      });

      testWidgets('a wrong current password clears only that field, with '
          'its message (FR-021)', (tester) async {
        when(
          () => changePassword(any()),
        ).thenAnswer((_) async => const Right(WrongCurrentPassword()));
        await pumpPage(tester, lang);
        await fill(tester);
        await update(tester);

        expect(find.text(l10n.errorCurrentPasswordWrong), findsOneWidget);
        expect(find.byType(AppBanner), findsNothing);
        expect(textOf(tester, 0), isEmpty);
        expect(textOf(tester, 1), password);
        expect(textOf(tester, 2), password);
        expect(hasFocus(tester, 0), isTrue);
        expect(done, 0);
      });

      testWidgets('the fifth wrong one: the button counts down 30 s, then '
          'works again (FR-024a)', (tester) async {
        when(
          () => changePassword(any()),
        ).thenAnswer((_) async => const Right(WrongCurrentPassword()));
        await pumpPage(tester, lang);
        await fill(tester);
        when(() => getAttempts(any())).thenAnswer(
          (_) async => Right(
            ChangePasswordAttempts(
              waitUntil: start.add(ChangePasswordAttempts.wait),
            ),
          ),
        );
        await update(tester);

        final button = find.byType(AppButton);
        expect(
          find.text(l10n.changePasswordWaitCountdown(30)),
          findsOneWidget,
        );
        expect(tester.widget<AppButton>(button).onPressed, isNull);
        final live = tester.widget<Semantics>(
          find.ancestor(of: button, matching: find.byType(Semantics)).first,
        );
        expect(live.properties.liveRegion, isTrue);

        // "Done" on the keyboard sends nothing either.
        await tester.enterText(field(0), current);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
        verify(() => changePassword(any())).called(1);

        now = now.add(const Duration(seconds: 1));
        unawaited(ticker.tick());
        // The tick reaches the cubit (and its zero timer ends), then the
        // page rebuilds.
        await tester.pump(Duration.zero);
        await tester.pump();
        expect(
          find.text(l10n.changePasswordWaitCountdown(29)),
          findsOneWidget,
        );

        now = start.add(ChangePasswordAttempts.wait);
        unawaited(ticker.tick());
        // The tick reaches the cubit (and its zero timer ends), then the
        // page rebuilds.
        await tester.pump(Duration.zero);
        await tester.pump();
        expect(find.text(l10n.changePasswordButton), findsOneWidget);
        expect(tester.widget<AppButton>(button).onPressed, isNotNull);
      });

      testWidgets('a wait already running is shown on arrival', (
        tester,
      ) async {
        when(() => getAttempts(any())).thenAnswer(
          (_) async => Right(
            ChangePasswordAttempts(
              waitUntil: start.add(const Duration(seconds: 12)),
            ),
          ),
        );
        await pumpPage(tester, lang);
        expect(
          find.text(l10n.changePasswordWaitCountdown(12)),
          findsOneWidget,
        );
      });

      testWidgets('PTS 2: a server error shows in the banner; the values '
          'stay', (tester) async {
        when(() => changePassword(any())).thenAnswer(
          (_) async => const Left(Failure.server(statusCode: 500)),
        );
        await pumpPage(tester, lang);
        await fill(tester);
        await update(tester);

        expect(banner(l10n.errorServer), findsOneWidget);
        expect(textOf(tester, 0), current);
        expect(textOf(tester, 1), password);
        expect(textOf(tester, 2), password);
        expect(done, 0);
      });

      testWidgets('PTS 2: offline shows the banner and the message, sends '
          'nothing', (tester) async {
        whenListen(
          connectivity,
          const Stream<ConnectivityState>.empty(),
          initialState: const ConnectivityState(
            status: ConnectivityStatus.offline,
          ),
        );
        when(
          () => getConnectivity(any()),
        ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));
        await pumpPage(tester, lang);
        await fill(tester);
        await update(tester);

        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(banner(l10n.errorNetwork), findsOneWidget);
        verifyNever(() => changePassword(any()));
      });

      testWidgets('too many attempts (a 429) reads "try again later" '
          '(FR-034)', (tester) async {
        when(() => changePassword(any())).thenAnswer(
          (_) async => const Left(Failure.server(statusCode: 429)),
        );
        await pumpPage(tester, lang);
        await fill(tester);
        await update(tester);
        expect(banner(l10n.signInTooManyAttempts), findsOneWidget);
      });

      testWidgets('a password the server refuses is marked under the field, '
          'in our words (FR-015)', (tester) async {
        const serverText = 'Passwords must have at least one digit.';
        when(() => changePassword(any())).thenAnswer(
          (_) async => const Left(
            Failure.validation(
              fieldErrors: {
                'NewPassword': [serverText],
              },
            ),
          ),
        );
        await pumpPage(tester, lang);
        await fill(tester);
        await update(tester);

        expect(find.text(l10n.errorFieldRejected), findsOneWidget);
        expect(find.byType(AppBanner), findsNothing);
        expect(find.textContaining(serverText), findsNothing);
        expect(hasFocus(tester, 1), isTrue);
      });

      testWidgets('changed: the system may save the password, then the '
          'route leaves', (tester) async {
        await pumpPage(tester, lang);
        tester.testTextInput.log.clear();
        await fill(tester);
        await update(tester);

        expect(done, 1);
        expect(
          tester.testTextInput.log.map((call) => call.method),
          contains('TextInput.finishAutofillContext'),
        );
      });

      testWidgets('back and "Forgot your current password?" call the route', (
        tester,
      ) async {
        await pumpPage(tester, lang);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        final link = find.text(l10n.changePasswordForgotCurrent);
        await tester.ensureVisible(link);
        await tester.tap(link);
        await tester.pump();
        expect((backs, forgots), (1, 1));
      });

      testWidgets('PTS 3: labelled 48 × 48 controls, read top to bottom', (
        tester,
      ) async {
        await pumpPage(tester, lang);
        await fill(tester);

        await expectAccessibleTargets(tester);
        final order = [
          find.bySemanticsLabel(l10n.actionBack),
          find.text(l10n.changePasswordTitle),
          field(0),
          field(1),
          field(2),
          find.text(l10n.passwordsMatch),
          find.byType(AppButton),
          find.text(l10n.changePasswordForgotCurrent),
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

  group('ChangePasswordPage with the captured change replies', () {
    final l10n = AppLocalizationsEn();
    // Each reply through the real API stack and repository.
    for (final (fixture, outcome) in [
      ('change_success_200', 'done'),
      ('change_wrong_current_400', 'current'),
      ('change_weak_password_400', 'field'),
      ('change_confirm_mismatch_400', 'banner'),
      ('change_validation_400', 'banner'),
      ('change_no_token_401', 'expired'),
    ]) {
      testWidgets(fixture, (tester) async {
        final api = AuthApiHarness()
          ..adapter.enqueue(authFakeResponse(fixture));
        // Signed in: the stored token is sent, so a 401 is this session's
        // expiry.
        when(
          api.secureStorage.readToken,
        ).thenAnswer((_) async => 'stored-token');
        final preferences = MockAuthPreferencesRepository();
        when(preferences.clearChangeAttempts).thenAnswer((_) async {});
        when(
          () => preferences.recordChangeFailure(any()),
        ).thenAnswer((_) async => const ChangePasswordAttempts(failures: 1));
        final change = ChangePasswordUseCase(
          AuthRepositoryImpl(
            remote: AuthRemoteDataSource(api.client),
            local: MockAuthLocalDataSource(),
            sessionExpiredNotifier: api.sessionExpired,
            logger: MockAppLogger(),
            now: () => start,
          ),
          preferences,
          now: () => start,
        );
        await pumpPage(tester, authLocales.first, change: change);
        await fill(tester);
        await update(tester);

        expect(done, outcome == 'done' ? 1 : 0);
        expect(
          find.text(l10n.errorCurrentPasswordWrong),
          outcome == 'current' ? findsOneWidget : findsNothing,
        );
        expect(
          find.text(l10n.errorFieldRejected),
          outcome == 'field' ? findsOneWidget : findsNothing,
        );
        expect(
          banner(l10n.errorServer),
          outcome == 'banner' ? findsOneWidget : findsNothing,
        );
        if (outcome == 'expired') {
          // Spec 003's expiry flow takes over; this page shows nothing.
          expect(api.sessionExpired.isExpired, isTrue);
          expect(find.byType(AppBanner), findsNothing);
        }
        // The server's own words never show (FR-015).
        for (final words in [
          'Passwords must',
          'field is required',
          'do not match',
          'Incorrect',
        ]) {
          expect(find.textContaining(words), findsNothing);
        }
      });
    }
  });
}
