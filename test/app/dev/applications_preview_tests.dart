import 'package:apply_uni_app/app/dev/applications/applications_preview_entry.dart';
import 'package:apply_uni_app/app/dev/applications_preview_page.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/repositories/applications_repository.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/application_details_page.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_card.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_details_skeleton.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/applications_skeleton.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/applied_university_row.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dev_app_harness.dart';
import 'preview_test_helpers.dart';

/// The dev-only Applications previews of spec 007 (T066): every entry opens
/// its real screen in its state, in English and Arabic, without an
/// exception or an overflow, on in-memory stubs. Nothing in the service
/// locator serves them here, so a screen reaching for it would throw, and
/// the app's own `AuthBloc` must stay as it was.
void applicationsPreviewTests(DevAppHarness harness) {
  group('applications', () {
    // The page each entry opens, and what shows it reached its state.
    final expected = <String, (Type, Finder Function(AppLocalizations))>{
      'MA.1 Applications list': (
        ApplicationsPage,
        (_) => find.byType(ApplicationCard),
      ),
      'MA.1 Pull to refresh fails': (
        ApplicationsPage,
        (_) => find.byType(SnackBar),
      ),
      'MA.1 Phone offline': (
        ApplicationsPage,
        (_) => find.byType(OfflineBanner),
      ),
      'MA.2 Application details': (
        ApplicationDetailsPage,
        (_) => find.byType(AppliedUniversityRow),
      ),
      'MA.2 Details, nothing from the catalogue': (
        ApplicationDetailsPage,
        (_) => find.byType(AppliedUniversityRow),
      ),
      'MA.2 Details, long programme name': (
        ApplicationDetailsPage,
        (_) => find.byType(AppliedUniversityRow),
      ),
      'MA.2 Details, loading': (
        ApplicationDetailsPage,
        (_) => find.byType(ApplicationDetailsSkeleton),
      ),
      'MA.2 Details, error': (
        ApplicationDetailsPage,
        (l) => find.text(l.applicationsErrorTitle),
      ),
      'MA.2 Details, offline': (
        ApplicationDetailsPage,
        (l) => find.text(l.applicationsOfflineTitle),
      ),
      'MA.3 Applications empty': (
        ApplicationsPage,
        (l) => find.text(l.applicationsEmptyTitle),
      ),
      'MA.4 Applications loading': (
        ApplicationsPage,
        (_) => find.byType(ApplicationsSkeleton),
      ),
      'MA.5 Applications error': (
        ApplicationsPage,
        (l) => find.text(l.applicationsErrorTitle),
      ),
      'MA.6 Applications offline': (
        ApplicationsPage,
        (l) => find.text(l.applicationsOfflineTitle),
      ),
      'MA.7 Application not found': (
        ApplicationDetailsPage,
        (l) => find.text(l.applicationsNotFoundTitle),
      ),
      'MA.7 Not found, the id is not a number': (
        ApplicationDetailsPage,
        (l) => find.text(l.applicationsNotFoundTitle),
      ),
    };

    Future<void> open(
      WidgetTester tester,
      AppLanguage language, {
      double textScale = 1,
    }) => openPreviewPage(
      tester,
      harness,
      const ApplicationsPreviewPage(),
      type: ApplicationsPreviewPage,
      language: language,
      textScale: textScale,
    );

    Future<void> openEntry(WidgetTester tester, ApplicationsPreviewEntry e) =>
        openPreviewEntry(tester, e.title, animates: e.animates);

    ApplicationsPreviewEntry entryOf(String title) =>
        ApplicationsPreviewEntry.all.firstWhere((e) => e.title == title);

    testWidgets('Dev tools links to it', (tester) async {
      final router = await harness.pump(tester);
      router.go('/dev');
      await tester.pumpAndSettle();
      final row = previewRow('Applications screens');
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationsPreviewPage), findsOneWidget);
      expect(locationOf(router), '/dev/applications');
    });

    test("the student's own applications are not in the service locator", () {
      expect(sl.isRegistered<ApplicationsRepository>(), isFalse);
    });

    test('every frame is covered, every entry is checked, titles are '
        'unique', () {
      expect(expected.keys, [
        for (final e in ApplicationsPreviewEntry.all) e.title,
      ]);
      final titles = expected.keys.toList();
      expect(titles.toSet(), hasLength(titles.length));
      for (var n = 1; n <= 7; n++) {
        expect(
          titles.any((title) => title.startsWith('MA.$n ')),
          isTrue,
          reason: 'MA.$n',
        );
      }
    });

    for (final language in AppLanguage.values) {
      for (final MapEntry(key: title, value: (page, marker))
          in expected.entries) {
        testWidgets('${language.name}: $title opens in its state, and back '
            'returns here', (tester) async {
          final entry = entryOf(title);
          await open(tester, language);
          await openEntry(tester, entry);

          expect(find.byType(page), findsWidgets);
          expect(
            marker(lookupAppLocalizations(Locale(language.name))),
            findsWidgets,
            reason: title,
          );
          expect(tester.takeException(), isNull);

          await systemBack(tester);
          await settlePreview(tester, animates: false);
          expect(find.byType(ApplicationsPreviewPage), findsOneWidget);
          expect(tester.takeException(), isNull);
          expect(
            appAuthOf(tester, ApplicationsPreviewPage),
            const AuthState.unauthenticated(),
          );
        });
      }
    }

    testWidgets('every entry fits at text scale 1.3 in Arabic', (
      tester,
    ) async {
      for (final entry in ApplicationsPreviewEntry.all) {
        await open(tester, AppLanguage.ar, textScale: 1.3);
        await openEntry(tester, entry);
        expect(tester.takeException(), isNull, reason: entry.title);
        // Another entry needs a fresh app.
        await tester.pumpWidget(const SizedBox.shrink());
        await harness.tearDown();
        harness.setUp();
      }
    });

    testWidgets('MA.1: four cards, and a card opens its application', (
      tester,
    ) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, entryOf('MA.1 Applications list'));
      expect(find.byType(ApplicationCard), findsNWidgets(4));

      await tester.tap(find.byType(ApplicationCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationDetailsPage), findsOneWidget);
      expect(find.byType(AppliedUniversityRow), findsNWidgets(3));
    });

    testWidgets('MA.2: a university opens a dead end that says where it goes, '
        'and back returns', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, entryOf('MA.2 Application details'));

      await tester.tap(find.byType(AppliedUniversityRow).first);
      await tester.pumpAndSettle();
      expect(find.text('Not in the preview'), findsOneWidget);
      expect(find.textContaining('/explore/university/'), findsOneWidget);

      await tapBack(tester);
      expect(find.byType(ApplicationDetailsPage), findsOneWidget);
    });

    testWidgets('MA.7: Go to Applications shows the list', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, entryOf('MA.7 Application not found'));

      await tester.tap(
        find.text(
          lookupAppLocalizations(
            const Locale('en'),
          ).applicationsGoToApplications,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationsPage), findsOneWidget);
      expect(find.byType(ApplicationCard), findsNWidgets(4));
    });

    testWidgets('MA.3: Explore programmes closes the entry', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, entryOf('MA.3 Applications empty'));

      await tester.tap(
        find.text(
          lookupAppLocalizations(const Locale('en')).applicationsEmptyAction,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationsPreviewPage), findsOneWidget);
    });
  });
}
