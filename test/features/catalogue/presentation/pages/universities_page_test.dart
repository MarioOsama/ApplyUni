// The Universities list (U.4, U.8, U.9, U.11; spec 005 US1, T035)
// against the page test standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/universities_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_skeleton.dart';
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

/// Three universities in Malaysia: APU (every value), UCSI and IMU.
final List<University> _three = [
  CatalogueSamples.university(),
  CatalogueSamples.university(id: 2, name: 'UCSI'),
  CatalogueSamples.university(id: 3, name: 'IMU'),
];

UniversitiesState _success(List<University> universities) => UniversitiesState(
  status: CatalogueStatus.success,
  all: universities,
  matches: universities,
);

Finder _university(int id) => find.byKey(ValueKey('university-$id'));

void main() {
  late MockUniversitiesBloc bloc;
  late MockConnectivityCubit connectivity;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(const UniversitiesEvent.started());
  });

  setUp(() {
    bloc = MockUniversitiesBloc();
    connectivity = MockConnectivityCubit();
  });

  /// Pumps the list at `/explore/universities` over a stand-in Explore,
  /// with stand-ins for the pages it opens (they show their location).
  Future<void> pumpList(
    WidgetTester tester,
    UniversitiesState state, {
    ConnectivityStatus status = ConnectivityStatus.online,
    int? levelId,
    bool focus = false,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    CatalogueSlots Function(Widget page)? slots,
  }) async {
    whenListen(
      bloc,
      const Stream<UniversitiesState>.empty(),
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
      initialLocation: AppRoutes.universitiesLocation(levelId: levelId),
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: location,
          routes: [
            GoRoute(
              path: 'universities',
              builder: (_, _) => MultiBlocProvider(
                providers: [
                  BlocProvider<UniversitiesBloc>.value(value: bloc),
                  BlocProvider<ConnectivityCubit>.value(value: connectivity),
                ],
                child: Builder(
                  builder: (_) {
                    final page = UniversitiesPage(
                      levelId: levelId,
                      focus: focus,
                    );
                    return slots?.call(page) ?? page;
                  },
                ),
              ),
            ),
            GoRoute(path: 'university/:id', builder: location),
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
      settle: settle,
    );
  }

  /// The refresh the page sent, completed so its indicator can finish.
  void completeRefresh() {
    final event =
        verify(
              () => bloc.add(captureAny(that: isA<UniversitiesRefreshed>())),
            ).captured.single
            as UniversitiesRefreshed;
    event.done?.complete();
  }

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no exception in ${locale.languageCode}', (tester) async {
        await pumpList(
          tester,
          _success([
            for (var id = 1; id <= 3; id++)
              CatalogueSamples.university(
                id: id,
                name: CatalogueSamples.longestUniversityName,
              ),
          ]).copyWith(refreshFailure: const Failure.timeout()),
          status: ConnectivityStatus.offline,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expect(tester.takeException(), isNull);
        expectNoOverflow(tester);
        expect(_university(1), findsOneWidget);
      });
    }
  });

  group('PTS 2: states', () {
    testWidgets('loading: the U.8 placeholders, announced, no count', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpList(tester, const UniversitiesState(), settle: false);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CatalogueSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel(_en.loadingLabel), findsOneWidget);
      expect(find.text(_en.universitiesTitle), findsOneWidget);
      expect(find.byType(AppSearchField), findsOneWidget);
      expect(find.text('0'), findsNothing);
      semantics.dispose();
    });

    testWidgets('success (U.4): the count, the featured card, then rows', (
      tester,
    ) async {
      await pumpList(tester, _success(_three));

      // The header's count, and the line under the search field.
      expect(find.text('3'), findsOneWidget);
      expect(
        find.text(_en.universitiesCountIn(3, isolate('Malaysia'))),
        findsOneWidget,
      );
      final featured = _university(1);
      expect(
        tester.widget(featured),
        isA<AppUniversityCard>().having(
          (c) => c.country,
          'line',
          'Kuala Lumpur',
        ),
      );
      for (final label in [
        _en.universityFeesFrom,
        _en.universityStudents,
        _en.programmesLabel,
      ]) {
        expect(
          find.descendant(of: featured, matching: find.text(label)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(of: featured, matching: find.text(ltr('13,000'))),
        findsOneWidget,
      );
      expect(find.byType(AppListRow), findsNWidgets(2));
      expect(
        find.text(
          '${isolate('Kuala Lumpur')}\u00A0· '
          '${_en.universityFromFee(ltr('7000'))}',
        ),
        findsNWidgets(2),
      );
      // Catalogue order: APU, then UCSI, then IMU.
      expect(
        tester.getTopLeft(_university(2)).dy,
        lessThan(tester.getTopLeft(_university(3)).dy),
      );
    });

    testWidgets('one featured card and no rows for a single university', (
      tester,
    ) async {
      await pumpList(tester, _success([CatalogueSamples.university()]));

      expect(_university(1), findsOneWidget);
      expect(find.byType(AppListCard), findsNothing);
      expect(
        find.text(_en.universitiesCountIn(1, isolate('Malaysia'))),
        findsOneWidget,
      );
    });

    testWidgets('universities in several countries: the plain count', (
      tester,
    ) async {
      await pumpList(
        tester,
        _success([
          CatalogueSamples.university(),
          const University(id: 2, name: 'Oxford', country: 'UK'),
        ]),
      );
      expect(find.text(_en.universitiesCount(2)), findsOneWidget);
    });

    testWidgets('empty (U.11): the message, a count of 0, Refresh reloads '
        'with the indicator', (tester) async {
      await pumpList(
        tester,
        const UniversitiesState(status: CatalogueStatus.empty),
      );

      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(find.text(_en.universitiesEmptyTitle), findsOneWidget);
      expect(find.text(_en.universitiesEmptyBody), findsOneWidget);
      expect(find.text('0'), findsOneWidget);

      await tester.tap(find.text(_en.universitiesEmptyRefresh));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      completeRefresh();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });

    testWidgets('empty: a pull still reloads', (tester) async {
      await pumpList(
        tester,
        const UniversitiesState(status: CatalogueStatus.empty),
      );

      await tester.fling(
        find.byType(AppEmptyState),
        const Offset(0, 400),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      completeRefresh();
      await tester.pumpAndSettle();
    });

    testWidgets('offline (U.9): one copy, Try again retries once, nothing '
        'about Saved (FR-036)', (tester) async {
      await pumpList(
        tester,
        const UniversitiesState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
      );

      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text(_en.universitiesLoadErrorTitle), findsOneWidget);
      expect(find.text(_en.exploreLoadErrorBody), findsOneWidget);
      expect(find.textContaining('Saved'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      await tester.pump();
      verify(() => bloc.add(const UniversitiesEvent.started())).called(1);
    });

    testWidgets('airplane mode at first load: the navy banner over U.9', (
      tester,
    ) async {
      await pumpList(
        tester,
        const UniversitiesState(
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
      expect(find.textContaining('saved'), findsNothing);
    });

    testWidgets('error: Try again retries once, no raw server text', (
      tester,
    ) async {
      await pumpList(
        tester,
        const UniversitiesState(
          status: CatalogueStatus.failure,
          failure: Failure.server(statusCode: 500, message: 'raw text'),
        ),
      );

      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text(_en.universitiesLoadErrorTitle), findsOneWidget);
      expect(find.textContaining('raw text'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      await tester.pump();
      verify(() => bloc.add(const UniversitiesEvent.started())).called(1);
    });

    testWidgets('offline over the list: the navy banner, the list kept', (
      tester,
    ) async {
      await pumpList(
        tester,
        _success(_three),
        status: ConnectivityStatus.offline,
      );
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(_university(1), findsOneWidget);
    });

    testWidgets('a failed pull shows its error line over the list', (
      tester,
    ) async {
      await pumpList(
        tester,
        _success(_three).copyWith(refreshFailure: const Failure.timeout()),
      );
      expect(find.byType(AppBanner), findsOneWidget);
      expect(_university(1), findsOneWidget);
    });

    testWidgets('a pull shows the indicator until the reload ends, and '
        'keeps the list (US1 #7)', (tester) async {
      await pumpList(tester, _success(_three));

      await tester.fling(_university(1), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      expect(_university(1), findsOneWidget);

      completeRefresh();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(_university(1), findsOneWidget);
    });
  });

  group('navigation', () {
    testWidgets('the featured card opens its university at the received '
        'level', (tester) async {
      await pumpList(tester, _success(_three), levelId: 6);

      await tester.tap(_university(1));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.universityLocation(1, levelId: 6)}'),
        findsOneWidget,
      );
    });

    testWidgets('a row opens its university at the received level', (
      tester,
    ) async {
      await pumpList(tester, _success(_three), levelId: 6);

      await tester.tap(_university(3));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.universityLocation(3, levelId: 6)}'),
        findsOneWidget,
      );
    });

    testWidgets('a double tap pushes once', (tester) async {
      await pumpList(tester, _success(_three));

      await tester.tap(_university(2));
      await tester.tap(_university(2), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('at /explore/university', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('back returns to Explore', (tester) async {
      await pumpList(tester, _success(_three));

      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(find.text('at ${AppRoutes.explorePath}'), findsOneWidget);
    });

    testWidgets('with focus the search field starts focused', (tester) async {
      await pumpList(tester, _success(_three), focus: true);

      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.focusNode.hasFocus, isTrue);
    });

    testWidgets('without focus it does not', (tester) async {
      await pumpList(tester, _success(_three));

      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.focusNode.hasFocus, isFalse);
    });
  });

  group('search (US2)', () {
    UniversitiesState searched(
      String query,
      List<University> matches, {
      List<University>? all,
    }) {
      final universities = all ?? _three;
      return _success(universities).copyWith(
        query: query,
        matches: matches,
        others: [
          for (final u in universities)
            if (!matches.contains(u)) u,
        ],
      );
    }

    testWidgets('typing sends the text to the bloc', (tester) async {
      await pumpList(tester, _success(_three));

      await tester.enterText(find.byType(TextField), 'ucsi');
      verify(
        () => bloc.add(const UniversitiesEvent.queryChanged('ucsi')),
      ).called(1);
    });

    testWidgets('emptying the field clears at once', (tester) async {
      await pumpList(tester, _success(_three));

      await tester.enterText(find.byType(TextField), 'u');
      await tester.enterText(find.byType(TextField), '');
      verify(() => bloc.add(const UniversitiesEvent.cleared())).called(1);
    });

    testWidgets('the × empties the field and clears', (tester) async {
      await pumpList(tester, _success(_three));

      await tester.enterText(find.byType(TextField), 'ucsi');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(_en.searchClear));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        isEmpty,
      );
      verify(() => bloc.add(const UniversitiesEvent.cleared())).called(1);
    });

    testWidgets('U.5: the result line, the match, then Other universities', (
      tester,
    ) async {
      final ucsi = _three[1];
      await pumpList(tester, searched('ucsi', [ucsi]));

      expect(
        find.text(_en.searchResultCount(1, isolate('ucsi'))),
        findsOneWidget,
      );
      // The header keeps the whole catalogue's count.
      expect(find.text('3'), findsOneWidget);
      expect(tester.widget(_university(2)), isA<AppUniversityCard>());
      expect(find.text(_en.searchOtherUniversities), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(_en.searchOtherUniversities)).dy,
        lessThan(tester.getTopLeft(_university(1)).dy),
      );
      expect(tester.widget(_university(1)), isA<AppListRow>());
      expect(tester.widget(_university(3)), isA<AppListRow>());
    });

    testWidgets('U.5 with several matches: the first featured, the other '
        'matches as rows, then the rest', (tester) async {
      await pumpList(tester, searched('u', [_three[0], _three[1]]));

      expect(
        find.text(_en.searchResultCount(2, isolate('u'))),
        findsOneWidget,
      );
      expect(tester.widget(_university(1)), isA<AppUniversityCard>());
      final heading = tester.getTopLeft(
        find.text(_en.searchOtherUniversities),
      );
      expect(tester.getTopLeft(_university(2)).dy, lessThan(heading.dy));
      expect(tester.getTopLeft(_university(3)).dy, greaterThan(heading.dy));
    });

    testWidgets('an Arabic text keeps its own direction in the line', (
      tester,
    ) async {
      await pumpList(tester, searched('جامعة', [_three[0]]));
      expect(
        find.text(_en.searchResultCount(1, isolate('جامعة'))),
        findsOneWidget,
      );
    });

    testWidgets('U.6: no match, with Clear search and Browse by field', (
      tester,
    ) async {
      await pumpList(tester, searched('oxford', const []));

      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(
        find.text(_en.searchNoResultsTitle(isolate('oxford'))),
        findsOneWidget,
      );
      expect(find.text(_en.searchNoResultsBody), findsOneWidget);
      expect(find.text(_en.universitiesEmptyTitle), findsNothing);
      expect(find.byType(AppUniversityCard), findsNothing);
    });

    testWidgets('U.6: Clear search empties the field and clears', (
      tester,
    ) async {
      await pumpList(tester, searched('oxford', const []));
      await tester.enterText(find.byType(TextField), 'oxford');
      clearInteractions(bloc);

      await tester.tap(find.widgetWithText(AppButton, _en.searchClear));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        isEmpty,
      );
      verify(() => bloc.add(const UniversitiesEvent.cleared())).called(1);
    });

    testWidgets('U.6: Browse by field goes to Explore', (tester) async {
      await pumpList(tester, searched('oxford', const []));

      await tester.tap(find.text(_en.exploreBrowseByField));
      await tester.pumpAndSettle();
      expect(find.text('at ${AppRoutes.explorePath}'), findsOneWidget);
    });

    testWidgets('U.6: a pull still reloads', (tester) async {
      await pumpList(tester, searched('oxford', const []));

      await tester.fling(
        find.byType(AppEmptyState),
        const Offset(0, 400),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      completeRefresh();
      await tester.pumpAndSettle();
    });

    for (final locale in ComponentLayout.locales) {
      testWidgets('U.5 and U.6 with long text at 360 x 640 @1.3 '
          '(${locale.languageCode})', (tester) async {
        final long = [
          for (var id = 1; id <= 3; id++)
            CatalogueSamples.university(
              id: id,
              name: CatalogueSamples.longestUniversityName,
            ),
        ];
        await pumpList(
          tester,
          searched('Poly-Tech', [long.first], all: long),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expect(tester.takeException(), isNull);
        expectNoOverflow(tester);

        await pumpList(
          tester,
          searched(CatalogueSamples.longestUniversityName * 2, const []),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expect(tester.takeException(), isNull);
        expectNoOverflow(tester);
      });
    }

    testWidgets('the text and the scroll survive opening a university', (
      tester,
    ) async {
      final many = [
        for (var id = 1; id <= 12; id++)
          CatalogueSamples.university(id: id, name: 'University $id'),
      ];
      await pumpList(tester, _success(many));
      await tester.enterText(find.byType(TextField), 'University');
      await tester.drag(_university(1), const Offset(0, -500));
      await tester.pumpAndSettle();
      final list = find.byKey(
        const PageStorageKey<String>('universities-list'),
      );
      final offset = tester
          .state<ScrollableState>(
            find.descendant(of: list, matching: find.byType(Scrollable)),
          )
          .position
          .pixels;
      expect(offset, greaterThan(0));

      await tester.tap(_university(8));
      await tester.pumpAndSettle();
      expect(find.textContaining('at /explore/university/8'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'University',
      );
      expect(
        tester
            .state<ScrollableState>(
              find.descendant(of: list, matching: find.byType(Scrollable)),
            )
            .position
            .pixels,
        offset,
      );
    });

    testWidgets('the field starts with the query the bloc holds', (
      tester,
    ) async {
      await pumpList(tester, searched('ucsi', [_three[1]]));
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'ucsi',
      );
    });
  });

  group('catalogue slots (spec 006, routing-and-slots §2)', () {
    const overlayKey = Key('overlay');

    testWidgets('the overlay sits at the bottom, under the list', (
      tester,
    ) async {
      await pumpList(
        tester,
        _success(_three),
        slots: (page) => CatalogueSlots(
          bottomOverlay: (_) => const SizedBox(key: overlayKey, height: 40),
          child: page,
        ),
      );
      final overlay = tester.getRect(find.byKey(overlayKey));
      expect(overlay.bottom, ComponentLayout.designSize.height);
      expect(
        tester.getRect(find.byType(ListView)).bottom,
        lessThanOrEqualTo(overlay.top),
      );
      expectNoOverflow(tester);
    });

    testWidgets('without slots nothing is at the bottom', (tester) async {
      await pumpList(tester, _success(_three));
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
        await pumpList(tester, _success(_three), locale: locale);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }
  });

  testWidgets('PTS 4: bare universities leave no empty label, "0", "null" '
      'or lone separator', (tester) async {
    await pumpList(
      tester,
      _success([
        CatalogueSamples.bareUniversity(),
        CatalogueSamples.bareUniversity(id: 36, name: 'XMU'),
      ]),
    );

    expect(find.text(_en.universitiesCount(2)), findsOneWidget);
    expect(find.textContaining('null'), findsNothing);
    expect(find.textContaining(' · '), findsNothing);
    expect(find.textContaining('\u00A0· '), findsNothing);
    expect(find.textContaining(RegExp(r'(^|\D)0(\D|$)')), findsNothing);
    expect(
      find.descendant(
        of: _university(35),
        matching: find.text(_en.universityFeesFrom),
      ),
      findsNothing,
    );
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
    expect(texts.where((t) => t.trim().isEmpty), isEmpty);
  });
}
