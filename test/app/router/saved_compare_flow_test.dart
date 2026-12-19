// F.2 end to end (spec 006 T076, US8): on the app's real router, a signed-in
// student ticks programmes on the Saved tab and "Compare {n} programmes"
// replaces the comparison and opens it, or says why not and stays in pick
// mode. Real saved, catalogue and compare stacks over the captured fixtures.
// No real network.
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/compare_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/saved_dependencies.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/presentation/pages/compare_page.dart';
import 'package:apply_uni_app/features/saved/presentation/pages/saved_page.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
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
import '../../helpers/component_harness.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_compare.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const AuthState _signedIn = AuthState.authenticated(student: sampleStudent);

/// `wishlist_list_three_200`'s programmes, newest first.
const List<int> _saved = [367, 29, 272];

/// The names the catalogue answers for them, so the Compare page shows
/// which is which (the wishlist fixture names them all alike).
const Map<int, String> _names = {
  367: 'Alpha Programme',
  29: 'Bravo Programme',
  272: 'Charlie Programme',
};

/// `programs/{id}` for [id]: the captured reply, named [_names] and with
/// the id the path asks for.
FakeResponse _programme(int id) {
  final body = catalogueFixtureBody('program_by_id_200')! as Map;
  final data = Map<String, Object?>.from(body['data']! as Map)
    ..['id'] = id
    ..['name'] = _names[id];
  return FakeResponse.json({...body, 'data': data});
}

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
      );
    for (final id in _saved) {
      api.adapter.onPath('/api/programs/$id', _programme(id));
    }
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
  /// every HTTP request with 400, and the logos reach `FlutterError`.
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

  /// The programme requests the app made, as "/api/programs/29".
  List<String> programmeRequests() => [
    for (final r in api.adapter.requests)
      if (RegExp(r'^/api/programs/\d+$').hasMatch(r.uri.path)) r.uri.path,
  ];

  /// The Saved tab as a signed-in student, with its three programmes.
  Future<void> openSaved(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) async {
    api.adapter.enqueue(savedResponse('wishlist_list_three_200'));
    await app.pump(
      tester,
      initial: _signedIn,
      locale: locale,
      size: size,
      textScale: textScale,
    );
    app.router.go(AppTab.saved.path);
    await tester.pumpAndSettle();
    expect(find.byType(SavedRow), findsNWidgets(3));
  }

  Finder rowOf(int id) => find.byKey(ValueKey(id));

  Future<void> tick(WidgetTester tester, int id) async {
    await tester.tap(rowOf(id));
    await tester.pumpAndSettle();
  }

  /// F.1's Compare, then the programmes [ids] in that order.
  Future<void> pick(WidgetTester tester, List<int> ids) async {
    await tester.tap(find.text(_en.savedCompare));
    await tester.pumpAndSettle();
    for (final id in ids) {
      await tick(tester, id);
    }
  }

  Finder compareButton(int count) => find.descendant(
    of: find.byType(AppActionBar),
    matching: find.text(_en.savedCompareCount(count)),
  );

  /// The comparison's programmes, as the store holds them.
  List<int> stored() => [for (final e in comparison.current.entries) e.id];

  flowTest('two ticked programmes open the comparison in tick order, and '
      'back returns to Saved out of pick mode', (tester) async {
    await openSaved(tester);
    await pick(tester, [272, 367]);
    expect(find.text(_en.savedSelectedCount(2, 3)), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);

    await tester.tap(compareButton(2));
    await tester.pumpAndSettle();

    // C.3: both programmes, the first ticked first.
    expect(app.location, AppRoutes.comparePath);
    expect(find.byType(ComparePage), findsOneWidget);
    expect(find.text(_en.compareTitle(2)), findsOneWidget);
    expect(stored(), [272, 367]);
    final charlie = find.textContaining('Charlie Programme');
    final alpha = find.textContaining('Alpha Programme');
    expect(charlie, findsOneWidget);
    expect(alpha, findsOneWidget);
    expect(find.textContaining('Bravo Programme'), findsNothing);
    expect(
      tester.getTopLeft(charlie).dx,
      lessThan(tester.getTopLeft(alpha).dx),
    );
    // The two were looked up; the third was not.
    expect(programmeRequests(), containsAll(['/api/programs/272']));
    expect(programmeRequests(), isNot(contains('/api/programs/29')));

    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.savedPath);
    expect(find.byType(SavedPage), findsOneWidget);
    expect(find.byType(AppActionBar), findsNothing);
    expect(find.byType(AppCheckboxRow), findsNothing);
    expect(find.text(_en.savedCount(3)), findsOneWidget);
    expect(find.byType(AppTabBar), findsOneWidget);
  });

  flowTest('three ticked programmes replace an earlier comparison', (
    tester,
  ) async {
    comparison.set(CompareSamples.comparison([101, 102]));
    await openSaved(tester);
    await pick(tester, [29, 367, 272]);

    await tester.tap(compareButton(3));
    await tester.pumpAndSettle();

    expect(stored(), [29, 367, 272]);
    expect(find.text(_en.compareTitle(3)), findsOneWidget);
  });

  flowTest('a lookup that fails opens nothing, says so, keeps pick mode and '
      'the old comparison, and a second press works', (tester) async {
    comparison.set(CompareSamples.comparison([101, 102]));
    api.adapter.onPath(
      '/api/programs/272',
      const FakeResponse(statusCode: 500, body: '{}'),
    );
    await openSaved(tester);
    await pick(tester, [367, 272]);

    await tester.tap(compareButton(2));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.savedPath);
    expect(find.byType(ComparePage), findsNothing);
    expect(find.text(_en.errorServer), findsOneWidget);
    // Still picking, with the same two ticked and the button ready.
    expect(find.text(_en.savedSelectedCount(2, 3)), findsOneWidget);
    expect(tester.widget<AppCheckboxRow>(rowOf(367)).checked, isTrue);
    expect(tester.widget<AppCheckboxRow>(rowOf(272)).checked, isTrue);
    expect(
      tester.widget<AppButton>(find.byType(AppButton).last).isLoading,
      isFalse,
    );
    expect(stored(), [101, 102]);

    api.adapter.onPath('/api/programs/272', _programme(272));
    // The snackbar is on screen above the bar until it goes.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(compareButton(2));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.comparePath);
    expect(stored(), [367, 272]);
  });

  flowTest('with no connection it shows the offline note, and nothing opens '
      'or changes', (tester) async {
    comparison.set(CompareSamples.comparison([101, 102]));
    api.adapter.onPath(
      '/api/programs/367',
      const FakeResponse(throwType: DioExceptionType.connectionError),
    );
    await openSaved(tester);
    await pick(tester, [367, 29]);

    await tester.tap(compareButton(2));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.savedPath);
    expect(find.text(_en.offlineBanner), findsOneWidget);
    expect(find.text(_en.savedSelectedCount(2, 3)), findsOneWidget);
    expect(stored(), [101, 102]);
  });

  flowTest('a programme that left the catalogue is skipped with its notice, '
      'and the comparison opens whatever it now holds', (tester) async {
    api.adapter.onPath(
      '/api/programs/29',
      catalogueResponse('program_not_found_400'),
    );
    await openSaved(tester);
    await pick(tester, [29, 367]);

    await tester.tap(compareButton(2));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.comparePath);
    expect(stored(), [367]);
    // One programme left: C.6, with the notice over it.
    expect(find.text(_en.compareNeedsMoreTitle), findsOneWidget);
    expect(
      find.text(_en.leftCatalogueNotice(ltr('Diploma in Accounting'))),
      findsOneWidget,
    );
  });

  flowTest('pick mode hides the tab bar and Cancel brings it back', (
    tester,
  ) async {
    await openSaved(tester);
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.byType(AppActionBar), findsNothing);

    await pick(tester, [367]);

    // F.2 draws no tab bar: the Compare bar takes its place at the bottom.
    expect(find.byType(AppTabBar), findsNothing);
    final bar = tester.getRect(find.byType(AppActionBar));
    expect(bar.bottom, moreOrLessEquals(ComponentLayout.designSize.height));
    expect(compareButton(1), findsOneWidget);
    // The list ends where the bar starts: nothing sits under it.
    expect(
      tester.getRect(find.byType(AppCheckboxRow).last).bottom,
      lessThanOrEqualTo(bar.top),
    );

    await tester.tap(find.text(_en.savedCancel));
    await tester.pumpAndSettle();

    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.byType(AppActionBar), findsNothing);
    expect(find.text(_en.savedCount(3)), findsOneWidget);
  });

  for (final (name, size, scale) in [
    ('402 x 874', ComponentLayout.designSize, 1.0),
    (
      '360 x 640 @1.3',
      ComponentLayout.smallSize,
      ComponentLayout.largeTextScale,
    ),
  ]) {
    flowTest('$name: a failure shows its message above the Compare button, '
        'and pick mode is kept', (tester) async {
      api.adapter.onPath(
        '/api/programs/272',
        const FakeResponse(statusCode: 500, body: '{}'),
      );
      await openSaved(tester, size: size, textScale: scale);
      await pick(tester, [367, 272]);

      await tester.tap(compareButton(2));
      await tester.pumpAndSettle();

      expect(find.text(_en.errorServer), findsOneWidget);
      final snackbar = tester.getRect(find.byType(SnackBar));
      final bar = tester.getRect(find.byType(AppActionBar));
      expect(snackbar.bottom, lessThanOrEqualTo(bar.top));
      expect(bar.bottom, moreOrLessEquals(size.height));
      // The button is still reachable under the message, and still there.
      expect(tester.takeException(), isNull);
      expect(find.byType(AppTabBar), findsNothing);
      expect(find.text(_en.savedSelectedCount(2, 3)), findsOneWidget);
      expect(compareButton(2), findsOneWidget);
    });
  }

  for (final locale in const [Locale('en'), Locale('ar')]) {
    flowTest('${locale.languageCode}: pick mode on the shell has no overflow '
        'at 360 x 640 @1.3, with the bar at the bottom', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await openSaved(
        tester,
        locale: locale,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      await tester.ensureVisible(find.text(l10n.savedCompare));
      await tester.tap(find.text(l10n.savedCompare));
      await tester.pumpAndSettle();
      for (final id in [367, 29, 272]) {
        await tester.ensureVisible(rowOf(id));
        await tick(tester, id);
      }

      expectNoOverflow(tester);
      expect(find.byType(AppTabBar), findsNothing);
      expect(
        tester.getRect(find.byType(AppActionBar)).bottom,
        moreOrLessEquals(ComponentLayout.smallSize.height),
      );
      // The last row can be scrolled clear of the bar.
      await tester.ensureVisible(rowOf(272));
      expect(
        tester.getRect(rowOf(272)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(AppActionBar)).top),
      );
    });
  }

  flowTest('signing out in pick mode leaves without a crash, the tab bar '
      'back and no new request', (tester) async {
    await openSaved(tester);
    await pick(tester, [367, 29]);
    expect(find.byType(AppTabBar), findsNothing);
    final requests = api.adapter.requests.length;

    app.authBloc.add(const AuthEvent.signOutRequested());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppActionBar), findsNothing);
    expect(find.byType(SavedPage), findsNothing);
    expect(app.location, isNot(startsWith(AppRoutes.savedPath)));
    expect(
      [
        for (final r in api.adapter.requests.skip(requests))
          if (r.uri.path.contains('Wishlist')) r.uri.path,
      ],
      isEmpty,
    );
  });

  flowTest('system back leaves pick mode first, and only then the tab', (
    tester,
  ) async {
    await openSaved(tester);
    await pick(tester, [367]);
    expect(find.byType(AppTabBar), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.savedPath);
    expect(find.byType(SavedPage), findsOneWidget);
    expect(find.byType(AppCheckboxRow), findsNothing);
    expect(find.byType(AppActionBar), findsNothing);
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.text(_en.savedCount(3)), findsOneWidget);

    // Nothing to leave now: the shell takes it back to Explore.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.explorePath);
    expect(find.byType(ExplorePage), findsOneWidget);
  });
}
