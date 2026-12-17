// The About section as the Profile tabs wire it (spec 009 T071, US10,
// FR-049, research R14): Rate ApplyUni hidden while the platform's store id
// is empty and opening the store page outside the app once it is set, with
// the toast when it cannot; Version as "version (build)", read left to
// right, doing nothing when tapped.
import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/settings_links.dart';
import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/domain/entities/store_link.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/about_section.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../../helpers/fake_settings.dart';
import '../../../../helpers/pump_app.dart';

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

const AppContacts _withStores = AppContacts(
  appStoreId: '1234567890',
  playPackage: 'com.example.applyuni',
);

void main() {
  late FakeSettings fake;

  /// Sets up get_it with [contacts] and pumps About as the Profile tab wires
  /// it: Rate shows only when [StoreLink] finds a page for the platform.
  Future<void> pump(
    WidgetTester tester, {
    AppContacts contacts = AppContacts.standard,
    bool isIos = false,
    String? version = '1.0.0 (12)',
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1,
  }) {
    fake = registerFakeSettings(sl, contacts: contacts);
    addTearDown(sl.reset);
    final page = StoreLink.ratePage(contacts, isIos: isIos);
    return tester.pumpApp(
      Scaffold(
        body: Builder(
          builder: (context) => AboutSection(
            showRate: page != null,
            onRate: () {
              if (page != null) unawaited(SettingsLinks.rate(context, page));
            },
            version: version,
          ),
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
  }

  Future<void> endToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final l10n = _l10n(locale);
    final lang = locale.languageCode;

    group('in $lang', () {
      testWidgets('with the real set Rate shows on Android (the Play package) '
          'and is hidden on iPhone (no App Store id yet, spec 010)', (
        tester,
      ) async {
        for (final isIos in [false, true]) {
          await pump(tester, isIos: isIos, locale: locale);

          expect(
            find.text(isolate(l10n.settingsRateApp)),
            isIos ? findsNothing : findsOneWidget,
          );
          expect(find.text(isolate(l10n.settingsVersion)), findsOneWidget);
          await tester.pumpWidget(const SizedBox.shrink());
          await sl.reset();
        }
      });

      testWidgets('Rate is hidden on a platform whose own id is empty', (
        tester,
      ) async {
        await pump(
          tester,
          contacts: const AppContacts(
            appStoreId: '1234567890',
            playPackage: '',
          ),
          locale: locale,
        );

        expect(find.text(isolate(l10n.settingsRateApp)), findsNothing);
      });

      testWidgets('Rate shows once the id is set, and opens the Google Play '
          'page outside the app', (tester) async {
        await pump(tester, contacts: _withStores, locale: locale);

        await tester.tap(find.text(isolate(l10n.settingsRateApp)));
        await tester.pumpAndSettle();

        final (url, options) = fake.platform.launches.single;
        expect(
          url,
          'https://play.google.com/store/apps/details'
          '?id=com.example.applyuni',
        );
        expect(options.mode, PreferredLaunchMode.externalApplication);
        expect(find.byType(SnackBar), findsNothing);
      });

      testWidgets('on iPhone Rate opens the App Store review page', (
        tester,
      ) async {
        await pump(
          tester,
          contacts: _withStores,
          isIos: true,
          locale: locale,
        );

        await tester.tap(find.text(isolate(l10n.settingsRateApp)));
        await tester.pumpAndSettle();

        final (url, options) = fake.platform.launches.single;
        expect(
          url,
          'https://apps.apple.com/app/id1234567890?action=write-review',
        );
        expect(options.mode, PreferredLaunchMode.externalApplication);
      });

      testWidgets('a store page that cannot open shows the toast', (
        tester,
      ) async {
        await pump(tester, contacts: _withStores, locale: locale);
        fake.platform.result = false;

        await tester.tap(find.text(isolate(l10n.settingsRateApp)));
        await tester.pumpAndSettle();

        expect(find.text(l10n.reachUsStoreCouldNotOpen), findsOneWidget);
        await endToast(tester);
      });

      testWidgets('Version shows "version (build)" left to right and does '
          'nothing when tapped', (tester) async {
        await pump(tester, contacts: _withStores, locale: locale);

        expect(find.text(ltr('1.0.0 (12)')), findsOneWidget);
        final row = find.byWidgetPredicate(
          (w) =>
              w is AppListRow &&
              w.leading is AppRowIconLeading &&
              (w.leading as AppRowIconLeading).icon == AppIcons.info,
        );
        expect(tester.widget<AppListRow>(row).onTap, isNull);

        await tester.tap(find.text(isolate(l10n.settingsVersion)));
        await tester.pumpAndSettle();

        expect(fake.platform.launches, isEmpty);
        expect(find.byType(SnackBar), findsNothing);
      });

      testWidgets('fits 360 × 640 at text scale 1.3', (tester) async {
        await pump(
          tester,
          contacts: _withStores,
          locale: locale,
          size: const Size(360, 640),
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull);
        expect(find.text(isolate(l10n.settingsRateApp)), findsOneWidget);
      });
    });
  }
}
