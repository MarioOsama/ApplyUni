import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/every_programme_link.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_rows_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programmes_section.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../catalogue_samples.dart';

Programme _programme(int id, {bool long = false}) => Programme(
  id: id,
  name: long
      ? 'Computing, Technology & Games Development Programmes $id'
      : 'Diploma in Accounting $id',
  university: const UniversityRef(id: 1, name: 'جامعة APU'),
  level: const LevelRef(id: 6, name: 'Diploma'),
  departmentId: 1,
  departmentName: 'ACCOUNTING',
  duration: const DurationText('2 Years.'),
  fee: '5800',
);

class _Calls {
  final List<int?> levels = [];
  final List<int> programmes = [];
  int seeEvery = 0;
  int retry = 0;
}

void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();
  const levels = [CatalogueSamples.diploma, CatalogueSamples.bachelor];

  ProgrammesSection section(
    CatalogueStatus status, {
    int? levelId = 6,
    int count = 3,
    bool long = false,
  }) => ProgrammesSection(
    status: status,
    levelId: levelId,
    items: [for (var i = 1; i <= count; i++) _programme(i, long: long)],
    total: count,
  );

  Future<_Calls> pumpSection(
    WidgetTester tester,
    ProgrammesSection state, {
    List<Level> levels = levels,
    Locale locale = const Locale('en'),
    bool animated = false,
  }) async {
    final calls = _Calls();
    await pumpComponent(
      tester,
      (_) => SingleChildScrollView(
        child: UniversityProgrammesSection(
          section: state,
          levels: levels,
          onLevel: calls.levels.add,
          onProgramme: calls.programmes.add,
          onSeeEvery: () => calls.seeEvery++,
          onRetry: () => calls.retry++,
        ),
      ),
      locale: locale,
      animated: animated,
    );
    return calls;
  }

  // The sheet's row: the last row with that title (the section's own
  // rows come first).
  Finder sheetRow(String label) =>
      find.byWidgetPredicate((w) => w is AppListRow && w.title == label).last;

  group('the level selector', () {
    testWidgets('shows the level and opens the sheet with it checked; a '
        'tap applies the level', (tester) async {
      final calls = await pumpSection(
        tester,
        section(CatalogueStatus.success),
      );
      expect(find.widgetWithText(AppDropdownButton, 'Diploma'), findsOne);
      await tester.tap(find.byType(AppDropdownButton));
      await tester.pumpAndSettle();
      expect(find.text(en.levelSheetTitle), findsOneWidget);
      expect(
        tester.widget<AppListRow>(sheetRow('Diploma')).trailing,
        AppRowTrailing.check,
      );
      expect(
        tester.widget<AppListRow>(sheetRow(en.levelAll)).trailing,
        AppRowTrailing.none,
      );
      await tester.tap(sheetRow('Bachelor'));
      await tester.pumpAndSettle();
      expect(calls.levels, [5]);
    });

    testWidgets('"All levels" is a choice: it applies null', (tester) async {
      final calls = await pumpSection(
        tester,
        section(CatalogueStatus.success),
      );
      await tester.tap(find.byType(AppDropdownButton));
      await tester.pumpAndSettle();
      await tester.tap(sheetRow(en.levelAll));
      await tester.pumpAndSettle();
      expect(calls.levels, [null]);
    });

    testWidgets('dismissing the sheet, or picking the level shown, changes '
        'nothing', (tester) async {
      final calls = await pumpSection(
        tester,
        section(CatalogueStatus.success),
      );
      await tester.tap(find.byType(AppDropdownButton));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppDropdownButton));
      await tester.pumpAndSettle();
      await tester.tap(sheetRow('Diploma'));
      await tester.pumpAndSettle();
      expect(calls.levels, isEmpty);
    });

    testWidgets('every level: "All levels", announced as the level', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(
        tester,
        section(CatalogueStatus.success, levelId: null),
      );
      expect(find.widgetWithText(AppDropdownButton, en.levelAll), findsOne);
      expect(
        find.bySemanticsLabel(en.levelSelectorLabel(en.levelAll)),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('Arabic: the level and the sheet in Arabic', (tester) async {
      await pumpSection(
        tester,
        section(CatalogueStatus.success),
        locale: const Locale('ar'),
      );
      expect(find.widgetWithText(AppDropdownButton, 'دبلومه'), findsOne);
      await tester.tap(find.byType(AppDropdownButton));
      await tester.pumpAndSettle();
      expect(sheetRow('بكالوريوس'), findsOneWidget);
      expect(sheetRow(ar.levelAll), findsOneWidget);
    });

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('the selector sits on the end edge '
          '(${locale.languageCode})', (tester) async {
        await pumpSection(
          tester,
          section(CatalogueStatus.success),
          locale: locale,
        );
        final row = tester.getRect(find.byType(UniversityProgrammesSection));
        final pill = tester.getRect(find.byType(AppDropdownButton));
        if (locale.languageCode == 'ar') {
          expect(pill.left, moreOrLessEquals(row.left));
        } else {
          expect(pill.right, moreOrLessEquals(row.right));
        }
      });
    }

    testWidgets('before the levels load, the level is named from its '
        'programmes', (tester) async {
      await pumpSection(
        tester,
        section(CatalogueStatus.success),
        levels: const [],
      );
      expect(find.widgetWithText(AppDropdownButton, 'Diploma'), findsOne);
    });
  });

  group('the list', () {
    for (final count in [1, 3]) {
      testWidgets('$count programme(s): rows, then "See every programme"', (
        tester,
      ) async {
        final calls = await pumpSection(
          tester,
          section(CatalogueStatus.success, count: count),
        );
        expect(find.byType(AppListRow), findsNWidgets(count + 1));
        await tester.tap(find.byKey(const ValueKey('programme-1')));
        await tester.tap(find.byType(EveryProgrammeLink));
        expect(calls.programmes, [1]);
        expect(calls.seeEvery, 1);
      });
    }

    testWidgets('a row: "{duration} · {fee} / year", each part isolated, '
        'and a chevron', (tester) async {
      await pumpSection(tester, section(CatalogueStatus.success));
      final row = tester.widget<AppListRow>(
        find.byKey(const ValueKey('programme-1')),
      );
      expect(
        row.subtitle,
        '${ltr('2 Years.')} · ${en.programmeFeePerYear(ltr('5800'))}',
      );
      expect(row.trailing, AppRowTrailing.chevron);
    });

    testWidgets('Arabic: the line keeps the app direction, "/ سنة" after '
        'the fee', (tester) async {
      await pumpSection(
        tester,
        section(CatalogueStatus.success),
        locale: const Locale('ar'),
      );
      final row = tester.widget<AppListRow>(
        find.byKey(const ValueKey('programme-1')),
      );
      expect(
        row.subtitle,
        '${ltr('2 Years.')} · ${ar.programmeFeePerYear(ltr('5800'))}',
      );
    });

    testWidgets('loading: two placeholder rows', (tester) async {
      await pumpSection(
        tester,
        section(CatalogueStatus.loading, count: 0),
        animated: true,
      );
      expect(
        tester
            .widget<ProgrammeRowsSkeleton>(
              find.byType(ProgrammeRowsSkeleton),
            )
            .rows,
        2,
      );
      expect(find.byType(EveryProgrammeLink), findsNothing);
    });

    testWidgets('none at the level: P.3\'s line and "Show all programmes"', (
      tester,
    ) async {
      final calls = await pumpSection(
        tester,
        section(CatalogueStatus.empty, count: 0),
      );
      expect(
        find.text(en.programmesNoneAtLevelTitle(isolate('Diploma'))),
        findsOneWidget,
      );
      expect(find.byType(EveryProgrammeLink), findsNothing);
      await tester.tap(find.widgetWithText(AppButton, en.programmesShowAll));
      expect(calls.levels, [null]);
    });

    for (final (status, body) in [
      (CatalogueStatus.offline, 'programmesOfflineBody'),
      (CatalogueStatus.failure, 'programmesLoadErrorBody'),
    ]) {
      testWidgets('${status.name}: its line and "Try again", the heading '
          'kept', (tester) async {
        final calls = await pumpSection(
          tester,
          section(status, count: 0),
        );
        expect(
          find.text(
            status == CatalogueStatus.offline
                ? en.programmesOfflineBody
                : en.programmesLoadErrorBody,
          ),
          findsOneWidget,
          reason: body,
        );
        expect(find.text(en.programmesLabel), findsOneWidget);
        await tester.tap(find.widgetWithText(AppButton, en.catalogueTryAgain));
        expect(calls.retry, 1);
      });
    }
  });

  testWidgets('long names at 1.3 in en and ar: no overflow', (tester) async {
    await forEachLayout(
      tester,
      (_) => SingleChildScrollView(
        child: UniversityProgrammesSection(
          section: section(CatalogueStatus.success, long: true),
          levels: levels,
          onLevel: (_) {},
          onProgramme: (_) {},
          onSeeEvery: () {},
          onRetry: () {},
        ),
      ),
      (_) => expectNoOverflow(tester),
    );
  });
}
