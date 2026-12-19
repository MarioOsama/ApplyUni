import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// The trailings of Profile's settings rows (spec 009, PR.1): the external
/// link, a value with the external link ("On" and the alert "Off"), and a
/// plain note (the version).
void main() {
  Widget rows(BuildContext context) => const AppListCard(
    rows: [
      AppListRow(
        title: 'Rate',
        leading: AppRowLeading.icon(AppIcons.star),
        trailing: AppRowTrailing.external,
      ),
      AppListRow(
        title: 'Notifications',
        leading: AppRowLeading.icon(AppIcons.bell),
        trailing: AppRowTrailing.externalValue('On'),
      ),
      AppListRow(
        title: 'Alerts',
        leading: AppRowLeading.icon(AppIcons.bell),
        trailing: AppRowTrailing.externalValue('Off', alert: true),
      ),
      AppListRow(
        title: 'Version',
        leading: AppRowLeading.icon(AppIcons.info),
        trailing: AppRowTrailing.note('1.0.0 (12)'),
      ),
    ],
  );

  testWidgets('every layout: the external glyph ends the three link rows, '
      'the note has none, and nothing overflows', (tester) {
    return forEachLayout(tester, rows, (layout) {
      expectNoOverflow(tester);
      expect(find.byIcon(AppIcons.externalLink), findsNWidgets(3));
      expect(find.text('1.0.0 (12)'), findsOneWidget);
      // The glyph sits at the end edge, after the value.
      final value = tester.getRect(find.text('On'));
      final glyph = tester.getRect(find.byIcon(AppIcons.externalLink).at(1));
      if (layout.locale.languageCode == 'ar') {
        expect(glyph.right, lessThanOrEqualTo(value.left));
      } else {
        expect(glyph.left, greaterThanOrEqualTo(value.right));
      }
    });
  });

  testWidgets('the alert value is Raspberry Deep and bold; the plain one is '
      'slate', (tester) async {
    await pumpComponent(tester, rows);

    final off = tester.widget<Text>(find.text('Off')).style!;
    final on = tester.widget<Text>(find.text('On')).style!;
    expect(off.color, AppColors.raspberryDeep);
    expect(off.fontWeight, FontWeight.w700);
    expect(on.color, isNot(AppColors.raspberryDeep));
  });

  testWidgets('the external glyph is read as "opens outside the app"', (
    tester,
  ) {
    return forEachLayout(tester, rows, (layout) {
      final handle = tester.ensureSemantics();
      final l10n = lookupAppLocalizations(layout.locale);
      expect(
        find.bySemanticsLabel(RegExp(l10n.settingsExternalLinkLabel)),
        findsWidgets,
      );
      handle.dispose();
    });
  });

  testWidgets('the in-app browser glyph is the same icon, read as "opens in a '
      'browser"', (tester) {
    Widget browserRow(BuildContext context) => const AppListCard(
      rows: [
        AppListRow(
          title: 'Privacy policy',
          leading: AppRowLeading.icon(AppIcons.star),
          trailing: AppRowTrailing.inAppBrowser,
        ),
      ],
    );
    return forEachLayout(tester, browserRow, (layout) {
      final handle = tester.ensureSemantics();
      final l10n = lookupAppLocalizations(layout.locale);
      expect(find.byIcon(AppIcons.externalLink), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(l10n.settingsInAppBrowserLinkLabel)),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(l10n.settingsExternalLinkLabel)),
        findsNothing,
      );
      handle.dispose();
    });
  });
}
