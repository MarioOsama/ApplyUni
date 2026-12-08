// Explore (U.1, U.8, U.9; spec 005 US1, T033) against the page test
// standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bell_button.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_grid.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/level_chip_row.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/universities_carousel.dart';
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
import '../../../auth/auth_samples.dart';
import '../../catalogue_fields.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

const _devEntryKey = Key('dev-entry');

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

ExploreState _success({
  List<University>? universities,
  List<Field>? fields,
  int? levelId,
}) => ExploreState(
  status: CatalogueStatus.success,
  overview: CatalogueSamples.overview(
    universities: universities,
    fields: fields,
  ),
  levelId: levelId,
);

void main() {
  late MockExploreCubit cubit;
  late MockConnectivityCubit connectivity;
  late GoRouter router;

  setUp(() {
    cubit = MockExploreCubit();
    connectivity = MockConnectivityCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
  });

  /// Pumps Explore at `/explore` in [state], with stand-ins for the pages
  /// it opens (they show their location).
  Future<void> pumpExplore(
    WidgetTester tester,
    ExploreState state, {
    Stream<ExploreState>? states,
    ConnectivityStatus status = ConnectivityStatus.online,
    WidgetBuilder? devEntry,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    AuthState authState = const AuthState.unauthenticated(),
    Widget Function(Widget page)? slots,
  }) async {
    whenListen(
      cubit,
      states ?? const Stream<ExploreState>.empty(),
      initialState: state,
    );
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: status),
    );
    Widget location(BuildContext _, GoRouterState route) =>
        Scaffold(body: Text('at ${route.uri}'));
    // U.2's and U.17's stand-ins close with a level, as the real ones do.
    Widget closing(BuildContext context, GoRouterState route) => Scaffold(
      body: Column(
        children: [
          Text('at ${route.uri}'),
          TextButton(
            onPressed: () => context.pop<int?>(5),
            child: const Text('close with 5'),
          ),
          TextButton(
            onPressed: () => context.pop<int?>(),
            child: const Text('close with none'),
          ),
        ],
      ),
    );
    router = GoRouter(
      initialLocation: AppRoutes.explorePath,
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider<ExploreCubit>.value(value: cubit),
              BlocProvider<ConnectivityCubit>.value(value: connectivity),
            ],
            child: (slots ?? (page) => page)(ExplorePage(devEntry: devEntry)),
          ),
          routes: [
            GoRoute(path: 'universities', builder: location),
            GoRoute(path: 'university/:id', builder: location),
            GoRoute(path: 'field/:id', builder: closing),
            GoRoute(path: 'fields', builder: closing),
          ],
        ),
        GoRoute(path: AppRoutes.notificationsPath, builder: location),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      locale: locale,
      size: size,
      textScale: textScale,
      settle: settle,
      authState: authState,
    );
  }

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no exception in ${locale.languageCode}', (tester) async {
        await pumpExplore(
          tester,
          _success(
            universities: [
              CatalogueSamples.university(
                name: CatalogueSamples.longestUniversityName,
              ),
              CatalogueSamples.university(
                id: 2,
                name: CatalogueSamples.longestUniversityName,
              ),
            ],
          ),
          status: ConnectivityStatus.offline,
          devEntry: (_) => const SizedBox(key: _devEntryKey, height: 48),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expect(tester.takeException(), isNull);
        expectNoOverflow(tester);
        expect(find.byType(UniversitiesCarousel), findsOneWidget);
      });
    }
  });

  group('PTS 2: states', () {
    testWidgets('loading: the U.8 placeholders, announced as loading', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpExplore(tester, const ExploreState(), settle: false);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CatalogueSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel(_en.loadingLabel), findsOneWidget);
      expect(find.byType(UniversitiesCarousel), findsNothing);
      // The header and its search stay while it loads.
      expect(find.text(_en.exploreTitle), findsOneWidget);
      expect(find.byType(AppSearchField), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('success: the header, the search entry and the carousel', (
      tester,
    ) async {
      await pumpExplore(tester, _success());

      expect(find.text(_en.exploreTitle), findsOneWidget);
      expect(find.text(_en.exploreSubtitle), findsOneWidget);
      expect(find.text(_en.exploreLanguageToggle), findsOneWidget);
      expect(find.byType(AppSearchField), findsOneWidget);
      expect(find.byType(UniversitiesCarousel), findsOneWidget);
      expect(find.text(isolate('UCSI')), findsOneWidget);
      expect(find.byType(CatalogueSkeleton), findsNothing);
      expect(find.byType(AppBanner), findsNothing);
      expect(find.byType(OfflineBanner), findsNothing);
    });

    testWidgets('success with no universities shows no carousel', (
      tester,
    ) async {
      await pumpExplore(tester, _success(universities: const []));

      expect(tester.takeException(), isNull);
      expect(find.byType(UniversitiesCarousel), findsNothing);
      expect(find.text(_en.exploreTitle), findsOneWidget);
    });

    testWidgets('offline (U.9): one copy, Try again retries once, nothing '
        'about Saved (FR-036)', (tester) async {
      await pumpExplore(
        tester,
        const ExploreState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
      );

      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text(_en.exploreLoadErrorTitle), findsOneWidget);
      expect(find.text(_en.exploreLoadErrorBody), findsOneWidget);
      expect(find.textContaining('Saved'), findsNothing);
      expect(find.byType(AppButton), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      await tester.pump();
      verify(() => cubit.load()).called(1);
    });

    testWidgets('airplane mode at first load: the navy banner over U.9, as '
        'the frame draws it', (tester) async {
      await pumpExplore(
        tester,
        const ExploreState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
        status: ConnectivityStatus.offline,
      );

      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(
        tester.getRect(find.byType(OfflineBanner)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(AppOfflineState)).top),
      );
      expect(find.textContaining('Saved'), findsNothing);
      expect(find.textContaining('saved'), findsNothing);
    });

    testWidgets('error (U.9): Try again retries once, no raw server text', (
      tester,
    ) async {
      await pumpExplore(
        tester,
        const ExploreState(
          status: CatalogueStatus.failure,
          failure: Failure.server(statusCode: 503, message: 'raw text'),
        ),
      );

      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text(_en.exploreLoadErrorTitle), findsOneWidget);
      expect(find.textContaining('raw text'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      await tester.pump();
      verify(() => cubit.load()).called(1);
    });

    testWidgets('offline over loaded content: the navy banner, content kept', (
      tester,
    ) async {
      await pumpExplore(
        tester,
        _success(),
        status: ConnectivityStatus.offline,
      );

      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(UniversitiesCarousel), findsOneWidget);
      expect(find.textContaining('Saved'), findsNothing);
    });

    testWidgets('a failed pull shows its error line over the content', (
      tester,
    ) async {
      await pumpExplore(
        tester,
        _success().copyWith(refreshFailure: const Failure.timeout()),
      );

      expect(find.byType(AppBanner), findsOneWidget);
      expect(find.byType(UniversitiesCarousel), findsOneWidget);
    });

    testWidgets('a pull shows the indicator, reloads and keeps the content '
        '(US1 #7)', (tester) async {
      final done = Completer<void>();
      when(() => cubit.refresh()).thenAnswer((_) => done.future);
      await pumpExplore(tester, _success());

      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 400),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      verify(() => cubit.refresh()).called(1);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      expect(find.byType(UniversitiesCarousel), findsOneWidget);

      done.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(find.byType(UniversitiesCarousel), findsOneWidget);
    });

    testWidgets('a short page still takes the pull', (tester) async {
      await pumpExplore(
        tester,
        const ExploreState(
          status: CatalogueStatus.failure,
          failure: Failure.unknown(),
        ),
      );

      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      verify(() => cubit.refresh()).called(1);
    });

    testWidgets('a new state from the cubit replaces the placeholders', (
      tester,
    ) async {
      final states = StreamController<ExploreState>();
      addTearDown(states.close);
      await pumpExplore(
        tester,
        const ExploreState(),
        states: states.stream,
        settle: false,
      );
      expect(find.byType(CatalogueSkeleton), findsOneWidget);

      states.add(_success());
      await tester.pumpAndSettle();
      expect(find.byType(CatalogueSkeleton), findsNothing);
      expect(find.byType(UniversitiesCarousel), findsOneWidget);
    });
  });

  group('the dev entry', () {
    testWidgets('shows at the end of the scroll when given', (tester) async {
      await pumpExplore(
        tester,
        _success(),
        devEntry: (_) => const SizedBox(key: _devEntryKey, height: 48),
      );
      await tester.scrollUntilVisible(
        find.byKey(_devEntryKey),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(_devEntryKey), findsOneWidget);
    });

    testWidgets('shows in the error state too', (tester) async {
      await pumpExplore(
        tester,
        const ExploreState(
          status: CatalogueStatus.failure,
          failure: Failure.unknown(),
        ),
        devEntry: (_) => const SizedBox(key: _devEntryKey, height: 48),
      );
      expect(
        find.byKey(_devEntryKey, skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('is absent when not given (prod)', (tester) async {
      await pumpExplore(tester, _success());
      expect(find.byKey(_devEntryKey, skipOffstage: false), findsNothing);
    });
  });

  group("Explore's prompts slot (spec 008 US4, N.6)", () {
    Widget Function(Widget) withPrompts(WidgetBuilder prompts) =>
        (page) => CatalogueSlots(
          explorePrompts: prompts,
          child: page,
        );

    testWidgets('without the slot, nothing is added', (tester) async {
      await pumpExplore(tester, _success());

      expect(find.byKey(const Key('prompts')), findsNothing);
    });

    testWidgets('the slot is built once, outside the scroll view, takes no '
        'room and no touch, and the page looks as before', (tester) async {
      var built = 0;
      await pumpExplore(
        tester,
        _success(),
        slots: withPrompts((_) {
          built++;
          return const SizedBox(key: Key('prompts'));
        }),
      );

      expect(find.byKey(const Key('prompts')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.byKey(const Key('prompts')),
        ),
        findsNothing,
      );
      expect(tester.getSize(find.byKey(const Key('prompts'))), Size.zero);
      expect(built, greaterThan(0));
      expect(find.text(_en.exploreTitle), findsOneWidget);
      expect(find.byType(UniversitiesCarousel), findsOneWidget);
      // The search entry still takes its tap.
      await tester.tap(find.byType(AppSearchField));
      await tester.pumpAndSettle();
      expect(find.textContaining('at /explore/universities'), findsOneWidget);
    });

    testWidgets('it stays built while the page scrolls far down', (
      tester,
    ) async {
      await pumpExplore(
        tester,
        _success(),
        slots: withPrompts((_) => const SizedBox(key: Key('prompts'))),
        size: ComponentLayout.smallSize,
      );

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('prompts')), findsOneWidget);
    });
  });

  group("the bell's badge (spec 008 US3, N.5)", () {
    // What the app layer's slot does, with a count the test sets.
    Widget Function(Widget) withCount(int? count) =>
        (page) => CatalogueSlots(
          bellBadge: (_, header) => header(count),
          child: page,
        );

    Finder badgeText(String text) => find.descendant(
      of: find.byType(NavBellButton),
      matching: find.text(text),
    );

    testWidgets('without the slot there is no count', (tester) async {
      await pumpExplore(tester, _success());

      expect(
        tester.widget<AppAppBar>(find.byType(AppAppBar)).unreadCount,
        isNull,
      );
      expect(
        find.descendant(
          of: find.byType(NavBellButton),
          matching: find.byType(Text),
        ),
        findsNothing,
      );
    });

    for (final locale in ComponentLayout.locales) {
      for (final (count, shown) in [(3, '3'), (9, '9'), (12, '9+')]) {
        testWidgets('${locale.languageCode}: $count shows "$shown" at '
            '360 x 640 @1.3, the label keeps the count, the bell still opens '
            'Notifications', (tester) async {
          final l10n = lookupAppLocalizations(locale);
          final semantics = tester.ensureSemantics();
          await pumpExplore(
            tester,
            _success(),
            slots: withCount(count),
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
          );

          expect(tester.takeException(), isNull);
          expectNoOverflow(tester);
          expect(badgeText(shown), findsOneWidget);
          final label = l10n.notificationsUnreadCount(count);
          expect(find.bySemanticsLabel(label), findsOneWidget);
          expect(find.bySemanticsLabel(l10n.notificationsLabel), findsNothing);
          final bell = tester.getSize(find.bySemanticsLabel(label));
          expect(
            bell.shortestSide,
            greaterThanOrEqualTo(AppSizes.minTapTarget),
          );

          await tester.tap(find.bySemanticsLabel(label));
          await tester.pumpAndSettle();
          expect(
            find.text('at ${AppRoutes.notificationsPath}'),
            findsOneWidget,
          );
          semantics.dispose();
        });
      }
    }

    testWidgets('null or zero shows no badge', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      for (final count in [null, 0]) {
        await pumpExplore(tester, _success(), slots: withCount(count));
        expect(
          find.bySemanticsLabel(l10n.notificationsLabel),
          findsOneWidget,
          reason: '$count',
        );
        expect(
          find.descendant(
            of: find.byType(NavBellButton),
            matching: find.byType(Text),
          ),
          findsNothing,
          reason: '$count',
        );
      }
    });
  });

  group('navigation', () {
    for (final authState in [
      const AuthState.guest(),
      const AuthState.authenticated(student: sampleStudent),
    ]) {
      final who = authState.isSignedIn ? 'signed in' : 'a guest';
      testWidgets('the bell pushes Notifications for $who, with no unread '
          'badge (US8, FR-031)', (tester) async {
        final l10n = lookupAppLocalizations(const Locale('en'));
        await pumpExplore(tester, _success(), authState: authState);

        expect(
          find.bySemanticsLabel(l10n.notificationsUnreadLabel),
          findsNothing,
        );
        final bar = tester.widget<AppAppBar>(find.byType(AppAppBar));
        expect(bar.hasUnread, isFalse);
        expect(bar.unreadCount, isNull);

        await tester.tap(find.bySemanticsLabel(l10n.notificationsLabel));
        await tester.pumpAndSettle();
        expect(find.text('at ${AppRoutes.notificationsPath}'), findsOneWidget);
        expect(router.canPop(), isTrue, reason: 'pushed over Explore');

        router.pop();
        await tester.pumpAndSettle();
        expect(find.byType(ExplorePage), findsOneWidget);
      });
    }

    testWidgets('a card opens its university, at the chosen level', (
      tester,
    ) async {
      await pumpExplore(tester, _success(levelId: 6));

      await tester.tap(find.byKey(const ValueKey('carousel-1')));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.universityLocation(1, levelId: 6)}'),
        findsOneWidget,
      );
    });

    testWidgets('the search entry opens the list focused, at the level '
        '(US2)', (tester) async {
      await pumpExplore(tester, _success(levelId: 6));

      await tester.tap(find.byType(AppSearchField));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'at ${AppRoutes.universitiesLocation(focus: true, levelId: 6)}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('"See all" opens the universities list', (tester) async {
      await pumpExplore(tester, _success());

      await tester.tap(find.byType(AppTextLink));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.universitiesLocation()}'),
        findsOneWidget,
      );
    });

    testWidgets('a double tap pushes once', (tester) async {
      await pumpExplore(tester, _success());

      final card = find.byKey(const ValueKey('carousel-1'));
      await tester.tap(card);
      await tester.tap(card, warnIfMissed: false);
      await tester.pumpAndSettle();
      // Offstage too: a second page would sit under the first.
      expect(
        find.textContaining('at /explore/university', skipOffstage: false),
        findsOneWidget,
      );

      router.pop();
      await tester.pumpAndSettle();
      // Back on Explore, a tap pushes again.
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.textContaining('at /explore/university'), findsOneWidget);
    });
  });

  group('PTS 3: semantics', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('every control labelled, 48 x 48 targets '
          '(${locale.languageCode})', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpExplore(tester, _success(), locale: locale);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }

    testWidgets('the header reads before the carousel', (tester) async {
      await pumpExplore(tester, _success());

      final title = tester.getRect(find.text(_en.exploreTitle));
      final search = tester.getRect(find.byType(AppSearchField));
      final carousel = tester.getRect(find.byType(UniversitiesCarousel));
      expect(title.top, lessThan(search.top));
      expect(search.bottom, lessThanOrEqualTo(carousel.top));
    });
  });

  testWidgets('PTS 4: a bare university leaves no empty label, "0" or '
      '"null"', (tester) async {
    await pumpExplore(
      tester,
      _success(universities: [CatalogueSamples.bareUniversity()]),
    );

    expect(find.text(isolate('IMU')), findsOneWidget);
    expect(find.textContaining('null'), findsNothing);
    expect(find.textContaining(RegExp(r'(^|\D)0(\D|$)')), findsNothing);
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
    expect(texts.where((t) => t.trim().isEmpty), isEmpty);
  });

  group('levels and fields (US3, T042)', () {
    setUp(() {
      when(() => cubit.selectLevel(any())).thenReturn(null);
      when(() => cubit.applyReturnedLevel(any())).thenReturn(null);
    });

    List<String> chipLabels(WidgetTester tester) => tester
        .widgetList<AppChip>(find.byType(AppChip))
        .map((chip) => chip.label)
        .toList();

    testWidgets('the chips in study order, then the fields, then the '
        'universities', (tester) async {
      await pumpExplore(tester, _success());
      expect(chipLabels(tester), ['Diploma', 'Bachelor']);
      final chips = tester.getRect(find.byType(LevelChipRow));
      final grid = tester.getRect(find.byType(FieldGrid));
      expect(chips.bottom, lessThan(grid.top));
      await tester.scrollUntilVisible(
        find.byType(UniversitiesCarousel),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.getRect(find.byType(UniversitiesCarousel)).top,
        greaterThan(tester.getRect(find.byType(FieldGrid)).bottom),
      );
    });

    testWidgets('Arabic level names in Arabic', (tester) async {
      await pumpExplore(tester, _success(), locale: const Locale('ar'));
      expect(chipLabels(tester), ['دبلومه', 'بكالوريوس']);
    });

    testWidgets('a chip chooses its level; the chosen one clears it', (
      tester,
    ) async {
      await pumpExplore(tester, _success(levelId: 6));
      await tester.tap(find.byKey(const ValueKey('level-5')));
      verify(() => cubit.selectLevel(5)).called(1);
      await tester.tap(find.byKey(const ValueKey('level-6')));
      verify(() => cubit.selectLevel(null)).called(1);
    });

    testWidgets('no programme count on Explore: it moved to U.17 (FR-012, '
        'amended 2026-11-09)', (tester) async {
      await pumpExplore(tester, _success(levelId: 6));
      expect(find.text(_en.programmeCount(400, '400')), findsNothing);
      expect(find.text(_en.programmeCount(2565, '2,565')), findsNothing);
    });

    testWidgets('40 fields: the first 6 tiles, and "See all 40" opens U.17 '
        "at the level; U.17's level comes back (FR-041, FR-014)", (
      tester,
    ) async {
      final fields = capturedFields();
      await pumpExplore(tester, _success(fields: fields, levelId: 6));
      expect(find.byType(AppFieldTile), findsNWidgets(FieldGrid.maxTiles));
      expect(find.byKey(ValueKey('field-${fields[6].id}')), findsNothing);

      final seeAllFields = find.text(_en.exploreSeeAll(40));
      await tester.tap(seeAllFields);
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.fieldsLocation(levelId: 6)}'),
        findsOneWidget,
      );
      await tester.tap(find.text('close with 5'));
      await tester.pumpAndSettle();
      verify(() => cubit.applyReturnedLevel(5)).called(1);

      await tester.tap(seeAllFields);
      await tester.pumpAndSettle();
      await tester.tap(find.text('close with none'));
      await tester.pumpAndSettle();
      verify(() => cubit.applyReturnedLevel(null)).called(1);
    });

    testWidgets('the two "See all" links say what they open', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpExplore(tester, _success(fields: capturedFields()));
      final links = find.byType(AppTextLink);
      expect(links, findsNWidgets(2));
      expect(
        tester.getSemantics(links.first).label,
        contains(_en.exploreSeeAllFieldsLabel(40)),
      );
      await tester.scrollUntilVisible(
        links.last,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.getSemantics(links.last).label,
        contains(_en.exploreSeeAllUniversitiesLabel(2)),
      );
      semantics.dispose();
    });

    testWidgets('a field opens at the level, and its level comes back '
        '(FR-014)', (tester) async {
      await pumpExplore(tester, _success(levelId: 6));
      await tester.tap(find.byKey(const ValueKey('field-1')));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.fieldLocation(1, levelId: 6)}'),
        findsOneWidget,
      );

      await tester.tap(find.text('close with 5'));
      await tester.pumpAndSettle();
      verify(() => cubit.applyReturnedLevel(5)).called(1);

      // "Every level" comes back too.
      await tester.tap(find.byKey(const ValueKey('field-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close with none'));
      await tester.pumpAndSettle();
      verify(() => cubit.applyReturnedLevel(null)).called(1);
    });

    testWidgets('a field dropped by a go returns no level, and Explore can '
        'open the next one', (tester) async {
      await pumpExplore(tester, _success(levelId: 6));
      await tester.tap(find.byKey(const ValueKey('field-1')));
      await tester.pumpAndSettle();

      // As a re-tapped Explore tab does.
      router.go(AppRoutes.explorePath);
      await tester.pumpAndSettle();
      verifyNever(() => cubit.applyReturnedLevel(any()));

      await tester.tap(find.byKey(const ValueKey('field-1')));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.fieldLocation(1, levelId: 6)}'),
        findsOneWidget,
      );
    });

    testWidgets('a double tap opens one field', (tester) async {
      await pumpExplore(tester, _success());
      await tester.tap(find.byKey(const ValueKey('field-1')));
      await tester.tap(find.byKey(const ValueKey('field-1')));
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ExplorePage), findsOneWidget);
      expect(find.textContaining('at /explore/field'), findsNothing);
    });
  });
}
