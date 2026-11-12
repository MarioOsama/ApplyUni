// Opening a university or programme by its identifier (spec 005 US6,
// T057): a cold start straight at the location, on the app's real router
// and the real catalogue stack over the captured fixtures, with nothing
// cached. No real network.
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/universities_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_content.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_details_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_header.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_saved.dart';
import '../../helpers/no_selection.dart';
import '../../helpers/pump_app.dart';
import '../auth/auth_api_harness.dart';
import '../auth/auth_bloc_setup.dart';
import '../auth/auth_samples.dart';
import 'catalogue_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// How long the server takes, so the loading state can be seen first.
const Duration _serverDelay = Duration(milliseconds: 400);

/// A request that fails as it would with no connection.
const FakeResponse _noConnection = FakeResponse(
  throwType: DioExceptionType.connectionError,
);

void main() {
  late AuthApiHarness api;
  late GoRouter router;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    api = AuthApiHarness();
    api.adapter
      ..onPath(
        ApiEndpoints.universities,
        catalogueResponse('universities_all_200', delay: _serverDelay),
      )
      ..onPath('/api/departments', catalogueResponse('departments_list_200'))
      ..onPath('/api/degrees', catalogueResponse('degrees_list_200'))
      ..onPath(
        '/api/programs',
        catalogueResponse('programs_by_university_200', delay: _serverDelay),
      )
      ..onPath(
        '/api/programs/23',
        catalogueResponse('program_by_id_200', delay: _serverDelay),
      )
      ..onPath(
        '/api/programs/999999',
        catalogueResponse('program_not_found_400'),
      );

    final getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl
      ..registerLazySingleton<ApiClient>(() => api.client)
      ..registerLazySingleton<GetConnectivityStatusUseCase>(
        () => getConnectivity,
      )
      ..registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerCatalogueDependencies(sl);
    registerNoSelection();
    registerNoSaved();
  });

  tearDown(() async {
    await sl.reset();
    await api.dispose();
  });

  /// Starts the app straight at [location], as a guest unless [auth] says
  /// otherwise, and stops after the first frame (the loading state).
  Future<void> openCold(
    WidgetTester tester,
    String location, {
    AuthState auth = const AuthState.guest(),
  }) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = location;
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    final authBloc = testAuthBloc(auth);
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
      settle: false,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: authBloc, child: app),
    );
    await tester.pump();
  }

  /// Runs [body] with image load failures ignored, then restores the
  /// handler before the test ends (the binding checks it).
  ///
  /// The test binding answers every HTTP request with 400, and Explore,
  /// built offstage under the opened page, stops listening to its photos
  /// there (`TickerMode` off), so their failures reach `FlutterError`. On
  /// screen, `AppImage` shows its placeholder instead.
  Future<void> ignoringImageFailures(Future<void> Function() body) async {
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception is NetworkImageLoadException) return;
      original?.call(details);
    };
    try {
      await body();
    } finally {
      FlutterError.onError = original;
    }
  }

  /// A widget test run through [ignoringImageFailures], which lets the
  /// server's last replies arrive before the tree goes.
  void flowTest(
    String description,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(
    description,
    (tester) => ignoringImageFailures(() async {
      await body(tester);
      // Explore, offstage under the page, may still wait on a delayed
      // reply once the page has settled.
      await tester.pump(_serverDelay * 2);
    }),
  );

  /// Taps the not-found state's [label] button.
  Future<void> tapAction(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(AppButton, label));
    await tester.pumpAndSettle();
  }

  group('a university', () {
    for (final (name, auth) in [
      ('a guest', const AuthState.guest()),
      (
        'a signed-in student',
        const AuthState.authenticated(student: sampleStudent),
      ),
    ]) {
      flowTest('/explore/university/7 as $name: U.14, then U.7, and '
          'back shows Explore', (tester) async {
        await openCold(tester, AppRoutes.universityLocation(7), auth: auth);
        expect(find.byType(UniversityDetailsPage), findsOneWidget);
        expect(find.byType(UniversityDetailsSkeleton), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.byType(UniversityDetailsSkeleton), findsNothing);
        expect(find.byType(UniversityHeader), findsOneWidget);
        expect(find.textContaining('جامعة MMU'), findsWidgets);
        expect(find.byType(NotFoundView), findsNothing);

        await tester.tap(find.bySemanticsLabel(_en.actionBack).first);
        await tester.pumpAndSettle();
        expect(find.byType(UniversityDetailsPage), findsNothing);
        expect(find.byType(ExplorePage), findsOneWidget);
      });
    }

    flowTest('/explore/university/999999: U.10, and "Browse '
        'universities" opens the list', (tester) async {
      await openCold(tester, AppRoutes.universityLocation(999999));
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundView), findsOneWidget);
      expect(find.text(_en.universityNotFoundTitle), findsOneWidget);

      await tapAction(tester, _en.catalogueBrowseUniversities);
      expect(find.byType(UniversitiesPage), findsOneWidget);
      expect(find.byType(NotFoundView), findsNothing);
    });

    flowTest('/explore/university/999999: "Back to Explore" opens '
        'Explore', (tester) async {
      await openCold(tester, AppRoutes.universityLocation(999999));
      await tester.pumpAndSettle();

      await tapAction(tester, _en.catalogueBackToExplore);
      expect(find.byType(ExplorePage), findsOneWidget);
      expect(find.byType(NotFoundView), findsNothing);
    });

    flowTest("/explore/university/999999: the bar's back opens Explore", (
      tester,
    ) async {
      await openCold(tester, AppRoutes.universityLocation(999999));
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundView), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(_en.actionBack).first);
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundView), findsNothing);
      expect(find.byType(ExplorePage), findsOneWidget);
    });

    flowTest('offline: the offline state with "Try again", never not '
        'found (FR-024)', (tester) async {
      api.adapter.onPath(ApiEndpoints.universities, _noConnection);
      await openCold(tester, AppRoutes.universityLocation(7));
      await tester.pumpAndSettle();
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(
        find.widgetWithText(AppButton, _en.catalogueTryAgain),
        findsOneWidget,
      );
      expect(find.byType(NotFoundView), findsNothing);
    });
  });

  group('a programme', () {
    for (final (name, auth) in [
      ('a guest', const AuthState.guest()),
      (
        'a signed-in student',
        const AuthState.authenticated(student: sampleStudent),
      ),
    ]) {
      flowTest('/explore/programme/23 as $name: P.5, then P.1', (
        tester,
      ) async {
        await openCold(tester, AppRoutes.programmeLocation(23), auth: auth);
        expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
        expect(find.byType(ProgrammeDetailsSkeleton), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.byType(ProgrammeDetailsSkeleton), findsNothing);
        expect(find.byType(ProgrammeDetailsContent), findsOneWidget);
        expect(
          find.textContaining(
            'Diploma in Information & Communication Technology',
          ),
          findsWidgets,
        );
        expect(find.byType(NotFoundView), findsNothing);
      });
    }

    flowTest('/explore/programme/999999 (a 400): the programme not-found '
        'copy, and "Back to Explore" opens Explore', (tester) async {
      await openCold(tester, AppRoutes.programmeLocation(999999));
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundView), findsOneWidget);
      expect(find.text(_en.programmeNotFoundTitle), findsOneWidget);

      await tapAction(tester, _en.catalogueBackToExplore);
      expect(find.byType(ExplorePage), findsOneWidget);
    });

    flowTest("/explore/programme/999999: the bar's back opens Explore", (
      tester,
    ) async {
      await openCold(tester, AppRoutes.programmeLocation(999999));
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundView), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(_en.actionBack).first);
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundView), findsNothing);
      expect(find.byType(ExplorePage), findsOneWidget);
    });

    flowTest('offline: the offline state with "Try again", never not '
        'found (FR-024)', (tester) async {
      api.adapter
        ..onPath(ApiEndpoints.universities, _noConnection)
        ..onPath('/api/programs/23', _noConnection);
      await openCold(tester, AppRoutes.programmeLocation(23));
      await tester.pumpAndSettle();
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text(_en.programmeOfflineBody), findsOneWidget);
      expect(find.byType(NotFoundView), findsNothing);
    });
  });
}
