// Complete your account's route (spec 009 T037, contracts/ui-routes.md): the
// in-flow guard on the pending sign-in, and the page the route builds.
import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/route_placeholder_page.dart';
import 'package:apply_uni_app/app/router/social_flow_routes.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/complete_account_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/complete_account_test_setup.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const _guest = AuthState.guest();

void main() {
  late GoRouter router;
  late FakeCompleteAccount fake;

  setUp(() {
    fake = FakeCompleteAccount();
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl
      ..registerFactory<CompleteAccountCubit>(fake.cubit)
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
        for (final path in [AppRoutes.explorePath, AppRoutes.signInPath])
          GoRoute(path: path, builder: (_, _) => Text('stub $path')),
        ...SocialFlowRoutes.rootRoutes(pending: () => fake.session),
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
      expect(find.byType(RoutePlaceholderPage), findsOneWidget);
    });
  });
}
