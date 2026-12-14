import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_groups.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump_app.dart';

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

String _name(String iso) => switch (iso) {
  'SA' => 'Saudi Arabia',
  'AE' => 'United Arab Emirates',
  'EG' => 'Egypt',
  'SD' => 'Sudan',
  'MY' => 'Malaysia',
  _ => iso,
};

/// The WhatsApp and Call sheets (spec 009 US8, ST.9 and ST.10).
void main() {
  ContactPoint? picked;
  var dismissed = false;

  /// A page with a button that opens the sheet, as the app layer does.
  Future<void> open(
    WidgetTester tester, {
    required ReachUsKind kind,
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1,
    String Function(String iso) countryName = _name,
  }) async {
    picked = null;
    dismissed = false;
    await tester.pumpApp(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final point = await showReachUsSheet(
                context,
                kind: kind,
                points: kind == ReachUsKind.whatsApp
                    ? AppContacts.defaultWhatsApp
                    : AppContacts.defaultPhones,
                countryName: countryName,
              );
              picked = point;
              dismissed = point == null;
            },
            child: const Text('open'),
          ),
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final l10n = _l10n(locale);
    final rtl = locale.languageCode == 'ar';

    group('in ${locale.languageCode}', () {
      testWidgets('ST.9: title, line and a card per country with its numbers', (
        tester,
      ) async {
        await open(tester, kind: ReachUsKind.whatsApp, locale: locale);

        expect(find.text(l10n.reachUsWhatsAppSheetTitle), findsOneWidget);
        expect(find.text(l10n.reachUsWhatsAppSheetBody), findsOneWidget);
        for (final iso in ['SA', 'AE', 'EG', 'SD', 'MY']) {
          expect(find.text(_name(iso)), findsOneWidget);
        }
        expect(find.byType(AppListCard), findsNWidgets(5));
        expect(find.byType(AppListRow), findsNWidgets(7));
        expect(find.byIcon(AppIcons.messageCircle), findsNWidgets(7));
        expect(find.byIcon(AppIcons.externalLink), findsNWidgets(7));
        expect(tester.takeException(), isNull);
      });

      testWidgets('ST.10: the main office first, then the offices', (
        tester,
      ) async {
        await open(tester, kind: ReachUsKind.call, locale: locale);

        expect(find.text(l10n.reachUsCallUs), findsOneWidget);
        expect(find.text(l10n.reachUsCallSheetBody), findsOneWidget);
        expect(find.text(l10n.reachUsMainOffice), findsOneWidget);
        expect(find.byType(AppListCard), findsNWidgets(6));
        expect(find.byIcon(AppIcons.phone), findsNWidgets(7));
        final main = tester.getTopLeft(find.text(l10n.reachUsMainOffice));
        final uae = tester.getTopLeft(find.text(_name('AE')));
        expect(main.dy, lessThan(uae.dy));
      });

      testWidgets('the close X sits at the end of the header and closes it', (
        tester,
      ) async {
        await open(tester, kind: ReachUsKind.whatsApp, locale: locale);

        final title = tester.getRect(find.text(l10n.reachUsWhatsAppSheetTitle));
        final close = tester.getRect(find.byIcon(AppIcons.x));
        if (rtl) {
          expect(close.center.dx, lessThan(title.center.dx));
        } else {
          expect(close.center.dx, greaterThan(title.center.dx));
        }
        expect(
          tester.getSize(find.byType(AppBareIconButton)).shortestSide,
          greaterThanOrEqualTo(48),
        );

        await tester.tap(find.byIcon(AppIcons.x));
        await tester.pumpAndSettle();

        expect(find.byType(ReachUsSheet), findsNothing);
        expect(dismissed, isTrue);
      });

      testWidgets('a tap on a row closes the sheet with that point', (
        tester,
      ) async {
        await open(tester, kind: ReachUsKind.whatsApp, locale: locale);

        await tester.tap(find.byType(AppListRow).at(1));
        await tester.pumpAndSettle();

        expect(find.byType(ReachUsSheet), findsNothing);
        expect(picked?.e164, '+966553051598');
      });

      testWidgets('each number reads left to right, and a screen reader '
          'says the country and the number', (tester) async {
        await open(tester, kind: ReachUsKind.whatsApp, locale: locale);

        final number = contactNumberLabel(AppContacts.defaultWhatsApp.first);
        expect(find.textContaining('+966 53 523 3261'), findsOneWidget);
        final handle = tester.ensureSemantics();
        expect(
          find.bySemanticsLabel(l10n.reachUsEntryLabel('Saudi Arabia', number)),
          findsOneWidget,
        );
        handle.dispose();
      });

      testWidgets('PTS 1: on the smallest phone at text scale 1.3 nothing '
          'overflows, and the last row is reachable by scrolling', (
        tester,
      ) async {
        await open(
          tester,
          kind: ReachUsKind.call,
          locale: locale,
          size: const Size(360, 640),
          textScale: 1.3,
        );

        final last = find.byType(AppListRow).last;
        await tester.ensureVisible(last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.getRect(last).bottom, lessThanOrEqualTo(640));
        // The header stays while the list scrolls.
        expect(find.byIcon(AppIcons.x), findsOneWidget);
        expect(tester.getRect(find.byIcon(AppIcons.x)).top, greaterThan(0));
      });

      testWidgets('PTS 2: a very long country name wraps without overflow', (
        tester,
      ) async {
        await open(
          tester,
          kind: ReachUsKind.whatsApp,
          locale: locale,
          size: const Size(360, 640),
          textScale: 1.3,
          countryName: (iso) =>
              '${_name(iso)} and its overseas territories and dependencies '
              'with a name far too long for one line',
        );

        expect(tester.takeException(), isNull);
      });
    });
  }
}
