// Spec 009's routes outside the tab roots (T023, contracts/ui-routes.md), on
// the real guard over their placeholder pages: who may open each, and where
// the others go.
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/profile_routes.dart';
import 'package:apply_uni_app/app/router/route_placeholder_page.dart';
import 'package:apply_uni_app/app/router/social_flow_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/confirm_identity_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/delete_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:apply_uni_app/features/contact/presentation/pages/contact_page.dart';
import 'package:apply_uni_app/features/contact/presentation/widgets/contact_reach_directly.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/connected_accounts_page.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_details_page.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_samples.dart';
import '../../features/auth/delete_account_test_setup.dart';
import '../../features/contact/contact_test_setup.dart';
import '../../features/profile/connected_accounts_test_setup.dart';
import '../../helpers/fake_profile.dart';
import '../../helpers/fake_reach_us.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const _signedIn = AuthState.authenticated(student: sampleStudent);
const _guest = AuthState.guest();
const _signedOut = AuthState.unauthenticated();

void main() {
  late GoRouter router;

  Future<void> open(
    WidgetTester tester,
    String location, {
    required AuthState session,
    Locale locale = const Locale('en'),
  }) async {
    final guard = AuthGuard(
      authState: () => session,
      onboarding: OnboardingStatus(seen: true),
      isDevFlavor: false,
    );
    router = GoRouter(
      initialLocation: location,
      redirect: guard.redirect,
      routes: [
        for (final path in [AppRoutes.explorePath, AppRoutes.signInPath])
          GoRoute(path: path, builder: (_, _) => Text('stub $path')),
        // Nothing is pending: Complete your account has its own tests.
        ...SocialFlowRoutes.rootRoutes(pending: SocialSignInSession.new),
        ...ProfileRoutes.rootRoutes(),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(router, authState: session, locale: locale);
  }

  String uri() => router.routerDelegate.currentConfiguration.uri.toString();

  group('Connected accounts (spec 009 US9)', () {
    setUp(() {
      final connectivity = MockConnectivityCubit();
      whenListen(
        connectivity,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(),
      );
      sl.registerFactory<ConnectivityCubit>(() => connectivity);
      registerFakeConnectedAccounts(sl);
      addTearDown(sl.reset);
    });

    testWidgets("opens for a signed-in student, with the account's email", (
      tester,
    ) async {
      await open(
        tester,
        AppRoutes.connectedAccountsPath,
        session: _signedIn,
      );

      expect(uri(), AppRoutes.connectedAccountsPath);
      expect(find.byType(ConnectedAccountsPage), findsOneWidget);
      expect(find.text(_en.connectedTitle), findsWidgets);
      expect(find.text(ltr(sampleStudent.email)), findsOneWidget);
    });

    testWidgets('sends a guest to Sign in, returning here', (tester) async {
      await open(tester, AppRoutes.connectedAccountsPath, session: _guest);

      expect(
        uri(),
        AppRoutes.withFrom(
          AppRoutes.signInPath,
          AppRoutes.connectedAccountsPath,
        ),
      );
      expect(find.byType(ConnectedAccountsPage), findsNothing);
    });

    testWidgets('is titled in Arabic', (tester) async {
      final ar = lookupAppLocalizations(const Locale('ar'));
      await open(
        tester,
        AppRoutes.connectedAccountsPath,
        session: _signedIn,
        locale: const Locale('ar'),
      );

      expect(find.text(ar.connectedTitle), findsWidgets);
    });
  });

  group('Delete account (spec 009 US4)', () {
    setUp(() {
      final connectivity = MockConnectivityCubit();
      whenListen(
        connectivity,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(),
      );
      sl.registerFactory<ConnectivityCubit>(() => connectivity);
      registerFakeDeleteAccount(sl);
      addTearDown(sl.reset);
    });

    testWidgets('AD.1 opens for a signed-in student', (tester) async {
      await open(tester, AppRoutes.deleteAccountPath, session: _signedIn);

      expect(uri(), AppRoutes.deleteAccountPath);
      expect(find.byType(DeleteAccountPage), findsOneWidget);
      expect(find.text(_en.deleteAccountHeading), findsOneWidget);
    });

    testWidgets('the identity step opens for a signed-in student', (
      tester,
    ) async {
      await open(
        tester,
        AppRoutes.deleteAccountConfirmPath,
        session: _signedIn,
      );

      expect(uri(), AppRoutes.deleteAccountConfirmPath);
      expect(find.byType(ConfirmIdentityPage), findsOneWidget);
      expect(find.text(_en.deleteAccountConfirmTitle), findsWidgets);
    });

    for (final path in [
      AppRoutes.deleteAccountPath,
      AppRoutes.deleteAccountConfirmPath,
    ]) {
      testWidgets('$path sends a guest to Sign in, returning here', (
        tester,
      ) async {
        await open(tester, path, session: _guest);

        expect(uri(), AppRoutes.withFrom(AppRoutes.signInPath, path));
        expect(find.byType(DeleteAccountPage), findsNothing);
        expect(find.byType(ConfirmIdentityPage), findsNothing);
      });
    }
  });

  group('Profile details (spec 009 US5)', () {
    setUp(() {
      registerFakeProfile();
      addTearDown(sl.reset);
    });

    testWidgets('opens the view-only details for a signed-in student', (
      tester,
    ) async {
      await open(tester, AppRoutes.profileDetailsPath, session: _signedIn);

      expect(uri(), AppRoutes.profileDetailsPath);
      expect(find.byType(ProfileDetailsPage), findsOneWidget);
      expect(find.byType(RoutePlaceholderPage), findsNothing);
      expect(find.text(_en.profileDetailsTitle), findsOneWidget);
      expect(find.textContaining('student@example.com'), findsOneWidget);
    });

    testWidgets('sends a guest to Sign in, returning here', (tester) async {
      await open(tester, AppRoutes.profileDetailsPath, session: _guest);

      expect(
        uri(),
        AppRoutes.withFrom(AppRoutes.signInPath, AppRoutes.profileDetailsPath),
      );
      expect(find.byType(ProfileDetailsPage), findsNothing);
    });

    testWidgets('Contact us opens the form route', (tester) async {
      final connectivity = MockConnectivityCubit();
      whenListen(
        connectivity,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(),
      );
      sl.registerFactory<ConnectivityCubit>(() => connectivity);
      registerFakeContact();
      addTearDown(sl.reset);
      await open(tester, AppRoutes.profileDetailsPath, session: _signedIn);

      final contact = find.widgetWithText(
        AppButton,
        _en.profileDetailsContactButton,
      );
      await tester.ensureVisible(contact);
      await tester.tap(contact);
      await tester.pumpAndSettle();

      // A pushed route: the router's state, not its base configuration.
      expect(router.routerDelegate.state.uri.toString(), AppRoutes.contactPath);
      expect(find.byType(ContactPage), findsOneWidget);
    });
  });

  group('Contact us (spec 009 US7)', () {
    setUp(() {
      final connectivity = MockConnectivityCubit();
      whenListen(
        connectivity,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(),
      );
      sl.registerFactory<ConnectivityCubit>(() => connectivity);
      registerFakeContact();
      addTearDown(sl.reset);
    });

    testWidgets('opens for a guest, with "Or reach us directly"', (
      tester,
    ) async {
      await open(tester, AppRoutes.contactPath, session: _guest);

      expect(uri(), AppRoutes.contactPath);
      expect(find.byType(ContactPage), findsOneWidget);
      expect(find.text(_en.contactTitle), findsWidgets);
      expect(find.byType(ContactReachDirectly), findsOneWidget);
    });

    testWidgets('Call opens the call sheet, and the pick dials (US8)', (
      tester,
    ) async {
      final platform = registerFakeReachUs(sl);
      await open(tester, AppRoutes.contactPath, session: _guest);

      await tester.ensureVisible(find.text(_en.contactDirectCall));
      await tester.tap(find.text(_en.contactDirectCall));
      await tester.pumpAndSettle();
      expect(find.byType(ReachUsSheet), findsOneWidget);
      await tester.tap(find.byType(AppListRow).first);
      await tester.pumpAndSettle();

      expect(find.byType(ReachUsSheet), findsNothing);
      expect(platform.launches.single.$1, 'tel:+97145850528');
    });

    testWidgets('WhatsApp that cannot open shows the CT.8 toast over the '
        'form (US8)', (tester) async {
      final platform = registerFakeReachUs(sl)..result = false;
      await open(tester, AppRoutes.contactPath, session: _signedIn);

      await tester.ensureVisible(find.text(_en.reachUsWhatsApp));
      await tester.tap(find.text(_en.reachUsWhatsApp));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppListRow).first);
      await tester.pumpAndSettle();

      expect(platform.launches, hasLength(1));
      expect(
        find.text(_en.reachUsCouldNotOpen(_en.reachUsWhatsApp)),
        findsOneWidget,
      );
      expect(uri(), AppRoutes.contactPath);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('Email opens the mail app (US8)', (tester) async {
      final platform = registerFakeReachUs(sl);
      await open(tester, AppRoutes.contactPath, session: _guest);

      await tester.ensureVisible(find.text(_en.contactDirectEmail));
      await tester.tap(find.text(_en.contactDirectEmail));
      await tester.pumpAndSettle();

      expect(platform.launches.single.$1, 'mailto:contact@applyuni.com');
    });

    testWidgets('opens for a signed-in student', (tester) async {
      await open(tester, AppRoutes.contactPath, session: _signedIn);

      expect(uri(), AppRoutes.contactPath);
      expect(find.byType(ContactPage), findsOneWidget);
    });
  });

  group('the in-flow link screens', () {
    // They need a pending sign-in that wants a link (their own tests cover
    // the screens): with nothing pending a student lands on Sign in.
    for (final path in [
      AppRoutes.linkAccountPath,
      AppRoutes.linkExistingPath,
    ]) {
      for (final (label, session) in [
        ('a signed-out student', _signedOut),
        ('a guest', _guest),
      ]) {
        testWidgets('$path with nothing pending opens Sign in for $label', (
          tester,
        ) async {
          await open(tester, path, session: session);

          expect(uri(), AppRoutes.signInPath);
        });
      }

      testWidgets('$path is left by a signed-in student, to Explore', (
        tester,
      ) async {
        await open(tester, path, session: _signedIn);

        // Public, so the guard moves a signed-in student off it; and since
        // it is never a return path, `from` can't bring the student back.
        expect(uri(), AppRoutes.explorePath);
      });
    }
  });

  testWidgets('/complete-account with no pending sign-in opens Sign in', (
    tester,
  ) async {
    await open(tester, AppRoutes.completeAccountPath, session: _guest);

    expect(uri(), AppRoutes.signInPath);
  });

  testWidgets('/complete-account is left by a signed-in student, to '
      'Explore', (tester) async {
    await open(tester, AppRoutes.completeAccountPath, session: _signedIn);

    expect(uri(), AppRoutes.explorePath);
  });
}
