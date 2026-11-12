// The comparison page (C.1 – C.3, C.6; spec 006 T074) against the page test
// standard (tasks.md, PTS), over a real CompareCubit on a real store whose
// catalogue lookups are mocked.
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/data/repositories/comparison_repository_impl.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/update_compared_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/pages/compare_page.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_add_programme_button.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_header_cell.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_remove_button.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_tap_area.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_value_cell.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';
import '../../../catalogue/catalogue_mocks.dart';
import '../../../catalogue/catalogue_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

const String _longProgramme = 'Bachelor of Mechanical Engineering with Honours';

/// A programme with every row filled. The universities are named
/// "University of Alpha" and so on, so their short names are Alpha, Beta
/// and Gamma, and every programme differs from the others in its name, fee
/// and study mode while the level and the duration are the same.
Programme _programme(
  int id, {
  String? name,
  String? university,
  String? fee,
  String? studyMode,
  String? intakes = 'Sep',
  ProgrammeDuration? duration = const DurationYears(2),
  bool bare = false,
}) => Programme(
  id: id,
  name: name ?? 'Diploma in Accounting $id',
  university: UniversityRef(
    id: id,
    name: university ?? 'University of ${['', 'Alpha', 'Beta', 'Gamma'][id]}',
  ),
  level: const LevelRef(id: 6, name: 'Diploma'),
  departmentId: 1,
  departmentName: 'ACCOUNTING',
  fee: bare ? null : (fee ?? '${id * 1000}'),
  duration: bare ? null : duration,
  studyMode: bare ? null : (studyMode ?? (id == 3 ? 'Part-time' : 'Full-time')),
  intakes: bare ? null : intakes,
);

ComparedProgramme _entry(int id, {Uri? logo, Programme? programme}) =>
    ComparedProgramme(programme: programme ?? _programme(id), logoUrl: logo);

String _short(int id) => ['', 'Alpha', 'Beta', 'Gamma'][id];

void main() {
  late ComparisonStore store;
  late MockGetProgrammeUseCase getProgramme;
  late MockGetExploreOverviewUseCase getOverview;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(const ProgrammeParams(programmeId: 1));
    registerFallbackValue(const RefreshParams());
  });

  setUp(() {
    store = ComparisonStore();
    getProgramme = MockGetProgrammeUseCase();
    getOverview = MockGetExploreOverviewUseCase();
    when(
      () => getOverview(any()),
    ).thenAnswer((_) async => Right(CatalogueSamples.overview()));
  });

  /// Pumps the page over stand-ins for Explore, P.1 and Saved (they show
  /// their location) with [entries] in the comparison.
  Future<CompareCubit> pumpCompare(
    WidgetTester tester, {
    List<ComparedProgramme>? entries,
    VoidCallback? onOpenSaved,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    // Whether the page is the first route, or pushed over Explore.
    bool pushed = false,
    bool refresh = false,
  }) async {
    store.set(Comparison.of(entries ?? [_entry(1), _entry(2), _entry(3)]));
    final repository = ComparisonRepositoryImpl(store);
    final cubit = CompareCubit(
      watchComparison: WatchComparisonUseCase(repository),
      removeFromComparison: RemoveFromComparisonUseCase(repository),
      updateComparedProgramme: UpdateComparedProgrammeUseCase(repository),
      getProgramme: getProgramme,
      getOverview: getOverview,
    );
    addTearDown(cubit.close);
    Widget location(BuildContext _, GoRouterState route) =>
        Scaffold(body: Text('at ${route.uri}'));
    router = GoRouter(
      initialLocation: pushed ? AppRoutes.explorePath : AppRoutes.comparePath,
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: location,
          routes: [
            GoRoute(
              path: 'compare',
              builder: (_, _) => BlocProvider.value(
                value: cubit,
                child: ComparePage(onOpenSaved: onOpenSaved),
              ),
            ),
            GoRoute(path: 'programme/:id', builder: location),
          ],
        ),
        GoRoute(path: AppRoutes.savedPath, builder: location),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      locale: locale,
      size: size,
      textScale: textScale,
    );
    if (pushed) {
      unawaited(router.push(AppRoutes.comparePath));
      await tester.pumpAndSettle();
    }
    if (refresh) {
      await cubit.refresh();
      await tester.pumpAndSettle();
    }
    return cubit;
  }

  AppLocalizations l10nOf(Locale locale) =>
      locale.languageCode == 'ar' ? _ar : _en;

  Finder removeOf(int id, {AppLocalizations? l10n}) => find.bySemanticsLabel(
    (l10n ?? _en).compareRemove(
      ltr(_programme(id).name),
      isolate(_programme(id).university.name),
    ),
  );

  double scrolled(WidgetTester tester) => tester
      .state<ScrollableState>(find.byType(Scrollable).last)
      .position
      .pixels;

  double maxScroll(WidgetTester tester) => tester
      .state<ScrollableState>(find.byType(Scrollable).last)
      .position
      .maxScrollExtent;

  group('PTS 1: long names at 360 x 640 @1.3', () {
    final longEntries = [
      for (var id = 1; id <= 3; id++)
        _entry(
          id,
          programme: _programme(
            id,
            name: _longProgramme,
            university: CatalogueSamples.longestUniversityName,
            fee: '12,500 USD',
            intakes: 'February,July, September, November',
            duration: const DurationText('2 years and 6 months, full time'),
          ),
        ),
    ];
    for (final locale in ComponentLayout.locales) {
      final lang = locale.languageCode;
      for (final count in [3, 2, 1, 0]) {
        testWidgets('$count programmes in $lang: no overflow', (tester) async {
          await pumpCompare(
            tester,
            entries: longEntries.take(count).toList(),
            onOpenSaved: () {},
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
          );
          expectNoOverflow(tester);
        });
      }

      testWidgets('only differences in $lang: no overflow', (tester) async {
        final cubit = await pumpCompare(
          tester,
          entries: longEntries,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        cubit.setOnlyDifferences(value: true);
        await tester.pumpAndSettle();
        expectNoOverflow(tester);
      });
    }
  });

  group('C.1 and C.2: three programmes', () {
    testWidgets('title, switch, header, rows and the fees note', (
      tester,
    ) async {
      await pumpCompare(tester);
      expect(find.text(_en.compareTitle(3)), findsOneWidget);
      expect(find.text(_en.compareOnlyDifferences), findsOneWidget);
      for (final id in [1, 2, 3]) {
        expect(find.text(isolate(_short(id))), findsOneWidget);
        expect(find.text(ltr('${id * 1000}')), findsOneWidget);
      }
      for (final label in [
        _en.compareRowProgramme,
        _en.compareRowFee,
        _en.compareRowDuration,
        _en.compareRowLevel,
        _en.compareRowStudyMode,
        _en.compareRowIntakes,
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      // No programme has a scholarship: no such row.
      expect(find.text(_en.compareRowScholarship), findsNothing);
      expect(find.text(_en.compareFeesNote), findsOneWidget);
      expect(find.text(_en.compareAddProgramme), findsNothing);
      // Compare has no Apply.
      expect(find.textContaining('Apply'), findsNothing);
    });

    testWidgets('the Fee row has the pale pink fill, the others none', (
      tester,
    ) async {
      await pumpCompare(tester);
      Finder fill(String text) => find.ancestor(
        of: find.text(text),
        matching: find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == AppColors.blush,
        ),
      );
      expect(fill(ltr('1000')), findsOneWidget);
      expect(fill(_en.compareRowFee), findsOneWidget);
      expect(fill(_en.compareRowDuration), findsNothing);
      expect(fill(ltr('Full-time')), findsNothing);
    });

    testWidgets('same-for-all values are grey, different ones bold ink', (
      tester,
    ) async {
      await pumpCompare(tester);
      final context = tester.element(find.byType(ComparePage));
      final colors = context.appColors;
      // The level and the duration are the same in all three.
      for (final same in ['Diploma', _en.durationYears(2)]) {
        for (final text in tester.widgetList<Text>(find.text(ltr(same)))) {
          expect(text.style?.color, colors.textSecondary, reason: same);
        }
      }
      expect(
        tester.widget<Text>(find.text(ltr('1000'))).style?.color,
        colors.textPrimary,
      );
      expect(
        tester.widget<Text>(find.text(ltr('Part-time'))).style?.fontWeight,
        FontWeight.w700,
      );
    });

    testWidgets('a missing value reads Not listed, grey', (tester) async {
      await pumpCompare(
        tester,
        entries: [
          _entry(1),
          _entry(2, programme: _programme(2, intakes: null)),
          _entry(3),
        ],
      );
      expect(find.text(_en.compareNotListed), findsOneWidget);
      final context = tester.element(find.byType(ComparePage));
      expect(
        tester.widget<Text>(find.text(_en.compareNotListed)).style?.color,
        context.appColors.textSecondary,
      );
    });

    testWidgets('a row nobody lists is not drawn; none shows "null"', (
      tester,
    ) async {
      await pumpCompare(
        tester,
        entries: [
          for (var id = 1; id <= 3; id++)
            _entry(
              id,
              programme: _programme(id, bare: true, name: 'Programme $id'),
            ),
        ],
      );
      expectNoOverflow(tester);
      for (final label in [
        _en.compareRowFee,
        _en.compareRowDuration,
        _en.compareRowStudyMode,
        _en.compareRowIntakes,
      ]) {
        expect(find.text(label), findsNothing, reason: label);
      }
      expect(find.text(_en.compareRowLevel), findsOneWidget);
      expect(find.textContaining('null'), findsNothing);
      expect(find.text(_en.compareNotListed), findsNothing);
    });

    testWidgets('a scholarship adds its row', (tester) async {
      await pumpCompare(
        tester,
        entries: [
          _entry(1),
          _entry(
            2,
            programme: const Programme(
              id: 2,
              name: 'Diploma in Accounting 2',
              university: UniversityRef(id: 2, name: 'Beta'),
              level: LevelRef(id: 6, name: 'Diploma'),
              departmentId: 1,
              departmentName: 'ACCOUNTING',
              fee: '2000',
              scholarship: Scholarship(text: '30% off'),
            ),
          ),
          _entry(3),
        ],
      );
      expect(find.text(_en.compareRowScholarship), findsOneWidget);
    });

    testWidgets('only differences hides the rows that are the same', (
      tester,
    ) async {
      await pumpCompare(tester);
      expect(find.text(_en.compareRowLevel), findsOneWidget);
      expect(find.text(_en.compareRowDuration), findsOneWidget);

      await tester.tap(find.byType(AppSwitchRow));
      await tester.pumpAndSettle();

      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      // Level, duration and intakes are the same in all three.
      expect(find.text(_en.compareRowLevel), findsNothing);
      expect(find.text(_en.compareRowDuration), findsNothing);
      expect(find.text(_en.compareRowIntakes), findsNothing);
      // Names, fees and study modes differ.
      expect(find.text(_en.compareRowProgramme), findsOneWidget);
      expect(find.text(_en.compareRowFee), findsOneWidget);
      expect(find.text(_en.compareRowStudyMode), findsOneWidget);
      // The header and the title are unchanged.
      expect(find.text(_en.compareTitle(3)), findsOneWidget);
      expect(find.byType(CompareHeaderCell), findsNWidgets(3));

      await tester.tap(find.byType(AppSwitchRow));
      await tester.pumpAndSettle();

      expect(find.text(_en.compareRowLevel), findsOneWidget);
      expect(find.text(_en.compareRowIntakes), findsOneWidget);
    });

    testWidgets('Arabic names the level in Arabic once the levels load', (
      tester,
    ) async {
      for (final id in [1, 2, 3]) {
        when(
          () => getProgramme(ProgrammeParams(programmeId: id, refresh: true)),
        ).thenAnswer((_) async => const Left(Failure.network()));
      }
      final cubit = await pumpCompare(tester, locale: const Locale('ar'));
      // Before the levels: the English name the programme carries.
      expect(find.text('Diploma'), findsWidgets);

      await cubit.refresh();
      await tester.pumpAndSettle();

      expect(find.text(CatalogueSamples.diploma.nameAr!), findsWidgets);
      expect(find.text('Diploma'), findsNothing);
    });

    testWidgets('a programme that left shows the notice and its column goes', (
      tester,
    ) async {
      when(
        () =>
            getProgramme(const ProgrammeParams(programmeId: 1, refresh: true)),
      ).thenAnswer((_) async => const Right(ProgrammeNotFound()));
      for (final id in [2, 3]) {
        when(
          () => getProgramme(ProgrammeParams(programmeId: id, refresh: true)),
        ).thenAnswer((_) async => const Left(Failure.network()));
      }
      final cubit = await pumpCompare(tester);

      await cubit.refresh();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(_en.compareTitle(2)), findsOneWidget);
      expect(
        find.text(_en.leftCatalogueNotice(ltr('Diploma in Accounting 1'))),
        findsOneWidget,
      );
      expect(find.byType(CompareHeaderCell), findsNWidgets(2));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('a failed refresh keeps the table and says nothing', (
      tester,
    ) async {
      for (final id in [1, 2, 3]) {
        when(
          () => getProgramme(ProgrammeParams(programmeId: id, refresh: true)),
        ).thenAnswer((_) async => const Left(Failure.network()));
      }
      final cubit = await pumpCompare(tester);
      await cubit.refresh();
      await tester.pumpAndSettle();
      expect(find.byType(CompareHeaderCell), findsNWidgets(3));
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('C.3: two programmes', () {
    testWidgets('two columns, the dashed add box, then the fees note (Maro '
        '2026-11-12)', (tester) async {
      await pumpCompare(tester, entries: [_entry(1), _entry(2)]);
      expect(find.text(_en.compareTitle(2)), findsOneWidget);
      expect(find.byType(CompareHeaderCell), findsNWidgets(2));
      expect(find.text(_en.compareAddProgramme), findsOneWidget);
      expect(find.text(_en.compareFeesNote), findsOneWidget);
      // The note is under the table and the add box.
      expect(
        tester.getTopLeft(find.text(_en.compareFeesNote)).dy,
        greaterThan(
          tester.getBottomLeft(find.text(_en.compareAddProgramme)).dy,
        ),
      );
      expect(
        tester.getTopLeft(find.text(_en.compareAddProgramme)).dy,
        greaterThan(
          tester.getBottomLeft(find.byType(CompareHeaderCell).first).dy,
        ),
      );
    });

    testWidgets('the add box is dashed like C.3: Control, a 1.5 stroke, a '
        'pill', (tester) async {
      await pumpCompare(tester, entries: [_entry(1), _entry(2)]);
      final dotted = tester.widget<DottedBorder>(
        find.descendant(
          of: find.byType(CompareAddProgrammeButton),
          matching: find.byType(DottedBorder),
        ),
      );
      final options = dotted.options as RoundedRectDottedBorderOptions;
      expect(options.color, AppColors.control);
      expect(options.strokeWidth, AppStrokes.outline);
      expect(options.dashPattern, AppStrokes.dashedOutline);
      expect(options.radius, AppRadii.pill);
      expect(
        tester.getSize(find.byType(CompareAddProgrammeButton)).height,
        greaterThanOrEqualTo(AppSizes.buttonSecondaryHeight),
      );
    });

    testWidgets('the note is shown with three and with two, not with fewer', (
      tester,
    ) async {
      await pumpCompare(tester);
      expect(find.text(_en.compareFeesNote), findsOneWidget);
      await tester.tap(removeOf(1));
      await tester.pumpAndSettle();
      expect(find.text(_en.compareFeesNote), findsOneWidget);
      await tester.tap(removeOf(2));
      await tester.pumpAndSettle();
      expect(find.text(_en.compareFeesNote), findsNothing);
    });

    testWidgets('Add a programme goes to Explore', (tester) async {
      await pumpCompare(tester, entries: [_entry(1), _entry(2)]);
      await tester.ensureVisible(find.text(_en.compareAddProgramme));
      await tester.tap(find.text(_en.compareAddProgramme));
      await tester.pumpAndSettle();
      expect(find.text('at ${AppRoutes.explorePath}'), findsOneWidget);
    });
  });

  group('removing a column', () {
    testWidgets('C.1 to C.3 to C.6, with no message', (tester) async {
      await pumpCompare(tester);

      await tester.tap(removeOf(1));
      await tester.pumpAndSettle();
      expect(find.text(_en.compareTitle(2)), findsOneWidget);
      expect(find.byType(CompareHeaderCell), findsNWidgets(2));
      expect(find.text(isolate('Alpha')), findsNothing);
      expect(find.text(_en.compareAddProgramme), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(store.current.entries.map((e) => e.id), [2, 3]);

      await tester.tap(removeOf(2));
      await tester.pumpAndSettle();
      expect(find.text(_en.compareTitle(1)), findsOneWidget);
      expect(find.text(_en.compareNeedsMoreTitle), findsOneWidget);
      expect(find.byType(CompareHeaderCell), findsNothing);
      expect(find.byType(AppSwitchRow), findsNothing);
    });

    testWidgets('the last programme can be removed from C.6 too', (
      tester,
    ) async {
      await pumpCompare(tester, entries: [_entry(1)]);
      await tester.tap(removeOf(1));
      await tester.pumpAndSettle();
      expect(find.text(_en.compareTitle(0)), findsOneWidget);
      expect(find.text(_en.compareNeedsMoreTitle), findsOneWidget);
      expect(store.current.isEmpty, isTrue);
    });
  });

  group('C.6: fewer than two', () {
    testWidgets('one programme: text, its card, Explore, no Open Saved', (
      tester,
    ) async {
      await pumpCompare(tester, entries: [_entry(1)]);
      expect(find.text(_en.compareTitle(1)), findsOneWidget);
      expect(find.text(_en.compareNeedsMoreTitle), findsOneWidget);
      expect(find.text(_en.compareNeedsMoreBody), findsOneWidget);
      expect(find.text(isolate(_programme(1).name)), findsOneWidget);
      expect(find.text(_en.compareExploreProgrammes), findsOneWidget);
      expect(find.text(_en.compareOpenSaved), findsNothing);
      expect(find.byType(CompareValueCell), findsNothing);
    });

    testWidgets('none: the text and the buttons only', (tester) async {
      await pumpCompare(tester, entries: []);
      expect(find.text(_en.compareNeedsMoreTitle), findsOneWidget);
      expect(find.byType(CompareRemoveButton), findsNothing);
      expect(find.text(_en.compareExploreProgrammes), findsOneWidget);
      expect(find.text(_en.compareOpenSaved), findsNothing);
    });

    testWidgets('with onOpenSaved the second button shows and calls it', (
      tester,
    ) async {
      var opened = 0;
      await pumpCompare(
        tester,
        entries: [_entry(1)],
        onOpenSaved: () => opened++,
      );
      expect(find.text(_en.compareOpenSaved), findsOneWidget);
      await tester.tap(find.text(_en.compareOpenSaved));
      expect(opened, 1);
    });

    testWidgets('Explore programmes goes to Explore', (tester) async {
      await pumpCompare(tester, entries: [_entry(1)]);
      await tester.tap(find.text(_en.compareExploreProgrammes));
      await tester.pumpAndSettle();
      expect(find.text('at ${AppRoutes.explorePath}'), findsOneWidget);
    });

    testWidgets('the remaining programme opens P.1', (tester) async {
      await pumpCompare(tester, entries: [_entry(1)], pushed: true);
      await tester.tap(find.text(isolate(_programme(1).name)));
      await tester.pumpAndSettle();
      expect(find.text('at ${AppRoutes.programmeLocation(1)}'), findsOneWidget);
    });

    testWidgets('Arabic: the same texts', (tester) async {
      await pumpCompare(
        tester,
        entries: [_entry(1)],
        onOpenSaved: () {},
        locale: const Locale('ar'),
      );
      expect(find.text(_ar.compareNeedsMoreTitle), findsOneWidget);
      expect(find.text(_ar.compareExploreProgrammes), findsOneWidget);
      expect(find.text(_ar.compareOpenSaved), findsOneWidget);
    });
  });

  group('opening a programme', () {
    testWidgets('a column header opens P.1 and back returns here', (
      tester,
    ) async {
      await pumpCompare(tester, pushed: true);
      await tester.tap(find.text(isolate('Beta')));
      await tester.pumpAndSettle();
      expect(find.text('at ${AppRoutes.programmeLocation(2)}'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text(_en.compareTitle(3)), findsOneWidget);
    });

    testWidgets('a programme name opens it too', (tester) async {
      await pumpCompare(tester, pushed: true);
      await tester.tap(find.text(ltr('Diploma in Accounting 3')));
      await tester.pumpAndSettle();
      expect(find.text('at ${AppRoutes.programmeLocation(3)}'), findsOneWidget);
    });

    testWidgets('a plain value opens nothing', (tester) async {
      await pumpCompare(tester, pushed: true);
      await tester.tap(find.text(ltr('Part-time')));
      await tester.pumpAndSettle();
      expect(find.text(_en.compareTitle(3)), findsOneWidget);
    });

    testWidgets('two taps in one frame open one programme', (tester) async {
      await pumpCompare(tester, pushed: true);
      final target = find.text(isolate('Alpha'));
      await tester.tap(target);
      await tester.tap(target, warnIfMissed: false);
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      // One pop was enough to be back: only one was pushed.
      expect(find.text(_en.compareTitle(3)), findsOneWidget);
    });
  });

  group('back', () {
    testWidgets('returns to where it came from', (tester) async {
      await pumpCompare(tester, pushed: true);
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(find.text('at ${AppRoutes.explorePath}'), findsOneWidget);
    });

    testWidgets('opened cold, it goes to Explore', (tester) async {
      await pumpCompare(tester);
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(find.text('at ${AppRoutes.explorePath}'), findsOneWidget);
    });
  });

  group('the table at 402 and at 360', () {
    testWidgets('three columns fit at 402: no sideways scroll', (
      tester,
    ) async {
      await pumpCompare(tester);
      expect(maxScroll(tester), 0);
      final width = tester.view.physicalSize.width;
      for (final id in [1, 2, 3]) {
        final rect = tester.getRect(
          find.widgetWithText(CompareHeaderCell, isolate(_short(id))),
        );
        expect(rect.left, greaterThanOrEqualTo(0), reason: 'column $id');
        expect(rect.right, lessThanOrEqualTo(width), reason: 'column $id');
      }
      // Equal columns, one after the other, the first beside the label.
      final rects = [
        for (final id in [1, 2, 3])
          tester.getRect(
            find.widgetWithText(CompareHeaderCell, isolate(_short(id))),
          ),
      ];
      expect(rects[0].width, closeTo(rects[1].width, 0.01));
      expect(rects[1].width, closeTo(rects[2].width, 0.01));
      expect(rects[0].right, closeTo(rects[1].left, 0.01));
      expect(rects[1].right, closeTo(rects[2].left, 0.01));
      expect(
        tester.getTopLeft(find.text(_en.compareRowFee)).dx,
        lessThan(rects[0].left),
      );
    });

    testWidgets('three columns fit at 402 in Arabic, mirrored', (
      tester,
    ) async {
      await pumpCompare(tester, locale: const Locale('ar'));
      expect(maxScroll(tester), 0);
      final first = tester.getRect(
        find.widgetWithText(CompareHeaderCell, isolate('Alpha')),
      );
      final third = tester.getRect(
        find.widgetWithText(CompareHeaderCell, isolate('Gamma')),
      );
      final label = tester.getRect(find.text(_ar.compareRowFee));
      // The label is at the right, the first programme beside it.
      expect(label.left, greaterThan(first.right - 1));
      expect(first.left, greaterThan(third.left));
    });

    for (final locale in ComponentLayout.locales) {
      final lang = locale.languageCode;
      testWidgets('at 360 it scrolls sideways and the labels stay ($lang)', (
        tester,
      ) async {
        final l10n = l10nOf(locale);
        await pumpCompare(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
        );
        expect(maxScroll(tester), greaterThan(0));
        expect(scrolled(tester), 0);

        Offset labelAt(String text) => tester.getTopLeft(find.text(text));
        final labels = [
          l10n.compareRowProgramme,
          l10n.compareRowFee,
          l10n.compareRowStudyMode,
          l10n.compareRowIntakes,
        ];
        final before = {for (final l in labels) l: labelAt(l)};
        final headerBefore = tester.getRect(
          find.byType(CompareHeaderCell).first,
        );
        final cellBefore = tester.getRect(find.byType(CompareValueCell).first);
        // The first programme starts where its header starts.
        expect(cellBefore.left, closeTo(headerBefore.left, 0.01));

        // Content moves toward the start in English (finger left, -x) and
        // toward the end in Arabic, where the scroll starts at the right.
        final drag = lang == 'ar'
            ? const Offset(120, 0)
            : const Offset(-120, 0);
        await tester.drag(find.byType(CompareHeaderCell).last, drag);
        await tester.pumpAndSettle();

        expect(scrolled(tester), greaterThan(0), reason: 'it scrolled');
        for (final label in labels) {
          expect(labelAt(label), before[label], reason: 'label $label stayed');
        }
        // The columns moved under the labels, together.
        final headerAfter = tester.getRect(
          find.byType(CompareHeaderCell).first,
        );
        final cellAfter = tester.getRect(find.byType(CompareValueCell).first);
        expect(headerAfter.left, isNot(closeTo(headerBefore.left, 1)));
        expect(cellAfter.left, closeTo(headerAfter.left, 0.01));
        expect(cellAfter.width, closeTo(headerAfter.width, 0.01));

        // To the far end and back.
        await tester.drag(find.byType(CompareHeaderCell).last, drag * 10);
        await tester.pumpAndSettle();
        expect(scrolled(tester), closeTo(maxScroll(tester), 0.001));
        for (final label in labels) {
          expect(labelAt(label), before[label], reason: 'label $label at end');
        }
        await tester.drag(find.byType(CompareHeaderCell).last, -drag * 10);
        await tester.pumpAndSettle();
        expect(scrolled(tester), 0);
        for (final label in labels) {
          expect(labelAt(label), before[label], reason: 'label $label back');
        }
        expectNoOverflow(tester);
      });

      testWidgets('at 360 the cells under the label are not tappable ($lang)', (
        tester,
      ) async {
        await pumpCompare(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          pushed: true,
        );
        final drag = lang == 'ar'
            ? const Offset(120, 0)
            : const Offset(-120, 0);
        await tester.drag(find.byType(CompareHeaderCell).last, drag);
        await tester.pumpAndSettle();
        // The first programme's name has slid under the label's end edge.
        // A tap there lands on the label, which does nothing, not on the
        // name that is hidden under it.
        final slot = tester.getRect(
          find
              .ancestor(
                of: find.text(l10nOf(locale).compareRowProgramme),
                matching: find.byWidgetPredicate(
                  (w) => w is SizedBox && w.width != null,
                ),
              )
              .first,
        );
        final nameRow = tester.getRect(find.byType(CompareValueCell).first);
        final x = lang == 'ar' ? slot.left + 4 : slot.right - 4;
        expect(
          nameRow.left < slot.right && nameRow.right > slot.left,
          isTrue,
          reason: 'the first column is under the label',
        );
        await tester.tapAt(Offset(x, nameRow.center.dy));
        await tester.pumpAndSettle();
        expect(find.text(l10nOf(locale).compareTitle(3)), findsOneWidget);
      });
    }

    testWidgets('a row is as tall as its tallest cell, label included', (
      tester,
    ) async {
      await pumpCompare(
        tester,
        entries: [
          _entry(1),
          _entry(
            2,
            programme: _programme(
              2,
              intakes: 'February,July, September, November',
            ),
          ),
          _entry(3),
        ],
        size: ComponentLayout.smallSize,
      );
      Size slot(Finder content, {required bool label}) => tester.getSize(
        find
            .ancestor(
              of: content,
              matching: find.byWidgetPredicate(
                (w) => w is SizedBox && w.width != null,
              ),
            )
            .first,
      );
      final labelSlot = slot(find.text(_en.compareRowIntakes), label: true);
      final cellSlot = slot(
        find.text(ltr('February,July, September, November')),
        label: false,
      );
      expect(labelSlot.height, cellSlot.height);
      expect(labelSlot.height, greaterThan(AppSizes.minTapTarget));
    });
  });

  group('the column head (C.1, Maro 2026-11-12)', () {
    Rect headOf(WidgetTester tester, int id) => tester.getRect(
      find.widgetWithText(CompareHeaderCell, isolate(_short(id))),
    );

    Finder inHead(int id, Type type) => find.descendant(
      of: find.widgetWithText(CompareHeaderCell, isolate(_short(id))),
      matching: find.byType(type),
    );

    testWidgets("a 40 logo, 12 above, 6 over the name, 12 below: the frame's "
        'height, with no band for the X', (tester) async {
      await pumpCompare(tester);
      for (final id in [1, 2, 3]) {
        final head = headOf(tester, id);
        final logo = tester.getRect(inHead(id, AppLogoTile));
        final name = tester.getRect(find.text(isolate(_short(id))));
        expect(logo.width, moreOrLessEquals(AppSizes.logoRow), reason: 'logo');
        expect(logo.height, moreOrLessEquals(AppSizes.logoRow), reason: 'logo');
        expect(logo.top - head.top, moreOrLessEquals(AppSpacing.s12));
        expect(name.top - logo.bottom, greaterThanOrEqualTo(AppSpacing.s6));
        expect(
          head.height,
          moreOrLessEquals(
            AppSpacing.s12 +
                AppSizes.logoRow +
                AppSpacing.s6 +
                name.height +
                AppSpacing.s12,
            epsilon: 1,
          ),
          reason: 'head $id',
        );
        // Centred in the column.
        expect(logo.center.dx, moreOrLessEquals(head.center.dx, epsilon: 0.5));
      }
    });

    for (final locale in ComponentLayout.locales) {
      final lang = locale.languageCode;
      final rtl = lang == 'ar';

      testWidgets('the X is in the top end corner, a 48 area over the logo '
          '($lang)', (tester) async {
        await pumpCompare(tester, locale: locale);
        for (final id in [1, 2, 3]) {
          final head = headOf(tester, id);
          final remove = tester.getRect(inHead(id, CompareRemoveButton));
          final logo = tester.getRect(inHead(id, AppLogoTile));
          expect(remove.width, moreOrLessEquals(AppSizes.minTapTarget));
          expect(remove.height, moreOrLessEquals(AppSizes.minTapTarget));
          expect(remove.top, head.top);
          if (rtl) {
            expect(remove.left, head.left);
          } else {
            expect(remove.right, head.right);
          }
          // It covers the logo's top end corner, and not all of the logo.
          final overlap = remove.intersect(logo);
          expect(overlap.width, greaterThan(0), reason: 'column $id');
          expect(overlap.height, greaterThan(0), reason: 'column $id');
          expect(overlap.width, lessThan(logo.width));
          // The glyph is the frame's: 16, 6 in from the corner.
          final glyph = tester.getRect(
            find.descendant(
              of: find.byType(CompareRemoveButton).at(id - 1),
              matching: find.byType(Icon),
            ),
          );
          expect(glyph.top - head.top, moreOrLessEquals(AppSpacing.s6));
          expect(
            rtl ? glyph.left - head.left : head.right - glyph.right,
            moreOrLessEquals(AppSpacing.s6),
          );
        }
      });

      testWidgets("a tap on the logo's end corner removes, the rest of the "
          'logo and the name open the programme ($lang)', (tester) async {
        await pumpCompare(tester, locale: locale, pushed: true);
        final logo = tester.getRect(inHead(1, AppLogoTile));

        // The corner the X covers.
        final corner = rtl
            ? logo.topLeft + const Offset(2, 2)
            : logo.topRight + const Offset(-2, 2);
        await tester.tapAt(corner);
        await tester.pumpAndSettle();
        expect(store.current.entries.map((e) => e.id), [2, 3]);
        expect(find.text(l10nOf(locale).compareTitle(2)), findsOneWidget);

        // The logo's opposite bottom corner opens the programme.
        final other = tester.getRect(inHead(2, AppLogoTile));
        await tester.tapAt(
          rtl
              ? other.bottomRight + const Offset(-2, -2)
              : other.bottomLeft + const Offset(2, -2),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('at ${AppRoutes.programmeLocation(2)}'),
          findsOneWidget,
        );
      });

      testWidgets('with the same programme at two universities, the labels '
          'differ ($lang)', (tester) async {
        final semantics = tester.ensureSemantics();
        final l10n = l10nOf(locale);
        await pumpCompare(
          tester,
          entries: [
            for (final id in [1, 2])
              _entry(id, programme: _programme(id, name: 'MBA')),
          ],
          locale: locale,
        );
        final labels = [
          for (final id in [1, 2])
            l10n.compareRemove(
              ltr('MBA'),
              isolate(_programme(id).university.name),
            ),
        ];
        expect(labels[0], isNot(labels[1]));
        for (final label in labels) {
          expect(find.bySemanticsLabel(label), findsOneWidget);
        }
        semantics.dispose();
      });

      testWidgets('at 360 × 640 × 1.3 the head fits and the X still is a 48 '
          'area ($lang)', (tester) async {
        await pumpCompare(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectNoOverflow(tester);
        expectMinTapTarget(tester, find.byType(CompareRemoveButton));
        final head = tester.getRect(find.byType(CompareHeaderCell).first);
        final remove = tester.getRect(find.byType(CompareRemoveButton).first);
        expect(head.contains(remove.center), isTrue);
      });
    }
  });

  group('semantics and tap targets', () {
    for (final locale in ComponentLayout.locales) {
      final lang = locale.languageCode;
      testWidgets('every control is labelled and 48 or more ($lang)', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final l10n = l10nOf(locale);
        await pumpCompare(
          tester,
          entries: [_entry(1), _entry(2)],
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expect(find.bySemanticsLabel(l10n.actionBack), findsOneWidget);
        for (final id in [1, 2]) {
          expect(
            removeOf(id, l10n: l10n),
            findsOneWidget,
            reason: 'remove $id',
          );
        }
        expect(find.bySemanticsLabel(l10n.compareAddProgramme), findsOneWidget);
        expectMinTapTarget(tester, find.byType(CompareRemoveButton));
        expectMinTapTarget(tester, find.byType(CompareTapArea));
        expectMinTapTarget(tester, find.byType(CompareAddProgrammeButton));
        expectMinTapTarget(tester, find.byType(AppSwitchRow));
        semantics.dispose();
      });

      testWidgets('C.6 buttons are 48 or more ($lang)', (tester) async {
        await pumpCompare(
          tester,
          entries: [_entry(1)],
          onOpenSaved: () {},
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectMinTapTarget(tester, find.byType(CompareRemoveButton));
        expectMinTapTarget(tester, find.byType(AppButton));
      });
    }

    for (final locale in ComponentLayout.locales) {
      testWidgets(
        'a screen reader reads a row as its label, then each value '
        '(${locale.languageCode})',
        (tester) async {
          final semantics = tester.ensureSemantics();
          final l10n = l10nOf(locale);
          await pumpCompare(tester, locale: locale);
          final labels = [
            for (final node
                in tester.semantics.simulatedAccessibilityTraversal())
              node.label,
          ];
          final fee = labels.indexOf(l10n.compareRowFee);
          expect(fee, isNonNegative);
          // The label, then the columns in order, each named by its
          // university, right to left in Arabic: the first column is next
          // to the label in both.
          expect(labels.sublist(fee, fee + 4), [
            l10n.compareRowFee,
            'Alpha, ${ltr('1000')}',
            'Beta, ${ltr('2000')}',
            'Gamma, ${ltr('3000')}',
          ]);
          semantics.dispose();
        },
      );

      testWidgets(
        'the header reads each column as a group: its university, then its '
        'remove button, naming the university (${locale.languageCode})',
        (tester) async {
          final semantics = tester.ensureSemantics();
          final l10n = l10nOf(locale);
          await pumpCompare(tester, locale: locale);
          final labels = [
            for (final node
                in tester.semantics.simulatedAccessibilityTraversal())
              node.label,
          ];
          final order = [
            for (final id in [1, 2, 3]) ...[
              _short(id),
              l10n.compareRemove(
                ltr(_programme(id).name),
                isolate(_programme(id).university.name),
              ),
            ],
          ];
          final first = labels.indexOf(order.first);
          expect(first, isNonNegative);
          expect(labels.sublist(first, first + order.length), order);
          semantics.dispose();
        },
      );
    }

    testWidgets('the column header reads as the university, a button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpCompare(tester);
      final node = tester.getSemantics(find.bySemanticsLabel('Beta'));
      expect(node.label, 'Beta');
      expect(
        node.getSemanticsData().flagsCollection.isButton,
        isTrue,
      );
      semantics.dispose();
    });
  });
}
