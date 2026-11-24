// Searching universities end to end (spec 005 US2, T037): Explore → the
// list → type → open → back, on the app's real router and the real
// catalogue stack (data source, repository, use cases, blocs) over the
// captured fixtures. No real network.
import 'dart:async';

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
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/universities_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_header.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/no_selection.dart';
import '../../helpers/pump_app.dart';
import '../auth/auth_api_harness.dart';
import '../auth/auth_bloc_setup.dart';
import 'catalogue_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

void main() {
  late AuthApiHarness api;
  late GoRouter router;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    api = AuthApiHarness();
    // Every catalogue request Explore and the list send, answered with
    // its captured reply.
    api.adapter
      ..onPath(
        ApiEndpoints.universities,
        catalogueResponse('universities_all_200'),
      )
      ..onPath('/api/departments', catalogueResponse('departments_list_200'))
      ..onPath('/api/degrees', catalogueResponse('degrees_list_200'))
      ..onPath('/api/programs', catalogueResponse('programs_page1_200'));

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
  });

  tearDown(() async {
    await sl.reset();
    await api.dispose();
  });

  /// The app's router as a guest, landed on Explore with the universities
  /// loaded.
  Future<void> pumpApp(WidgetTester tester) async {
    final authBloc = testAuthBloc(const AuthState.guest());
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
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(find.text(_en.exploreSeeAll(28)), findsOneWidget);
  }

  /// Types [text] into the list's field and lets the debounce pass.
  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  int universityRequests() => api.adapter.requests
      .where((r) => r.uri.path == ApiEndpoints.universities)
      .length;

  testWidgets('Explore → the list → "apu" → open → back keeps the search', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byType(AppSearchField));
    await tester.pumpAndSettle();
    expect(find.byType(UniversitiesPage), findsOneWidget);
    // Opened from the entry: the field is focused, ready to type.
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    expect(
      find.text(_en.universitiesCountIn(28, isolate('Malaysia'))),
      findsOneWidget,
    );

    await type(tester, 'apu');
    expect(
      find.text(_en.searchResultCount(1, isolate('apu'))),
      findsOneWidget,
    );
    expect(find.text(isolate('جامعة APU')), findsOneWidget);
    expect(find.text(_en.searchOtherUniversities), findsOneWidget);

    await tester.tap(find.text(isolate('جامعة APU')));
    await tester.pumpAndSettle();
    // U.7, its header straight from the cached list (FR-017).
    expect(find.byType(UniversityDetailsPage), findsOneWidget);
    expect(find.byType(UniversityHeader), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'apu',
    );
    expect(
      find.text(_en.searchResultCount(1, isolate('apu'))),
      findsOneWidget,
    );
    // The list came from the session cache Explore filled: one request.
    expect(universityRequests(), 1);
  });

  testWidgets('"oxford" → U.6 → Clear search → every university', (
    tester,
  ) async {
    await pumpApp(tester);
    unawaited(router.push<Object?>(AppRoutes.universitiesLocation()));
    await tester.pumpAndSettle();

    await type(tester, 'oxford');
    expect(
      find.text(_en.searchNoResultsTitle(isolate('oxford'))),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(AppButton, _en.searchClear));
    await tester.pumpAndSettle();
    expect(
      find.text(_en.universitiesCountIn(28, isolate('Malaysia'))),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      isEmpty,
    );
  });

  testWidgets('U.6 "Browse by field" → Explore, whose entry still opens the '
      'list', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byType(AppSearchField));
    await tester.pumpAndSettle();
    await type(tester, 'oxford');

    // `go` drops the list without completing its push: Explore must not
    // stay locked (PushOnce).
    await tester.tap(find.widgetWithText(AppButton, _en.exploreBrowseByField));
    await tester.pumpAndSettle();
    expect(find.byType(UniversitiesPage), findsNothing);

    await tester.tap(find.byType(AppSearchField));
    await tester.pumpAndSettle();
    expect(find.byType(UniversitiesPage), findsOneWidget);
  });

  testWidgets('an Arabic name is found in the English app, however its '
      'taa marbuta is typed', (tester) async {
    await pumpApp(tester);
    unawaited(router.push<Object?>(AppRoutes.universitiesLocation()));
    await tester.pumpAndSettle();

    await type(tester, 'جامعه مالايا');
    expect(
      find.text(_en.searchResultCount(1, isolate('جامعه مالايا'))),
      findsOneWidget,
    );
    expect(find.text(isolate('جامعة مالايا (UM)')), findsOneWidget);
  });
}
