import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/pick_universities_page.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/apply/apply_mocks.dart';
import '../../features/apply/apply_samples.dart';
import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

/// Pick universities' route on the app's real router (spec 006, T030;
/// contracts/routing-and-slots.md §1).
void main() {
  late AuthBloc authBloc;
  late GoRouter router;
  late MockPickUniversitiesCubit pickCubit;
  late MockWatchSelectionUseCase watch;
  Selection? selection;

  setUp(() {
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
    registerFakeSignIn(sl);
    pickCubit = MockPickUniversitiesCubit();
    whenListen(
      pickCubit,
      const Stream<PickUniversitiesState>.empty(),
      initialState: PickUniversitiesState(
        status: PickUniversitiesStatus.failure,
        subject: ApplySamples.programme(),
        startUniversityId: 1,
      ),
    );
    when(() => pickCubit.load()).thenAnswer((_) async {});
    sl.registerFactory<PickUniversitiesCubit>(() => pickCubit);
    selection = ApplySamples.selection();
    watch = MockWatchSelectionUseCase();
    when(() => watch.current).thenAnswer((_) => selection);
    sl.registerSingleton<WatchSelectionUseCase>(watch);
  });

  tearDown(sl.reset);

  Future<void> pumpRouter(
    WidgetTester tester, {
    AuthState initial = const AuthState.guest(),
  }) async {
    authBloc = testAuthBloc(initial);
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    router = AppRouter.create(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      guards: [
        AuthGuard(
          authState: () => authBloc.state,
          onboarding: OnboardingStatus(seen: true),
          isDevFlavor: false,
        ),
      ],
      refreshListenable: refresh,
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: authBloc, child: app),
    );
  }

  String uri() => router.routerDelegate.currentConfiguration.uri.toString();

  test('guests may open it (rule 3)', () {
    expect(
      accessOf(AppRoutes.pickUniversitiesPath),
      RouteAccess.guestAllowed,
    );
  });

  testWidgets('a guest with a selection: AP.3 covers the tab bar and loads', (
    tester,
  ) async {
    await pumpRouter(tester);
    router.go(AppRoutes.pickUniversitiesPath);
    await tester.pumpAndSettle();

    expect(find.byType(PickUniversitiesPage), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
    expect(uri(), AppRoutes.pickUniversitiesPath);
    verify(() => pickCubit.load()).called(1);
  });

  testWidgets('a signed-in student opens it too', (tester) async {
    await pumpRouter(
      tester,
      initial: const AuthState.authenticated(student: sampleStudent),
    );
    router.go(AppRoutes.pickUniversitiesPath);
    await tester.pumpAndSettle();
    expect(find.byType(PickUniversitiesPage), findsOneWidget);
  });

  testWidgets('pushed from Explore, back returns there', (tester) async {
    await pumpRouter(tester);
    await tester.pumpAndSettle();
    expect(find.byType(ExplorePage), findsOneWidget);
    // Not awaited: a push ends only when the screen pops.
    unawaited(router.push(AppRoutes.pickUniversitiesPath));
    await tester.pumpAndSettle();
    expect(find.byType(PickUniversitiesPage), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(uri(), AppRoutes.explorePath);
  });

  testWidgets('no selection (a cold link, or one cleared): Explore', (
    tester,
  ) async {
    selection = null;
    await pumpRouter(tester);
    router.go(AppRoutes.pickUniversitiesPath);
    await tester.pumpAndSettle();
    expect(find.byType(PickUniversitiesPage), findsNothing);
    expect(uri(), AppRoutes.explorePath);
    verifyNever(() => pickCubit.load());
  });
}
