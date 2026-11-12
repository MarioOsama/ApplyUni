// A university's details (U.7, U.10, U.14–U.16; spec 005 US4, T048)
// against the page test standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/every_programme_link.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_rows_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/read_more_text.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_details_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_header.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_stat_tiles.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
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

List<Programme> _programmes(int count) => [
  for (var id = 1; id <= count; id++) CatalogueSamples.programme(id: id),
];

/// APU with every value, as [CatalogueSamples.university], with the
/// given changes (the entity has no `copyWith`).
University _apu({
  String name = 'جامعة APU',
  String? feeFrom = '7000',
  String? description,
}) => University(
  id: 1,
  name: name,
  country: 'Malaysia',
  location: 'Kuala Lumpur',
  programmeCount: 30,
  studentCount: 13000,
  feeFrom: feeFrom,
  description: description,
);

UniversityDetailsState _loaded({
  University? university,
  CatalogueStatus section = CatalogueStatus.success,
  int? levelId = 6,
  int count = 3,
}) => UniversityDetailsState(
  status: CatalogueStatus.success,
  university: university ?? CatalogueSamples.university(),
  levels: _levels,
  section: ProgrammesSection(
    status: section,
    levelId: levelId,
    items: section == CatalogueStatus.success ? _programmes(count) : const [],
    total: section == CatalogueStatus.success ? count : 0,
  ),
);

/// About 600 characters, as long as a real description might run.
final String _longDescription = List.filled(
  12,
  'APU is one of Malaysia’s highest rated private universities.',
).join(' ');

void main() {
  late MockUniversityDetailsCubit cubit;
  late MockConnectivityCubit connectivity;
  late GoRouter router;

  setUp(() {
    cubit = MockUniversityDetailsCubit();
    connectivity = MockConnectivityCubit();
    when(() => cubit.retry()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.selectLevel(any())).thenAnswer((_) async {});
  });

  /// Pumps U.7 at `/explore/university/1?level=6` over a stand-in
  /// Explore, with stand-ins for the pages it opens (they show their
  /// location).
  Future<void> pumpDetails(
    WidgetTester tester,
    UniversityDetailsState state, {
    ConnectivityStatus status = ConnectivityStatus.online,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    CatalogueSlots Function(Widget page)? slots,
  }) async {
    whenListen(
      cubit,
      const Stream<UniversityDetailsState>.empty(),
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
      initialLocation: AppRoutes.explorePath,
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: location,
          routes: [
            GoRoute(
              path: 'university/:id',
              builder: (_, _) => MultiBlocProvider(
                providers: [
                  BlocProvider<UniversityDetailsCubit>.value(value: cubit),
                  BlocProvider<ConnectivityCubit>.value(value: connectivity),
                ],
                child: slots == null
                    ? const UniversityDetailsPage()
                    : slots(const UniversityDetailsPage()),
              ),
              routes: [GoRoute(path: 'programmes', builder: location)],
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
    unawaited(router.push(AppRoutes.universityLocation(1, levelId: 6)));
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
        final university = _apu(
          name: CatalogueSamples.longestUniversityName,
          description: _longDescription,
        );
        await pumpDetails(
          tester,
          _loaded(university: university).copyWith(
            refreshFailure: const Failure.timeout(),
          ),
          status: ConnectivityStatus.offline,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expect(tester.takeException(), isNull);
        expectNoOverflow(tester);
        expect(find.byType(UniversityHeader), findsOneWidget);
      });
    }
  });

  group('PTS 2: states', () {
    testWidgets('loading (U.14): the hero with back over the placeholders, '
        'announced once', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpDetails(tester, const UniversityDetailsState(), settle: false);

      expect(find.byType(AppAppBar), findsOneWidget);
      expect(find.bySemanticsLabel(_en.actionBack), findsOneWidget);
      expect(find.byType(UniversityDetailsSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel(_en.loadingLabel), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('the header shows before the section (US4 #1)', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        _loaded(section: CatalogueStatus.loading),
        settle: false,
      );

      expect(find.text(isolate('جامعة APU')), findsOneWidget);
      expect(find.byType(AppStatTile), findsNWidgets(3));
      expect(find.text(_en.programmesLabel), findsWidgets);
      expect(find.byType(ProgrammeRowsSkeleton), findsOneWidget);
      expect(find.byType(UniversityDetailsSkeleton), findsNothing);
    });

    testWidgets('success (U.7): the header, the three tiles, three '
        'programmes, then "See every programme"', (tester) async {
      await pumpDetails(tester, _loaded());

      expect(find.byType(UniversityHeader), findsOneWidget);
      for (final label in [
        _en.universityFeesFrom,
        _en.universityStudents,
        _en.programmesLabel,
      ]) {
        expect(
          find.descendant(
            of: find.byType(AppStatTile),
            matching: find.text(label),
          ),
          findsOneWidget,
        );
      }
      expect(find.text(ltr('7000')), findsOneWidget);
      expect(find.text('13,000'), findsOneWidget);
      for (var id = 1; id <= 3; id++) {
        expect(programme(id), findsOneWidget);
      }
      expect(find.byType(EveryProgrammeLink), findsOneWidget);
      // The catalogue sends no description today.
      expect(find.byType(ReadMoreText), findsNothing);
      // Saving and sharing aren't in 005 (FR-018).
      expect(find.bySemanticsLabel(_en.actionSave), findsNothing);
      expect(find.bySemanticsLabel(_en.actionShare), findsNothing);
    });

    testWidgets('every stat missing: no tile row (US4 #2)', (tester) async {
      await pumpDetails(
        tester,
        _loaded(university: CatalogueSamples.bareUniversity()),
      );
      expect(find.byType(AppStatTile), findsNothing);
      expect(find.byType(UniversityHeader), findsOneWidget);
    });

    testWidgets('a missing stat is left out, the others close up from the '
        'start', (tester) async {
      await pumpDetails(
        tester,
        _loaded(
          university: _apu(feeFrom: null),
        ),
      );
      final tiles = find.byType(AppStatTile);
      expect(tiles, findsNWidgets(2));
      expect(find.text(_en.universityFeesFrom), findsNothing);
      final header = tester.getRect(find.byType(UniversityHeader));
      expect(tester.getRect(tiles.first).left, header.left);
    });

    testWidgets('a description of 600 characters at 1.3: three lines, then '
        '"Read more" shows it all (US4 #3)', (tester) async {
      await pumpDetails(
        tester,
        _loaded(
          university: _apu(description: _longDescription),
        ),
        textScale: ComponentLayout.largeTextScale,
      );
      Text body() => tester.widget<Text>(
        find
            .descendant(
              of: find.byType(ReadMoreText),
              matching: find.byType(Text),
            )
            .first,
      );
      expect(body().maxLines, ReadMoreText.universityLines);
      final link = find.widgetWithText(AppTextLink, _en.catalogueReadMore);
      await tester.ensureVisible(link);
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(body().maxLines, isNull);
      expect(link, findsNothing);
      expectNoOverflow(tester);
    });

    testWidgets('a short description: no "Read more"', (tester) async {
      await pumpDetails(
        tester,
        _loaded(
          university: _apu(description: 'A short line.'),
        ),
      );
      expect(find.byType(ReadMoreText), findsOneWidget);
      expect(find.text(_en.catalogueReadMore), findsNothing);
    });

    testWidgets('a university with no programmes at all: no section', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        _loaded(section: CatalogueStatus.empty, levelId: null),
      );
      expect(find.byType(AppDropdownButton), findsNothing);
      expect(find.text(_en.programmesShowAll), findsNothing);
    });

    testWidgets('not found (U.10): "University" over the state', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        const UniversityDetailsState(status: CatalogueStatus.notFound),
      );
      expect(find.text(_en.universityLabel), findsOneWidget);
      expect(find.byType(NotFoundView), findsOneWidget);
      expect(find.text(_en.universityNotFoundTitle), findsOneWidget);
    });

    testWidgets('offline with nothing known (U.16): its copy, Try again '
        'retries once, nothing about Saved (FR-036)', (tester) async {
      await pumpDetails(
        tester,
        const UniversityDetailsState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
        status: ConnectivityStatus.offline,
      );
      expect(find.text(_en.universityLabel), findsOneWidget);
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text(_en.universityOfflineBody), findsOneWidget);
      expect(find.textContaining('Saved'), findsNothing);
      expect(find.textContaining('saved'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      await tester.pump();
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('offline with the university known: the banner, the '
        "header, and the section's offline line", (tester) async {
      await pumpDetails(
        tester,
        _loaded(section: CatalogueStatus.offline),
        status: ConnectivityStatus.offline,
      );
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(UniversityHeader), findsOneWidget);
      expect(find.text(_en.programmesOfflineBody), findsOneWidget);
      expect(find.textContaining('Saved'), findsNothing);

      final retry = find.widgetWithText(AppButton, _en.catalogueTryAgain);
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pump();
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('error (U.15): its copy, no raw server text, Try again '
        'retries once', (tester) async {
      await pumpDetails(
        tester,
        const UniversityDetailsState(
          status: CatalogueStatus.failure,
          failure: Failure.server(statusCode: 500, message: 'raw text'),
        ),
      );
      expect(find.text(_en.universityLabel), findsOneWidget);
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text(_en.universityLoadErrorBody), findsOneWidget);
      expect(find.textContaining('raw text'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      await tester.pump();
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('a failed pull shows its error line over the content', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        _loaded().copyWith(refreshFailure: const Failure.timeout()),
      );
      expect(find.byType(AppBanner), findsOneWidget);
      expect(find.byType(UniversityHeader), findsOneWidget);
    });

    testWidgets('a pull shows the indicator until the reload ends, and '
        'keeps the content', (tester) async {
      final done = Completer<void>();
      when(() => cubit.refresh()).thenAnswer((_) => done.future);
      await pumpDetails(tester, _loaded());

      await tester.fling(
        find.byType(UniversityHeader),
        const Offset(0, 400),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      expect(find.byType(UniversityHeader), findsOneWidget);
      verify(() => cubit.refresh()).called(1);

      done.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(programme(1), findsOneWidget);
    });

    testWidgets('a pull on the error state reloads', (tester) async {
      await pumpDetails(
        tester,
        const UniversityDetailsState(
          status: CatalogueStatus.failure,
          failure: Failure.timeout(),
        ),
      );
      await tester.fling(
        find.byType(AppErrorState),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      verify(() => cubit.refresh()).called(1);
    });
  });

  group('navigation', () {
    testWidgets("a programme opens at the section's level", (tester) async {
      await pumpDetails(tester, _loaded());

      await tester.ensureVisible(programme(2));
      await tester.tap(programme(2));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.programmeLocation(2, levelId: 6)}'),
        findsOneWidget,
      );
    });

    testWidgets('"See every programme" opens P.2 at the level shown', (
      tester,
    ) async {
      await pumpDetails(tester, _loaded());

      await tester.ensureVisible(find.byType(EveryProgrammeLink));
      await tester.tap(find.byType(EveryProgrammeLink));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'at ${AppRoutes.universityProgrammesLocation(1, levelId: 6)}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('every level: a programme opens with no level', (
      tester,
    ) async {
      await pumpDetails(tester, _loaded(levelId: null));

      await tester.ensureVisible(programme(1));
      await tester.tap(programme(1));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.programmeLocation(1)}'),
        findsOneWidget,
      );
    });

    testWidgets('a double tap pushes once', (tester) async {
      await pumpDetails(tester, _loaded());

      await tester.ensureVisible(programme(1));
      await tester.tap(programme(1));
      await tester.tap(programme(1), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('at /explore/programme', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('a level picked in the sheet goes to the cubit', (
      tester,
    ) async {
      await pumpDetails(tester, _loaded());

      await tester.ensureVisible(find.byType(AppDropdownButton));
      await tester.tap(find.byType(AppDropdownButton));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .byWidgetPredicate((w) => w is AppListRow && w.title == 'Bachelor')
            .last,
      );
      await tester.pumpAndSettle();
      verify(() => cubit.selectLevel(5)).called(1);
    });

    for (final (name, state) in [
      ('U.7', _loaded()),
      (
        'U.10',
        const UniversityDetailsState(status: CatalogueStatus.notFound),
      ),
    ]) {
      testWidgets('back on $name returns to Explore', (tester) async {
        await pumpDetails(tester, state);

        await tester.tap(find.bySemanticsLabel(_en.actionBack));
        await tester.pumpAndSettle();
        expect(find.text('at ${AppRoutes.explorePath}'), findsOneWidget);
      });
    }
  });

  group('catalogue slots (spec 006, routing-and-slots §2)', () {
    const cardKey = Key('university-card');
    const overlayKey = Key('overlay');

    CatalogueSlots Function(Widget page) withSlots(List<int> cards) =>
        (page) => CatalogueSlots(
          universityCard: (_, id) {
            cards.add(id);
            return const SizedBox(key: cardKey, height: 64);
          },
          bottomOverlay: (_) => const SizedBox(key: overlayKey, height: 40),
          child: page,
        );

    testWidgets('the card sits under the stat tiles, for this university; '
        'the overlay at the bottom', (tester) async {
      final cards = <int>[];
      await pumpDetails(tester, _loaded(), slots: withSlots(cards));

      expect(cards.toSet(), {1});
      expect(
        tester.getRect(find.byKey(cardKey)).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byType(UniversityStatTiles)).bottom,
        ),
      );
      final overlay = tester.getRect(find.byKey(overlayKey));
      expect(overlay.bottom, ComponentLayout.designSize.height);
      expectNoOverflow(tester);
    });

    testWidgets('the overlay shows while loading and on the framed states', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        const UniversityDetailsState(),
        settle: false,
        slots: withSlots([]),
      );
      expect(find.byKey(overlayKey), findsOneWidget);

      await pumpDetails(
        tester,
        const UniversityDetailsState(status: CatalogueStatus.notFound),
        slots: withSlots([]),
      );
      expect(find.byKey(overlayKey), findsOneWidget);
    });

    testWidgets('without slots: no card, nothing at the bottom', (
      tester,
    ) async {
      await pumpDetails(tester, _loaded());
      expect(find.byKey(cardKey), findsNothing);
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
        await pumpDetails(tester, _loaded(), locale: locale);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expectMinTapTarget(tester, find.byType(AppDropdownButton));
        expect(
          tester.getSemantics(find.text(isolate('جامعة APU'))),
          matchesSemantics(label: isolate('جامعة APU'), isHeader: true),
        );
        semantics.dispose();
      });
    }
  });

  testWidgets('PTS 4: a bare university and bare programmes leave no empty '
      'label, "null" or lone separator', (tester) async {
    await pumpDetails(
      tester,
      _loaded(university: CatalogueSamples.bareUniversity()).copyWith(
        section: const ProgrammesSection(
          status: CatalogueStatus.success,
          levelId: 6,
          items: [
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
