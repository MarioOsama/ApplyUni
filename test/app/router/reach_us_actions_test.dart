import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/reach_us_actions.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../helpers/fake_reach_us.dart';
import '../../helpers/fake_url_launcher.dart';
import '../../helpers/pump_app.dart';

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

/// WhatsApp, Call us and Email us as the app layer runs them (spec 009 US8,
/// T063/T064): the sheet, the launch after the pick and CT.8's toast.
void main() {
  late FakeUrlLauncher platform;

  setUp(() {
    platform = registerFakeReachUs(sl);
    addTearDown(sl.reset);
  });

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1,
  }) => tester.pumpApp(
    Scaffold(
      body: Builder(
        builder: (context) => Column(
          children: [
            TextButton(
              onPressed: () => ReachUs.whatsApp(context),
              child: const Text('whatsapp'),
            ),
            TextButton(
              onPressed: () => ReachUs.call(context),
              child: const Text('call'),
            ),
            TextButton(
              onPressed: () => ReachUs.email(context),
              child: const Text('email'),
            ),
          ],
        ),
      ),
    ),
    locale: locale,
    size: size,
    textScale: textScale,
  );

  /// Lets the toast's own 4 s timer run out, so no timer is left pending.
  Future<void> endToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final l10n = _l10n(locale);
    final lang = locale.languageCode;

    group('in $lang', () {
      testWidgets('WhatsApp lists the numbers by country, and the pick opens '
          'a wa.me chat after the sheet closes', (tester) async {
        await pump(tester, locale: locale);

        await tester.tap(find.text('whatsapp'));
        await tester.pumpAndSettle();

        expect(find.byType(ReachUsSheet), findsOneWidget);
        expect(find.text(l10n.reachUsWhatsAppSheetTitle), findsOneWidget);
        expect(platform.launches, isEmpty, reason: 'nothing opens yet');

        await tester.tap(find.byType(AppListRow).first);
        await tester.pumpAndSettle();

        expect(find.byType(ReachUsSheet), findsNothing);
        final (url, options) = platform.launches.single;
        expect(url, 'https://wa.me/966535233261');
        expect(
          options.mode,
          PreferredLaunchMode.externalNonBrowserApplication,
        );
        expect(find.byType(SnackBar), findsNothing);
      });

      testWidgets('WhatsApp that cannot open shows the CT.8 toast on the '
          'screen and stays put', (tester) async {
        platform.result = false;
        await pump(tester, locale: locale);

        await tester.tap(find.text('whatsapp'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(AppListRow).first);
        await tester.pumpAndSettle();

        expect(find.byType(ReachUsSheet), findsNothing);
        expect(
          find.text(l10n.reachUsCouldNotOpen(l10n.reachUsWhatsApp)),
          findsOneWidget,
        );
        await endToast(tester);
      });

      testWidgets('Call opens the dialler with the picked number', (
        tester,
      ) async {
        await pump(tester, locale: locale);

        await tester.tap(find.text('call'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.reachUsMainOffice), findsOneWidget);
        await tester.tap(find.byType(AppListRow).first);
        await tester.pumpAndSettle();

        final (url, options) = platform.launches.single;
        expect(url, 'tel:+97145850528');
        expect(options.mode, PreferredLaunchMode.externalApplication);
      });

      testWidgets('Call that cannot open names the phone app', (tester) async {
        platform.launchError = Exception('no dialler');
        await pump(tester, locale: locale);

        await tester.tap(find.text('call'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(AppListRow).first);
        await tester.pumpAndSettle();

        expect(
          find.text(l10n.reachUsCouldNotOpen(l10n.reachUsAppPhone)),
          findsOneWidget,
        );
        await endToast(tester);
      });

      testWidgets('Email opens the mail app at once, with no sheet', (
        tester,
      ) async {
        await pump(tester, locale: locale);

        await tester.tap(find.text('email'));
        await tester.pumpAndSettle();

        expect(find.byType(ReachUsSheet), findsNothing);
        final (url, options) = platform.launches.single;
        expect(url, 'mailto:contact@applyuni.com');
        expect(options.mode, PreferredLaunchMode.externalApplication);
      });

      testWidgets('Email without a mail app shows the CT.8 toast', (
        tester,
      ) async {
        platform.result = false;
        await pump(tester, locale: locale);

        await tester.tap(find.text('email'));
        await tester.pumpAndSettle();

        expect(
          find.text(l10n.reachUsCouldNotOpen(l10n.reachUsAppMail)),
          findsOneWidget,
        );
        await endToast(tester);
      });

      testWidgets('closing the sheet with the X opens nothing', (tester) async {
        await pump(tester, locale: locale);

        await tester.tap(find.text('whatsapp'));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(AppIcons.x));
        await tester.pumpAndSettle();

        expect(find.byType(ReachUsSheet), findsNothing);
        expect(platform.launches, isEmpty);
        expect(find.byType(SnackBar), findsNothing);
      });
    });
  }

  testWidgets('the country names follow the language', (tester) async {
    await pump(tester, locale: const Locale('ar'));

    await tester.tap(find.text('whatsapp'));
    await tester.pumpAndSettle();

    expect(find.text('المملكة العربية السعودية'), findsOneWidget);
    expect(find.text('Saudi Arabia'), findsNothing);
  });

  testWidgets('when the names cannot load, the ISO codes head the groups', (
    tester,
  ) async {
    await sl.reset();
    platform = registerFakeReachUs(
      sl,
      loadCountries: () => Future.error(StateError('asset')),
    );
    await pump(tester);

    await tester.tap(find.text('whatsapp'));
    await tester.pumpAndSettle();

    for (final iso in ['SA', 'AE', 'EG', 'SD', 'MY']) {
      expect(find.text(iso), findsOneWidget);
    }
    expect(find.byType(AppListRow), findsNWidgets(7));
  });

  testWidgets('a pick on the smallest phone at large text still launches', (
    tester,
  ) async {
    await pump(
      tester,
      locale: const Locale('ar'),
      size: const Size(360, 640),
      textScale: 1.3,
    );

    await tester.tap(find.text('call'));
    await tester.pumpAndSettle();
    final last = find.byType(AppListRow).last;
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(platform.launches.single.$1, 'tel:+249967222335');
  });
}
