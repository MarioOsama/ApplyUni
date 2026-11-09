// Tests for the `bottom` slot of AppAppBar.root and AppAppBar.back (spec
// 005: U.1 and U.4 put the search field inside the white header).
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/app_app_bar.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bar_frame.dart';
import 'package:apply_uni_app/core/widgets/src/nav_title_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import 'app_app_bar_helpers.dart';

const _slotKey = Key('bottom-slot');

// A stand-in for the search field: the frames' 52-tall box.
const Widget _slot = SizedBox(key: _slotKey, height: 52);

Widget _root({Widget? bottom}) => AppAppBar.root(
  key: appBarKey,
  title: 'Find your programme',
  subtitle: 'Pick a field, then a level.',
  languageLabel: 'EN · ع',
  hasUnread: false,
  bottom: bottom,
);

Widget _back({Widget? bottom, bool fullWidth = false}) => AppAppBar.back(
  key: appBarKey,
  title: 'Universities',
  trailing: '28',
  onBack: () {},
  bottom: bottom,
  bottomFullWidth: fullWidth,
);

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

Rect _frame(WidgetTester tester) =>
    _rect(tester, inBar(find.byType(NavBarFrame)));

void main() {
  testWidgets('root: the slot sits 16 under the title, above the hairline', (
    tester,
  ) async {
    await forEachLayout(tester, (_) => _root(bottom: _slot), (layout) {
      expectNoOverflow(tester);
      final title = _rect(tester, inBar(find.byType(NavTitleBlock)));
      final slot = _rect(tester, find.byKey(_slotKey));
      final frame = _frame(tester);
      expect(slot.top - title.bottom, moreOrLessEquals(AppSpacing.s16));
      // Inside the header: its 20 bottom padding, then the hairline.
      expect(
        frame.bottom - slot.bottom,
        moreOrLessEquals(AppSpacing.s20 + AppStrokes.hairline),
      );
      // The header's content width: the 20 screen margin on both sides.
      expect(slot.left, moreOrLessEquals(AppSpacing.screenMargin));
      expect(
        frame.right - slot.right,
        moreOrLessEquals(AppSpacing.screenMargin),
      );
    }, gutter: false);
  });

  testWidgets('back: the slot sits 12 under the row, inset to the margin', (
    tester,
  ) async {
    await forEachLayout(tester, (_) => _back(bottom: _slot), (layout) {
      expectNoOverflow(tester);
      final title = _rect(tester, inBar(find.text('Universities')));
      final slot = _rect(tester, find.byKey(_slotKey));
      final frame = _frame(tester);
      expect(slot.top, greaterThan(title.bottom));
      expect(
        frame.bottom - slot.bottom,
        moreOrLessEquals(AppSpacing.s14 + AppStrokes.hairline),
      );
      // The bar's 16 plus the field's own 4 (U.4's `margin: 0 4px`).
      expect(slot.left, moreOrLessEquals(AppSpacing.s16 + AppSpacing.s4));
      expect(
        frame.right - slot.right,
        moreOrLessEquals(AppSpacing.s16 + AppSpacing.s4),
      );
    }, gutter: false);
  });

  testWidgets('back: the gap under the row is 12', (tester) async {
    await pumpComponent(tester, (_) => _back(bottom: _slot), gutter: false);
    final withSlot = _frame(tester).height;
    await pumpComponent(tester, (_) => _back(), gutter: false);
    final without = _frame(tester).height;
    expect(withSlot - without, moreOrLessEquals(AppSpacing.s12 + 52));
  });

  testWidgets('root: the slot adds exactly its height and the 16 gap', (
    tester,
  ) async {
    await pumpComponent(tester, (_) => _root(bottom: _slot), gutter: false);
    final withSlot = _frame(tester).height;
    await pumpComponent(tester, (_) => _root(), gutter: false);
    final without = _frame(tester).height;
    expect(withSlot - without, moreOrLessEquals(AppSpacing.s16 + 52));
  });

  testWidgets('back, full width: the slot spans edge to edge, 12 under the '
      'row, which keeps its place', (tester) async {
    await forEachLayout(tester, (_) => _back(bottom: _slot, fullWidth: true), (
      layout,
    ) {
      expectNoOverflow(tester);
      final slot = _rect(tester, find.byKey(_slotKey));
      final frame = _frame(tester);
      expect(slot.left, moreOrLessEquals(frame.left));
      expect(slot.right, moreOrLessEquals(frame.right));
      expect(
        frame.bottom - slot.bottom,
        moreOrLessEquals(AppSpacing.s14 + AppStrokes.hairline),
      );
    }, gutter: false);

    // The row is where it is without the option.
    await pumpComponent(
      tester,
      (_) => _back(bottom: _slot, fullWidth: true),
      gutter: false,
    );
    final full = _rect(tester, inBar(find.text('Universities')));
    final fullHeight = _frame(tester).height;
    await pumpComponent(tester, (_) => _back(bottom: _slot), gutter: false);
    expect(_rect(tester, inBar(find.text('Universities'))), full);
    expect(_frame(tester).height, moreOrLessEquals(fullHeight));
  });

  testWidgets('full width changes nothing without a slot', (tester) async {
    await pumpComponent(tester, (_) => _back(fullWidth: true), gutter: false);
    final full = _frame(tester);
    await pumpComponent(tester, (_) => _back(), gutter: false);
    expect(_frame(tester), full);
  });

  testWidgets('the other variants take no slot', (tester) async {
    expect(
      const AppAppBar.large(title: 'Saved').bottom,
      isNull,
    );
    expect(const AppAppBar.modal(title: 'Apply').bottom, isNull);
    expect(const AppAppBar.hero().bottom, isNull);
    expect(const AppAppBar.large(title: 'Saved').bottomFullWidth, isFalse);
  });
}
