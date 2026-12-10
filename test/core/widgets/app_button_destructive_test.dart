import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// The destructive fill and the busy label (spec 009, AD.1 to AD.7).
void main() {
  Finder fill() => find.descendant(
    of: find.byType(AppButton),
    matching: find.byType(DecoratedBox),
  );

  testWidgets('destructive is a solid Raspberry Deep pill with a white '
      'label, at the primary height', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      (_) => AppButton.destructive(label: 'Delete', onPressed: () => taps++),
    );

    final decoration = tester
        .widgetList<DecoratedBox>(fill())
        .map((box) => box.decoration)
        .whereType<ShapeDecoration>()
        .firstWhere((d) => d.color == AppColors.raspberryDeep);
    expect(decoration.gradient, isNull);
    final label = tester.widget<Text>(find.text('Delete'));
    expect(label.style?.color, AppColors.white);
    expect(
      tester.getSize(find.byType(AppButton)).height,
      greaterThanOrEqualTo(AppSizes.buttonHeight),
    );

    await tester.tap(find.byType(AppButton));
    expect(taps, 1);
  });

  testWidgets('disabled, a destructive button takes no tap', (tester) async {
    await pumpComponent(
      tester,
      (_) => const AppButton.destructive(label: 'Delete'),
    );

    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    // No callback to call; the widget builds and stays a button.
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('loading with a busy label shows the spinner and the label, '
      'and takes no tap; the screen reader hears the label', (tester) async {
    var taps = 0;
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => AppButton.destructive(
        label: 'Delete',
        busyLabel: 'Deleting…',
        isLoading: true,
        onPressed: () => taps++,
      ),
      animated: true,
    );

    expect(find.text('Deleting…'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    expect(taps, 0);
    expect(find.bySemanticsLabel('Deleting…'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('every variant takes a busy label', (tester) async {
    const label = 'Busy';
    final buttons = <Widget>[
      const AppButton.primary(label: 'x', isLoading: true, busyLabel: label),
      const AppButton.navy(label: 'x', isLoading: true, busyLabel: label),
      const AppButton.outline(label: 'x', isLoading: true, busyLabel: label),
      const AppButton.text(label: 'x', isLoading: true, busyLabel: label),
    ];
    await pumpComponent(
      tester,
      (_) => Column(children: buttons),
      animated: true,
    );

    expect(find.text(label), findsNWidgets(4));
  });
}
