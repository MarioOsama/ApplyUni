import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const ValueKey<String> _rowKey = ValueKey('language-row');

/// `AppRowTrailing.value` (spec 005 T062, G.7's Language row): the current
/// value, then the chevron, read with the row.
void main() {
  Widget row(BuildContext context, {VoidCallback? onTap}) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return AppListCard(
      rows: [
        AppListRow(
          key: _rowKey,
          title: arabic ? 'اللغة' : 'Language',
          leading: const AppRowLeading.icon(AppIcons.globe),
          trailing: AppRowTrailing.value(arabic ? 'العربية' : ltr('English')),
          onTap: onTap ?? () {},
        ),
      ],
    );
  }

  testWidgets('every layout: the value and the chevron after the title, no '
      'overflow, the value read with the row', (tester) async {
    final handle = tester.ensureSemantics();
    await forEachLayout(tester, row, (layout) {
      expectNoOverflow(tester);
      final arabic = layout.locale.languageCode == 'ar';
      final value = find.text(arabic ? 'العربية' : ltr('English'));
      final chevron = find.byIcon(AppIcons.chevronRight);
      expect(value, findsOneWidget);
      expect(chevron, findsOneWidget);
      // The chevron sits at the end edge, after the value.
      final valueBox = tester.getRect(value);
      final chevronBox = tester.getRect(chevron);
      if (arabic) {
        expect(chevronBox.right, lessThanOrEqualTo(valueBox.left));
      } else {
        expect(chevronBox.left, greaterThanOrEqualTo(valueBox.right));
      }
      expectLocalizedLabel(
        tester,
        find.byKey(_rowKey),
        en: '${isolate('Language')}\n${ltr('English')}',
        ar: '${isolate('اللغة')}\nالعربية',
      );
    });
    handle.dispose();
  });

  testWidgets('a tap on the row calls onTap', (tester) async {
    var taps = 0;
    await pumpComponent(tester, (context) => row(context, onTap: () => taps++));
    await tester.tap(find.byKey(_rowKey));
    expect(taps, 1);
  });
}
