// All fields (U.17; spec 005 FR-041, T085) against the page test standard
// (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/all_fields_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_tile_grid.dart';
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
import '../../catalogue_fields.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final List<Field> _fields = capturedFields();

ExploreState _success({List<Field>? fields, int? levelId}) => ExploreState(
  status: CatalogueStatus.success,
  overview: CatalogueSamples.overview(fields: fields ?? _fields),
  levelId: levelId,
);

String _summary(int programmes, String text) => _en.allFieldsSummary(
  _en.fieldsCount(_fields.length),
  _en.programmeCount(programmes, text),
);

void main() {
  late MockExploreCubit cubit;
  late MockConnectivityCubit connectivity;
  late GoRouter router;
  // What U.17 closed with, as Explore's `pushOnceForResult` receives it.
  late List<int?> closedWith;

  setUp(() {
    cubit = MockExploreCubit();
    connectivity = MockConnectivityCubit();
    closedWith = [];
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.selectLevel(any())).thenReturn(null);
    when(() => cubit.applyReturnedLevel(any())).thenReturn(null);
  });

  /// Pumps U.17 in [state]. With [fromExplore], it starts on a stand-in
  /// Explore that opens U.17 and records the level it closes with.
  Future<void> pumpFields(
    WidgetTester tester,
    ExploreState state, {
    ConnectivityStatus status = ConnectivityStatus.online,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    bool fromExplore = false,
  }) async {
    whenListen(
      cubit,
      const Stream<ExploreState>.empty(),
      initialState: state,
    );
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: status),
    );
    router = GoRouter(
      initialLocation: fromExplore
          ? AppRoutes.explorePath
          : AppRoutes.exploreFieldsPath,
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => unawaited(
                context
                    .push<int?>(AppRoutes.exploreFieldsPath)
                    .then(closedWith.add),
              ),
              child: const Text('open'),
            ),
          ),
          routes: [
            GoRoute(
              path: 'fields',
              builder: (_, _) => MultiBlocProvider(
                providers: [
                  BlocProvider<ExploreCubit>.value(value: cubit),
                  BlocProvider<ConnectivityCubit>.value(value: connectivity),
                ],
                child: const AllFieldsPage(),
              ),
            ),
            // U.2's stand-in closes with a level, as the real one does.
            GoRoute(
              path: 'field/:id',
              builder: (context, route) => Scaffold(
                body: Column(
                  children: [
                    Text('at ${route.uri}'),
                    TextButton(
                      onPressed: () => context.pop<int?>(5),
                      child: const Text('close with 5'),
                    ),
                  ],
                ),
              ),
            ),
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
    if (fromExplore) {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }
  }

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no exception in ${locale.languageCode}', (tester) async {
        await pumpFields(
          tester,
          _success(levelId: 6),
          status: ConnectivityStatus.offline,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expect(tester.takeException(), isNull);
        expectNoOverflow(tester);
        await tester.scrollUntilVisible(
          find.byKey(ValueKey('field-${_fields.last.id}')),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('PTS 2: states', () {
    testWidgets('loading: the placeholders, announced as loading, under the '
        'title', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpFields(tester, const ExploreState(), settle: false);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CatalogueSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel(_en.loadingLabel), findsOneWidget);
      expect(find.text(_en.exploreBrowseByField), findsOneWidget);
      // No chips until the levels are known.
      expect(find.byType(AppChip), findsNothing);
      semantics.dispose();
    });

    testWidgets('success: the title, the chips on the level, the count line '
        'and every field in catalogue order', (tester) async {
      await pumpFields(tester, _success(levelId: 6));

      expect(find.text(_en.exploreBrowseByField), findsOneWidget);
      final chips = tester.widgetList<AppChip>(find.byType(AppChip)).toList();
      expect(chips.map((chip) => chip.label), ['Diploma', 'Bachelor']);
      expect(chips.map((chip) => chip.selected), [true, false]);
      expect(find.text(_summary(400, '400')), findsOneWidget);
      final grid = tester.widget<FieldTileGrid>(find.byType(FieldTileGrid));
      expect(grid.fields, _fields);
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('the count follows the level (FR-012)', (tester) async {
      await pumpFields(tester, _success());
      expect(find.text(_summary(2565, '2,565')), findsOneWidget);
    });

    testWidgets('a chip chooses its level', (tester) async {
      await pumpFields(tester, _success());
      await tester.tap(find.widgetWithText(AppChip, 'Bachelor'));
      verify(() => cubit.selectLevel(5)).called(1);
    });

    testWidgets('an empty catalogue: "No fields yet", Refresh reloads with '
        'the indicator', (tester) async {
      final done = Completer<void>();
      when(() => cubit.refresh()).thenAnswer((_) => done.future);
      await pumpFields(tester, _success(fields: const []));

      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(find.text(_en.allFieldsEmptyTitle), findsOneWidget);
      expect(find.text(_en.universitiesEmptyBody), findsOneWidget);

      await tester.tap(find.text(_en.universitiesEmptyRefresh));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verify(() => cubit.refresh()).called(1);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      done.complete();
      await tester.pumpAndSettle();
    });

    testWidgets("offline: Explore's copy, Try again retries once, nothing "
        'about Saved (FR-036)', (tester) async {
      await pumpFields(
        tester,
        const ExploreState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
        status: ConnectivityStatus.offline,
      );

      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text(_en.exploreLoadErrorTitle), findsOneWidget);
      expect(find.text(_en.exploreLoadErrorBody), findsOneWidget);
      expect(find.textContaining('Saved'), findsNothing);

      await tester.tap(find.byType(AppButton));
      await tester.pump();
      verify(() => cubit.load()).called(1);
    });

    testWidgets('error: Try again retries once, no raw server text', (
      tester,
    ) async {
      await pumpFields(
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
      await pumpFields(
        tester,
        _success(),
        status: ConnectivityStatus.offline,
      );
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(FieldTileGrid), findsOneWidget);
    });

    testWidgets('a failed pull shows its error line over the content', (
      tester,
    ) async {
      await pumpFields(
        tester,
        _success().copyWith(refreshFailure: const Failure.timeout()),
      );
      expect(find.byType(AppBanner), findsOneWidget);
      expect(find.byType(FieldTileGrid), findsOneWidget);
    });

    testWidgets('a pull shows the indicator, reloads and keeps the content', (
      tester,
    ) async {
      final done = Completer<void>();
      when(() => cubit.refresh()).thenAnswer((_) => done.future);
      await pumpFields(tester, _success());

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verify(() => cubit.refresh()).called(1);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);

      done.complete();
      await tester.pumpAndSettle();
      expect(find.byType(FieldTileGrid), findsOneWidget);
    });
  });

  group('navigation (FR-014)', () {
    testWidgets("a field opens U.2 at U.17's level, and U.2's level comes "
        'back', (tester) async {
      await pumpFields(tester, _success(levelId: 6));
      await tester.tap(find.byKey(ValueKey('field-${_fields[1].id}')));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.fieldLocation(_fields[1].id, levelId: 6)}'),
        findsOneWidget,
      );

      await tester.tap(find.text('close with 5'));
      await tester.pumpAndSettle();
      verify(() => cubit.applyReturnedLevel(5)).called(1);
      expect(find.byType(AllFieldsPage), findsOneWidget);
    });

    testWidgets("the app bar's back closes with the level", (tester) async {
      await pumpFields(tester, _success(levelId: 6), fromExplore: true);
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(find.byType(AllFieldsPage), findsNothing);
      expect(closedWith, [6]);
    });

    testWidgets('system back closes with the level, or none', (tester) async {
      await pumpFields(tester, _success(levelId: 5), fromExplore: true);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AllFieldsPage), findsNothing);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      // The stand-in keeps the state it was given: 5 both times. What
      // matters is that back pops with the cubit's level, not null.
      expect(closedWith, [5, 5]);
    });

    testWidgets('a double tap opens one field', (tester) async {
      await pumpFields(tester, _success());
      final tile = find.byKey(ValueKey('field-${_fields.first.id}'));
      await tester.tap(tile);
      await tester.tap(tile, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.fieldLocation(_fields.first.id)}'),
        findsOneWidget,
      );
      // Explore, U.17 and one U.2: a second push would add a fourth.
      expect(router.routerDelegate.currentConfiguration.matches, hasLength(3));
    });
  });

  group('PTS 3: semantics', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('every control labelled, 48 x 48 targets '
          '(${locale.languageCode})', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpFields(tester, _success(levelId: 6), locale: locale);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }

    testWidgets('the title, the chips, the count, then the tiles', (
      tester,
    ) async {
      await pumpFields(tester, _success());
      final title = tester.getRect(find.text(_en.exploreBrowseByField));
      final chips = tester.getRect(find.byType(AppChip).first);
      final count = tester.getRect(find.text(_summary(2565, '2,565')));
      final grid = tester.getRect(find.byType(FieldTileGrid));
      expect(title.bottom, lessThanOrEqualTo(chips.top));
      expect(chips.bottom, lessThanOrEqualTo(count.top));
      expect(count.bottom, lessThanOrEqualTo(grid.top));
    });
  });
}
