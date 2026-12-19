import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/level_chip_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

// The seven visible levels of the captured `/degrees`, in study order.
const _levels = [
  Level(id: 1, nameEn: 'Certificate', nameAr: 'شهادة'),
  Level(id: 2, nameEn: 'Foundation', nameAr: 'تأسيسي'),
  Level(id: 6, nameEn: 'Diploma', nameAr: 'دبلومه'),
  Level(id: 5, nameEn: 'Bachelor', nameAr: 'بكالوريوس'),
  Level(id: 7, nameEn: 'Masters', nameAr: 'ماجستير'),
  Level(id: 8, nameEn: 'Phd', nameAr: 'دكتوراه'),
  Level(id: 10, nameEn: 'Doctor'),
];

void main() {
  Future<List<int?>> pumpRow(
    WidgetTester tester, {
    int? selected,
    Locale locale = const Locale('en'),
    bool inHeader = false,
  }) async {
    final changes = <int?>[];
    await pumpComponent(
      tester,
      (_) => LevelChipRow(
        levels: _levels,
        selectedId: selected,
        onChanged: changes.add,
        inHeader: inHeader,
      ),
      locale: locale,
      gutter: false,
    );
    return changes;
  }

  AppChip chip(WidgetTester tester, int id) =>
      tester.widget<AppChip>(find.byKey(ValueKey('level-$id')));

  testWidgets('one chip per level, in study order, English names', (
    tester,
  ) async {
    await pumpRow(tester);
    final labels = tester
        .widgetList<AppChip>(find.byType(AppChip))
        .map((c) => c.label)
        .toList();
    expect(labels, [
      'Certificate',
      'Foundation',
      'Diploma',
      'Bachelor',
      'Masters',
      'Phd',
      'Doctor',
    ]);
    expect(
      tester.widgetList<AppChip>(find.byType(AppChip)).where((c) => c.selected),
      isEmpty,
    );
  });

  testWidgets('Arabic names, the English one when there is none, from the '
      'start edge', (tester) async {
    await pumpRow(tester, locale: const Locale('ar'));
    expect(chip(tester, 1).label, 'شهادة');
    expect(chip(tester, 10).label, 'Doctor');
    // RTL: the first level sits at the right, the next one to its left.
    final first = tester.getRect(find.byKey(const ValueKey('level-1')));
    final second = tester.getRect(find.byKey(const ValueKey('level-2')));
    expect(first.left, greaterThan(second.left));
  });

  testWidgets('tapping a chip chooses it; the chosen one shows selected', (
    tester,
  ) async {
    final changes = await pumpRow(tester, selected: 6);
    expect(chip(tester, 6).selected, isTrue);
    expect(chip(tester, 5).selected, isFalse);
    expect(
      tester.getSemantics(find.byKey(const ValueKey('level-6'))),
      matchesSemantics(
        label: 'Diploma',
        isSelected: true,
        hasSelectedState: true,
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('level-5')));
    expect(changes, [5]);
  });

  testWidgets('tapping the chosen chip clears it', (tester) async {
    final changes = await pumpRow(tester, selected: 6);
    await tester.tap(find.byKey(const ValueKey('level-6')));
    expect(changes, [null]);
  });

  testWidgets("U.2's header chips are the small ones, still 48 to tap", (
    tester,
  ) async {
    await pumpRow(tester, inHeader: true);
    final box = tester.getSize(
      find
          .descendant(
            of: find.byKey(const ValueKey('level-1')),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(box.height, AppSizes.chipSm);
    expectMinTapTarget(tester, find.byKey(const ValueKey('level-1')));
  });
}
