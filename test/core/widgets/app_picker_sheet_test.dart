import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/widgets/app_list_row.dart';
import 'package:apply_uni_app/core/widgets/app_picker_sheet.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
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

  group('spec 007 (D.2, D.3): icon and enabled', () {
    // The upload sheets' shape: three choices with icons, the last one
    // disabled with its reason as the sub-label.
    List<AppPickerItem<String>> uploadItems({
      String reason = 'Uploading…',
      bool disabledLast = true,
    }) => [
      const AppPickerItem(
        label: 'Take a photo',
        subLabel: 'Lay the photo page flat in good light.',
        value: 'camera',
        icon: AppIcons.upload,
      ),
      const AppPickerItem(
        label: 'Choose from photos',
        value: 'photos',
        icon: AppIcons.fileImage,
      ),
      AppPickerItem(
        label: 'Choose a file',
        subLabel: reason,
        value: 'file',
        icon: AppIcons.folder,
        enabled: !disabledLast,
      ),
    ];

    /// Opens a sheet of [items] and records what it returns.
    Future<_Result> open(
      WidgetTester tester,
      List<AppPickerItem<String>> items, {
      String? selected,
      Locale locale = const Locale('en'),
      Size size = ComponentLayout.designSize,
      double textScale = 1,
    }) async {
      final result = _Result();
      await pumpComponent(
        tester,
        (context) => TextButton(
          onPressed: () async {
            final answer = await showAppPickerSheet<String>(
              context,
              title: 'What are you uploading?',
              items: items,
              selected: selected,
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
      return result;
    }

    // Other widgets use an Opacity of 1; the dimming is the disabled one.
    final dimming = find.byWidgetPredicate(
      (widget) =>
          widget is Opacity && widget.opacity == AppStateTokens.disabledOpacity,
    );

    // The node a disabled row announces itself with.
    Finder disabledNode(String label) => find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.enabled == false &&
          (widget.properties.label ?? '').startsWith(label),
    );

    Finder rowOf(String label) => find.ancestor(
      of: find.textContaining(label),
      matching: find.byType(AppListRow),
    );

    testWidgets('an icon draws a Blush rounded tile and a chevron; a tap '
        'returns the value', (tester) async {
      final result = await open(tester, uploadItems(disabledLast: false));
      final tile = tester.widget<IconBubble>(
        find.descendant(
          of: rowOf('Take a photo'),
          matching: find.byType(IconBubble),
        ),
      );
      expect(tile.icon, AppIcons.upload);
      expect(tile.size, AppSizes.iconBubble);
      expect(tile.background, AppColors.blush);
      expect(tile.iconColor, AppColors.raspberryDeep);
      expect(tile.borderRadius, AppRadii.bubbleBorder);
      expect(
        tester.widget<AppListRow>(rowOf('Take a photo')).trailing,
        isA<AppRowChevronTrailing>(),
      );
      await tester.tap(find.textContaining('Take a photo'));
      await tester.pumpAndSettle();
      expect(result.value, 'camera');
    });

    testWidgets('a selected row with an icon ends in the check, not the '
        'chevron', (tester) async {
      await open(tester, uploadItems(disabledLast: false), selected: 'photos');
      expect(
        tester.widget<AppListRow>(rowOf('Choose from photos')).trailing,
        isA<AppRowCheckTrailing>(),
      );
    });

    testWidgets('a disabled row does not pop, and the others still do', (
      tester,
    ) async {
      final result = await open(tester, uploadItems());
      await tester.tap(find.textContaining('Choose a file'));
      await tester.pumpAndSettle();
      expect(result.returned, isFalse);
      expect(find.byType(AppPickerSheet<String>), findsOneWidget);
      await tester.tap(find.textContaining('Choose from photos'));
      await tester.pumpAndSettle();
      expect(result.value, 'photos');
    });

    testWidgets('a disabled row is dimmed, shows its reason and is '
        'announced as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, uploadItems());
      expect(find.text('Uploading…'), findsOneWidget);
      expect(
        find.ancestor(of: rowOf('Choose a file'), matching: dimming),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(disabledNode('Choose a file')),
        containsSemantics(
          label: 'Choose a file\nUploading…',
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      // An enabled neighbour is not dimmed and is not announced disabled.
      expect(
        find.ancestor(of: rowOf('Choose from photos'), matching: dimming),
        findsNothing,
      );
      expect(
        tester.getSemantics(find.textContaining('Choose from photos')),
        containsSemantics(hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('a disabled row without a reason still reads as disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, [
        const AppPickerItem(label: 'Passport', value: 'p', enabled: false),
      ]);
      expect(
        tester.getSemantics(disabledNode('Passport')),
        containsSemantics(
          label: 'Passport',
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('items without an icon look as before: no tile, no chevron, '
        'nothing dimmed', (tester) async {
      await open(tester, [
        const AppPickerItem(label: 'English', value: 'en'),
        const AppPickerItem(label: 'Arabic', value: 'ar', subLabel: 'RTL'),
      ], selected: 'en');
      expect(find.byType(IconBubble), findsOneWidget, reason: 'the check');
      expect(dimming, findsNothing);
      for (final row in tester.widgetList<AppListRow>(
        find.byType(AppListRow),
      )) {
        expect(row.leading, same(AppRowLeading.none));
      }
      final arabic = tester.widget<AppListRow>(rowOf('Arabic'));
      expect(arabic.trailing, same(AppRowTrailing.none));
      expect(arabic.onTap, isNotNull);
    });

    testWidgets('long labels, an icon and a disabled row: no overflow at '
        '360 × 640 × 1.3, EN and AR, and every row is a 48 target', (
      tester,
    ) async {
      for (final locale in ComponentLayout.locales) {
        await open(
          tester,
          uploadItems(
            reason:
                'Uploading… wait for the first file to finish before adding '
                'another one to the same list',
          ),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectNoOverflow(tester, reason: locale.languageCode);
        for (final label in ['Take a photo', 'Choose a file']) {
          expect(
            tester.getSize(rowOf(label)).height,
            greaterThanOrEqualTo(AppSizes.minTapTarget),
            reason: '${locale.languageCode} $label',
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('Arabic mirrors: the tile at the start, the chevron at the '
        'end', (tester) async {
      final tileX = <String, double>{};
      final chevronX = <String, double>{};
      for (final locale in ComponentLayout.locales) {
        await open(tester, uploadItems(disabledLast: false), locale: locale);
        final row = rowOf('Take a photo');
        tileX[locale.languageCode] = tester
            .getCenter(
              find.descendant(of: row, matching: find.byType(IconBubble)),
            )
            .dx;
        chevronX[locale.languageCode] = tester
            .getCenter(
              find.descendant(
                of: row,
                matching: find.byIcon(AppIcons.chevronRight),
              ),
            )
            .dx;
        await tester.pumpWidget(const SizedBox.shrink());
      }
      final middle = ComponentLayout.designSize.width / 2;
      expect(tileX['en'], lessThan(middle));
      expect(chevronX['en'], greaterThan(middle));
      expect(tileX['ar'], greaterThan(middle));
      expect(chevronX['ar'], lessThan(middle));
    });
  });
}
