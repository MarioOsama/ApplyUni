import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const _rowKey = Key('row');

String _title(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar'
    ? 'جامعة آسيا والمحيط الهادئ للتكنولوجيا والابتكار في كوالالمبور'
    : 'Asia Pacific University of Technology & Innovation, Kuala Lumpur';

Widget _card(
  BuildContext context, {
  bool checked = true,
  ValueChanged<bool>? onChanged,
  String? tag = 'Your pick',
}) => AppListCard(
  rows: [
    AppCheckboxRow(
      key: _rowKey,
      checked: checked,
      onChanged: onChanged,
      title: _title(context),
      subtitle: 'Malaysia · 5800 / year',
      leading: const AppRowLeading.logo(null),
      tag: tag,
    ),
    AppCheckboxRow(
      checked: false,
      onChanged: (_) {},
      title: 'MAHSA University',
      subtitle: 'Malaysia · 1900 / year',
    ),
    const AppListRow(
      title: 'An AppListRow in the same card',
      leading: AppRowLeading.none,
      trailing: AppRowTrailing.none,
    ),
  ],
);

void main() {
  testWidgets('a tap toggles: onChanged gets the opposite of checked', (
    tester,
  ) async {
    final values = <bool>[];
    await pumpComponent(
      tester,
      (context) => _card(context, onChanged: values.add),
    );
    await tester.tap(find.byKey(_rowKey));
    expect(values, [false]);

    await pumpComponent(
      tester,
      (context) => _card(context, checked: false, onChanged: values.add),
    );
    // A tap on the subtitle toggles too: the whole row is the target.
    await tester.tap(find.text('Malaysia · 5800 / year'));
    expect(values, [false, true]);
  });

  testWidgets('ticked: a Navy box with a white check; not ticked: a Control '
      'outline', (tester) async {
    await pumpComponent(tester, (context) => _card(context, onChanged: (_) {}));
    final check = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(_rowKey),
        matching: find.byIcon(AppIcons.check),
      ),
    );
    expect(check.color, AppColors.white);
    // The second row draws an empty outlined box.
    final boxes = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .where(
          (d) => d.border == Border.all(color: AppColors.control, width: 2),
        );
    expect(boxes, isNotEmpty);
  });

  testWidgets('disabled (no onChanged): dimmed, the empty box filled grey, '
      'taps do nothing', (tester) async {
    await pumpComponent(
      tester,
      (context) => _card(context, checked: false),
    );
    final opacity = tester.widget<Opacity>(
      find
          .ancestor(
            of: find.text('Malaysia · 5800 / year'),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(opacity.opacity, AppStateTokens.disabledOpacity);
    final filled = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byKey(_rowKey),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.color == AppColors.skeletonSoft);
    expect(filled, hasLength(1));
    await tester.tap(find.byKey(_rowKey), warnIfMissed: false);
  });

  testWidgets('semantics: one checkbox node with the title, subtitle and '
      'tag; disabled is announced', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(tester, (context) => _card(context, onChanged: (_) {}));
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('Asia Pacific University')),
    );
    expect(node.label, contains('Asia Pacific University'));
    expect(node.label, contains('Malaysia · 5800 / year'));
    expect(node.label, contains('Your pick'));
    expect(
      node,
      containsSemantics(
        hasCheckedState: true,
        isChecked: true,
        hasEnabledState: true,
        isEnabled: true,
        isButton: false,
        hasTapAction: true,
      ),
    );

    await pumpComponent(tester, (context) => _card(context, checked: false));
    final disabled = tester.getSemantics(
      find.bySemanticsLabel(RegExp('Asia Pacific University')),
    );
    expect(
      disabled,
      containsSemantics(
        isChecked: false,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('the hit area is at least 48 tall', (tester) async {
    await pumpComponent(
      tester,
      (context) => AppListCard(
        rows: [
          AppCheckboxRow(
            key: _rowKey,
            checked: false,
            onChanged: (_) {},
            title: 'A',
          ),
        ],
      ),
    );
    expect(
      tester.getSize(find.byKey(_rowKey)).height,
      greaterThanOrEqualTo(AppSizes.minTapTarget),
    );
  });

  testWidgets('RTL: the box sits at the start edge, the tag at the end', (
    tester,
  ) async {
    for (final (locale, startIsLeft) in [
      (const Locale('en'), true),
      (const Locale('ar'), false),
    ]) {
      await pumpComponent(
        tester,
        (context) => _card(context, onChanged: (_) {}),
        locale: locale,
      );
      final box = tester.getRect(
        find.descendant(
          of: find.byKey(_rowKey),
          matching: find.byIcon(AppIcons.check),
        ),
      );
      final tag = tester.getRect(find.text('Your pick'));
      expect(
        startIsLeft ? box.left < tag.left : box.left > tag.left,
        isTrue,
        reason: locale.languageCode,
      );
    }
  });

  testWidgets('long names fit every layout, in a card with an AppListRow', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => _card(context, onChanged: (_) {}),
      (layout) async {
        expectNoOverflow(tester);
        expect(find.text('Your pick'), findsOneWidget);
      },
    );
  });
}
