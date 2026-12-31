import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/step_counter_l10n.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/request_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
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

void main() {
  late MockRequestResetCodeUseCase requestCode;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late MockConnectivityCubit connectivity;
  late PasswordRecoveryBloc bloc;
  late int codeRequests;
  late int backs;
  late int signIns;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RequestCodeParams(email: 'x@example.com'));
  });

  setUp(() {
    requestCode = MockRequestResetCodeUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => requestCode(any()),
    ).thenAnswer((_) async => const Right(CodeSent()));
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    codeRequests = backs = signIns = 0;
  });

  /// A.6 as its route builds it, over [useCase] (the mock by default).
  ///
  /// The bloc is made here, inside the test's fake-async zone, as Sign in's
  /// test does with its session bloc.
  Widget page({
    String? email,
    RequestResetCodeUseCase? useCase,
    RecoveryMode mode = RecoveryMode.public,
  }) {
    bloc = PasswordRecoveryBloc(
      mode: mode,
      email: email,
      requestCode: useCase ?? requestCode,
      verifyCode: MockVerifyResetCodeUseCase(),
      resetPassword: MockResetPasswordUseCase(),
      getConnectivity: getConnectivity,
      ticker: FakeTicker(),
      now: () => DateTime.utc(2026, 10, 28, 12),
    );
    addTearDown(bloc.close);
    return MultiBlocProvider(
      providers: [
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        BlocProvider<PasswordRecoveryBloc>.value(value: bloc),
      ],
      child: ForgotPasswordEmailPage(
        onCodeRequested: () => codeRequests++,
        onBack: () => backs++,
        // The own-account route passes none (FR-027).
        onSignIn: mode == RecoveryMode.public ? () => signIns++ : null,
      ),
    );
  }

  // A reply a test holds back would keep the bloc's handler waiting, and
  // its close() in the tear-down with it, if the test fails first. Call it
  // after the page is built: tear-downs run last first.
  void releaseOnTearDown(Completer<Either<Failure, RequestCodeOutcome>> c) =>
      addTearDown(() {
        if (!c.isCompleted) c.complete(const Right(CodeSent()));
      });

  Finder input(AppLocalizations l10n) => find.descendant(
    of: find.ancestor(
      of: find.text(l10n.authEmailLabel),
      matching: find.byType(AppTextField),
    ),
    matching: find.byType(TextField),
  );
  Finder submitButton(AppLocalizations l10n) => find.ancestor(
    of: find.text(l10n.resetSendCode),
    matching: find.byType(AppButton),
  );
  String textOf(WidgetTester tester, Finder input) =>
      tester.widget<TextField>(input).controller?.text ?? '';

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('ForgotPasswordEmailPage (${lang.languageCode})', () {
      testWidgets('PTS 1: no overflow at 360 × 640 × 1.3, and with the '
          'keyboard up the field and the button stay on screen', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.forgotPasswordTitle), findsOneWidget);
        expect(find.text(l10n.resetEmailBody), findsOneWidget);
        expect(find.text(l10n.stepCounterLtr(1, 3)), findsOneWidget);

        setKeyboard(tester, open: true);
        await tester.tap(input(l10n));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectVisible(tester, input(l10n));
        expectVisible(tester, submitButton(l10n));
      });

      testWidgets('PTS 1: the sending hint fits with the keyboard up', (
        tester,
      ) async {
        final reply = Completer<Either<Failure, RequestCodeOutcome>>();
        when(() => requestCode(any())).thenAnswer((_) => reply.future);
        await pumpAuthPage(
          tester,
          page(email: 'student@example.com'),
          locale: lang,
        );
        releaseOnTearDown(reply);
        setKeyboard(tester, open: true);
        await tester.tap(input(l10n));
        await tester.pumpAndSettle();
        // The button is under the keyboard here: "done" sends (PTS 4).
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.resetSendingHint), findsOneWidget);

        reply.complete(const Right(CodeSent()));
        await tester.pumpAndSettle();
      });

      testWidgets('starts with the email typed on Sign in (FR-002)', (
        tester,
      ) async {
        await pumpAuthPage(
          tester,
          page(email: 'Student@Example.com'),
          locale: lang,
        );
        expect(textOf(tester, input(l10n)), 'Student@Example.com');
        expect(find.text(l10n.errorEmailInvalid), findsNothing);
      });

      testWidgets('PTS 2: loading shows the spinner and the hint from the '
          'first frame; a second tap and back send nothing', (tester) async {
        final reply = Completer<Either<Failure, RequestCodeOutcome>>();
        when(() => requestCode(any())).thenAnswer((_) => reply.future);
        await pumpAuthPage(
          tester,
          page(email: 'student@example.com'),
          locale: lang,
        );
        releaseOnTearDown(reply);

        await tester.tap(submitButton(l10n));
        await tester.pump();
        // research R4: shown at once for every email, never after a delay.
        expect(find.text(l10n.resetSendingHint), findsOneWidget);
        final button = tester.widget<AppButton>(
          find.byWidgetPredicate((w) => w is AppButton && w.isLoading),
        );
        await tester.tap(find.byWidget(button), warnIfMissed: false);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.tap(find.text(l10n.resetSignInLink), warnIfMissed: false);
        await tester.pump();
        verify(() => requestCode(any())).called(1);
        expect((backs, signIns), (0, 0));
        // System back is refused too.
        final pop = tester.widget<PopScope<dynamic>>(
          find.byWidgetPredicate((w) => w is PopScope),
        );
        expect(pop.canPop, isFalse);

        reply.complete(const Left(Failure.timeout()));
        await tester.pumpAndSettle();
        expect(find.text(l10n.resetSendingHint), findsNothing);
      });

      testWidgets('PTS 2: an error keeps the email and shows one message, '
          'in the error banner', (tester) async {
        when(
          () => requestCode(any()),
        ).thenAnswer((_) async => const Left(Failure.server(statusCode: 500)));
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n), 'Student@Example.com');

        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(AppBanner),
            matching: find.text(l10n.errorServer),
          ),
          findsOneWidget,
        );
        expect(textOf(tester, input(l10n)), 'Student@Example.com');
        expect(codeRequests, 0);
      });

      testWidgets('a 429 shows "Too many attempts" (FR-034)', (tester) async {
        when(
          () => requestCode(any()),
        ).thenAnswer((_) async => const Left(Failure.server(statusCode: 429)));
        await pumpAuthPage(
          tester,
          page(email: 'student@example.com'),
          locale: lang,
        );
        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();
        expect(find.text(l10n.signInTooManyAttempts), findsOneWidget);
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
          () => getConnectivity(any()),
        ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n), 'Student@Example.com');

        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();

        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(find.text(l10n.offlineBanner), findsOneWidget);
        expect(find.text(l10n.errorNetwork), findsOneWidget);
        verifyNever(() => requestCode(any()));
        expect(textOf(tester, input(l10n)), 'Student@Example.com');
      });

      testWidgets('an empty or invalid email shows its message and sends '
          'nothing', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();
        expect(find.text(l10n.errorEmailEmpty), findsOneWidget);

        await tester.enterText(input(l10n), 'student@');
        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();
        expect(find.text(l10n.errorEmailInvalid), findsOneWidget);
        verifyNever(() => requestCode(any()));
        expect(codeRequests, 0);
      });

      testWidgets('leaving the field shows its message', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n), 'student@');
        await tester.pump();
        expect(find.text(l10n.errorEmailInvalid), findsNothing);

        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        expect(find.text(l10n.errorEmailInvalid), findsOneWidget);
      });

      testWidgets('PTS 4: "done" sends the code request, and a sent code '
          'opens the code step once', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n), '  Student@Example.com ');
        final field = tester.widget<TextField>(input(l10n));
        expect(field.textInputAction, TextInputAction.done);

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        verify(() => requestCode(any())).called(1);
        expect(codeRequests, 1);
        expect(bloc.state.requestedEmail, 'student@example.com');
      });

      testWidgets('back and "Remembered it? Sign in" call the route', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.ensureVisible(find.text(l10n.resetSignInLink));
        await tester.tap(find.text(l10n.resetSignInLink));
        expect((backs, signIns), (1, 1));
      });

      testWidgets('PTS 3: labelled 48 × 48 controls, read top to bottom', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await expectAccessibleTargets(tester);
        final order = [
          find.bySemanticsLabel(l10n.actionBack),
          find.text(l10n.forgotPasswordTitle),
          input(l10n),
          submitButton(l10n),
          find.text(l10n.resetSignInLink),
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

  testWidgets('a registered and an unknown email look the same (SC-002)', (
    tester,
  ) async {
    // The captured replies, through the real API stack and repository.
    Future<String> screenAfter(String fixture) async {
      final api = AuthApiHarness()..adapter.enqueue(authFakeResponse(fixture));
      final useCase = RequestResetCodeUseCase(
        AuthRepositoryImpl(
          remote: AuthRemoteDataSource(api.client),
          local: MockAuthLocalDataSource(),
          sessionExpiredNotifier: api.sessionExpired,
          logger: MockAppLogger(),
          now: () => DateTime.utc(2026, 10, 28),
        ),
      );
      await pumpAuthPage(
        tester,
        // A new page per screen, as each route makes one with its bloc.
        KeyedSubtree(
          key: ValueKey(fixture),
          child: page(email: 'student@example.com', useCase: useCase),
        ),
      );
      await tester.tap(submitButton(AppLocalizationsEn()));
      await tester.pumpAndSettle();
      expect(codeRequests, 1, reason: fixture);
      codeRequests = 0;
      // Every text on screen, in order.
      return tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
          .join('|');
    }

    final registered = await screenAfter('forgot_success_200');
    final unknown = await screenAfter('forgot_unknown_email_200');
    expect(unknown, registered);
    expect(bloc.state.step, RecoveryStep.code);
  });

  group('own account (FR-027, T042)', () {
    const own = 'student@example.com';

    for (final lang in authLocales) {
      final l10n = lang.languageCode == 'ar'
          ? AppLocalizationsAr()
          : AppLocalizationsEn();

      testWidgets('${lang.languageCode}: the account email, shown but not '
          'editable, no "Remembered it? Sign in"; Send code sends it', (
        tester,
      ) async {
        await pumpAuthPage(
          tester,
          page(email: own, mode: RecoveryMode.ownAccount),
          locale: lang,
        );
        expect(tester.takeException(), isNull);
        expect(textOf(tester, input(l10n)), own);
        expect(tester.widget<TextField>(input(l10n)).enabled, isFalse);
        expect(find.text(l10n.resetRememberedIt), findsNothing);
        expect(find.text(l10n.resetSignInLink), findsNothing);

        await tester.tap(submitButton(l10n));
        await tester.pumpAndSettle();
        verify(
          () => requestCode(const RequestCodeParams(email: own)),
        ).called(1);
        expect(codeRequests, 1);
      });

      testWidgets('${lang.languageCode}: back drops the flow, which frees '
          'the field while the page leaves, with no empty-email error', (
        tester,
      ) async {
        await pumpAuthPage(
          tester,
          page(email: own, mode: RecoveryMode.ownAccount),
          locale: lang,
        );

        // What the route's back does before it pops.
        bloc.add(const PasswordRecoveryEvent.flowExited());
        await tester.pumpAndSettle();

        expect(tester.widget<TextField>(input(l10n)).enabled, isTrue);
        expect(find.text(l10n.errorEmailEmpty), findsNothing);
      });
    }

    testWidgets('back calls the route', (tester) async {
      await pumpAuthPage(
        tester,
        page(email: own, mode: RecoveryMode.ownAccount),
      );
      await tester.tap(find.bySemanticsLabel(AppLocalizationsEn().actionBack));
      await tester.pump();
      expect((backs, signIns), (1, 0));
    });

    testWidgets('an account without an email types one, and Send code sends '
        'it (Maro, 2026-10-29)', (tester) async {
      final l10n = AppLocalizationsEn();
      await pumpAuthPage(
        tester,
        page(email: '', mode: RecoveryMode.ownAccount),
      );
      expect(tester.widget<TextField>(input(l10n)).enabled, isTrue);
      expect(find.text(l10n.resetRememberedIt), findsNothing);

      await tester.enterText(input(l10n), own);
      await tester.tap(submitButton(l10n));
      await tester.pumpAndSettle();
      verify(() => requestCode(const RequestCodeParams(email: own))).called(1);
    });
  });
}
