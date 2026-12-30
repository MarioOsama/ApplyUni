// Connected accounts (spec 009 T068, ST.4 to ST.8) against the page test
// standard: en and ar at 360 x 640 and text scale 1.3, every state the
// frames draw, the password sheet, labelled 48 x 48 targets.
import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/connect_provider.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/connect_provider_usecase.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/connected_accounts_page.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/connect_password_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../../auth/auth_samples.dart';
import '../../../auth/presentation/pages/auth_page_harness.dart';
import '../../connected_accounts_test_setup.dart';

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

const Student _layla = Student(
  firstName: 'Layla',
  lastName: 'Al-Sayed',
  email: 'layla@example.com',
  userId: 'u1',
);

final Student _long = Student(
  firstName: 'Layla',
  lastName: 'Al-Sayed',
  email: '${'x'.padRight(40, 'k')}@privaterelay.appleid.com',
  userId: 'u2',
);

const List<SocialProvider> _both = [
  SocialProvider.google,
  SocialProvider.apple,
];
const List<SocialProvider> _android = [SocialProvider.google];

/// Runs the frames of a sheet opening or closing. Not `pumpAndSettle`: the
/// row's spinner turns for as long as the sheet is open.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late FakeConnectedAccounts fake;
  late int backs;

  setUp(() => backs = 0);

  /// Pumps the page over a real cubit and the fakes. [online] is what the
  /// route's `ConnectivityCubit` says; the cubit's own check stays online
  /// unless a test restubs it.
  Future<ConnectedAccountsCubit> open(
    WidgetTester tester, {
    SignInMethods methods = const SignInMethods(google: true),
    List<SocialProvider> available = _both,
    Student student = _layla,
    bool online = true,
    Locale locale = const Locale('en'),
    bool largeText = true,
  }) async {
    fake = FakeConnectedAccounts(methods: methods, available: available);
    final cubit = fake.cubit();
    addTearDown(cubit.close);
    await cubit.load();
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(
        status: online ? ConnectivityStatus.online : ConnectivityStatus.offline,
      ),
    );
    final page = MultiBlocProvider(
      providers: [
        BlocProvider<ConnectedAccountsCubit>.value(value: cubit),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
      ],
      child: ConnectedAccountsPage(student: student, onBack: () => backs++),
    );
    if (largeText) {
      await pumpAuthPage(tester, page, locale: locale);
    } else {
      await tester.pumpApp(page, locale: locale);
    }
    return cubit;
  }

  Finder connectButton(SocialProvider provider) => find.byWidgetPredicate(
    (w) => w is AppProviderButton && w.provider == provider && w.compact,
  );

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('ConnectedAccountsPage (${lang.languageCode})', () {
      testWidgets("ST.4: the account's email, Google connected, Apple to "
          'connect; no overflow at 360 × 640 × 1.3', (tester) async {
        await open(tester, locale: lang);

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.connectedTitle), findsOneWidget);
        expect(find.text(l10n.connectedIntro), findsOneWidget);
        expect(find.text(l10n.connectedEmailPassword), findsOneWidget);
        expect(find.text(ltr('layla@example.com')), findsOneWidget);
        expect(find.text('Google'), findsOneWidget);
        expect(find.text(l10n.connectedStatus), findsNWidgets(2));
        expect(find.text('Apple'), findsOneWidget);
        expect(find.text(l10n.connectedHintApple), findsOneWidget);
        expect(connectButton(SocialProvider.apple), findsOneWidget);
        expect(connectButton(SocialProvider.google), findsNothing);
        expect(find.text(l10n.connectedRemoveNote), findsOneWidget);
        expect(find.text(l10n.connectedProviderOnlyNote), findsNothing);
        expect(find.byType(AppBanner), findsNothing);
      });

      testWidgets('Android: no Apple row; Google shows its hint and '
          'Connect', (tester) async {
        await open(
          tester,
          methods: const SignInMethods(),
          available: _android,
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Apple'), findsNothing);
        expect(connectButton(SocialProvider.apple), findsNothing);
        expect(find.text(l10n.connectedHintGoogle), findsOneWidget);
        expect(connectButton(SocialProvider.google), findsOneWidget);
        expect(find.text(l10n.connectedStatus), findsOneWidget);
      });

      testWidgets('a long email stays on one line (PTS 2)', (tester) async {
        await open(
          tester,
          methods: const SignInMethods(),
          student: _long,
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        final email = find.textContaining('@privaterelay.appleid.com');
        expect(tester.widget<Text>(email).maxLines, 1);
        expect(
          tester.widget<Text>(email).overflow,
          TextOverflow.ellipsis,
        );
      });

      testWidgets('a provider-only account: no Email row, no Connect, and '
          'the note says why (FR-042)', (tester) async {
        await open(
          tester,
          methods: const SignInMethods(password: false, google: true),
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.connectedEmailPassword), findsNothing);
        expect(find.text(l10n.connectedStatus), findsOneWidget);
        expect(find.byType(AppProviderButton), findsNothing);
        expect(find.text(l10n.connectedProviderOnlyNote), findsOneWidget);
        expect(find.text(l10n.connectedRemoveNote), findsOneWidget);
      });

      testWidgets('ST.8: offline shows the bar and disables Connect', (
        tester,
      ) async {
        await open(tester, online: false, locale: lang);

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.connectedOffline), findsOneWidget);
        final button = tester.widget<AppProviderButton>(
          connectButton(SocialProvider.apple),
        );
        expect(button.onPressed, isNull);
        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);
        verifyNever(() => fake.start(any()));
      });

      testWidgets("ST.7: another account's provider is the error bar", (
        tester,
      ) async {
        final cubit = await open(tester, locale: lang);
        when(() => fake.connectUseCase(any())).thenAnswer(
          (_) async => const Right(LinkLinkedElsewhere()),
        );

        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);
        await tester.enterText(find.byType(EditableText), 'pw');
        await tester.tap(find.widgetWithText(AppButton, l10n.connectedConnect));
        await settle(tester);

        expect(tester.takeException(), isNull);
        expect(cubit.state.step, ConnectStep.idle);
        expect(find.byType(ConnectPasswordSheet), findsNothing);
        expect(find.text(l10n.socialLinkedElsewhereApple), findsOneWidget);
        expect(connectButton(SocialProvider.apple), findsOneWidget);
      });

      // The device check of Phase 12: the reply came 1.4 s after Connect, so
      // a busy frame was drawn first and the sheet must still close.
      for (final (name, outcome) in [
        ('ST.6', LinkSignedIn(sampleSession)),
        ('ST.7', const LinkLinkedElsewhere()),
      ]) {
        testWidgets('$name: a slow reply still closes the sheet', (
          tester,
        ) async {
          final cubit = await open(tester, locale: lang);
          final reply = Completer<Either<Failure, LinkOutcome>>();
          when(
            () => fake.connectUseCase(any()),
          ).thenAnswer((_) => reply.future);

          await tester.tap(connectButton(SocialProvider.apple));
          await settle(tester);
          await tester.enterText(find.byType(EditableText), 'pw');
          await tester.tap(
            find.widgetWithText(AppButton, l10n.connectedConnect),
          );
          await settle(tester);
          expect(cubit.state.step, ConnectStep.connecting);

          reply.complete(Right(outcome));
          await settle(tester);

          expect(tester.takeException(), isNull);
          expect(cubit.state.step, ConnectStep.idle);
          expect(find.byType(ConnectPasswordSheet), findsNothing);
          await tester.pump(const Duration(seconds: 5));
          await settle(tester);
        });
      }

      testWidgets('a failed provider sheet is the general bar', (tester) async {
        await open(tester, locale: lang);
        when(() => fake.start(any())).thenAnswer(
          (_) async => const ConnectStartFailed(SocialSignInFailure.unknown),
        );

        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);

        expect(find.text(l10n.connectedFailed('Apple')), findsOneWidget);
      });

      testWidgets('ST.5: Connect opens the provider, then the password '
          'sheet over the page, with the row spinning', (tester) async {
        await open(tester, locale: lang);

        await tester.tap(connectButton(SocialProvider.apple));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(find.byType(ConnectPasswordSheet), findsOneWidget);
        expect(find.text(l10n.connectedSheetTitle('Apple')), findsOneWidget);
        expect(find.text(l10n.connectedSheetBodyApple), findsOneWidget);
        expect(find.text(l10n.authPasswordLabel), findsOneWidget);
        expect(
          find.widgetWithText(AppButton, l10n.connectedConnect),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(AppButton, l10n.actionCancel),
          findsOneWidget,
        );
        expect(
          tester
              .widget<AppProviderButton>(connectButton(SocialProvider.apple))
              .isLoading,
          isTrue,
        );
      });

      testWidgets('the Google sheet says Google', (tester) async {
        await open(
          tester,
          methods: const SignInMethods(),
          available: _android,
          locale: lang,
        );

        await tester.tap(connectButton(SocialProvider.google));
        await settle(tester);

        expect(find.text(l10n.connectedSheetTitle('Google')), findsOneWidget);
        expect(find.text(l10n.connectedSheetBodyGoogle), findsOneWidget);
      });

      testWidgets('ST.6: the right password connects, closes the sheet, '
          'shows the toast and the row turns Connected', (tester) async {
        await open(tester, locale: lang);
        fake.answerMethods(const SignInMethods(google: true, apple: true));

        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);
        await tester.enterText(find.byType(EditableText), ' pass word ');
        await tester.tap(find.widgetWithText(AppButton, l10n.connectedConnect));
        await settle(tester);

        expect(tester.takeException(), isNull);
        verify(
          () => fake.connectUseCase(
            const ConnectProviderParams(
              grant: ConnectGrant(
                provider: SocialProvider.apple,
                idToken: FakeConnectedAccounts.grantToken,
                providerEmail: 'layla@gmail.com',
              ),
              password: ' pass word ',
            ),
          ),
        ).called(1);
        expect(find.byType(ConnectPasswordSheet), findsNothing);
        expect(find.text(l10n.connectedDone('Apple')), findsOneWidget);
        expect(find.text(l10n.connectedStatus), findsNWidgets(3));
        expect(connectButton(SocialProvider.apple), findsNothing);
        // What Apple shared shows for this visit.
        expect(find.text(ltr('layla@gmail.com')), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await settle(tester);
      });

      testWidgets('a wrong password keeps the sheet open with the message '
          'and an empty field', (tester) async {
        await open(tester, locale: lang);
        when(() => fake.connectUseCase(any())).thenAnswer(
          (_) async => const Right(LinkWrongPassword()),
        );

        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);
        await tester.enterText(find.byType(EditableText), 'nope');
        await tester.tap(find.widgetWithText(AppButton, l10n.connectedConnect));
        await settle(tester);

        expect(tester.takeException(), isNull);
        expect(find.byType(ConnectPasswordSheet), findsOneWidget);
        expect(find.text(l10n.connectedWrongPassword), findsOneWidget);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          isEmpty,
        );
      });

      testWidgets('the field emptied by a wrong password was not left, so '
          'typing and erasing shows no empty-field error', (tester) async {
        await open(tester, locale: lang);
        final gate = Completer<Either<Failure, LinkOutcome>>();
        when(
          () => fake.connectUseCase(any()),
        ).thenAnswer((_) => gate.future);

        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);
        await tester.enterText(find.byType(EditableText), 'nope');
        await tester.tap(find.widgetWithText(AppButton, l10n.connectedConnect));
        // The field is disabled while the request runs.
        await settle(tester);
        gate.complete(const Right(LinkWrongPassword()));
        await settle(tester);

        await tester.enterText(find.byType(EditableText), 'a');
        await tester.pump();
        await tester.enterText(find.byType(EditableText), '');
        await settle(tester);

        expect(find.text(l10n.errorPasswordEmpty), findsNothing);
      });

      testWidgets('an empty password says so and sends nothing', (
        tester,
      ) async {
        await open(tester, locale: lang);

        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);
        await tester.tap(find.widgetWithText(AppButton, l10n.connectedConnect));
        await settle(tester);

        expect(find.text(l10n.errorPasswordEmpty), findsOneWidget);
        verifyNever(() => fake.connectUseCase(any()));
      });

      testWidgets('a wait on the change-password count shows the countdown '
          'on a disabled Connect', (tester) async {
        final start = DateTime.utc(2026, 12, 11, 9);
        await open(tester, locale: lang);
        fake.now = () => start;
        when(() => fake.getAttempts(any())).thenAnswer(
          (_) async => Right(
            ChangePasswordAttempts(
              waitUntil: start.add(const Duration(seconds: 30)),
            ),
          ),
        );

        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);

        expect(tester.takeException(), isNull);
        final wait = find.widgetWithText(
          AppButton,
          l10n.signInWaitCountdown(30),
        );
        expect(wait, findsOneWidget);
        expect(tester.widget<AppButton>(wait).onPressed, isNull);
        expect(
          find.widgetWithText(AppButton, l10n.connectedConnect),
          findsNothing,
        );
      });

      testWidgets('Cancel closes the sheet, links nothing and signs out of '
          'the provider', (tester) async {
        final cubit = await open(tester, locale: lang);

        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);
        await tester.tap(find.widgetWithText(AppButton, l10n.actionCancel));
        await settle(tester);

        expect(find.byType(ConnectPasswordSheet), findsNothing);
        expect(cubit.state.step, ConnectStep.idle);
        verify(() => fake.discard()).called(1);
        verifyNever(() => fake.connectUseCase(any()));
        expect(find.text(l10n.connectedStatus), findsNWidgets(2));
      });

      testWidgets('the system back closes the sheet like Cancel', (
        tester,
      ) async {
        final cubit = await open(tester, locale: lang);

        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);
        await tester.binding.handlePopRoute();
        await settle(tester);

        expect(find.byType(ConnectPasswordSheet), findsNothing);
        expect(cubit.state.step, ConnectStep.idle);
        verify(() => fake.discard()).called(1);
        expect(backs, 0, reason: 'the page stays');
      });

      testWidgets('a closed provider sheet shows nothing', (tester) async {
        await open(tester, locale: lang);
        when(
          () => fake.start(any()),
        ).thenAnswer((_) async => const ConnectStartCancelled());

        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);

        expect(find.byType(ConnectPasswordSheet), findsNothing);
        expect(find.byType(AppBanner), findsNothing);
      });

      testWidgets('the password sheet scrolls above the keyboard (PTS 1)', (
        tester,
      ) async {
        await open(tester, locale: lang);
        await tester.tap(connectButton(SocialProvider.apple));
        await settle(tester);

        setKeyboard(tester, open: true);
        await settle(tester);

        expect(tester.takeException(), isNull);
        final field = find.byType(AppPasswordField);
        await tester.ensureVisible(field);
        await settle(tester);
        expectVisible(tester, field);
      });

      testWidgets('Back calls back; the targets are labelled and 48 × 48 '
          '(PTS 3)', (tester) async {
        await open(tester, locale: lang);

        await expectAccessibleTargets(tester);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        expect(backs, 1);
      });
    });
  }

  testWidgets('at the design size the rows fit as the frame draws them', (
    tester,
  ) async {
    await open(tester, largeText: false);

    expect(tester.takeException(), isNull);
    expect(find.byType(ConnectedAccountsPage), findsOneWidget);
  });

  testWidgets('without a session read the page draws only its bar', (
    tester,
  ) async {
    fake = FakeConnectedAccounts();
    when(
      () => fake.getMethods(any()),
    ).thenAnswer((_) async => const Right(null));
    final cubit = fake.cubit();
    addTearDown(cubit.close);
    await cubit.load();
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );

    await pumpAuthPage(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<ConnectedAccountsCubit>.value(value: cubit),
          BlocProvider<ConnectivityCubit>.value(value: connectivity),
        ],
        child: ConnectedAccountsPage(student: sampleStudent, onBack: () {}),
      ),
    );

    expect(find.byType(AppCard), findsNothing);
  });
}
