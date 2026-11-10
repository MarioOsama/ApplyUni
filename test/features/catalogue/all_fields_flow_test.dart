// The level chain through All fields (spec 005 FR-014, FR-041, T086), on
// the app's real router and catalogue stack over the captured replies:
// Explore → a level → "See all" → U.17 on that level → a field → U.2 →
// another level → back to U.17 on U.2's level → clear it → back to Explore
// with no level.
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/all_fields_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/field_results_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_grid.dart';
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
      ..registerLazySingleton<AppLogger>(MockAppLogger.new)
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
  }

  /// The chosen chip's label on the top screen, or null for none.
  String? chosenLevel(WidgetTester tester) {
    final chosen = tester
        .widgetList<AppChip>(find.byType(AppChip))
        .where((chip) => chip.selected);
    return chosen.isEmpty ? null : chosen.single.label;
  }

  Future<void> tapChip(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(AppChip, label).first);
    await tester.pumpAndSettle();
  }

  testWidgets('Explore → Diploma → See all → a field → Bachelor → back → '
      'clear → back: each screen shows the last level chosen (FR-014)', (
    tester,
  ) async {
    await pumpApp(tester);
    // Explore: the first 6 fields, the link, no programme count.
    expect(find.byType(AppFieldTile), findsNWidgets(FieldGrid.maxTiles));
    await tapChip(tester, 'Diploma');
    expect(chosenLevel(tester), 'Diploma');

    await tester.tap(find.text(_en.exploreSeeAll(40)));
    await tester.pumpAndSettle();
    expect(find.byType(AllFieldsPage), findsOneWidget);
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(chosenLevel(tester), 'Diploma');
    expect(find.textContaining(_en.fieldsCount(40)), findsOneWidget);

    // A field past Explore's first 6 opens U.2 on Diploma.
    final tiles = find.byType(AppFieldTile);
    await tester.scrollUntilVisible(
      tiles.at(7),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(tiles.at(7));
    await tester.pumpAndSettle();
    expect(find.byType(FieldResultsPage), findsOneWidget);
    expect(chosenLevel(tester), 'Diploma');

    await tapChip(tester, 'Bachelor');
    expect(chosenLevel(tester), 'Bachelor');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AllFieldsPage), findsOneWidget);
    expect(chosenLevel(tester), 'Bachelor');

    // The chosen chip clears the level.
    await tapChip(tester, 'Bachelor');
    expect(chosenLevel(tester), isNull);
    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(find.byType(AllFieldsPage), findsNothing);
    expect(chosenLevel(tester), isNull);

    // And back once more with a level set on U.17.
    await tester.tap(find.text(_en.exploreSeeAll(40)));
    await tester.pumpAndSettle();
    expect(chosenLevel(tester), isNull);
    await tapChip(tester, 'Bachelor');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(chosenLevel(tester), 'Bachelor');
  });
}
