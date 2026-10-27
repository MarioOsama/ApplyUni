import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_checklist.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

List<AppChecklistItem> _items(BuildContext context) {
  final arabic = Localizations.localeOf(context).languageCode == 'ar';
  return [
    AppChecklistItem(
      label: arabic ? '6 أحرف على الأقل' : 'At least 6 characters',
      met: true,
    ),
    AppChecklistItem(
      label: arabic ? 'رقم (0–9)' : 'A number (0–9)',
      met: false,
    ),
  ];
}

Icon _iconOf(WidgetTester tester, String label) => tester.widget<Icon>(
  find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Row)),
    matching: find.byType(Icon),
  ),
);

void main() {
  testWidgets('a met point is a Success check, an open one a Slate circle', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (context) => AppChecklist(items: _items(context)),
    );

    final met = _iconOf(tester, 'At least 6 characters');
    expect((met.icon, met.color), (AppIcons.circleCheck, AppColors.success));
    final open = _iconOf(tester, 'A number (0–9)');
    expect((open.icon, open.color), (AppIcons.circle, AppColors.slate));
    expect(
      tester.widget<Text>(find.text('A number (0–9)')).style?.color,
      AppColors.slate,
    );
  });

  testWidgets('each point is read with its state, and announced when it '
      'changes', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (context) => AppChecklist(items: _items(context)),
    );
    final en = AppLocalizationsEn();

    final met = tester.getSemantics(
      find.bySemanticsLabel('At least 6 characters, ${en.checklistItemMet}'),
    );
    expect(met.flagsCollection.isLiveRegion, isTrue);
    expect(
      find.bySemanticsLabel('A number (0–9), ${en.checklistItemNotMet}'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('CTS: no overflow, read in each language', (tester) {
    final ar = AppLocalizationsAr();
    return forEachLayout(
      tester,
      (context) => AppChecklist(items: _items(context)),
      (_) {
        expectNoOverflow(tester);
        final handle = tester.ensureSemantics();
        final en = AppLocalizationsEn();
        expect(
          find.bySemanticsLabel(
            RegExp(
              '^(At least 6 characters, ${en.checklistItemMet}|'
              '6 أحرف على الأقل, ${ar.checklistItemMet})\$',
            ),
          ),
          findsOneWidget,
        );
        handle.dispose();
      },
    );
  });

  testWidgets('a long point wraps without overflow in a narrow slot', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => const SizedBox(
        width: 120,
        child: AppChecklist(
          items: [
            AppChecklistItem(
              label: 'A point long enough to wrap onto a second line',
              met: false,
            ),
            AppChecklistItem(label: 'Short', met: true),
          ],
        ),
      ),
    );
    expectNoOverflow(tester);
  });
}
