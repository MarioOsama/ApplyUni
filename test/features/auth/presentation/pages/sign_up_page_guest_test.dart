import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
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

/// "Not ready? Continue as guest" on Create account (T065, A.3, FR-030).
void main() {
  late FakeSignUp fake;
  late int guests;

  setUp(() {
    fake = FakeSignUp();
    guests = 0;
  });

  /// Create account over the fake use cases, made in the test body (its
  /// fake-async zone).
  Widget page() {
    final auth = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(auth.close);
    final locale = MockLocaleCubit();
    whenListen(
      locale,
      const Stream<LocaleState>.empty(),
      initialState: const LocaleState(),
    );
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<LocaleCubit>.value(value: locale),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        BlocProvider<SocialSignInCubit>.value(value: stubSocialCubit()),
        BlocProvider<SignUpCubit>(
          create: (_) {
            final cubit = fake.cubit();
            unawaited(cubit.init());
            return cubit;
          },
        ),
      ],
      child: SignUpPage(
        isRoot: true,
        onBack: () {},
        onSignIn: () {},
        onContinueAsGuest: () => guests++,
        openLink: (_) async => true,
        onSocialPending: (_) async {},
      ),
    );
  }

  Finder guestButton(AppLocalizations l10n) =>
      find.widgetWithText(AppButton, l10n.authContinueAsGuest);

  for (final lang in authLocales) {
    final l10n = _l10n(lang);

    testWidgets('${lang.languageCode}: "${l10n.signUpNotReady}" and a navy '
        'text button, last, under the way to Sign in (A.3)', (
      tester,
    ) async {
      await tester.pumpApp(page(), locale: lang);

      final question = tester.getRect(find.text(l10n.signUpNotReady));
      final guest = tester.getRect(guestButton(l10n));
      expect((question.center.dy - guest.center.dy).abs(), lessThan(24));
      expect(
        guest.top,
        greaterThan(tester.getRect(find.byType(ConsentLine)).bottom),
      );
      expect(
        guest.top,
        greaterThan(tester.getRect(find.text(l10n.signUpHaveAccount)).bottom),
      );
      expect(
        tester.widget<Text>(find.text(l10n.authContinueAsGuest)).style?.color,
        AppColors.navy,
      );
    });

    testWidgets('${lang.languageCode}: PTS 1, no overflow at 360 × 640 × '
        '1.3; it scrolls into view and works', (tester) async {
      await pumpAuthPage(tester, page(), locale: lang);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(guestButton(l10n));
      await tester.pumpAndSettle();
      expectVisible(tester, guestButton(l10n));
      await tester.tap(guestButton(l10n));
      expect(guests, 1);
    });
  }

  testWidgets('ignored while the account is being created', (tester) async {
    final l10n = AppLocalizationsEn();
    final reply = Completer<Either<Failure, CreateAccountOutcome>>();
    when(() => fake.createAccount(any())).thenAnswer((_) => reply.future);
    await tester.pumpApp(page());
    Finder input(String label) => find.descendant(
      of: find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate(
          (w) =>
              w is AppTextField || w is AppPasswordField || w is AppPhoneField,
        ),
      ),
      matching: find.byType(TextField),
    );
    await tester.enterText(input(l10n.signUpFirstNameLabel), 'Test');
    await tester.enterText(input(l10n.signUpLastNameLabel), 'Student');
    await tester.enterText(input(l10n.authEmailLabel), 'student@example.com');
    await tester.enterText(input(l10n.signUpPhoneLabel), '1000000000');
    await tester.enterText(input(l10n.authPasswordLabel), 'Pa55 word');
    await tester.ensureVisible(
      find.widgetWithText(AppButton, l10n.signUpButton),
    );
    await tester.tap(find.widgetWithText(AppButton, l10n.signUpButton));
    await tester.pump();
    verify(() => fake.createAccount(any())).called(1);

    await tester.ensureVisible(guestButton(l10n));
    await tester.tap(guestButton(l10n));
    expect(guests, 0);

    reply.complete(Right(AccountCreated(sampleSession)));
    await tester.pumpAndSettle();
  });
}
