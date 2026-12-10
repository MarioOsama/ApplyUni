import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_option_card_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// What the last opened sheet returned, and whether it has returned.
class _Result {
  bool returned = false;
  String? value;
}

/// Pumps a button that opens a two-card sheet, "en" selected, and records
/// what it returns in [result].
Future<void> _pumpOpener(
  WidgetTester tester,
  _Result result, {
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.designSize,
  double textScale = 1,
  String? note = 'A note under the cards.',
}) async {
  await pumpComponent(
    tester,
    (context) => TextButton(
      onPressed: () async {
        result.returned = false;
        final answer = await showAppOptionCardSheet<String>(
          context,
          title: 'Language',
          note: note,
          items: const [
            AppOptionCardItem(
              label: 'English',
              subLabel: 'English',
              value: 'en',
            ),
            AppOptionCardItem(
              label: 'العربية',
              subLabel: 'Arabic',
              value: 'ar',
            ),
          ],
          selected: 'en',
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

void main() {
  testWidgets('shows the title, both cards with their second lines and the '
      'note', (tester) async {
    await _pumpOpener(tester, _Result());

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('Arabic'), findsOneWidget);
    expect(find.text('A note under the cards.'), findsOneWidget);
  });

  testWidgets('the note is optional', (tester) async {
    await _pumpOpener(tester, _Result(), note: null);

    expect(find.text('A note under the cards.'), findsNothing);
    expect(find.text('العربية'), findsOneWidget);
  });

  testWidgets('only the selected card has the check, a navy outline and the '
      'selected state', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpOpener(tester, _Result());

    expect(find.byIcon(AppIcons.check), findsOneWidget);
    final english = tester.getSemantics(find.text('English').first);
    expect(english.getSemanticsData().flagsCollection.isSelected, isTrue);
    final arabic = tester.getSemantics(find.text('العربية'));
    expect(arabic.getSemanticsData().flagsCollection.isSelected, isFalse);

    final selectedBorder = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.border != null && d.shape == BoxShape.rectangle)
        .map((d) => (d.border! as Border).top.color)
        .toList();
    expect(selectedBorder, [AppColors.navy, AppColors.lineStrong]);
    handle.dispose();
  });

  testWidgets('a tap on a card pops with its value at once', (tester) async {
    final result = _Result();
    await _pumpOpener(tester, result);

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(result.returned, isTrue);
    expect(result.value, 'ar');
    expect(find.byType(AppOptionCardSheet<String>), findsNothing);
  });

  testWidgets('the selected card pops its value too (the caller decides)', (
    tester,
  ) async {
    final result = _Result();
    await _pumpOpener(tester, result);

    await tester.tap(find.text('English').first);
    await tester.pumpAndSettle();

    expect(result.value, 'en');
  });

  testWidgets('a tap outside pops null', (tester) async {
    final result = _Result();
    await _pumpOpener(tester, result);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(result.returned, isTrue);
    expect(result.value, isNull);
  });

  testWidgets('fits 360 × 640 at text scale 1.3 without overflow, EN and AR, '
      'with 48 × 48 cards', (tester) async {
    for (final locale in ComponentLayout.locales) {
      await _pumpOpener(
        tester,
        _Result(),
        locale: locale,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      expectNoOverflow(tester);
      for (final label in ['العربية', 'Arabic']) {
        final size = tester.getSize(find.text(label));
        expect(size.height, greaterThan(0));
      }
      final card = tester.getSize(
        find
            .ancestor(
              of: find.text('العربية'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(card.height, greaterThanOrEqualTo(48));
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
