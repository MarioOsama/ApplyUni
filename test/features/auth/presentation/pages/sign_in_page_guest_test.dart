import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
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
import '../../sign_in_test_setup.dart';
import 'auth_page_harness.dart';
import 'social_page_stub.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

/// "Continue as guest" on Sign in (T065, A.5, FR-030).
void main() {
  late FakeSignIn fake;
  late int guests;

  setUp(() {
    fake = FakeSignIn();
    guests = 0;
  });

  /// Sign in over the fake use cases, made in the test body (its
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
        BlocProvider<SignInCubit>(
          create: (_) {
            final cubit = fake.cubit();
            unawaited(cubit.init());
            return cubit;
          },
        ),
      ],
      child: SignInPage(
        isRoot: true,
        onBack: () {},
        onForgotPassword: (_) {},
        onCreateAccount: () {},
        onContinueAsGuest: () => guests++,
        onSocialPending: (_) async {},
      ),
    );
  }

  Finder guestButton(AppLocalizations l10n) =>
      find.widgetWithText(AppButton, l10n.authContinueAsGuest);

  for (final lang in authLocales) {
    final l10n = _l10n(lang);

    testWidgets('${lang.languageCode}: at the bottom of the screen, under '
        'the way to Create an account, as a navy text button', (tester) async {
      await tester.pumpApp(page(), locale: lang);

      expect(
        tester.widget<Text>(find.text(l10n.authContinueAsGuest)).style?.color,
        AppColors.navy,
        reason: 'a quiet action, not a link',
      );
      final create = tester.getRect(find.text(l10n.signInCreateAccountLink));
      final guest = tester.getRect(guestButton(l10n));
      expect(guest.top, greaterThan(create.bottom));
      // The Spacer takes the room left: the button sits near the bottom of
      // the screen, not right under the form (A.5).
      final screen = tester.getSize(find.byType(SignInPage)).height;
      expect(screen - guest.bottom, lessThan(guest.top - create.bottom));
      expect(
        guest.center.dx,
        closeTo(tester.getCenter(find.byType(SignInPage)).dx, 1),
      );
    });

    testWidgets('${lang.languageCode}: PTS 1, it is reached by scrolling '
        'at 360 × 640 × 1.3, with no overflow', (tester) async {
      await pumpAuthPage(tester, page(), locale: lang);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(guestButton(l10n));
      await tester.pumpAndSettle();
      expectVisible(tester, guestButton(l10n));
      await tester.tap(guestButton(l10n));
      expect(guests, 1);
    });
  }

  testWidgets('a tap calls onContinueAsGuest once', (tester) async {
    final l10n = AppLocalizationsEn();
    await tester.pumpApp(page());

    await tester.tap(guestButton(l10n));
    await tester.pumpAndSettle();

    expect(guests, 1);
  });

  testWidgets('disabled while a sign-in is in progress, so a guest tap '
      "can't race the session", (tester) async {
    final l10n = AppLocalizationsEn();
    final reply = Completer<Either<Failure, SignInOutcome>>();
    when(() => fake.signIn(any())).thenAnswer((_) => reply.future);
    await tester.pumpApp(page());
    await tester.enterText(
      find.byType(TextField).first,
      'student@example.com',
    );
    await tester.enterText(find.byType(TextField).last, 'secret1');
    await tester.tap(find.widgetWithText(AppButton, l10n.signInButton));
    await tester.pump();

    expect(tester.widget<AppButton>(guestButton(l10n)).onPressed, isNull);
    await tester.tap(guestButton(l10n), warnIfMissed: false);
    expect(guests, 0);

    reply.complete(Right(SignedIn(sampleSession)));
    await tester.pumpAndSettle();
  });
}
