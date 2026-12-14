// The Settings section widgets of the Profile tab (spec 009 T048, PR.1,
// ST.1) against the page test standard: en and ar at 360 x 640 and text
// scale 1.3, visibility rules (FR-036, FR-049), labelled 48 x 48 rows.
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/about_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/account_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/legal_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/preferences_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/session_actions.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

final List<ComponentLayout> _small = [
  for (final locale in ComponentLayout.locales)
    ComponentLayout(
      locale: locale,
      size: ComponentLayout.smallSize,
      textScale: ComponentLayout.largeTextScale,
    ),
];

/// A stand-in for 007's My documents row, which the app layer passes.
AppListRow _documents() => const AppListRow(
  title: 'My documents stand-in',
  leading: AppRowLeading.icon(AppIcons.folderOpen),
  trailing: AppRowTrailing.chevron,
);

Widget _account(SignInMethods methods, {List<String>? taps}) => AccountSection(
  documentsEntry: _documents(),
  methods: methods,
  onConnectedAccounts: () => taps?.add('connected'),
  onChangePassword: () => taps?.add('password'),
);

void main() {
  group('AccountSection', () {
    testWidgets('a password account: My documents, Connected accounts and '
        'Change password, in that order (FR-036)', (tester) {
      return forEachLayout(
        tester,
        (_) => _account(const SignInMethods()),
        (layout) {
          final l10n = _l10n(layout.locale);
          expectNoOverflow(tester);
          expect(find.text(l10n.settingsSectionAccount), findsOneWidget);
          final ys = [
            for (final label in [
              isolate('My documents stand-in'),
              isolate(l10n.connectedTitle),
              isolate(l10n.profileChangePassword),
            ])
              tester.getTopLeft(find.text(label)).dy,
          ];
          expect(ys, orderedEquals([...ys]..sort()));
          expect(ys.toSet(), hasLength(3));
        },
      );
    });

    testWidgets('a provider-only account must not see Change password', (
      tester,
    ) {
      return forEachLayout(
        tester,
        (_) => _account(const SignInMethods(password: false, apple: true)),
        (layout) {
          final l10n = _l10n(layout.locale);
          expectNoOverflow(tester);
          expect(find.text(isolate(l10n.profileChangePassword)), findsNothing);
          expect(find.text(isolate(l10n.connectedTitle)), findsOneWidget);
          expect(find.text(isolate('My documents stand-in')), findsOneWidget);
          // The value names the connected provider.
          expect(find.text('Apple'), findsOneWidget);
        },
      );
    });

    testWidgets('Connected accounts names the known providers, and shows '
        'only a chevron when there is none', (tester) {
      return forEachLayout(
        tester,
        (_) => _account(const SignInMethods(google: true, apple: true)),
        (layout) {
          expect(find.text('Google, Apple'), findsOneWidget);
        },
        layouts: _small,
      ).then((_) async {
        await forEachLayout(
          tester,
          (_) => _account(const SignInMethods()),
          (layout) {
            expect(find.text('Google'), findsNothing);
            expect(find.byIcon(AppIcons.chevronRight), findsNWidgets(3));
          },
        );
      });
    });

    test('connectedValue', () {
      expect(AccountSection.connectedValue(const SignInMethods()), isNull);
      expect(
        AccountSection.connectedValue(const SignInMethods(google: true)),
        'Google',
      );
      expect(
        AccountSection.connectedValue(
          const SignInMethods(google: true, apple: true),
        ),
        'Google, Apple',
      );
    });

    testWidgets('the rows call back and are 48 x 48 targets (PTS 3)', (
      tester,
    ) async {
      final taps = <String>[];
      await forEachLayout(
        tester,
        (_) => _account(const SignInMethods(), taps: taps),
        (layout) async {
          final l10n = _l10n(layout.locale);
          await tester.tap(find.text(isolate(l10n.connectedTitle)));
          await tester.tap(find.text(isolate(l10n.profileChangePassword)));
          expectMinTapTarget(tester, find.byType(AppListRow).at(1));
          expectMinTapTarget(tester, find.byType(AppListRow).at(2));
        },
        layouts: _small,
      );
      expect(taps, ['connected', 'password', 'connected', 'password']);
    });
  });

  group('PreferencesSection', () {
    Widget section({
      bool? on,
      VoidCallback? onLanguage,
      VoidCallback? onNotif,
    }) => PreferencesSection(
      language: 'English',
      onLanguage: onLanguage ?? () {},
      notificationsOn: on,
      onNotifications: onNotif ?? () {},
    );

    testWidgets('Language shows the current language; Notifications On has '
        'no hint', (tester) {
      return forEachLayout(tester, (_) => section(on: true), (layout) {
        final l10n = _l10n(layout.locale);
        expectNoOverflow(tester);
        expect(find.text(isolate(l10n.languageRowLabel)), findsOneWidget);
        expect(find.text('English'), findsOneWidget);
        expect(find.text(isolate(l10n.notificationsLabel)), findsOneWidget);
        expect(find.text(l10n.settingsNotificationsOn), findsOneWidget);
        expect(find.text(l10n.settingsNotificationsOffHint), findsNothing);
        expect(find.byIcon(AppIcons.externalLink), findsOneWidget);
      });
    });

    testWidgets('the guest variant keeps Language and leaves Notifications '
        'out (ST.2)', (tester) {
      return forEachLayout(
        tester,
        (_) => PreferencesSection.languageOnly(
          language: 'English',
          onLanguage: () {},
        ),
        (layout) {
          final l10n = _l10n(layout.locale);
          expectNoOverflow(tester);
          expect(find.text(isolate(l10n.languageRowLabel)), findsOneWidget);
          expect(find.text(isolate(l10n.notificationsLabel)), findsNothing);
          expect(find.byIcon(AppIcons.externalLink), findsNothing);
        },
      );
    });

    testWidgets('ST.1: Notifications Off is highlighted with its hint', (
      tester,
    ) {
      return forEachLayout(tester, (_) => section(on: false), (layout) {
        final l10n = _l10n(layout.locale);
        expectNoOverflow(tester);
        expect(find.text(l10n.settingsNotificationsOff), findsOneWidget);
        expect(find.text(l10n.settingsNotificationsOffHint), findsOneWidget);
      });
    });

    testWidgets('an unknown status shows no value and no hint', (tester) {
      return forEachLayout(tester, (_) => section(), (layout) {
        final l10n = _l10n(layout.locale);
        expect(find.text(l10n.settingsNotificationsOn), findsNothing);
        expect(find.text(l10n.settingsNotificationsOff), findsNothing);
        expect(find.text(l10n.settingsNotificationsOffHint), findsNothing);
      });
    });

    testWidgets('the rows call back', (tester) async {
      final taps = <String>[];
      await forEachLayout(
        tester,
        (_) => section(
          on: true,
          onLanguage: () => taps.add('language'),
          onNotif: () => taps.add('notifications'),
        ),
        (layout) async {
          final l10n = _l10n(layout.locale);
          await tester.tap(find.text(isolate(l10n.languageRowLabel)));
          await tester.tap(find.text(isolate(l10n.notificationsLabel)));
        },
        layouts: _small,
      );
      expect(taps, ['language', 'notifications', 'language', 'notifications']);
    });
  });

  group('ReachUsSection', () {
    testWidgets('Contact us (with its line), WhatsApp, Call us and Email '
        'us, each calling back; the last three leave the app', (tester) async {
      final taps = <String>[];
      await forEachLayout(
        tester,
        (_) => ReachUsSection(
          onContact: () => taps.add('contact'),
          onWhatsApp: () => taps.add('whatsapp'),
          onCall: () => taps.add('call'),
          onEmail: () => taps.add('email'),
        ),
        (layout) async {
          final l10n = _l10n(layout.locale);
          expectNoOverflow(tester);
          expect(find.text(l10n.settingsSectionReachUs), findsOneWidget);
          expect(find.text(l10n.settingsContactSubtitle), findsOneWidget);
          expect(find.byIcon(AppIcons.externalLink), findsNWidgets(3));
          for (final label in [
            isolate(l10n.contactTitle),
            isolate(l10n.reachUsWhatsApp),
            isolate(l10n.reachUsCallUs),
            isolate(l10n.reachUsEmailUs),
          ]) {
            await tester.tap(find.text(label));
          }
        },
        layouts: _small,
      );
      expect(taps, [
        'contact',
        'whatsapp',
        'call',
        'email',
        'contact',
        'whatsapp',
        'call',
        'email',
      ]);
    });

    testWidgets('an external row says so to a screen reader', (tester) {
      return forEachLayout(
        tester,
        (_) => ReachUsSection(
          onContact: () {},
          onWhatsApp: () {},
          onCall: () {},
          onEmail: () {},
        ),
        (layout) {
          final l10n = _l10n(layout.locale);
          final handle = tester.ensureSemantics();
          expect(
            find.bySemanticsLabel(RegExp(l10n.settingsExternalLinkLabel)),
            findsNWidgets(3),
          );
          handle.dispose();
        },
      );
    });
  });

  group('LegalSection', () {
    testWidgets('Privacy policy and Terms of use call back', (tester) async {
      final taps = <String>[];
      await forEachLayout(
        tester,
        (_) => LegalSection(
          onPrivacyPolicy: () => taps.add('privacy'),
          onTermsOfUse: () => taps.add('terms'),
        ),
        (layout) async {
          final l10n = _l10n(layout.locale);
          expectNoOverflow(tester);
          expect(find.text(l10n.settingsSectionLegal), findsOneWidget);
          await tester.tap(find.text(isolate(l10n.settingsPrivacyPolicy)));
          await tester.tap(find.text(isolate(l10n.settingsTermsOfUse)));
        },
        layouts: _small,
      );
      expect(taps, ['privacy', 'terms', 'privacy', 'terms']);
    });

    testWidgets('both rows say "opens in a browser", not "outside the app" '
        '(P15-15)', (tester) {
      return forEachLayout(
        tester,
        (_) => LegalSection(onPrivacyPolicy: () {}, onTermsOfUse: () {}),
        (layout) {
          final l10n = _l10n(layout.locale);
          final handle = tester.ensureSemantics();
          expect(
            find.bySemanticsLabel(RegExp(l10n.settingsInAppBrowserLinkLabel)),
            findsNWidgets(2),
          );
          expect(
            find.bySemanticsLabel(RegExp(l10n.settingsExternalLinkLabel)),
            findsNothing,
          );
          expect(find.byIcon(AppIcons.externalLink), findsNWidgets(2));
          handle.dispose();
        },
      );
    });
  });

  group('AboutSection', () {
    Widget section({required bool rate, String? version}) => AboutSection(
      showRate: rate,
      onRate: () {},
      version: version,
    );

    testWidgets('Rate is hidden while the store page is not configured '
        '(FR-049)', (tester) {
      return forEachLayout(
        tester,
        (_) => section(rate: false, version: '1.0.0 (12)'),
        (layout) {
          final l10n = _l10n(layout.locale);
          expectNoOverflow(tester);
          expect(find.text(isolate(l10n.settingsRateApp)), findsNothing);
          expect(find.text(isolate(l10n.settingsVersion)), findsOneWidget);
          expect(find.textContaining('1.0.0 (12)'), findsOneWidget);
        },
      );
    });

    testWidgets('Rate shows when it can be opened; Version does nothing', (
      tester,
    ) async {
      var rated = 0;
      await forEachLayout(
        tester,
        (_) => AboutSection(
          showRate: true,
          onRate: () => rated++,
          version: '1.0.0 (12)',
        ),
        (layout) async {
          final l10n = _l10n(layout.locale);
          await tester.tap(find.text(isolate(l10n.settingsRateApp)));
          await tester.tap(find.text(isolate(l10n.settingsVersion)));
          expect(find.byIcon(AppIcons.externalLink), findsOneWidget);
        },
        layouts: _small,
      );
      expect(rated, 2);
    });

    testWidgets('an unread version shows no value', (tester) {
      return forEachLayout(tester, (_) => section(rate: false), (layout) {
        final l10n = _l10n(layout.locale);
        expect(find.text(isolate(l10n.settingsVersion)), findsOneWidget);
        expect(find.textContaining('('), findsNothing);
      });
    });
  });

  group('SessionActions', () {
    Widget actions({VoidCallback? onSignOut, VoidCallback? onDelete}) =>
        SessionActions(
          onSignOut: onSignOut ?? () {},
          onDeleteAccount: onDelete ?? () {},
        );

    testWidgets('Sign out asks first (A.12); Cancel changes nothing', (
      tester,
    ) async {
      var signedOut = 0;
      await forEachLayout(
        tester,
        (_) => actions(onSignOut: () => signedOut++),
        (layout) async {
          final l10n = _l10n(layout.locale);
          await tester.tap(find.text(isolate(l10n.profileSignOut)));
          await tester.pumpAndSettle();
          expect(find.byType(AppConfirmSheet), findsOneWidget);
          expect(find.text(l10n.signOutSheetTitle), findsOneWidget);
          await tester.tap(find.text(l10n.signOutCancel));
          await tester.pumpAndSettle();
          expect(find.byType(AppConfirmSheet), findsNothing);
        },
        layouts: _small,
      );
      expect(signedOut, 0);
    });

    testWidgets('confirming signs out', (tester) async {
      var signedOut = 0;
      await forEachLayout(
        tester,
        (_) => actions(onSignOut: () => signedOut++),
        (layout) async {
          final l10n = _l10n(layout.locale);
          await tester.tap(find.text(isolate(l10n.profileSignOut)));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l10n.signOutConfirm));
          await tester.pumpAndSettle();
        },
        layouts: _small,
      );
      expect(signedOut, 2);
    });

    testWidgets('Delete account is a Raspberry Deep action that calls back', (
      tester,
    ) async {
      var deleted = 0;
      await forEachLayout(
        tester,
        (_) => actions(onDelete: () => deleted++),
        (layout) async {
          final l10n = _l10n(layout.locale);
          expectNoOverflow(tester);
          final row = tester.widget<AppListRow>(
            find.widgetWithText(AppListRow, isolate(l10n.deleteAccountTitle)),
          );
          expect(row.accent, isTrue);
          expectMinTapTarget(
            tester,
            find.widgetWithText(AppListRow, isolate(l10n.deleteAccountTitle)),
          );
          await tester.tap(find.text(isolate(l10n.deleteAccountTitle)));
        },
        layouts: _small,
      );
      expect(deleted, 2);
    });
  });

  testWidgets('every section heading is announced as a header (PTS 3)', (
    tester,
  ) {
    return forEachLayout(
      tester,
      (_) => _account(const SignInMethods()),
      (layout) {
        final l10n = _l10n(layout.locale);
        final handle = tester.ensureSemantics();
        final node = tester.getSemantics(
          find.text(l10n.settingsSectionAccount),
        );
        expect(node.getSemanticsData().flagsCollection.isHeader, isTrue);
        handle.dispose();
      },
    );
  });
}
