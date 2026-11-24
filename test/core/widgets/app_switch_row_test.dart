import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

String _label(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar'
    ? 'إظهار الاختلافات فقط بين البرامج المختارة في هذه المقارنة'
    : 'Only show differences between the programmes in this comparison';

void main() {
  testWidgets('a tap on the label or the switch toggles it', (tester) async {
    final values = <bool>[];
    await pumpComponent(
      tester,
      (context) => AppSwitchRow(
        label: 'Only show differences',
        value: false,
        onChanged: values.add,
      ),
    );
    await tester.tap(find.text('Only show differences'));
    await tester.tap(find.byType(Switch));
    expect(values, [true, true]);
  });

  testWidgets('screen readers read one switch with its label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (context) => AppSwitchRow(
        label: 'Only show differences',
        value: true,
        onChanged: (_) {},
      ),
    );
    final node = tester.getSemantics(
      find.bySemanticsLabel('Only show differences'),
    );
    expect(
      node,
      containsSemantics(
        label: 'Only show differences',
        hasToggledState: true,
        isToggled: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('RTL: the switch sits at the end edge', (tester) async {
    for (final (locale, endIsRight) in [
      (const Locale('en'), true),
      (const Locale('ar'), false),
    ]) {
      await pumpComponent(
        tester,
        (context) => AppSwitchRow(label: 'A', value: false, onChanged: (_) {}),
        locale: locale,
      );
      final row = tester.getRect(find.byType(AppSwitchRow));
      final toggle = tester.getRect(find.byType(Switch));
      expect(
        endIsRight ? toggle.right > row.center.dx : toggle.left < row.center.dx,
        isTrue,
        reason: locale.languageCode,
      );
    }
  });

  testWidgets('a long label wraps in every layout; the row is at least 48 '
      'tall', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppSwitchRow(
        label: _label(context),
        value: false,
        onChanged: (_) {},
      ),
      (layout) async {
        expectNoOverflow(tester);
        expect(
          tester.getSize(find.byType(AppSwitchRow)).height,
          greaterThanOrEqualTo(48),
        );
      },
    );
  });
}
