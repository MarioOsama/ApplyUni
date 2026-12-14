import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account_result.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/confirm_identity_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/delete_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/delete_account_test_setup.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_profile.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_documents.dart';
import '../../helpers/pump_app.dart';

/// Delete account, from Profile to Welcome (spec 009 T056, US4): the real
/// router and session over a mocked deletion.
void main() {
  final en = AppLocalizationsEn();
  const signedIn = AuthState.authenticated(student: sampleStudent);
  late AuthBloc auth;
  late FakeDeleteAccount fake;

  setUp(() {
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivity);
    registerFakeExplore();
    registerNoDocuments();
    registerFakeProfile();
    addTearDown(() => sl.unregister<ConnectivityCubit>());
    addTearDown(unregisterFakeExplore);
    fake = registerFakeDeleteAccount(sl);
    registerQuietSocialSignIn(sl);
  });

  Future<GoRouter> pumpRouter(WidgetTester tester) async {
    auth = testAuthBloc(signedIn);
    addTearDown(auth.close);
    final refresh = AuthRefresh(auth);
    addTearDown(refresh.dispose);
    final router = AppRouter.create(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      guards: [
        AuthGuard(
          authState: () => auth.state,
          // Onboarding was seen: a deleted account must still land on
          // Welcome, not on onboarding again.
          onboarding: OnboardingStatus(seen: true),
          isDevFlavor: false,
        ),
      ],
      refreshListenable: refresh,
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: auth, child: app),
    );
    return router;
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).first;
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> toIdentityStep(WidgetTester tester, GoRouter router) async {
    router.go(AppRoutes.profilePath);
    await tester.pumpAndSettle();
    await tapText(tester, isolate(en.deleteAccountTitle));
    expect(find.byType(DeleteAccountPage), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);

    await tapText(tester, en.deleteAccountContinue);
    await tapText(tester, en.deleteAccountSheetConfirm);
    expect(find.byType(ConfirmIdentityPage), findsOneWidget);
    expect(router.state.uri.toString(), AppRoutes.deleteAccountConfirmPath);
    // The account's email is not in the address.
    expect(router.state.uri.toString(), isNot(contains('example.com')));
  }

  Finder field() => find.descendant(
    of: find.byType(AppPasswordField),
    matching: find.byType(TextField),
  );

  testWidgets('a deletion ends on Welcome with the confirmation, once, and '
      'with no onboarding in between', (tester) async {
    final router = await pumpRouter(tester);
    await toIdentityStep(tester, router);

    await tester.enterText(field(), 'Pa ss-1');
    await tester.pump();
    await tapText(tester, en.deleteAccountButton);

    expect(find.byType(WelcomePage), findsOneWidget);
    expect(router.state.uri.path, AppRoutes.welcomePath);
    expect(find.text(en.deleteAccountDone), findsOneWidget);
    // Shown once: the reason is taken by the notice.
    expect(auth.state, const AuthState.unauthenticated());
  });

  testWidgets('a wrong password stays on the step and the student is still '
      'signed in', (tester) async {
    when(() => fake.deleteAccount(any())).thenAnswer(
      (_) async => const Right(DeleteAccountWrongPassword()),
    );
    final router = await pumpRouter(tester);
    await toIdentityStep(tester, router);

    await tester.enterText(field(), 'nope');
    await tester.pump();
    await tapText(tester, en.deleteAccountButton);

    expect(find.text(en.deleteAccountWrongPassword), findsOneWidget);
    expect(auth.state, signedIn);
    expect(find.byType(WelcomePage), findsNothing);
  });

  testWidgets('a failure stays on the step, signed in, and a retry '
      'deletes', (tester) async {
    when(() => fake.deleteAccount(any())).thenAnswer(
      (_) async => const Left(Failure.server(statusCode: 500)),
    );
    final router = await pumpRouter(tester);
    await toIdentityStep(tester, router);

    await tester.enterText(field(), 'right');
    await tester.pump();
    await tapText(tester, en.deleteAccountButton);
    expect(find.text(en.deleteAccountFailed), findsOneWidget);
    expect(auth.state, signedIn);

    when(() => fake.deleteAccount(any())).thenAnswer(
      (_) async => const Right(DeleteAccountDone()),
    );
    await tapText(tester, en.deleteAccountButton);

    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('"Keep my account" and Cancel return to Profile, signed in', (
    tester,
  ) async {
    final router = await pumpRouter(tester);
    router.go(AppRoutes.profilePath);
    await tester.pumpAndSettle();
    await tapText(tester, isolate(en.deleteAccountTitle));

    await tapText(tester, en.deleteAccountKeep);
    expect(router.state.uri.path, AppRoutes.profilePath);

    await toIdentityStep(tester, router);
    await tapText(tester, en.actionCancel);
    expect(router.state.uri.path, AppRoutes.profilePath);
    expect(auth.state, signedIn);
  });

  testWidgets('back from the identity step returns to Delete account', (
    tester,
  ) async {
    final router = await pumpRouter(tester);
    await toIdentityStep(tester, router);

    await tester.tap(find.bySemanticsLabel(en.actionBack));
    await tester.pumpAndSettle();

    expect(find.byType(DeleteAccountPage), findsOneWidget);
    expect(router.state.uri.path, AppRoutes.deleteAccountPath);
  });
}
