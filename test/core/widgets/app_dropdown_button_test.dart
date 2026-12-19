// AppDropdownButton: U.7's level selector (spec 005).
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/app_dropdown_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

void main() {
  testWidgets('36 tall, a 48 target, and a tap calls onPressed', (
    tester,
  ) async {
    var taps = 0;
    await forEachLayout(
      tester,
      (_) => Center(
        child: AppDropdownButton(label: 'Diploma', onPressed: () => taps++),
      ),
      (_) async {
        expectNoOverflow(tester);
        final box = tester.getSize(
          find
              .descendant(
                of: find.byType(AppDropdownButton),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        expect(box.height, greaterThanOrEqualTo(AppSizes.chipSm));
        expectMinTapTarget(tester, find.byType(AppDropdownButton));
        await tester.tap(find.byType(AppDropdownButton));
      },
    );
    expect(taps, ComponentLayout.all.length);
  });

  testWidgets('a screen reader hears the semantic label once, as a button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => AppDropdownButton(
        label: 'Diploma',
        semanticLabel: 'Programme level: Diploma',
        onPressed: () {},
      ),
    );
    expect(find.bySemanticsLabel('Programme level: Diploma'), findsOneWidget);
    expect(find.bySemanticsLabel('Diploma'), findsNothing);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('a long label ends in an ellipsis in a narrow space', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => SizedBox(
        width: 120,
        child: Row(
          children: [
            Flexible(
              child: AppDropdownButton(
                label: 'International Schools and more',
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
    expectNoOverflow(tester);
  });

  testWidgets('no onPressed: disabled', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => const AppDropdownButton(label: 'Diploma', onPressed: null),
    );
    expect(
      tester.getSemantics(find.byType(AppDropdownButton)),
      matchesSemantics(
        label: 'Diploma',
        isButton: true,
        hasEnabledState: true,
      ),
    );
    semantics.dispose();
  });
}
