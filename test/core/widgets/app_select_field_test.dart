import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_select_field.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const String _longName =
    'South Georgia & South Sandwich Islands of the Atlantic';

AppSelectField _field({
  String? value = 'Egypt',
  String? errorText,
  VoidCallback? onTap,
  FocusNode? focusNode,
}) => AppSelectField(
  label: 'Country',
  value: value,
  errorText: errorText,
  focusNode: focusNode,
  onTap: onTap ?? () {},
);

void main() {
  testWidgets('shows the label, the value and a chevron', (tester) async {
    await pumpComponent(tester, (_) => _field());
    expect(find.text('Country'), findsOneWidget);
    expect(find.text('Egypt'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Icon && w.icon == AppIcons.chevronRight,
      ),
      findsOneWidget,
    );
  });

  testWidgets('an empty value leaves the box empty, with no message', (
    tester,
  ) async {
    await pumpComponent(tester, (_) => _field(value: null));
    expect(find.text('Country'), findsOneWidget);
    expect(find.text('Egypt'), findsNothing);
    expect(find.byIcon(AppIcons.circleAlert), findsNothing);
  });

  testWidgets('the chevron points to the end edge in both languages', (
    tester,
  ) async {
    await pumpComponent(tester, (_) => _field());
    final icon = find.byWidgetPredicate(
      (w) => w is Icon && w.icon == AppIcons.chevronRight,
    );
    final box = find.byType(InteractiveSurface);
    expect(
      tester.getRect(box).right - tester.getRect(icon).right,
      lessThan(tester.getRect(box).width / 2),
    );
    await pumpComponent(tester, (_) => _field(), locale: const Locale('ar'));
    expect(
      tester.getRect(icon).left - tester.getRect(box).left,
      lessThan(tester.getRect(box).width / 2),
    );
    expect(tester.widget<Icon>(icon).icon!.matchTextDirection, isTrue);
  });

  testWidgets('a tap anywhere on the box calls onTap', (tester) async {
    var taps = 0;
    await pumpComponent(tester, (_) => _field(onTap: () => taps++));
    await tester.tap(find.byType(InteractiveSurface));
    expect(taps, 1);
  });

  testWidgets('an error shows its message and the alert icon', (tester) async {
    await pumpComponent(
      tester,
      (_) => _field(value: null, errorText: 'Choose your country'),
    );
    expect(find.text('Choose your country'), findsOneWidget);
    expect(find.byIcon(AppIcons.circleAlert), findsOneWidget);
  });

  testWidgets('the label and value are read as one button; the error is '
      'announced', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => _field(errorText: 'Choose your country'),
    );
    final data = tester
        .getSemantics(find.byType(InteractiveSurface))
        .getSemanticsData();
    expect(data.label, contains('Country'));
    expect(data.label, contains('Egypt'));
    expect(data.flagsCollection.isButton, isTrue);
    expect(find.bySemanticsLabel('Choose your country'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('its focus node can take focus, and a tap still '
      'opens the picker', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    var taps = 0;
    await pumpComponent(
      tester,
      (_) => _field(focusNode: node, onTap: () => taps++),
    );
    node.requestFocus();
    await tester.pump();
    expect(node.hasFocus, isTrue);
    await tester.tap(find.byType(InteractiveSurface));
    expect(taps, 1);
  });

  testWidgets('PTS: a long name, with and without an error, in EN and AR at '
      'every layout: no overflow, a 48 target', (tester) async {
    await forEachLayout(
      tester,
      (_) => _field(value: _longName, errorText: 'Choose your country again'),
      (layout) {
        expectNoOverflow(tester);
        expectMinTapTarget(tester, find.byType(InteractiveSurface));
      },
    );
    await forEachLayout(tester, (_) => _field(value: _longName), (layout) {
      expectNoOverflow(tester);
      expectMinTapTarget(tester, find.byType(InteractiveSurface));
    });
  });
}
