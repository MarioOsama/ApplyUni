// N.7, the "Notifications are off" banner (spec 008 US4, T051) against the
// page test standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_text_link.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_off_banner.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

void main() {
  testWidgets('every layout: the icon, the title, the text and "Turn on", no '
      'overflow', (tester) {
    return forEachLayout(
      tester,
      (context) => NotificationsOffBanner(onTurnOn: () {}),
      (layout) {
        final l10n = _l10n(layout.locale);
        expectNoOverflow(tester);
        expect(find.byIcon(AppIcons.bellOff), findsOneWidget);
        expect(find.text(l10n.notificationsOffTitle), findsOneWidget);
        expect(find.text(l10n.notificationsOffBody), findsOneWidget);
        expect(find.text(l10n.notificationsOffAction), findsOneWidget);
      },
    );
  });

  testWidgets('"Turn on" calls back once, and is a 48 x 48 target', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(
      tester,
      (context) => NotificationsOffBanner(onTurnOn: () => taps++),
    );

    expectMinTapTarget(tester, find.byType(AppTextLink));
    await tester.tap(
      find.text(_l10n(const Locale('en')).notificationsOffAction),
    );

    expect(taps, 1);
  });

  testWidgets('the title and the text are one item for a screen reader, and '
      'the link is its own button, in both languages', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final locale in ComponentLayout.locales) {
      final l10n = _l10n(locale);
      await pumpComponent(
        tester,
        (context) => NotificationsOffBanner(onTurnOn: () {}),
        locale: locale,
      );

      expect(
        find.bySemanticsLabel(
          '${l10n.notificationsOffTitle}\n${l10n.notificationsOffBody}',
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.text(l10n.notificationsOffAction)),
        containsSemantics(
          label: l10n.notificationsOffAction,
          isButton: true,
          hasTapAction: true,
        ),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
    semantics.dispose();
  });
}
