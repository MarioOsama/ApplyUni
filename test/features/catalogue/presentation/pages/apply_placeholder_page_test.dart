// The Apply placeholder (P.6; spec 005 US5, T055) against the page test
// standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/apply_placeholder_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

ProgrammeDetailsState _loaded({
  Programme? programme,
  University? university,
  bool unlisted = false,
  List<Level> levels = const [CatalogueSamples.diploma],
}) => ProgrammeDetailsState(
  status: CatalogueStatus.success,
  programme: programme ?? CatalogueSamples.programme(),
  university: unlisted ? null : university ?? CatalogueSamples.university(),
  levels: levels,
);

void main() {
  late MockProgrammeDetailsCubit cubit;
  late GoRouter router;

  setUp(() {
    cubit = MockProgrammeDetailsCubit();
    when(() => cubit.retry()).thenAnswer((_) async {});
  });

  /// Pumps P.6 at `/explore/programme/23/apply?university=1`: pushed over
  /// a stand-in P.1, or as the first page with [first].
  Future<void> pumpApply(
    WidgetTester tester,
    ProgrammeDetailsState state, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool first = false,
    bool settle = true,
  }) async {
    whenListen(
      cubit,
      const Stream<ProgrammeDetailsState>.empty(),
      initialState: state,
    );
    Widget location(BuildContext _, GoRouterState route) =>
        Scaffold(body: Text('at ${route.uri}'));
    final apply = AppRoutes.applyLocation(23, 1);
    router = GoRouter(
      initialLocation: first ? apply : AppRoutes.programmeLocation(23),
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: location,
          routes: [
            GoRoute(
              path: 'programme/:id',
              builder: location,
              routes: [
                GoRoute(
                  path: 'apply',
                  builder: (_, _) => BlocProvider<ProgrammeDetailsCubit>.value(
                    value: cubit,
                    child: const ApplyPlaceholderPage(programmeId: 23),
                  ),
                ),
              ],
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
      settle: false,
    );
    if (!first) unawaited(router.push(apply));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  AppListRow card(WidgetTester tester) =>
      tester.widget<AppListRow>(find.byType(AppListRow));

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no exception in ${locale.languageCode}', (tester) async {
        await pumpApply(
          tester,
          _loaded(
            programme: const Programme(
              id: 23,
              name:
                  'Bachelor of Science (Honours) in Accounting and Finance '
                  'with a Specialism in Forensic Accounting',
              university: UniversityRef(id: 1, name: 'APU'),
              level: LevelRef(id: 6, name: 'Diploma'),
              departmentId: 1,
              departmentName: 'ACCOUNTING',
            ),
            university: CatalogueSamples.university(
              name: CatalogueSamples.longestUniversityName,
            ),
          ),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expect(tester.takeException(), isNull);
        expectNoOverflow(tester);
        expect(find.byType(AppListRow), findsOneWidget);
      });
    }
  });

  group('PTS 2: states', () {
    testWidgets('loading: the "Apply" bar over a placeholder, announced '
        'once', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApply(tester, const ProgrammeDetailsState(), settle: false);
      expect(find.text(_en.applyTitle), findsOneWidget);
      expect(find.byType(AppSkeletonCard), findsOneWidget);
      expect(find.bySemanticsLabel(_en.loadingLabel), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('success (P.6): the message, "Your choice is kept" and the '
        'card, then "Back to programme"', (tester) async {
      await pumpApply(tester, _loaded());

      expect(find.text(_en.applyTitle), findsOneWidget);
      expect(find.text(_en.applySoonTitle), findsOneWidget);
      expect(find.text(_en.applySoonBody), findsOneWidget);
      expect(find.text(_en.applyChoiceKept), findsOneWidget);
      final row = card(tester);
      expect(row.title, 'Diploma in Accounting');
      expect(row.subtitleName, 'جامعة APU');
      expect(row.subtitle, 'Diploma');
      expect(row.trailing, AppRowTrailing.check);
      expect(
        find.widgetWithText(AppButton, _en.applyBackToProgramme),
        findsOneWidget,
      );
      final kept = tester.getRect(find.text(_en.applyChoiceKept));
      final cardRect = tester.getRect(find.byType(AppListRow));
      final back = tester.getRect(
        find.widgetWithText(AppButton, _en.applyBackToProgramme),
      );
      expect(cardRect.top, greaterThan(kept.bottom));
      expect(back.top, greaterThan(cardRect.bottom));
    });

    testWidgets('Arabic: the level in Arabic from the overview', (
      tester,
    ) async {
      await pumpApply(tester, _loaded(), locale: const Locale('ar'));
      expect(card(tester).subtitle, 'دبلومه');
      expect(find.text(_ar.applySoonTitle), findsOneWidget);
    });

    testWidgets('before the overview: the level the programme carries', (
      tester,
    ) async {
      await pumpApply(
        tester,
        _loaded(levels: const []),
        locale: const Locale('ar'),
      );
      expect(card(tester).subtitle, 'Diploma');
    });

    testWidgets("an unlisted university: the programme's own name", (
      tester,
    ) async {
      await pumpApply(
        tester,
        _loaded(
          programme: CatalogueSamples.programme(
            universityId: 37,
            universityName: 'Unlisted University',
          ),
          unlisted: true,
        ),
      );
      expect(card(tester).subtitleName, 'Unlisted University');
      expect((card(tester).leading as AppRowLogoLeading).image, isNull);
    });

    testWidgets('not found: the state under the "Apply" bar', (tester) async {
      await pumpApply(
        tester,
        const ProgrammeDetailsState(status: CatalogueStatus.notFound),
      );
      expect(find.text(_en.applyTitle), findsOneWidget);
      expect(find.byType(NotFoundView), findsOneWidget);
      expect(find.text(_en.programmeNotFoundTitle), findsOneWidget);
    });

    testWidgets('offline: its copy, Try again retries once', (tester) async {
      await pumpApply(
        tester,
        const ProgrammeDetailsState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
      );
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text(_en.programmeOfflineBody), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      await tester.pump();
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('error: its copy, no raw server text, Try again retries '
        'once', (tester) async {
      await pumpApply(
        tester,
        const ProgrammeDetailsState(
          status: CatalogueStatus.failure,
          failure: Failure.server(statusCode: 500, message: 'raw text'),
        ),
      );
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text(_en.programmeLoadErrorBody), findsOneWidget);
      expect(find.textContaining('raw text'), findsNothing);
      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      await tester.pump();
      verify(() => cubit.retry()).called(1);
    });
  });

  group('navigation', () {
    for (final (name, tap) in [
      (
        '"Back to programme"',
        () => find.widgetWithText(AppButton, _en.applyBackToProgramme),
      ),
      ("the bar's back", () => find.bySemanticsLabel(_en.actionBack)),
    ]) {
      testWidgets('$name pops to P.1', (tester) async {
        await pumpApply(tester, _loaded());
        await tester.tap(tap());
        await tester.pumpAndSettle();
        expect(find.byType(ApplyPlaceholderPage), findsNothing);
        expect(
          find.text('at ${AppRoutes.programmeLocation(23)}'),
          findsOneWidget,
        );
      });

      // Opened by its location alone, go_router builds P.1 under P.6 (the
      // parent route, with the link's query), so back still pops to it.
      testWidgets('$name opened by its location returns to P.1', (
        tester,
      ) async {
        await pumpApply(tester, _loaded(), first: true);
        await tester.tap(tap());
        await tester.pumpAndSettle();
        expect(find.byType(ApplyPlaceholderPage), findsNothing);
        expect(
          find.textContaining('at ${AppRoutes.programmeLocation(23)}'),
          findsOneWidget,
        );
      });
    }
  });

  group('PTS 3: semantics', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('every control labelled, 48 x 48 targets, the card read '
          'as selected (${locale.languageCode})', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpApply(tester, _loaded(), locale: locale);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expect(
          tester.getSemantics(find.byType(AppListRow)),
          containsSemantics(isSelected: true),
        );
        semantics.dispose();
      });
    }
  });

  testWidgets('PTS 4: a bare programme at an unlisted university leaves no '
      'empty label, "null" or lone separator', (tester) async {
    await pumpApply(
      tester,
      _loaded(
        programme: const Programme(
          id: 23,
          name: 'Diploma in Law',
          university: UniversityRef(id: 37, name: 'IMU'),
          level: LevelRef(id: 6, name: 'Diploma'),
          departmentId: 999,
          departmentName: 'LAW',
        ),
        unlisted: true,
        levels: const [],
      ),
    );
    expect(find.textContaining('null'), findsNothing);
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
    expect(texts.where((t) => t.trim().isEmpty), isEmpty);
    expect(
      texts.where((t) => t.trim().startsWith('·') || t.trim().endsWith('·')),
      isEmpty,
    );
  });
}
