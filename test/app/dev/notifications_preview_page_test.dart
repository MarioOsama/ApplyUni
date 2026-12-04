import 'dart:convert';
import 'dart:io';

import 'package:apply_uni_app/app/dev/notifications/notifications_preview_entry.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_fixture.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_repository.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_push_banner_preview.dart';
import 'package:apply_uni_app/app/dev/notifications_preview_page.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/widgets/app_push_banner.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:apply_uni_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_skeleton.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/pre_prompt_sheet.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/push_banner_host.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dev_app_harness.dart';
import 'preview_test_helpers.dart';

/// The dev-only Notifications previews of spec 008 (T029): every entry opens
/// the real list in its state, in English and Arabic, without an exception
/// or an overflow, on a stub server. Nothing in the service locator serves
/// them here, so a screen reaching for it would throw, and the app's own
/// `AuthBloc` must stay as it was.
void main() {
  final harness = DevAppHarness();

  setUp(harness.setUp);
  tearDown(harness.tearDown);

  // The page each entry opens, and what shows it reached its state.
  final expected = <String, Finder Function(AppLocalizations)>{
    'N.2 Notifications list': (l) => find.text(l.notificationsGroupNew),
    'N.4 Notifications empty': (l) => find.text(l.notificationsEmptyTitle),
    'N.7 Notifications turned off': (l) => find.text(l.notificationsOffTitle),
    'N.10 Notifications loading': (_) => find.byType(NotificationsSkeleton),
    'N.11 Notifications error': (l) => find.text(l.catalogueErrorTitle),
    'N.11 Error, then Try again works': (l) => find.text(l.catalogueErrorTitle),
    'N.12 Notifications offline': (l) => find.text(l.notificationsOfflineTitle),
    'N.12 Offline, then Try again works': (l) =>
        find.text(l.notificationsOfflineTitle),
    'N.13 Mark as read fails': (l) => find.text(l.notificationsGroupNew),
  };

  Future<void> open(
    WidgetTester tester,
    AppLanguage language, {
    double textScale = 1,
  }) => openPreviewPage(
    tester,
    harness,
    const NotificationsPreviewPage(),
    type: NotificationsPreviewPage,
    language: language,
    textScale: textScale,
  );

  Future<void> openEntry(WidgetTester tester, NotificationsPreviewEntry e) =>
      openPreviewEntry(tester, e.title, animates: e.animates);

  NotificationsPreviewEntry entryOf(String title) =>
      NotificationsPreviewEntry.all.firstWhere((e) => e.title == title);

  group('the embedded fixture', () {
    test('is a copy of the PROVISIONAL fixture file', () {
      final file = File(
        'test/fixtures/api/notifications/list_provisional_200.json',
      );
      final fixture =
          jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      final body = fixture['body']! as Map<String, Object?>;

      expect(jsonDecode(notificationsPreviewFixture), body['data']);
    });

    test('keeps the five items the app does not skip', () {
      expect(
        [for (final n in NotificationsPreviewRepository.fixtureItems) n.id],
        [101, 102, 103, 104, 105],
      );
    });
  });

  group('NotificationsPreviewPage', () {
    testWidgets('Dev tools links to it', (tester) async {
      final router = await harness.pump(tester);
      router.go('/dev');
      await tester.pumpAndSettle();
      final row = previewRow('Notifications screens');
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsPreviewPage), findsOneWidget);
      expect(locationOf(router), '/dev/notifications');
    });

    test("the student's own notifications are not in the service locator", () {
      expect(sl.isRegistered<NotificationsRepository>(), isFalse);
    });

    test('every frame is covered, every entry is checked, titles are '
        'unique', () {
      expect(expected.keys, [
        for (final e in NotificationsPreviewEntry.all) e.title,
      ]);
      final titles = expected.keys.toList();
      expect(titles.toSet(), hasLength(titles.length));
      for (final frame in [
        'N.2 ',
        'N.4 ',
        'N.7 ',
        'N.10 ',
        'N.11 ',
        'N.12 ',
        'N.13 ',
      ]) {
        expect(titles.any((t) => t.startsWith(frame)), isTrue, reason: frame);
      }
    });

    for (final language in AppLanguage.values) {
      for (final MapEntry(key: title, value: marker) in expected.entries) {
        testWidgets('${language.name}: $title opens in its state, and back '
            'returns here', (tester) async {
          final entry = entryOf(title);
          await open(tester, language);
          await openEntry(tester, entry);

          expect(find.byType(NotificationsPage), findsOneWidget);
          expect(
            marker(lookupAppLocalizations(Locale(language.name))),
            findsWidgets,
            reason: title,
          );
          expect(tester.takeException(), isNull);

          await systemBack(tester);
          await settlePreview(tester, animates: false);
          expect(find.byType(NotificationsPreviewPage), findsOneWidget);
          expect(tester.takeException(), isNull);
          expect(
            appAuthOf(tester, NotificationsPreviewPage),
            const AuthState.unauthenticated(),
          );
        });
      }
    }

    testWidgets('every entry fits at text scale 1.3 in Arabic', (
      tester,
    ) async {
      for (final entry in NotificationsPreviewEntry.all) {
        await open(tester, AppLanguage.ar, textScale: 1.3);
        await openEntry(tester, entry);
        expect(tester.takeException(), isNull, reason: entry.title);
        // Another entry needs a fresh app.
        await tester.pumpWidget(const SizedBox.shrink());
        await harness.tearDown();
        harness.setUp();
      }
    });

    testWidgets('N.2: the unread items are under New, the read ones under '
        'Earlier, and the skipped ones are not shown', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, entryOf('N.2 Notifications list'));
      final l10n = lookupAppLocalizations(const Locale('en'));

      expect(find.text(l10n.notificationsGroupNew), findsOneWidget);
      expect(find.text('Document needed'), findsOneWidget);
      expect(find.text("We couldn't reach you"), findsOneWidget);
      // A blank item and one with no id never reach the list.
      expect(find.text('Reminder'), findsNothing);
      await tester.scrollUntilVisible(
        find.text(l10n.notificationsGroupEarlier),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(l10n.notificationsGroupEarlier), findsOneWidget);
    });

    testWidgets('N.11: Try again fails again, and the recovering entry shows '
        'the list', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      await open(tester, AppLanguage.en);
      await openEntry(tester, entryOf('N.11 Notifications error'));
      await tester.tap(find.text(l10n.catalogueTryAgain));
      await tester.pumpAndSettle();
      expect(find.text(l10n.catalogueErrorTitle), findsOneWidget);

      await systemBack(tester);
      await tester.pumpAndSettle();
      await openEntry(tester, entryOf('N.11 Error, then Try again works'));
      await tester.tap(find.text(l10n.catalogueTryAgain));
      await tester.pumpAndSettle();
      expect(find.text(l10n.notificationsGroupNew), findsOneWidget);
    });

    testWidgets('N.12: the offline bar shows, and Try again shows the list '
        'in the recovering entry', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      await open(tester, AppLanguage.en);
      await openEntry(tester, entryOf('N.12 Offline, then Try again works'));
      expect(find.text(l10n.offlineBanner), findsOneWidget);

      await tester.tap(find.text(l10n.catalogueTryAgain));
      await tester.pumpAndSettle();
      expect(find.text(l10n.notificationsGroupNew), findsOneWidget);
      expect(find.text(l10n.offlineBanner), findsNothing);
    });

    testWidgets('N.7: the banner shows above the list, and Turn on hides '
        'it', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      await open(tester, AppLanguage.en);
      await openEntry(tester, entryOf('N.7 Notifications turned off'));
      expect(find.text(l10n.notificationsOffTitle), findsOneWidget);
      expect(find.text(l10n.notificationsGroupNew), findsOneWidget);

      await tester.tap(find.text(l10n.notificationsOffAction));
      await tester.pumpAndSettle();
      expect(find.text(l10n.notificationsOffTitle), findsNothing);
    });

    testWidgets('N.13: the first mark is refused with a note and Retry, and '
        'Retry marks it', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      await open(tester, AppLanguage.en);
      await openEntry(tester, entryOf('N.13 Mark as read fails'));

      await tester.tap(find.text('Document needed'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.notificationsMarkReadFailed), findsOneWidget);

      await tester.tap(find.text(l10n.notificationsMarkReadRetry));
      await tester.pumpAndSettle();
      expect(find.text(l10n.notificationsMarkReadFailed), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final language in AppLanguage.values) {
      testWidgets('${language.name}: N.6 opens the sheet over the page and '
          'its buttons close it', (tester) async {
        final l10n = lookupAppLocalizations(Locale(language.name));
        await open(tester, language, textScale: 1.3);
        final row = previewRow('N.6 Notifications pre-prompt');
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        await tester.tap(row);
        await tester.pumpAndSettle();

        expect(find.byType(PrePromptSheet), findsOneWidget);
        expect(find.text(l10n.notificationsPromptTitle), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(find.text(l10n.notificationsPromptLater));
        await tester.tap(find.text(l10n.notificationsPromptLater));
        await tester.pumpAndSettle();
        expect(find.byType(PrePromptSheet), findsNothing);
        expect(find.byType(NotificationsPreviewPage), findsOneWidget);
      });
    }

    testWidgets('N.8: a push shows the banner, a tap closes it, and the '
        'Arabic one fits at 1.3', (tester) async {
      await open(tester, AppLanguage.ar, textScale: 1.3);
      final row = previewRow('N.8 Push banner');
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsPushBannerPreview), findsOneWidget);
      expect(find.byType(AppPushBanner), findsNothing);

      await tester.tap(find.text('Send a long Arabic push'));
      await tester.pumpAndSettle();
      expect(find.byType(AppPushBanner), findsOneWidget);
      expect(find.text('مستند مطلوب'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(AppPushBanner));
      await tester.pumpAndSettle();
      expect(find.byType(AppPushBanner), findsNothing);

      // One that nobody touches goes by itself after its few seconds.
      await tester.tap(find.text('Send a push'));
      await tester.pump();
      expect(find.byType(AppPushBanner), findsOneWidget);
      await tester.pump(PushBannerHost.visibleFor);
      await tester.pumpAndSettle();
      expect(find.byType(AppPushBanner), findsNothing);
    });

    testWidgets('N.4: Back to Explore closes the entry', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      await open(tester, AppLanguage.en);
      await openEntry(tester, entryOf('N.4 Notifications empty'));
      await tester.tap(find.text(l10n.catalogueBackToExplore));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsPreviewPage), findsOneWidget);
    });
  });
}
