/// Shared setup for the Google and Apple sign-in goldens (spec 009, T033).
///
/// Goldens run only on Linux: Windows and macOS rasterize text and
/// anti-aliasing differently, so a baseline made there never matches CI
/// (research R16).
///
/// The matrix is the two extremes of the page test standard: the design frame
/// (402 x 874 at text scale 1.0) and the smallest phone with large text
/// (360 x 640 at 1.3), each in English and Arabic.
library;

import 'dart:async';
import 'dart:io';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/welcome_picture.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/presentation/pages/social_page_stub.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../features/auth/sign_up_test_setup.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

/// True off Linux, where goldens are skipped.
final bool goldenSkip = !Platform.isLinux;

/// One screen and text scale a frame is drawn at, with the suffix its PNGs
/// carry.
typedef GoldenLayout = (Size size, double scale, String suffix);

/// The two extremes (see the library comment).
const List<GoldenLayout> goldenLayouts = [
  (Size(402, 874), 1.0, '402x874_1_0'),
  (Size(360, 640), 1.3, '360x640_1_3'),
];

/// Hides the debug banner, which would otherwise be painted in a corner of
/// every full-screen capture.
void initGolden() => WidgetsApp.debugAllowBannerOverride = false;

/// Registers one `testWidgets` per language and layout for the frame [name];
/// the PNG is `goldens/<name>_<language>_<suffix>.png`.
///
/// [run] pumps the frame.
void goldenMatrix(
  String name,
  Future<void> Function(WidgetTester tester, Locale locale, GoldenLayout l) run,
) {
  for (final language in ['en', 'ar']) {
    for (final layout in goldenLayouts) {
      testWidgets(
        '$name golden ($language, ${layout.$3})',
        (tester) async {
          await run(tester, Locale(language), layout);
          expect(tester.takeException(), isNull, reason: 'overflow or error');
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/${name}_${language}_${layout.$3}.png'),
          );
          // Ends every timer and animation the frame started.
          await tester.pumpWidget(const SizedBox.shrink());
        },
        skip: goldenSkip,
      );
    }
  }
}

/// The page under test.
enum GoldenPage {
  /// Welcome (A.1).
  welcome,

  /// Create account (A.3).
  createAccount,

  /// Sign in (A.5; A.16, A.21 and A.22 are its states).
  signIn,
}

/// Pumps [page] over a stub social cubit holding [state], on iPhone, so both
/// buttons show.
///
/// [settle] false pumps one frame and 300 ms more, for the spinner, which
/// never settles.
Future<void> pumpSocialGolden(
  WidgetTester tester,
  GoldenPage page,
  SocialSignInState state, {
  required Locale locale,
  required GoldenLayout layout,
  bool settle = true,
}) async {
  final social = stubSocialCubit(state: state);
  final connectivity = MockConnectivityCubit();
  whenListen(
    connectivity,
    const Stream<ConnectivityState>.empty(),
    initialState: const ConnectivityState(),
  );
  final localeCubit = MockLocaleCubit();
  whenListen(
    localeCubit,
    const Stream<LocaleState>.empty(),
    initialState: const LocaleState(),
  );
  final auth = testAuthBloc(const AuthState.unauthenticated());
  addTearDown(auth.close);

  final providers = <BlocProvider<dynamic>>[
    BlocProvider<AuthBloc>.value(value: auth),
    BlocProvider<LocaleCubit>.value(value: localeCubit),
    BlocProvider<ConnectivityCubit>.value(value: connectivity),
    BlocProvider<SocialSignInCubit>.value(value: social),
  ];
  final Widget child;
  switch (page) {
    case GoldenPage.welcome:
      child = WelcomePage(
        onStart: () {},
        onHaveAccount: () {},
        onSocialPending: (_) async {},
      );
    case GoldenPage.createAccount:
      providers.add(
        BlocProvider<SignUpCubit>(
          create: (_) {
            final cubit = FakeSignUp().cubit();
            unawaited(cubit.init());
            return cubit;
          },
        ),
      );
      child = SignUpPage(
        isRoot: false,
        step: 3,
        onBack: () {},
        onSignIn: () {},
        onContinueAsGuest: () {},
        openLink: (_) async => true,
        onSocialPending: (_) async {},
      );
    case GoldenPage.signIn:
      providers.add(
        BlocProvider<SignInCubit>(
          create: (_) {
            final cubit = FakeSignIn().cubit();
            unawaited(cubit.init(prefillEmail: 'layla@example.com'));
            return cubit;
          },
        ),
      );
      child = SignInPage(
        isRoot: false,
        onBack: () {},
        onForgotPassword: (_) {},
        onCreateAccount: () {},
        onContinueAsGuest: () {},
        onSocialPending: (_) async {},
      );
  }

  await tester.pumpApp(
    MultiBlocProvider(providers: providers, child: child),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
    settle: settle,
  );
  if (page == GoldenPage.welcome) {
    // The bundled logo and mark otherwise paint nothing in the first frame.
    for (final image in [WelcomePage.logo, WelcomePicture.mark]) {
      await tester.runAsync(
        () => precacheImage(image, tester.element(find.byType(WelcomePage))),
      );
    }
    await tester.pump();
  }
  if (!settle) await tester.pump(const Duration(milliseconds: 300));
}
