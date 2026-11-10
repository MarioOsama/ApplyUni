// The selection sheet (AP.6; spec 006 US2, T036) against the page test
// standard (tasks.md, PTS).
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_sheet.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_sheet_row.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../catalogue/catalogue_samples.dart';
import '../selection_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

const _labels = ProgrammeLabels(
  levels: [Level(id: 6, nameEn: 'Diploma', nameAr: 'دبلومه')],
  fields: [
    Field(
      id: 1,
      key: 'accounting',
      displayName: 'Accounting, banking & finance',
      departmentIds: [1],
    ),
  ],
);

Finder get _sheet => find.byType(SelectionSheet);

Finder _removeButton(int universityId) => find.descendant(
  of: find.byKey(ValueKey(universityId)),
  matching: find.byType(AppIconButton),
);

void main() {
  late SelectionHarness harness;
  late List<BuildContext> continued;

  setUp(() {
    harness = SelectionHarness();
    continued = [];
  });
  tearDown(() => harness.dispose());

  /// Explore with the bar, and the sheet opened from it.
  Future<void> openSheet(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool withContinue = true,
  }) async {
    await harness.pump(
      tester,
      (_) => Scaffold(
        body: const SizedBox.expand(),
        bottomNavigationBar: SelectionBar(
          onContinue: withContinue ? continued.add : null,
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
    await tester.tap(find.byType(SelectionBar));
    await tester.pumpAndSettle();
  }

  testWidgets('AP.6: the programme with its field and level and Change, '
      '"3 of 5", each university with its fee and a remove button, Add '
      'universities and Continue · 3 universities (FR-007)', (tester) async {
    harness = SelectionHarness(labels: _labels);
    harness.repository.start(sampleSelection());
    await openSheet(tester);

    expect(find.text(_en.applyYourApplication), findsOneWidget);
    expect(find.text(ltr('Diploma in Accounting')), findsWidgets);
    expect(
      find.text(
        _en.applyProgrammeMeta(ltr('Accounting, banking & finance'), 'Diploma'),
      ),
      findsOneWidget,
    );
    expect(find.text(_en.applyChange), findsOneWidget);
    expect(find.text(_en.applyUniversitiesHeading), findsOneWidget);
    expect(find.text(_en.applyCountOfFive(3)), findsOneWidget);
    expect(find.byType(SelectionSheetRow), findsNWidgets(3));
    for (final id in [1, 2, 3]) {
      expect(find.text(isolate('University $id')), findsOneWidget);
    }
    expect(
      find.text(_en.programmeFeePerYear(ltr('5800'))),
      findsNWidgets(3),
    );
    expect(find.textContaining(_en.applyAddUniversities), findsOneWidget);
    expect(find.text(_en.applyContinue(3)), findsOneWidget);
    expectMinTapTarget(tester, find.byType(AppIconButton));
    expectMinTapTarget(tester, find.byType(AppTextLink));
  });

  testWidgets('before the catalogue names load: the department as a field '
      "reads it and the programme's own level name", (tester) async {
    harness.repository.start(sampleSelection());
    await openSheet(tester);
    expect(
      find.text(
        _en.applyProgrammeMeta(
          ltr('Accounting, banking, finance'),
          ltr('Diploma'),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a record with no fee: no fee line, no empty label', (
    tester,
  ) async {
    harness.repository.start(sampleSelection(fee: null));
    await openSheet(tester);
    expect(find.textContaining(' / '), findsNothing);
  });

  testWidgets('ar: the level in Arabic, Western digits', (tester) async {
    harness = SelectionHarness(labels: _labels);
    harness.repository.start(sampleSelection());
    await openSheet(tester, locale: const Locale('ar'));
    expect(
      find.text(
        _ar.applyProgrammeMeta(
          ltr('Accounting, banking & finance'),
          isolate('دبلومه'),
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(_ar.applyCountOfFive(3)), findsOneWidget);
    expect(_ar.applyCountOfFive(3), contains('3'));
  });

  testWidgets('remove: the row goes, and the count updates on the sheet and '
      'the bar (US2 #2)', (tester) async {
    harness.repository.start(sampleSelection());
    await openSheet(tester);
    await tester.tap(_removeButton(2));
    await tester.pumpAndSettle();
    expect(find.byType(SelectionSheetRow), findsNWidgets(2));
    expect(find.text(_en.applyCountOfFive(2)), findsOneWidget);
    expect(find.text(_en.applyContinue(2)), findsOneWidget);
    expect(find.text(_en.applyBarCount(2)), findsOneWidget);
  });

  testWidgets('removing the last one clears the selection and closes the '
      'sheet; the bar goes (US2 #2)', (tester) async {
    harness.repository.start(sampleSelection(count: 1));
    await openSheet(tester);
    await tester.tap(_removeButton(1));
    await tester.pumpAndSettle();
    expect(_sheet, findsNothing);
    expect(harness.repository.current, isNull);
    expect(find.byType(SelectionBar), findsOneWidget);
    expect(find.text(_en.applyReview), findsNothing);
  });

  testWidgets('at 5: no Add universities', (tester) async {
    harness.repository.start(sampleSelection(count: 5));
    await openSheet(tester);
    expect(find.textContaining(_en.applyAddUniversities), findsNothing);
    expect(find.text(_en.applyContinue(5)), findsOneWidget);
  });

  testWidgets('Add universities closes the sheet and opens Pick '
      'universities (US2 #4)', (tester) async {
    harness.repository.start(sampleSelection());
    await openSheet(tester);
    await tester.tap(find.textContaining(_en.applyAddUniversities));
    await tester.pumpAndSettle();
    expect(_sheet, findsNothing);
    // Pushed over Explore: the stand-in for Pick universities shows.
    expect(find.text('Pick'), findsOneWidget);
  });

  testWidgets('Change closes the sheet and goes to Explore; the selection '
      'stays (US3 #4)', (tester) async {
    harness.repository.start(sampleSelection());
    await openSheet(tester);
    await tester.tap(find.text(_en.applyChange));
    await tester.pumpAndSettle();
    expect(_sheet, findsNothing);
    expect(
      harness.router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.explorePath,
    );
    expect(harness.repository.current, isNotNull);
  });

  testWidgets('Continue closes the sheet and calls onContinue with the '
      "opener's context", (tester) async {
    harness.repository.start(sampleSelection());
    await openSheet(tester);
    await tester.tap(find.text(_en.applyContinue(3)));
    await tester.pumpAndSettle();
    expect(_sheet, findsNothing);
    expect(continued, hasLength(1));
    expect(continued.single.mounted, isTrue);
  });

  testWidgets('with no onContinue, Continue only closes the sheet', (
    tester,
  ) async {
    harness.repository.start(sampleSelection());
    await openSheet(tester, withContinue: false);
    await tester.tap(find.text(_en.applyContinue(3)));
    await tester.pumpAndSettle();
    expect(_sheet, findsNothing);
    expect(harness.repository.current, isNotNull);
  });

  testWidgets('each remove button is announced with its university', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    harness.repository.start(sampleSelection());
    await openSheet(tester);
    expect(
      tester.getSemantics(_removeButton(2)),
      containsSemantics(
        label: _en.applyRemoveUniversity(isolate('University 2')),
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  group('PTS 1: 5 long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no overflow, the rows scroll and Continue stays on '
          'screen in ${locale.languageCode}', (tester) async {
        harness.repository.start(
          sampleSelection(
            count: 5,
            name: CatalogueSamples.longestUniversityName,
          ),
        );
        await openSheet(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectNoOverflow(tester);
        final l10n = locale.languageCode == 'ar' ? _ar : _en;
        final continueButton = find.text(l10n.applyContinue(5));
        const screen = ComponentLayout.smallSize;
        expect(
          tester.getRect(continueButton).bottom,
          lessThanOrEqualTo(screen.height),
        );
        expect(
          tester.getSize(find.byType(AppButton)).height,
          greaterThanOrEqualTo(AppSizes.minTapTarget),
        );
        // The last row is reached by scrolling, above Continue.
        await tester.dragUntilVisible(
          _removeButton(5),
          find.byType(SingleChildScrollView),
          const Offset(0, -80),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(_removeButton(5)).bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(AppButton)).top),
        );
        await tester.tap(_removeButton(5));
        await tester.pumpAndSettle();
        expect(find.text(l10n.applyCountOfFive(4)), findsOneWidget);
      });
    }
  });
}
