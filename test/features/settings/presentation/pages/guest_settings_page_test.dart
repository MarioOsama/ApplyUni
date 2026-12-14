// ST.2, a guest's Profile tab (spec 009 T058, US11, FR-058) against the page
// test standard: en and ar at 360 x 640 and text scale 1.3, only the sections
// a guest may see, labelled 48 x 48 targets. How the app layer wires the
// actions is tested in `test/app/router/guest_profile_tab_page_test.dart`.
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/pages/guest_settings_page.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/guest_account_card.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/mocks.dart';
import '../../../auth/presentation/pages/auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

void main() {
  late List<String> taps;

  setUp(() => taps = []);

  Widget page({bool rate = true, String? version = '1.0.0 (12)'}) {
    void tap(String name) => taps.add(name);
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    return BlocProvider<ConnectivityCubit>.value(
      value: connectivity,
      child: GuestSettingsPage(
        onSignIn: () => tap('signIn'),
        onCreateAccount: () => tap('createAccount'),
        language: 'English',
        onLanguage: () => tap('language'),
        onContact: () => tap('contact'),
        onWhatsApp: () => tap('whatsApp'),
        onCall: () => tap('call'),
        onEmail: () => tap('email'),
        onPrivacyPolicy: () => tap('privacy'),
        onTermsOfUse: () => tap('terms'),
        showRate: rate,
        onRate: () => tap('rate'),
        version: version,
      ),
    );
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  // Row titles are isolated from their neighbours' direction; headings are
  // plain text.
  Finder row(String title) => find.text(isolate(title));

  Future<void> tapRow(WidgetTester tester, String title) async {
    await scrollTo(tester, row(title));
    await tester.tap(row(title));
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('GuestSettingsPage (${lang.languageCode})', () {
      testWidgets('ST.2: the guest line, the card with both buttons, then '
          'Preferences, Reach us, Legal and About; no overflow at '
          '360 × 640 × 1.3 (PTS 1)', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        expect(tester.takeException(), isNull);
        final bar = tester.widget<AppAppBar>(find.byType(AppAppBar));
        expect(bar.title, l10n.tabProfile);
        expect(bar.subtitle, l10n.guestPromptTitle);
        expect(find.byType(GuestAccountCard), findsOneWidget);
        for (final heading in [
          l10n.settingsSectionPreferences,
          l10n.settingsSectionReachUs,
          l10n.settingsSectionLegal,
          l10n.settingsSectionAbout,
        ]) {
          await scrollTo(tester, find.text(heading));
          expect(find.text(heading), findsOneWidget, reason: heading);
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('only what a guest may see: no Account, Notifications, '
          'My documents, Connected accounts, Change password, Sign out or '
          'Delete account (FR-058)', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        // Lazy list: scroll to the end so every row has been built.
        await scrollTo(tester, row(l10n.settingsVersion));

        for (final hidden in [
          l10n.notificationsLabel,
          l10n.connectedTitle,
          l10n.profileChangePassword,
          l10n.profileSignOut,
          l10n.deleteAccountTitle,
        ]) {
          expect(row(hidden), findsNothing, reason: hidden);
        }
        expect(find.text(l10n.settingsSectionAccount), findsNothing);
        expect(row(l10n.languageRowLabel), findsOneWidget);
      });

      testWidgets('every row and both buttons call their action', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.tap(
          find.widgetWithText(AppButton, l10n.guestPromptSignIn),
        );
        await tester.tap(
          find.widgetWithText(AppButton, l10n.accountPromptCreateAccount),
        );
        await tapRow(tester, l10n.languageRowLabel);
        await tapRow(tester, l10n.contactTitle);
        await tapRow(tester, l10n.reachUsWhatsApp);
        await tapRow(tester, l10n.reachUsCallUs);
        await tapRow(tester, l10n.reachUsEmailUs);
        await tapRow(tester, l10n.settingsPrivacyPolicy);
        await tapRow(tester, l10n.settingsTermsOfUse);
        await tapRow(tester, l10n.settingsRateApp);

        expect(taps, [
          'signIn',
          'createAccount',
          'language',
          'contact',
          'whatsApp',
          'call',
          'email',
          'privacy',
          'terms',
          'rate',
        ]);
      });

      testWidgets('Rate is hidden without a store page, and the version '
          'reads left to right', (tester) async {
        await pumpAuthPage(tester, page(rate: false), locale: lang);

        await scrollTo(tester, row(l10n.settingsVersion));
        expect(row(l10n.settingsRateApp), findsNothing);
        expect(find.text(ltr('1.0.0 (12)')), findsOneWidget);
      });

      testWidgets('PTS 3: labelled controls, 48 × 48 targets', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await expectAccessibleTargets(tester);
      });
    });
  }
}
