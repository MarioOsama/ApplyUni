// Complete your account's route (spec 009 T037, contracts/ui-routes.md): the
// in-flow guard on the pending sign-in, and the page the route builds.
import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/recovery_email_handoff.dart';
import 'package:apply_uni_app/app/router/social_flow_routes.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/complete_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_existing_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/complete_account_test_setup.dart';
import '../../features/auth/link_account_test_setup.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const _guest = AuthState.guest();

void main() {
  late GoRouter router;
  late FakeCompleteAccount fake;
  late FakeLinkAccount link;
  late RecoveryEmailHandoff handoff;

  setUp(() {
    fake = FakeCompleteAccount();
    // The same pending sign-in, which the link screens read too.
    link = FakeLinkAccount(holder: fake.session);
    handoff = RecoveryEmailHandoff();
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl
      ..registerFactory<CompleteAccountCubit>(fake.cubit)
      ..registerFactory<LinkAccountCubit>(link.accountCubit)
      ..registerFactory<LinkExistingCubit>(link.existingCubit)
      ..registerFactory<ConnectivityCubit>(() => connectivity);
  });

  tearDown(sl.reset);

  Future<void> open(
    WidgetTester tester,
    String location, {
    bool pushed = false,
  }) async {
    final guard = AuthGuard(
      authState: () => _guest,
      onboarding: OnboardingStatus(seen: true),
      isDevFlavor: false,
    );
    router = GoRouter(
      initialLocation: pushed ? AppRoutes.signInPath : location,
      redirect: guard.redirect,
      routes: [
        for (final path in [
          AppRoutes.explorePath,
          AppRoutes.signInPath,
          AppRoutes.forgotPasswordPath,
        ])
          GoRoute(path: path, builder: (_, _) => Text('stub $path')),
        ...SocialFlowRoutes.rootRoutes(
          pending: () => fake.session,
          recoveryEmail: handoff,
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(router, authState: _guest);
    if (pushed) {
      unawaited(router.push(location));
      await tester.pumpAndSettle();
    }
  }

  // The screen on top, also when it was pushed over another.
  String uri() =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;

  group('Complete your account', () {
    testWidgets('opens with a pending sign-in that needs an account', (
      tester,
    ) async {
      await open(tester, AppRoutes.completeAccountPath);

      expect(uri(), AppRoutes.completeAccountPath);
      expect(find.byType(CompleteAccountPage), findsOneWidget);
      expect(find.text(_en.completeAccountTitle), findsOneWidget);
    });

    testWidgets('with nothing pending (a cold start, a deep link) Sign in '
        'opens instead', (tester) async {
      fake.session.clear();

      await open(tester, AppRoutes.completeAccountPath);

      expect(uri(), AppRoutes.signInPath);
      expect(find.byType(CompleteAccountPage), findsNothing);
    });

    testWidgets('a pending sign-in that needs a link is not this '
        "screen's: Sign in opens", (tester) async {
      fake.session.set(
        const PendingSocialSignIn(
          provider: SocialProvider.google,
          idToken: 'token',
          outcome: PendingNeedsLink('layla@gmail.com'),
        ),
      );

      await open(tester, AppRoutes.completeAccountPath);

      expect(uri(), AppRoutes.signInPath);
    });

    testWidgets('back, when pushed over Sign in, returns to it and drops '
        'the pending sign-in', (tester) async {
      await open(tester, AppRoutes.completeAccountPath, pushed: true);
      expect(uri(), AppRoutes.completeAccountPath);

      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();

      expect(uri(), AppRoutes.signInPath);
      expect(fake.session.peek(), isNull);
    });

    testWidgets('back with nothing below it opens Sign in', (tester) async {
      await open(tester, AppRoutes.completeAccountPath);

      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();

      expect(uri(), AppRoutes.signInPath);
    });

    testWidgets('"Link it instead" replaces the screen with Link your '
        "existing account, the guest's return path carried", (tester) async {
      await open(tester, '${AppRoutes.completeAccountPath}?from=%2Fsaved');

      await tester.ensureVisible(find.text(_en.completeAccountLinkInstead));
      await tester.tap(find.text(_en.completeAccountLinkInstead));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        AppRoutes.withFrom(AppRoutes.linkExistingPath, '/saved'),
      );
      expect(find.byType(LinkExistingPage), findsOneWidget);
    });
  });

  group('Link account', () {
    setUp(() => fake.session.set(pendingNeedsLink(returnTo: '/saved')));

    testWidgets('opens with a pending sign-in that needs a link', (
      tester,
    ) async {
      await open(tester, AppRoutes.linkAccountPath);

      expect(uri(), AppRoutes.linkAccountPath);
      expect(find.byType(LinkAccountPage), findsOneWidget);
      expect(find.text(_en.linkAccountTitle), findsOneWidget);
    });

    testWidgets('with nothing pending (a cold start, a deep link) Sign in '
        'opens instead', (tester) async {
      fake.session.clear();

      await open(tester, AppRoutes.linkAccountPath);

      expect(uri(), AppRoutes.signInPath);
      expect(find.byType(LinkAccountPage), findsNothing);
    });

    testWidgets('a pending sign-in that needs an account is not this '
        "screen's: Sign in opens", (tester) async {
      fake.session.set(pendingNeedsAccount());

      await open(tester, AppRoutes.linkAccountPath);

      expect(uri(), AppRoutes.signInPath);
    });

    testWidgets('back, when pushed over Sign in, returns to it and drops '
        'the pending sign-in', (tester) async {
      await open(tester, AppRoutes.linkAccountPath, pushed: true);
      expect(uri(), AppRoutes.linkAccountPath);

      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();

      expect(uri(), AppRoutes.signInPath);
      expect(fake.session.peek(), isNull);
      expect(link.service.signOutCalls, 1);
    });

    testWidgets('Cancel with nothing below it opens Sign in', (tester) async {
      await open(tester, AppRoutes.linkAccountPath);

      await tester.ensureVisible(find.text(_en.actionCancel));
      await tester.tap(find.text(_en.actionCancel));
      await tester.pumpAndSettle();

      expect(uri(), AppRoutes.signInPath);
    });

    testWidgets('"Forgot password?" replaces the screen with the reset, '
        'the email handed over and the return path carried, and the '
        'pending sign-in dropped', (tester) async {
      await open(
        tester,
        AppRoutes.withFrom(AppRoutes.linkAccountPath, '/saved'),
      );

      await tester.ensureVisible(find.text(_en.signInForgotPassword));
      await tester.tap(find.text(_en.signInForgotPassword));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        AppRoutes.withFrom(AppRoutes.forgotPasswordPath, '/saved'),
      );
      expect(handoff.take(), 'layla@gmail.com');
      expect(fake.session.peek(), isNull);
      expect(find.byType(LinkAccountPage), findsNothing);
    });

    testWidgets('a provider with no account after all replaces the screen '
        'with Complete your account, the return path carried', (tester) async {
      link.linkWith(const LinkRefused());
      await open(
        tester,
        AppRoutes.withFrom(AppRoutes.linkAccountPath, '/saved'),
      );
      await tester.enterText(find.byType(TextField).last, 'pw');
      await tester.pump();
      await tester.ensureVisible(find.text(_en.linkAccountButton));
      await tester.tap(find.text(_en.linkAccountButton));
      await tester.pumpAndSettle();
      fake.session.set(pendingNeedsAccount(returnTo: '/saved'));
      when(
        () => link.signIn(any()),
      ).thenAnswer((_) async => const ProviderNeedsAccount());

      await tester.ensureVisible(find.byType(AppProviderButton));
      await tester.tap(find.byType(AppProviderButton));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        AppRoutes.withFrom(AppRoutes.completeAccountPath, '/saved'),
      );
      expect(find.byType(CompleteAccountPage), findsOneWidget);
    });
  });

  group('Link your existing account', () {
    setUp(() => fake.session.set(pendingNeedsLink()));

    testWidgets('opens with a pending sign-in', (tester) async {
      await open(tester, AppRoutes.linkExistingPath);

      expect(uri(), AppRoutes.linkExistingPath);
      expect(find.byType(LinkExistingPage), findsOneWidget);
      expect(find.text(_en.linkExistingTitle), findsOneWidget);
    });

    testWidgets('with nothing pending Sign in opens instead', (tester) async {
      fake.session.clear();

      await open(tester, AppRoutes.linkExistingPath);

      expect(uri(), AppRoutes.signInPath);
    });

    testWidgets('back, when pushed over Sign in, returns to it and drops '
        'the pending sign-in', (tester) async {
      await open(tester, AppRoutes.linkExistingPath, pushed: true);

      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();

      expect(uri(), AppRoutes.signInPath);
      expect(fake.session.peek(), isNull);
    });

    testWidgets('"Forgot password?" hands over the typed email', (
      tester,
    ) async {
      await open(tester, AppRoutes.linkExistingPath, pushed: true);
      await tester.enterText(
        find.byType(TextField).first,
        'layla@work.com',
      );
      await tester.pump();

      await tester.ensureVisible(find.text(_en.signInForgotPassword));
      await tester.tap(find.text(_en.signInForgotPassword));
      await tester.pumpAndSettle();

      expect(uri(), AppRoutes.forgotPasswordPath);
      expect(handoff.take(), 'layla@work.com');
    });
  });
}
