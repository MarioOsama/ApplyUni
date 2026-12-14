// Where a student lands once the link succeeds (spec 009 T042, the
// advisor's "return path" check): the use case drops the pending sign-in
// before the session changes, so the route's own redirect must not send the
// student to Sign in, losing the guest's `from`.
import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/social_flow_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/link_account_test_setup.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

void main() {
  late FakeLinkAccount fake;
  late AuthBloc authBloc;
  late GoRouter router;

  setUp(() {
    fake = FakeLinkAccount(pending: pendingNeedsLink());
    // As the real use case does: the pending sign-in is dropped before the
    // session changes.
    when(() => fake.link(any())).thenAnswer((_) async {
      fake.session.clear();
      return Right(LinkSignedIn(sampleSession));
    });
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl
      ..registerFactory<LinkAccountCubit>(fake.accountCubit)
      ..registerFactory<LinkExistingCubit>(fake.existingCubit)
      ..registerFactory<ConnectivityCubit>(() => connectivity);
  });

  tearDown(sl.reset);

  // The authoritative session is the test's own bloc, which the page reads:
  // `pumpRouterApp` provides its own, so wrap with ours above it.
  Future<void> open(
    WidgetTester tester,
    String location, {
    required AuthState initial,
  }) async {
    authBloc = testAuthBloc(initial);
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    final guard = AuthGuard(
      authState: () => authBloc.state,
      onboarding: OnboardingStatus(seen: true),
      isDevFlavor: false,
    );
    router = GoRouter(
      initialLocation: AppRoutes.signInPath,
      refreshListenable: refresh,
      redirect: guard.redirect,
      routes: [
        for (final path in [
          AppRoutes.explorePath,
          AppRoutes.savedPath,
          AppRoutes.signInPath,
        ])
          GoRoute(path: path, builder: (_, _) => Text('stub $path')),
        ...SocialFlowRoutes.rootRoutes(pending: () => fake.session),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      authState: initial,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: authBloc, child: app),
    );
    unawaited(router.push(location));
    await tester.pumpAndSettle();
  }

  String shown() =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;

  Future<void> linkWithPassword(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).last, 'pw');
    await tester.pump();
    await tester.ensureVisible(find.text(_en.linkAccountButton));
    await tester.tap(find.text(_en.linkAccountButton));
    await tester.pumpAndSettle();
  }

  group('Link account, pushed over Sign in', () {
    testWidgets("a guest's `from` is where the linked student lands", (
      tester,
    ) async {
      await open(
        tester,
        AppRoutes.withFrom(AppRoutes.linkAccountPath, '/saved'),
        initial: const AuthState.guest(),
      );
      expect(shown(), AppRoutes.linkAccountPath);

      await linkWithPassword(tester);

      expect(authBloc.state, isA<Authenticated>());
      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        AppRoutes.savedPath,
      );
      expect(find.text('stub ${AppRoutes.savedPath}'), findsOneWidget);
    });

    testWidgets('with no `from` the student lands on Explore', (tester) async {
      await open(
        tester,
        AppRoutes.linkAccountPath,
        initial: const AuthState.unauthenticated(),
      );

      await linkWithPassword(tester);

      expect(authBloc.state, isA<Authenticated>());
      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        AppRoutes.explorePath,
      );
      expect(find.text('stub ${AppRoutes.explorePath}'), findsOneWidget);
    });
  });

  group('Link your existing account, pushed over Sign in', () {
    testWidgets('lands where Link account does', (tester) async {
      await open(
        tester,
        AppRoutes.withFrom(AppRoutes.linkExistingPath, '/saved'),
        initial: const AuthState.guest(),
      );
      await tester.enterText(find.byType(TextField).first, 'layla@work.com');
      await linkWithPassword(tester);

      expect(authBloc.state, isA<Authenticated>());
      expect(find.text('stub ${AppRoutes.savedPath}'), findsOneWidget);
    });
  });
}
