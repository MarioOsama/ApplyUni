// The field results (U.2, U.3, U.8, U.12, U.13; spec 005 US3, T045)
// against the page test standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/field_results_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/field_results_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/level_chip_row.dart';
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
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

const List<Level> _levels = [
  CatalogueSamples.diploma,
  CatalogueSamples.bachelor,
];
const Field _field = CatalogueSamples.accounting;

Programme _programme(int id, int universityId, {bool long = false}) =>
    Programme(
      id: id,
      name: long
          ? 'Computing, Technology & Games Development Programmes'
          : 'Diploma in Accounting $id',
      university: UniversityRef(id: universityId, name: 'U$universityId'),
      level: const LevelRef(id: 6, name: 'Diploma'),
      departmentId: 1,
      departmentName: 'ACCOUNTING',
      duration: const DurationText('2 Years.'),
      intakes: long ? 'February,July, September, November' : 'March',
      fee: '5800',
    );

UniversityProgrammes _group(int id, int programmes, {bool long = false}) =>
    UniversityProgrammes(
      university: UniversityRef(id: id, name: 'U$id'),
      listed: CatalogueSamples.university(
        id: id,
        name: long ? CatalogueSamples.longestUniversityName : 'جامعة APU',
      ),
      programmes: [
        for (var i = 1; i <= programmes; i++)
          _programme(id * 100 + i, id, long: long),
      ],
    );

FieldResultsState _success({
  int? levelId = 6,
  Set<int> expanded = const {},
  bool long = false,
}) => FieldResultsState(
  status: CatalogueStatus.success,
  field: _field,
  levels: _levels,
  levelId: levelId,
  results: FieldResults(
    field: _field,
    levelId: levelId,
    groups: [
      _group(1, 7, long: long),
      _group(2, 1, long: long),
    ],
  ),
  expanded: expanded,
);

const _header = FieldResultsState(field: _field, levels: _levels, levelId: 6);

void main() {
  late MockFieldResultsCubit cubit;
  late MockConnectivityCubit connectivity;
  late GoRouter router;
  late List<Object?> closedWith;

  setUp(() {
    cubit = MockFieldResultsCubit();
    connectivity = MockConnectivityCubit();
    closedWith = [];
    when(() => cubit.selectLevel(any())).thenAnswer((_) async {});
    when(() => cubit.retry()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.expand(any())).thenReturn(null);
  });

  /// Explore at `/explore` opening U.2 in [state], with stand-ins for the
  /// pages U.2 opens; what U.2 closes with lands in `closedWith`.
  Future<void> pumpField(
    WidgetTester tester,
    FieldResultsState state, {
    Stream<FieldResultsState>? states,
    ConnectivityStatus status = ConnectivityStatus.online,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) async {
    whenListen(
      cubit,
      states ?? const Stream<FieldResultsState>.empty(),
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
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async => closedWith.add(
                await context.push<int?>(AppRoutes.fieldLocation(1)),
              ),
              child: const Text('Explore'),
            ),
          ),
          routes: [
            GoRoute(
              path: 'field/:id',
              builder: (_, _) => MultiBlocProvider(
                providers: [
                  BlocProvider<FieldResultsCubit>.value(value: cubit),
                  BlocProvider<ConnectivityCubit>.value(value: connectivity),
                ],
                child: const FieldResultsPage(),
              ),
            ),
            GoRoute(path: 'university/:id', builder: location),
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
    );
    await tester.tap(find.text('Explore'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Finder card(int id) => find.byKey(ValueKey('field-university-$id'));
  Finder inCard(int id, String key) =>
      find.descendant(of: card(id), matching: find.byKey(ValueKey(key)));

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no exception in ${locale.languageCode}', (tester) async {
        await pumpField(
          tester,
          _success(long: true, expanded: {1}),
          status: ConnectivityStatus.offline,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectNoOverflow(tester);
        expect(find.byType(FieldResultsPage), findsOneWidget);
      });
    }
  });

  group('PTS 2: states', () {
    testWidgets('loading: the header and chips over the U.8 placeholders, '
        'announced as loading', (tester) async {
      await pumpField(tester, _header);
      expect(find.text(isolate(_field.displayName)), findsOneWidget);
      expect(find.byType(LevelChipRow), findsOneWidget);
      expect(find.byType(CatalogueSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel(_en.loadingLabel), findsOneWidget);
    });

    testWidgets('success (U.2): the count line, then a card per '
        'university, two programmes and "+ 5 more Diploma programmes"', (
      tester,
    ) async {
      await pumpField(tester, _success());
      expect(
        find.text(
          '${_en.universitiesCount(2)} '
          '${_en.fieldOfferLevel(2, isolate('Diploma'))}',
        ),
        findsOneWidget,
      );
      expect(card(1), findsOneWidget);
      expect(card(2), findsOneWidget);
      expect(inCard(1, 'programme-101'), findsOneWidget);
      expect(inCard(1, 'programme-102'), findsOneWidget);
      expect(inCard(1, 'programme-103'), findsNothing);
      expect(
        tester.widget<AppListRow>(inCard(1, 'more')).title,
        _en.fieldMoreAtLevel(5, isolate('Diploma')),
      );
      expect(inCard(2, 'more'), findsNothing);
      // No "Ask a counsellor" (spec 011).
      expect(find.textContaining('counsellor'), findsNothing);
    });

    testWidgets('with every level: "offer programmes in this field" and '
        '"+ 5 more programmes"', (tester) async {
      await pumpField(tester, _success(levelId: null));
      expect(
        find.text('${_en.universitiesCount(2)} ${_en.fieldOfferAny(2)}'),
        findsOneWidget,
      );
      expect(
        tester.widget<AppListRow>(inCard(1, 'more')).title,
        _en.fieldMoreAny(5),
      );
    });

    testWidgets('Arabic: the level name in the lines, the field name kept', (
      tester,
    ) async {
      await pumpField(tester, _success(), locale: const Locale('ar'));
      expect(find.text(isolate(_field.displayName)), findsOneWidget);
      expect(
        find.text(
          '${_ar.universitiesCount(2)} '
          '${_ar.fieldOfferLevel(2, isolate('دبلومه'))}',
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<AppListRow>(inCard(1, 'more')).title,
        _ar.fieldMoreAtLevel(5, isolate('دبلومه')),
      );
    });

    testWidgets('"+ more" expands the card; an expanded card shows every '
        'programme', (tester) async {
      await pumpField(tester, _success());
      await tester.tap(inCard(1, 'more'));
      verify(() => cubit.expand(1)).called(1);

      await pumpField(tester, _success(expanded: {1}));
      for (var i = 1; i <= 7; i++) {
        expect(inCard(1, 'programme-10$i'), findsOneWidget);
      }
      expect(inCard(1, 'more'), findsNothing);
    });

    testWidgets('a chip changes the level; the chosen one clears it', (
      tester,
    ) async {
      await pumpField(tester, _success());
      await tester.tap(find.byKey(const ValueKey('level-5')));
      verify(() => cubit.selectLevel(5)).called(1);
      await tester.tap(find.byKey(const ValueKey('level-6')));
      verify(() => cubit.selectLevel(null)).called(1);
    });

    testWidgets('U.3 at a level: the frame\'s copy; "Show all" shows every '
        'level, "Keep" closes with the level', (tester) async {
      await pumpField(
        tester,
        _header.copyWith(status: CatalogueStatus.empty),
      );
      expect(
        find.text(_en.fieldNoResultsTitle(isolate('Diploma'))),
        findsOneWidget,
      );
      expect(find.text(_en.fieldNoResultsBody), findsOneWidget);
      expect(find.textContaining('counsellor'), findsNothing);

      await tester.tap(
        find.widgetWithText(
          AppButton,
          _en.fieldShowAll(isolate(_field.displayName)),
        ),
      );
      verify(() => cubit.selectLevel(null)).called(1);

      await tester.tap(
        find.widgetWithText(AppButton, _en.fieldKeepLevel(isolate('Diploma'))),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FieldResultsPage), findsNothing);
      expect(closedWith, [6]);
    });

    testWidgets('no programmes at all: "No {field} programmes yet", and '
        '"Change field" closes with no level', (tester) async {
      await pumpField(
        tester,
        _header.copyWith(status: CatalogueStatus.empty, levelId: null),
      );
      expect(
        find.text(_en.fieldEmptyTitle(isolate(_field.displayName))),
        findsOneWidget,
      );
      expect(find.text(_en.fieldEmptyBody), findsOneWidget);
      expect(find.byType(AppButton), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, _en.fieldChangeField));
      await tester.pumpAndSettle();
      expect(closedWith, [null]);
    });

    testWidgets('offline (U.13): the field copy, Try again retries once, '
        'nothing about Saved', (tester) async {
      await pumpField(
        tester,
        _header.copyWith(
          status: CatalogueStatus.offline,
          failure: const Failure.network(),
        ),
        status: ConnectivityStatus.offline,
      );
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text(_en.catalogueOfflineTitle), findsOneWidget);
      expect(find.text(_en.fieldOfflineBody), findsOneWidget);
      expect(find.byType(AppButton), findsOneWidget);
      expect(find.textContaining('aved'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('error (U.12): the field copy, Try again retries once, no '
        'raw server text', (tester) async {
      await pumpField(
        tester,
        _header.copyWith(
          status: CatalogueStatus.failure,
          failure: const Failure.server(statusCode: 500, message: 'raw text'),
        ),
      );
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text(_en.catalogueErrorTitle), findsOneWidget);
      expect(find.text(_en.fieldLoadErrorBody), findsOneWidget);
      expect(find.textContaining('raw text'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('an unknown field gives way to Explore', (tester) async {
      await pumpField(
        tester,
        _header,
        states: Stream.value(
          const FieldResultsState(status: CatalogueStatus.notFound),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FieldResultsPage), findsNothing);
      expect(find.text('Explore'), findsOneWidget);
      // Nothing comes back: Explore keeps its level.
      expect(closedWith, isEmpty);
    });

    testWidgets('a failed pull shows its error line over the results', (
      tester,
    ) async {
      await pumpField(
        tester,
        _success().copyWith(refreshFailure: const Failure.timeout()),
      );
      expect(find.byType(AppBanner), findsOneWidget);
      expect(card(1), findsOneWidget);
    });

    testWidgets('a pull shows the indicator until the reload ends, and '
        'keeps the results (US1 #7)', (tester) async {
      // Made inside the test so it completes in the test's fake time.
      final refresh = Completer<void>();
      when(() => cubit.refresh()).thenAnswer((_) => refresh.future);
      await pumpField(tester, _success());
      await tester.fling(card(1), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      expect(card(1), findsOneWidget);
      verify(() => cubit.refresh()).called(1);

      refresh.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(card(1), findsOneWidget);
    });
  });

  group('navigation', () {
    testWidgets('a university opens at the level', (tester) async {
      await pumpField(tester, _success());
      await tester.tap(inCard(1, 'university-header'));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.universityLocation(1, levelId: 6)}'),
        findsOneWidget,
      );
    });

    testWidgets('a programme opens at the level', (tester) async {
      await pumpField(tester, _success());
      await tester.tap(inCard(1, 'programme-102'));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.programmeLocation(102, levelId: 6)}'),
        findsOneWidget,
      );
    });

    testWidgets('expanded cards and the scroll are kept after a push and '
        'pop', (tester) async {
      await pumpField(tester, _success(expanded: {1}));
      await tester.drag(card(1), const Offset(0, -200));
      await tester.pumpAndSettle();
      final scrolled = tester.getTopLeft(card(1)).dy;

      await tester.tap(inCard(1, 'programme-107'));
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();

      expect(inCard(1, 'programme-107'), findsOneWidget);
      expect(inCard(1, 'more'), findsNothing);
      expect(tester.getTopLeft(card(1)).dy, scrolled);
    });

    testWidgets('system back closes with the level', (tester) async {
      await pumpField(tester, _success());
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(FieldResultsPage), findsNothing);
      expect(closedWith, [6]);
    });

    testWidgets("the app bar's back closes with the level", (tester) async {
      await pumpField(tester, _success(levelId: 5));
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(closedWith, [5]);
    });

    testWidgets('back while loading still closes with the level', (
      tester,
    ) async {
      await pumpField(tester, const FieldResultsState(levelId: 6));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(closedWith, [6]);
    });
  });

  group('PTS 3: semantics', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('every control labelled, 48 x 48 targets '
          '(${locale.languageCode})', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpField(tester, _success(), locale: locale);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expectMinTapTarget(tester, find.byKey(const ValueKey('level-6')));
        semantics.dispose();
      });
    }
  });

  testWidgets('PTS 4: an unlisted university and bare programmes leave no '
      'empty label, "null" or lone separator', (tester) async {
    await pumpField(
      tester,
      _success().copyWith(
        results: const FieldResults(
          field: _field,
          levelId: 6,
          groups: [
            UniversityProgrammes(
              university: UniversityRef(id: 9, name: 'Unlisted College'),
              listed: null,
              programmes: [
                Programme(
                  id: 1,
                  name: 'Diploma in Law',
                  university: UniversityRef(id: 9, name: 'Unlisted College'),
                  level: LevelRef(id: 6, name: 'Diploma'),
                  departmentId: 1,
                  departmentName: 'LAW',
                ),
              ],
            ),
          ],
        ),
      ),
    );
    expect(find.textContaining('null'), findsNothing);
    expect(find.textContaining(' · '), findsNothing);
    expect(find.textContaining('\u00A0· '), findsNothing);
    final header = tester.widget<AppListRow>(inCard(9, 'university-header'));
    expect(header.onTap, isNull);
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
    expect(texts.where((t) => t.trim().isEmpty), isEmpty);
  });
}
