// P.1's compare button on the app's real router with the real catalogue,
// saved and compare stacks over the captured fixtures (spec 006 US8, T075).
// No real network.
import 'dart:async';

import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/compare_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/saved_dependencies.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_bar.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/presentation/pages/compare_page.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_button.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_header_cell.dart';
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

/// P.1 as a guest asks to open it.
final String _p1 = AppRoutes.programmeLocation(_programmeId);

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

  Future<void> openProgramme(
    WidgetTester tester, {
    AuthState initial = const AuthState.guest(),
  }) async {
    // A signed-in student's heart asks for the Saved list once.
    if (initial.isSignedIn) {
      api.adapter.enqueue(savedResponse('wishlist_list_empty_200'));
    }
    await app.pump(tester, initial: initial);
    expect(find.byType(ExplorePage), findsOneWidget);
    unawaited(app.router.push<void>(_p1));
    await tester.pumpAndSettle();
    expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
  }

  Finder compare() => find.descendant(
    of: find.byType(CompareButton),
    matching: find.byType(AppIconButton),
  );

  bool inComparison(WidgetTester tester) =>
      tester.widget<AppIconButton>(compare()).selected ?? false;

  Future<void> tapCompare(WidgetTester tester) async {
    await tester.tap(compare());
    await tester.pumpAndSettle();
  }

  const signedIn = AuthState.authenticated(student: sampleStudent);

  for (final (label, initial) in [
    ('a guest', const AuthState.guest()),
    ('a signed-in student', signedIn),
  ]) {
    group(label, () {
      flowTest("P.1's hero shows the compare button, empty", (tester) async {
        await openProgramme(tester, initial: initial);

        expect(find.byType(CompareButton), findsOneWidget);
        expect(tester.widget<AppIconButton>(compare()).icon, AppIcons.columns3);
        expect(inComparison(tester), isFalse);
        expect(
          find.bySemanticsLabel(RegExp(r'^Add .* to compare$')),
          findsOneWidget,
        );
      });

      flowTest('a tap adds it: the button fills, C.4 shows "1 of 3" above '
          "P.1's action bar", (tester) async {
        await openProgramme(tester, initial: initial);
        await tapCompare(tester);

        expect(inComparison(tester), isTrue);
        expect(comparison.current.contains(_programmeId), isTrue);
        expect(find.text(_en.compareAdded(1)), findsOneWidget);
        expect(find.text(_en.compareView), findsOneWidget);

        // The bar is the scaffold's bottom bar, so the snack bar floats
        // above it rather than over the Apply button.
        final snack = tester.getRect(find.byType(SnackBar));
        final bar = tester.getRect(find.byType(ProgrammeDetailsBar));
        expect(snack.bottom, lessThanOrEqualTo(bar.top));
      });

      flowTest('a tap again removes it', (tester) async {
        await openProgramme(tester, initial: initial);
        await tapCompare(tester);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tapCompare(tester);

        expect(inComparison(tester), isFalse);
        expect(comparison.current.isEmpty, isTrue);
        expect(find.text(_en.compareRemoved), findsOneWidget);
      });

      flowTest('at 3: C.5 shows above the bar and nothing is added', (
        tester,
      ) async {
        comparison.set(CompareSamples.comparison([101, 102, 103]));
        await openProgramme(tester, initial: initial);
        await tapCompare(tester);

        expect(find.text(_en.compareFull), findsOneWidget);
        expect(inComparison(tester), isFalse);
        expect(
          comparison.current,
          CompareSamples.comparison([101, 102, 103]),
        );
        final snack = tester.getRect(find.byType(SnackBar));
        final bar = tester.getRect(find.byType(ProgrammeDetailsBar));
        expect(snack.bottom, lessThanOrEqualTo(bar.top));
      });

      flowTest('a programme already in the comparison opens filled', (
        tester,
      ) async {
        comparison.set(CompareSamples.comparison([_programmeId, 101]));
        await openProgramme(tester, initial: initial);
        expect(inComparison(tester), isTrue);
      });

      flowTest('View opens the comparison with the added programme, and '
          'back returns to P.1 with the button still filled', (tester) async {
        comparison.set(CompareSamples.comparison([101]));
        await openProgramme(tester, initial: initial);
        await tapCompare(tester);
        await tester.tap(find.text(_en.compareView));
        await tester.pumpAndSettle();

        expect(app.location, AppRoutes.comparePath);
        expect(find.byType(ComparePage), findsOneWidget);
        expect(find.text(_en.compareTitle(2)), findsOneWidget);
        // One column for each: the one already there and the added one.
        expect(find.byType(CompareHeaderCell), findsNWidgets(2));
        expect(
          comparison.current.entries.map((e) => e.id),
          [101, _programmeId],
        );

        await tester.tap(find.bySemanticsLabel(_en.actionBack));
        await tester.pumpAndSettle();
        expect(app.location, _p1);
        expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
        expect(inComparison(tester), isTrue);
      });

      flowTest('View with just this programme shows C.6 with it', (
        tester,
      ) async {
        await openProgramme(tester, initial: initial);
        await tapCompare(tester);
        await tester.tap(find.text(_en.compareView));
        await tester.pumpAndSettle();

        expect(find.byType(ComparePage), findsOneWidget);
        expect(find.text(_en.compareNeedsMoreTitle), findsOneWidget);
        expect(find.text(_en.compareTitle(1)), findsOneWidget);
        // Only a signed-in student is offered Saved.
        expect(
          find.text(_en.compareOpenSaved),
          initial.isSignedIn ? findsOneWidget : findsNothing,
        );
      });
    });
  }

  flowTest('a guest makes no Wishlist request, adding or removing', (
    tester,
  ) async {
    await openProgramme(tester);
    await tapCompare(tester);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapCompare(tester);

    expect(wishlistCalls(), isEmpty);
  });

  flowTest('comparing is not saving: the heart is untouched and no '
      'Wishlist write is made', (tester) async {
    await openProgramme(tester, initial: signedIn);
    final before = wishlistCalls();
    await tapCompare(tester);

    expect(wishlistCalls(), before);
    expect(
      wishlistCalls().where((call) => !call.startsWith('GET')),
      isEmpty,
    );
  });
}
