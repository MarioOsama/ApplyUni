// Every programme at a university (P.2, P.3, P.7–P.9; spec 005 US4, T050)
// against the page test standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_programmes_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_programmes_skeleton.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const List<Level> _levels = [
  CatalogueSamples.diploma,
  CatalogueSamples.bachelor,
];

List<Programme> _programmes(int count, {int from = 1}) => [
  for (var id = from; id < from + count; id++)
    CatalogueSamples.programme(id: id),
];

UniversityProgrammesState _loaded({
  University? university,
  int count = 3,
  int? levelId = 6,
  int page = 1,
  int lastPage = 1,
  int? total,
  NextPageStatus next = NextPageStatus.idle,
}) => UniversityProgrammesState(
  status: count == 0 ? CatalogueStatus.empty : CatalogueStatus.success,
  university: university ?? CatalogueSamples.university(),
  levels: _levels,
  levelId: levelId,
  items: _programmes(count),
  page: page,
  lastPage: lastPage,
  total: total ?? count,
  nextPageStatus: next,
);

void main() {
  late MockUniversityProgrammesBloc bloc;
  late MockConnectivityCubit connectivity;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(const UniversityProgrammesEvent.retried());
  });

  setUp(() {
    bloc = MockUniversityProgrammesBloc();
    connectivity = MockConnectivityCubit();
  });

  /// Pumps P.2 at `/explore/university/1/programmes` over a stand-in U.7,
  /// with a stand-in for P.1 (it shows its location). [real] replaces the
  /// mocked bloc.
  Future<void> pumpProgrammes(
    WidgetTester tester,
    UniversityProgrammesState state, {
    UniversityProgrammesBloc? real,
    ConnectivityStatus status = ConnectivityStatus.online,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    CatalogueSlots Function(Widget page)? slots,
  }) async {
    whenListen(
      bloc,
      const Stream<UniversityProgrammesState>.empty(),
      initialState: state,
    );
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: status),
    );
    Widget location(BuildContext _, GoRouterState route) =>
        Scaffold(body: Text('at ${route.uri}'));
    router = GoRouter(
      initialLocation: AppRoutes.universityLocation(1),
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: location,
          routes: [
            GoRoute(
              path: 'university/:id',
              builder: location,
              routes: [
                GoRoute(
                  path: 'programmes',
                  builder: (_, _) => MultiBlocProvider(
                    providers: [
                      BlocProvider<UniversityProgrammesBloc>.value(
                        value: real ?? bloc,
                      ),
                      BlocProvider<ConnectivityCubit>.value(
                        value: connectivity,
                      ),
                    ],
                    child: slots == null
                        ? const UniversityProgrammesPage()
                        : slots(const UniversityProgrammesPage()),
                  ),
                ),
              ],
            ),
            GoRoute(path: 'programme/:id', builder: location),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      locale: locale,
      size: size,
      textScale: textScale,
      settle: false,
    );
    unawaited(
      router.push(AppRoutes.universityProgrammesLocation(1, levelId: 6)),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Finder programme(int id) => find.byKey(ValueKey('programme-$id'));

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no exception in ${locale.languageCode}', (tester) async {
        await pumpProgrammes(
          tester,
          _loaded(
            university: CatalogueSamples.university(
              name: CatalogueSamples.longestUniversityName,
            ),
            count: 15,
            lastPage: 3,
            total: 40,
            next: NextPageStatus.failure,
          ).copyWith(refreshFailure: const Failure.timeout()),
          status: ConnectivityStatus.offline,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expect(tester.takeException(), isNull);
        expectNoOverflow(tester);
        expect(programme(1), findsOneWidget);
      });
    }
  });

  group('PTS 2: states', () {
    testWidgets('loading (P.7): the header, then the placeholders, '
        'announced once', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpProgrammes(
        tester,
        UniversityProgrammesState(
          university: CatalogueSamples.university(),
          levels: _levels,
          levelId: 6,
        ),
        settle: false,
      );
      expect(find.text(_en.programmesLabel), findsOneWidget);
      expect(find.byType(AppLogoTile), findsOneWidget);
      expect(find.byType(UniversityProgrammesSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel(_en.loadingLabel), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('success (P.2): the header, the chips, the count line, the '
        'rows and the fees note', (tester) async {
      await pumpProgrammes(tester, _loaded());

      // The university's own total, whatever the level (Maro, 2026-11-08).
      expect(
        find.text('${isolate('جامعة APU')} · ${_en.programmeCount(30, '30')}'),
        findsOneWidget,
      );
      expect(find.byType(AppLogoTile), findsOneWidget);
      expect(
        tester.widget<AppChip>(find.byKey(const ValueKey('level-6'))).selected,
        isTrue,
      );
      expect(
        find.text(
          '${_en.programmesAtLevelCount(3, isolate('Diploma'))} '
          '${_en.programmesAtThisUniversity}',
          findRichText: true,
        ),
        findsOneWidget,
      );
      for (var id = 1; id <= 3; id++) {
        expect(programme(id), findsOneWidget);
      }
      expect(find.text(_en.programmesFeesNote), findsOneWidget);
    });

    testWidgets('every level: "{n} programmes at this university"', (
      tester,
    ) async {
      await pumpProgrammes(tester, _loaded(levelId: null, total: 15));
      expect(
        find.text(
          '${_en.programmeCount(15, '15')} ${_en.programmesAtThisUniversity}',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('no programme count in the catalogue: the name alone', (
      tester,
    ) async {
      await pumpProgrammes(
        tester,
        _loaded(university: const University(id: 1, name: 'APU')),
      );
      expect(find.text(isolate('APU')), findsOneWidget);
    });

    testWidgets('none at the level (P.3): the line and "Show all '
        'programmes", which clears the level', (tester) async {
      await pumpProgrammes(tester, _loaded(count: 0, levelId: 5));

      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(
        find.text(_en.programmesNoneAtLevelTitle(isolate('Bachelor'))),
        findsOneWidget,
      );
      expect(find.textContaining('counsellor'), findsNothing);
      await tester.tap(find.widgetWithText(AppButton, _en.programmesShowAll));
      verify(
        () => bloc.add(const UniversityProgrammesEvent.levelChanged(null)),
      ).called(1);
    });

    testWidgets('offline (P.9): the banner, its copy, Try again retries '
        'once, nothing about Saved (FR-036)', (tester) async {
      await pumpProgrammes(
        tester,
        UniversityProgrammesState(
          status: CatalogueStatus.offline,
          university: CatalogueSamples.university(),
          levels: _levels,
          levelId: 6,
          failure: const Failure.network(),
        ),
        status: ConnectivityStatus.offline,
      );
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text(_en.programmesOfflineBody), findsOneWidget);
      expect(find.textContaining('Saved'), findsNothing);
      expect(find.textContaining('saved'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      verify(
        () => bloc.add(const UniversityProgrammesEvent.retried()),
      ).called(1);
    });

    testWidgets('error (P.8): its copy, no raw server text, Try again '
        'retries once', (tester) async {
      await pumpProgrammes(
        tester,
        const UniversityProgrammesState(
          status: CatalogueStatus.failure,
          failure: Failure.server(statusCode: 500, message: 'raw text'),
        ),
      );
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text(_en.programmesLoadErrorBody), findsOneWidget);
      expect(find.textContaining('raw text'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      verify(
        () => bloc.add(const UniversityProgrammesEvent.retried()),
      ).called(1);
    });

    testWidgets('not found (U.10)', (tester) async {
      await pumpProgrammes(
        tester,
        const UniversityProgrammesState(status: CatalogueStatus.notFound),
      );
      expect(find.byType(NotFoundView), findsOneWidget);
      expect(find.text(_en.programmesLabel), findsOneWidget);
    });

    testWidgets('a failed pull shows its error line over the list', (
      tester,
    ) async {
      await pumpProgrammes(
        tester,
        _loaded().copyWith(refreshFailure: const Failure.timeout()),
      );
      expect(find.byType(AppBanner), findsNWidgets(2));
      expect(programme(1), findsOneWidget);
    });

    testWidgets('a pull shows the indicator until the reload ends, and '
        'keeps the list', (tester) async {
      await pumpProgrammes(tester, _loaded());

      await tester.fling(programme(1), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      expect(programme(1), findsOneWidget);

      final event =
          verify(
                () => bloc.add(
                  captureAny(that: isA<UniversityProgrammesRefreshed>()),
                ),
              ).captured.single
              as UniversityProgrammesRefreshed;
      event.done?.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(programme(1), findsOneWidget);
    });
  });

  group('paging (US4 #7)', () {
    testWidgets('scrolling near the end loads page 2 once', (tester) async {
      final getProgrammes = MockGetUniversityProgrammesUseCase();
      final getUniversities = MockGetUniversitiesUseCase();
      final getOverview = MockGetExploreOverviewUseCase();
      final getConnectivity = MockGetConnectivityStatusUseCase();
      registerFallbackValue(const NoParams());
      registerFallbackValue(const RefreshParams());
      registerFallbackValue(const UniversityProgrammesParams(universityId: 0));
      when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
      when(
        () => getUniversities(any()),
      ).thenAnswer((_) async => Right([CatalogueSamples.university()]));
      when(() => getOverview(any())).thenAnswer(
        (_) async => Right<Failure, ExploreOverview>(
          CatalogueSamples.overview(),
        ),
      );
      // Long pages, so the first is well over a screen from its end.
      ProgrammePage page(int number) => CatalogueSamples.page(
        _programmes(40, from: number * 100),
        page: number,
        lastPage: 3,
        total: 45,
      );
      for (final number in [1, 3]) {
        when(
          () => getProgrammes(
            any(
              that: isA<UniversityProgrammesParams>().having(
                (p) => p.page,
                'page',
                number,
              ),
            ),
          ),
        ).thenAnswer((_) async => Right(page(number)));
      }
      // Page 2 waits until the test lets it through.
      final second = Completer<Either<Failure, ProgrammePage>>();
      when(
        () => getProgrammes(
          any(
            that: isA<UniversityProgrammesParams>().having(
              (p) => p.page,
              'page',
              2,
            ),
          ),
        ),
      ).thenAnswer((_) => second.future);
      final real = UniversityProgrammesBloc(
        getUniversities: getUniversities,
        getProgrammes: getProgrammes,
        getOverview: getOverview,
        getConnectivity: getConnectivity,
      )..add(const UniversityProgrammesEvent.started(universityId: 1));

      await pumpProgrammes(tester, _loaded(), real: real);
      expect(programme(101), findsOneWidget);
      verifyNever(
        () => getProgrammes(
          any(
            that: isA<UniversityProgrammesParams>().having(
              (p) => p.page,
              'page',
              2,
            ),
          ),
        ),
      );

      // Several drags while page 2 is on its way.
      for (var i = 0; i < 4; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pump(const Duration(milliseconds: 20));
      }
      // Let the last fling settle before page 2 lands.
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      second.complete(Right(page(2)));
      await tester.pump();
      await tester.pump();
      verify(
        () => getProgrammes(
          any(
            that: isA<UniversityProgrammesParams>().having(
              (p) => p.page,
              'page',
              2,
            ),
          ),
        ),
      ).called(1);
      expect(real.state.items.length, greaterThanOrEqualTo(80));

      // The bloc isn't closed: under the widget test's fake clock its close
      // never completes. Its own tests close it after paging.
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('a list too short to scroll asks for the next page itself', (
      tester,
    ) async {
      await pumpProgrammes(tester, _loaded(lastPage: 2, total: 20));
      verify(
        () => bloc.add(const UniversityProgrammesEvent.nextPageRequested()),
      ).called(greaterThanOrEqualTo(1));
    });

    testWidgets('the last page asks for nothing more', (tester) async {
      await pumpProgrammes(tester, _loaded(count: 15));
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      verifyNever(
        () => bloc.add(const UniversityProgrammesEvent.nextPageRequested()),
      );
    });

    testWidgets('a next page on its way: the loader, announced', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpProgrammes(
        tester,
        // Three rows, so the loader under them is on screen.
        _loaded(lastPage: 3, next: NextPageStatus.loading),
        settle: false,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.bySemanticsLabel(_en.loadingLabel), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a next page that failed: its line and "Try again", which '
        'asks again; scrolling alone does not', (tester) async {
      await pumpProgrammes(
        tester,
        _loaded(count: 15, lastPage: 3, next: NextPageStatus.failure),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      verifyNever(
        () => bloc.add(const UniversityProgrammesEvent.nextPageRequested()),
      );
      expect(find.text(_en.programmesLoadMoreFailed), findsOneWidget);
      final retry = find.widgetWithText(AppButton, _en.catalogueTryAgain);
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      verify(
        () => bloc.add(
          const UniversityProgrammesEvent.nextPageRequested(retry: true),
        ),
      ).called(1);
    });
  });

  group('navigation', () {
    testWidgets('a row opens its programme at the current level', (
      tester,
    ) async {
      await pumpProgrammes(tester, _loaded());
      await tester.tap(programme(2));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.programmeLocation(2, levelId: 6)}'),
        findsOneWidget,
      );
    });

    testWidgets('a chip changes the level; the chosen one again clears it', (
      tester,
    ) async {
      await pumpProgrammes(tester, _loaded());
      await tester.tap(find.byKey(const ValueKey('level-5')));
      await tester.tap(find.byKey(const ValueKey('level-6')));
      verify(
        () => bloc.add(const UniversityProgrammesEvent.levelChanged(5)),
      ).called(1);
      verify(
        () => bloc.add(const UniversityProgrammesEvent.levelChanged(null)),
      ).called(1);
    });

    testWidgets('back returns to U.7', (tester) async {
      await pumpProgrammes(tester, _loaded());
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.universityLocation(1)}'),
        findsOneWidget,
      );
    });
  });

  group('catalogue slots (spec 006, routing-and-slots §2)', () {
    const overlayKey = Key('overlay');

    testWidgets('the overlay sits at the bottom, under the list', (
      tester,
    ) async {
      await pumpProgrammes(
        tester,
        _loaded(),
        slots: (page) => CatalogueSlots(
          bottomOverlay: (_) => const SizedBox(key: overlayKey, height: 40),
          child: page,
        ),
      );
      final overlay = tester.getRect(find.byKey(overlayKey));
      expect(overlay.bottom, ComponentLayout.designSize.height);
      expectNoOverflow(tester);
    });

    testWidgets('without slots nothing is at the bottom', (tester) async {
      await pumpProgrammes(tester, _loaded());
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold).last).bottomNavigationBar,
        isNull,
      );
    });
  });

  group('PTS 3: semantics', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('every control labelled, 48 x 48 targets '
          '(${locale.languageCode})', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpProgrammes(tester, _loaded(), locale: locale);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expectMinTapTarget(tester, find.byKey(const ValueKey('level-6')));
        semantics.dispose();
      });
    }
  });

  testWidgets('PTS 4: a bare university and bare programmes leave no empty '
      'label, "null" or lone separator', (tester) async {
    await pumpProgrammes(
      tester,
      _loaded(
        university: CatalogueSamples.bareUniversity(),
      ).copyWith(
        items: const [
          Programme(
            id: 1,
            name: 'Diploma in Law',
            university: UniversityRef(id: 35, name: 'IMU'),
            level: LevelRef(id: 6, name: 'Diploma'),
            departmentId: 1,
            departmentName: 'LAW',
          ),
        ],
        total: 1,
      ),
    );
    expect(find.textContaining('null'), findsNothing);
    expect(find.textContaining(' · '), findsNothing);
    expect(find.textContaining('\u00A0· '), findsNothing);
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
    expect(texts.where((t) => t.trim().isEmpty), isEmpty);
  });
}
