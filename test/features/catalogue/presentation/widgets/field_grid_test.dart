import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_grid.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../catalogue_fields.dart';

/// Explore's "Browse by field": the first 6 fields and "See all {n}"
/// (spec 005 FR-011, FR-041; Maro, 2026-11-09).
void main() {
  final fields = capturedFields();
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  Widget section(
    List<Field> fields, {
    ValueChanged<int>? onField,
    VoidCallback? onSeeAll,
  }) => SingleChildScrollView(
    child: FieldGrid(
      fields: fields,
      onField: onField ?? (_) {},
      onSeeAll: onSeeAll ?? () {},
    ),
  );

  testWidgets('the first 6 fields in catalogue order, with no overflow at '
      '1.3 in en and ar', (tester) async {
    expect(fields, hasLength(40));
    await forEachLayout(tester, (_) => section(fields), (_) {
      expectNoOverflow(tester);
      final tiles = tester
          .widgetList<AppFieldTile>(
            find.byType(AppFieldTile, skipOffstage: false),
          )
          .toList();
      expect(tiles.map((tile) => tile.key), [
        for (final field in fields.take(FieldGrid.maxTiles))
          ValueKey('field-${field.id}'),
      ]);
    }, gutter: false);
  });

  testWidgets('"See all 40" ends the heading, announced as fields, and opens '
      'every field', (tester) async {
    final semantics = tester.ensureSemantics();
    var opened = 0;
    await pumpComponent(
      tester,
      (_) => section(fields, onSeeAll: () => opened++),
      gutter: false,
    );
    final link = find.byType(AppTextLink);
    expect(tester.widget<AppTextLink>(link).label, en.exploreSeeAll(40));
    expect(
      tester.getSemantics(link).label,
      contains(en.exploreSeeAllFieldsLabel(40)),
    );
    // On the heading's line, at its end.
    final heading = tester.getRect(find.text(en.exploreBrowseByField));
    final linkRect = tester.getRect(link);
    expect(linkRect.left, greaterThan(heading.right));
    expect(linkRect.overlaps(heading.inflate(24)), isTrue);
    expect(
      tester.getSemantics(find.text(en.exploreBrowseByField)),
      matchesSemantics(label: en.exploreBrowseByField, isHeader: true),
    );
    expectMinTapTarget(tester, link);

    await tester.tap(link);
    expect(opened, 1);
    semantics.dispose();
  });

  testWidgets('no programme count on Explore any more (FR-012 moved to U.17)', (
    tester,
  ) async {
    await pumpComponent(tester, (_) => section(fields), gutter: false);
    expect(find.textContaining('programmes'), findsNothing);
  });

  testWidgets('Arabic: the link keeps Western digits', (tester) async {
    await pumpComponent(
      tester,
      (_) => section(fields),
      locale: const Locale('ar'),
      gutter: false,
    );
    expect(find.text(ar.exploreSeeAll(40)), findsOneWidget);
    expect(ar.exploreSeeAll(40), contains('40'));
  });

  for (final count in [6, 3]) {
    testWidgets('$count fields: every one shows and no link', (tester) async {
      await pumpComponent(
        tester,
        (_) => section(fields.take(count).toList()),
        gutter: false,
      );
      expect(find.byType(AppFieldTile), findsNWidgets(count));
      expect(find.byType(AppTextLink), findsNothing);
    });
  }

  testWidgets('7 fields: 6 tiles and "See all 7"', (tester) async {
    await pumpComponent(
      tester,
      (_) => section(fields.take(7).toList()),
      gutter: false,
    );
    expect(find.byType(AppFieldTile), findsNWidgets(6));
    expect(find.text(en.exploreSeeAll(7)), findsOneWidget);
  });

  testWidgets('a tile carries its field id', (tester) async {
    final tapped = <int>[];
    await pumpComponent(
      tester,
      (_) => section(fields, onField: tapped.add),
      gutter: false,
    );
    await tester.tap(find.byType(AppFieldTile).at(5));
    expect(tapped, [fields[5].id]);
  });
}
