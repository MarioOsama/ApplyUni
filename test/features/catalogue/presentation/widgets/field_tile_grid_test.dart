import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_grid.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../catalogue_fields.dart';

void main() {
  final fields = capturedFields();
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  // The grid is taller than any screen: it scrolls on Explore, so it does
  // here.
  Widget grid(ValueChanged<int> onField, {int count = 2565}) =>
      SingleChildScrollView(
        child: FieldGrid(
          fields: fields,
          programmeCount: count,
          onField: onField,
        ),
      );

  testWidgets('40 tiles, two to a row, with no overflow at 1.3 in en and ar', (
    tester,
  ) async {
    await forEachLayout(tester, (_) => grid((_) {}), (layout) {
      expectNoOverflow(tester);
      expect(find.byType(AppFieldTile, skipOffstage: false), findsNWidgets(40));
      // A row's two tiles share the taller one's height.
      final a = tester.getRect(find.byType(AppFieldTile).at(0));
      final b = tester.getRect(find.byType(AppFieldTile).at(1));
      expect(a.top, b.top);
      expect(a.height, b.height);
      // Catalogue order from the start edge.
      final rtl = layout.locale.languageCode == 'ar';
      expect(rtl ? a.left > b.left : a.left < b.left, isTrue);
    }, gutter: false);
  });

  testWidgets('the names as the catalogue spells them, in both languages, '
      'with their icons', (tester) async {
    for (final locale in ComponentLayout.locales) {
      await pumpComponent(
        tester,
        (_) => grid((_) {}),
        locale: locale,
        gutter: false,
      );
      final first = tester.widget<AppFieldTile>(
        find.byType(AppFieldTile).first,
      );
      expect(first.label, isolate('Accounting, banking, finance'));
      expect(first.icon, AppIcons.landmark);
    }
  });

  testWidgets('the heading and the programme count, Western digits', (
    tester,
  ) async {
    await pumpComponent(tester, (_) => grid((_) {}), gutter: false);
    expect(find.text(en.exploreBrowseByField), findsOneWidget);
    expect(find.text(en.programmeCount(2565, '2,565')), findsOneWidget);
    expect(
      tester.getSemantics(find.text(en.exploreBrowseByField)),
      matchesSemantics(label: en.exploreBrowseByField, isHeader: true),
    );

    await pumpComponent(
      tester,
      (_) => grid((_) {}, count: 1),
      locale: const Locale('ar'),
      gutter: false,
    );
    expect(find.text(ar.programmeCount(1, '1')), findsOneWidget);
  });

  testWidgets('a tap carries the field id', (tester) async {
    final tapped = <int>[];
    await pumpComponent(tester, (_) => grid(tapped.add), gutter: false);
    await tester.tap(find.byType(AppFieldTile).at(1));
    expect(tapped, [fields[1].id]);
    expectMinTapTarget(tester, find.byType(AppFieldTile).first);
  });
}
