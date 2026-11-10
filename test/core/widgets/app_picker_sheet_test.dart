import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/app_list_row.dart';
import 'package:apply_uni_app/core/widgets/app_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const _levels = [
  'Certificate',
  'Foundation',
  'Diploma',
  'Bachelor',
  'Masters',
  'Phd',
  'Doctor',
];

/// What the last opened sheet returned, and whether it has returned.
class _Result {
  bool returned = false;
  String? value;
}

/// Pumps a button that opens a level sheet with "All levels" and seven
/// levels, Diploma selected, and records what it returns in [result].
Future<void> _pumpOpener(
  WidgetTester tester,
  _Result result, {
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.designSize,
  double textScale = 1,
  List<String> levels = _levels,
}) async {
  await pumpComponent(
    tester,
    (context) => TextButton(
      onPressed: () async {
        result.returned = false;
        final answer = await showAppPickerSheet<String>(
          context,
          title: 'Level',
          items: [
            const AppPickerItem(label: 'All levels', value: 'all'),
            for (final level in levels)
              AppPickerItem(label: level, value: level),
          ],
          selected: 'Diploma',
          closeLabel: 'Close',
        );
        result
          ..value = answer
          ..returned = true;
      },
      child: const Text('open'),
    ),
    locale: locale,
    size: size,
    textScale: textScale,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

// AppListRow isolates its title for bidi text, so titles are found by
// containment, not exact match.
void main() {
  testWidgets('a tap on a row pops with its value at once', (tester) async {
    final result = _Result();
    await _pumpOpener(tester, result);
    await tester.tap(find.textContaining('Bachelor'));
    await tester.pumpAndSettle();
    expect(result.returned, isTrue);
    expect(result.value, 'Bachelor');
    expect(find.byType(AppPickerSheet<String>), findsNothing);
  });

  testWidgets('"All levels" returns its own value, never null', (tester) async {
    final result = _Result();
    await _pumpOpener(tester, result);
    await tester.tap(find.textContaining('All levels'));
    await tester.pumpAndSettle();
    expect(result.returned, isTrue);
    expect(result.value, 'all');
  });

  testWidgets('a tap outside pops null', (tester) async {
    final result = _Result();
    await _pumpOpener(tester, result);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(result.returned, isTrue);
    expect(result.value, isNull);
  });

  testWidgets('a swipe down pops null', (tester) async {
    final result = _Result();
    await _pumpOpener(tester, result);
    await tester.fling(find.text('Level'), const Offset(0, 600), 2000);
    await tester.pumpAndSettle();
    expect(result.returned, isTrue);
    expect(result.value, isNull);
  });

  testWidgets('only the selected row reads "selected"', (tester) async {
    final handle = tester.ensureSemantics();
    final result = _Result();
    await _pumpOpener(tester, result);
    final rows = find.byType(AppListRow);
    expect(rows, findsNWidgets(8));
    for (var i = 0; i < 8; i++) {
      final row = tester.widget<AppListRow>(rows.at(i));
      final data = tester.getSemantics(rows.at(i)).getSemanticsData();
      expect(
        data.flagsCollection.isSelected,
        row.title == 'Diploma',
        reason: row.title,
      );
    }
    expect(find.bySemanticsLabel('Level'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('8 rows scroll at 360 × 640 × 1.3 without overflow, EN and AR', (
    tester,
  ) async {
    for (final locale in ComponentLayout.locales) {
      final result = _Result();
      await _pumpOpener(
        tester,
        result,
        locale: locale,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      expectNoOverflow(tester, reason: locale.languageCode);
      final scroll = find.descendant(
        of: find.byType(AppPickerSheet<String>),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.textContaining('Doctor'),
        100,
        scrollable: scroll,
      );
      await tester.tap(find.textContaining('Doctor'));
      await tester.pumpAndSettle();
      expect(result.value, 'Doctor');
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('a tall sheet leaves a full tap target of the page above it, '
      'and a tap there pops null (T068)', (tester) async {
    for (final locale in ComponentLayout.locales) {
      final result = _Result();
      await _pumpOpener(
        tester,
        result,
        locale: locale,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
        // U.7's longest level list is 11 rows; twice the sample is more.
        levels: [..._levels, ..._levels.map((level) => '$level 2')],
      );
      final sheet = tester.getRect(find.byType(BottomSheet));
      // The rows are taller than the screen, so only the cap holds the
      // sheet down.
      final list = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(AppPickerSheet<String>),
          matching: find.byType(Scrollable),
        ),
      );
      expect(list.position.maxScrollExtent, greaterThan(0));
      expect(
        sheet.top,
        greaterThanOrEqualTo(AppSizes.minTapTarget - 0.5),
        reason: locale.languageCode,
      );
      await tester.tapAt(Offset(sheet.center.dx, sheet.top / 2));
      await tester.pumpAndSettle();
      expect(result.returned, isTrue);
      expect(result.value, isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('Arabic mirrors: the check sits at the start edge', (
    tester,
  ) async {
    final rowsEnd = <String, double>{};
    for (final locale in ComponentLayout.locales) {
      final result = _Result();
      await _pumpOpener(tester, result, locale: locale);
      final row = find.ancestor(
        of: find.textContaining('Diploma'),
        matching: find.byType(AppListRow),
      );
      final check = find.descendant(of: row, matching: find.byType(Icon));
      rowsEnd[locale.languageCode] = tester.getCenter(check).dx;
      await tester.pumpWidget(const SizedBox.shrink());
    }
    final middle = ComponentLayout.designSize.width / 2;
    expect(rowsEnd['en'], greaterThan(middle));
    expect(rowsEnd['ar'], lessThan(middle));
  });
}
