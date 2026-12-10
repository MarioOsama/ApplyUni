// The Legal section as the Profile tabs wire it (spec 009 T070, US10,
// FR-047): Privacy policy and Terms of use open in the in-app browser, and a
// page that cannot open shows the link-failed toast.
import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/settings_links.dart';
import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/legal_section.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../../helpers/fake_settings.dart';
import '../../../../helpers/pump_app.dart';

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

void main() {
  late FakeSettings fake;

  setUp(() {
    fake = registerFakeSettings(sl);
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
        builder: (context) => LegalSection(
          onPrivacyPolicy: () =>
              unawaited(SettingsLinks.privacyPolicy(context)),
          onTermsOfUse: () => unawaited(SettingsLinks.terms(context)),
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
      testWidgets('Privacy policy opens the policy in the in-app browser', (
        tester,
      ) async {
        await pump(tester, locale: locale);

        await tester.tap(find.text(isolate(l10n.settingsPrivacyPolicy)));
        await tester.pumpAndSettle();

        final (url, options) = fake.platform.launches.single;
        expect(url, AppLinks.privacyPolicy.toString());
        expect(options.mode, PreferredLaunchMode.inAppBrowserView);
        expect(find.byType(SnackBar), findsNothing);
      });

      testWidgets('Terms of use opens the terms in the in-app browser', (
        tester,
      ) async {
        await pump(tester, locale: locale);

        await tester.tap(find.text(isolate(l10n.settingsTermsOfUse)));
        await tester.pumpAndSettle();

        final (url, options) = fake.platform.launches.single;
        expect(url, AppLinks.terms.toString());
        expect(options.mode, PreferredLaunchMode.inAppBrowserView);
        expect(find.byType(SnackBar), findsNothing);
      });

      testWidgets('a page that cannot open shows the link-failed toast and '
          'the student stays put', (tester) async {
        fake.platform.result = false;
        await pump(tester, locale: locale);

        await tester.tap(find.text(isolate(l10n.settingsPrivacyPolicy)));
        await tester.pumpAndSettle();

        expect(find.text(l10n.linkOpenFailed), findsOneWidget);
        expect(find.text(l10n.settingsSectionLegal), findsOneWidget);
        await endToast(tester);

        await tester.tap(find.text(isolate(l10n.settingsTermsOfUse)));
        await tester.pumpAndSettle();
        expect(find.text(l10n.linkOpenFailed), findsOneWidget);
        await endToast(tester);
      });

      testWidgets('a launcher that throws is the same toast, not a crash', (
        tester,
      ) async {
        fake.platform.launchError = Exception('no browser');
        await pump(tester, locale: locale);

        await tester.tap(find.text(isolate(l10n.settingsTermsOfUse)));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.linkOpenFailed), findsOneWidget);
        await endToast(tester);
      });

      testWidgets('fits 360 × 640 at text scale 1.3 with its toast', (
        tester,
      ) async {
        fake.platform.result = false;
        await pump(
          tester,
          locale: locale,
          size: const Size(360, 640),
          textScale: 1.3,
        );

        await tester.tap(find.text(isolate(l10n.settingsPrivacyPolicy)));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.linkOpenFailed), findsOneWidget);
        await endToast(tester);
      });
    });
  }
}
