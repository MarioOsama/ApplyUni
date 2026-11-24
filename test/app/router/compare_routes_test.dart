// The comparison's route on the app's real router with the real catalogue,
// saved and compare stacks over the captured fixtures (spec 006 US8, T074).
// No real network.
import 'dart:async';

import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/compare_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/saved_dependencies.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/presentation/pages/compare_page.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_tap_area.dart';
import 'package:apply_uni_app/features/saved/presentation/pages/saved_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_api_harness.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/catalogue/catalogue_fixtures.dart';
import '../../features/compare/compare_samples.dart';
import '../../features/saved/saved_fixtures.dart';
import '../../helpers/apply_flow_harness.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_compare.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The programme in `program_by_id_200.json`.
const int _programmeId = 23;

void main() {
  late ApplyFlowHarness app;
  late AuthApiHarness api;
  late ComparisonStore comparison;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() async {
    app = ApplyFlowHarness()..setUp();
    api = AuthApiHarness();
    api.adapter
      ..onPath(
        ApiEndpoints.universities,
        catalogueResponse('universities_all_200'),
      )
      ..onPath('/api/departments', catalogueResponse('departments_list_200'))
      ..onPath('/api/degrees', catalogueResponse('degrees_list_200'))
      ..onPath(
        '/api/programs',
        catalogueResponse('programs_by_university_200'),
      )
      ..onPath(
        '/api/programs/$_programmeId',
        catalogueResponse('program_by_id_200'),
      );
    final online = MockGetConnectivityStatusUseCase();
    when(
      () => online(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    sl
      ..registerLazySingleton<ApiClient>(() => api.client)
      ..registerLazySingleton<GetConnectivityStatusUseCase>(() => online)
      ..registerLazySingleton<AppLogger>(MockAppLogger.new)
      ..registerLazySingleton<UserDataCleaner>(
        () => UserDataCleaner(logger: MockAppLogger()),
      );
    // The harness's Explore is the fake; the catalogue's real cubits come
    // with the real stack, so Explore's is put back after it.
    await unregisterFakeExplore();
    registerCatalogueDependencies(sl);
    await sl.unregister<ExploreCubit>();
    registerFakeExplore();
    registerSavedDependencies(sl);
    // The real compare stack in place of the tests' empty one.
    await unregisterNoCompare();
    registerCompareDependencies(sl);
    comparison = sl<ComparisonStore>();
  });

  tearDown(() async {
    await sl.reset();
    await api.dispose();
  });

  /// Runs [body] with image load failures ignored: the test binding answers
  /// every HTTP request with 400 and the pages' photos reach `FlutterError`.
  void flowTest(
    String description,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(description, (tester) async {
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception is NetworkImageLoadException) return;
      original?.call(details);
    };
    try {
      await body(tester);
    } finally {
      FlutterError.onError = original;
    }
  });

  /// The Wishlist calls the app made, as "GET /api/Wishlist".
  List<String> wishlistCalls() => [
    for (final r in api.adapter.requests)
      if (r.uri.path.startsWith('/api/Wishlist')) '${r.method} ${r.uri.path}',
  ];

  /// The paths of the requests the app made.
  List<String> paths() => [
    for (final r in api.adapter.requests) r.uri.path,
  ];

  /// The app on Explore, then the comparison pushed over it.
  Future<void> openCompare(
    WidgetTester tester, {
    AuthState initial = const AuthState.guest(),
  }) async {
    await app.pump(tester, initial: initial);
    expect(find.byType(ExplorePage), findsOneWidget);
    unawaited(app.router.push<void>(AppRoutes.comparePath));
    await tester.pumpAndSettle();
  }

  const signedIn = AuthState.authenticated(student: sampleStudent);

  test('a guest may open the comparison', () {
    expect(accessOf(AppRoutes.comparePath), RouteAccess.guestAllowed);
  });

  flowTest('a guest opens it over Explore, with the tab bar covered and '
      'no Wishlist request', (tester) async {
    comparison.set(CompareSamples.comparison([_programmeId, 101, 102]));
    await openCompare(tester);

    expect(find.byType(ComparePage), findsOneWidget);
    expect(app.location, AppRoutes.comparePath);
    expect(find.text(_en.compareTitle(3)), findsOneWidget);
    // On the root navigator: the shell's tab bar is under it.
    expect(find.byType(AppTabBar), findsNothing);
    // The cubit refreshed the programmes it could look up, not the saved list.
    expect(paths(), contains('/api/programs/$_programmeId'));
    expect(wishlistCalls(), isEmpty);
  });

  flowTest('opened by a link (nothing below it), a guest is not sent to '
      'sign in', (tester) async {
    comparison.set(CompareSamples.comparison([_programmeId, 101]));
    await app.pump(tester);
    app.router.go(AppRoutes.comparePath);
    await tester.pumpAndSettle();

    expect(find.byType(ComparePage), findsOneWidget);
    expect(app.location, AppRoutes.comparePath);
    expect(wishlistCalls(), isEmpty);

    // Nothing to go back to: back leaves for Explore.
    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.explorePath);
    expect(find.byType(ExplorePage), findsOneWidget);
  });

  flowTest('with one programme a guest sees C.6 without Open Saved', (
    tester,
  ) async {
    comparison.set(CompareSamples.comparison([_programmeId]));
    await openCompare(tester);

    expect(find.text(_en.compareNeedsMoreTitle), findsOneWidget);
    expect(find.text(_en.compareExploreProgrammes), findsOneWidget);
    expect(find.text(_en.compareOpenSaved), findsNothing);
    expect(wishlistCalls(), isEmpty);
  });

  flowTest('a signed-in student sees Open Saved on C.6, which opens '
      'the Saved tab', (tester) async {
    comparison.set(CompareSamples.comparison([_programmeId]));
    api.adapter.enqueue(savedResponse('wishlist_list_empty_200'));
    await openCompare(tester, initial: signedIn);

    expect(find.text(_en.compareOpenSaved), findsOneWidget);
    await tester.tap(find.text(_en.compareOpenSaved));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.savedPath);
    expect(find.byType(SavedPage), findsOneWidget);
    expect(find.byType(ComparePage), findsNothing);
  });

  flowTest('Explore programmes on C.6 goes to Explore', (tester) async {
    comparison.set(CompareSamples.comparison([_programmeId]));
    await openCompare(tester);
    await tester.tap(find.text(_en.compareExploreProgrammes));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.explorePath);
    expect(find.byType(ExplorePage), findsOneWidget);
  });

  flowTest('back returns to Explore, where it came from', (tester) async {
    comparison.set(CompareSamples.comparison([_programmeId, 101]));
    await openCompare(tester);
    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.explorePath);
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(find.byType(ComparePage), findsNothing);
  });

  flowTest('a column opens P.1 over the comparison, and back returns to it', (
    tester,
  ) async {
    comparison.set(CompareSamples.comparison([_programmeId, 101]));
    await openCompare(tester);

    // The first column's header: the university's short name.
    await tester.tap(find.byType(CompareTapArea).first);
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.programmeLocation(_programmeId));
    expect(find.byType(ProgrammeDetailsPage), findsOneWidget);

    app.router.pop();
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.comparePath);
    expect(find.byType(ComparePage), findsOneWidget);
    // Still both programmes: opening one took nothing out.
    expect(find.text(_en.compareTitle(2)), findsOneWidget);
  });

  flowTest("opened from P.1 (its compare button's View), back returns to P.1", (
    tester,
  ) async {
    comparison.set(CompareSamples.comparison([_programmeId, 101]));
    await app.pump(tester);
    unawaited(
      app.router.push<void>(AppRoutes.programmeLocation(_programmeId)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProgrammeDetailsPage), findsOneWidget);

    unawaited(app.router.push<void>(AppRoutes.comparePath));
    await tester.pumpAndSettle();
    expect(find.byType(ComparePage), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.programmeLocation(_programmeId));
    expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
    expect(find.byType(ComparePage), findsNothing);
  });
}
