import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_confirm_sheet.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// AD.2: a sheet without a bubble, a destructive confirm and a text Cancel.
void main() {
  testWidgets('no icon leaves the bubble out; destructive shows the solid '
      'confirm and a text Cancel', (tester) async {
    await pumpComponent(
      tester,
      (_) => const AppConfirmSheet(
        title: 'Delete?',
        body: 'Gone for good.',
        confirmLabel: 'Yes, delete',
        cancelLabel: 'Cancel',
        destructive: true,
      ),
      gutter: false,
    );

    expect(find.byType(IconBubble), findsNothing);
    expect(find.text('Delete?'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Yes, delete'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Cancel'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('destructive: confirm returns true, Cancel false', (
    tester,
  ) async {
    bool? outcome;
    await pumpComponent(
      tester,
      (context) => TextButton(
        onPressed: () async => outcome = await showAppConfirmSheet(
          context,
          destructive: true,
          title: 'Delete?',
          body: 'Gone for good.',
          confirmLabel: 'Yes, delete',
          cancelLabel: 'Cancel',
        ),
        child: const Text('open'),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(outcome, isFalse);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Yes, delete'));
    await tester.pumpAndSettle();
    expect(outcome, isTrue);
  });

  testWidgets('the choice sheet takes no icon either', (tester) async {
    await pumpComponent(
      tester,
      (context) => TextButton(
        onPressed: () => showAppConfirmChoiceSheet(
          context,
          title: 'T',
          body: 'B',
          confirmLabel: 'Yes',
          cancelLabel: 'No',
          secondaryLabel: 'Later',
        ),
        child: const Text('open'),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(IconBubble), findsNothing);
  });
}
