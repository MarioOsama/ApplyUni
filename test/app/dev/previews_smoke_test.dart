import 'dart:async';
import 'dart:io';

import 'package:apply_uni_app/app/dev/apply/apply_preview_entry.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_kit.dart';
import 'package:apply_uni_app/app/dev/apply_preview_page.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:apply_uni_app/app/dev/compare/compare_preview_entry.dart';
import 'package:apply_uni_app/app/dev/compare_preview_page.dart';
import 'package:apply_uni_app/app/dev/saved/saved_preview_entry.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_dead_end.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_scenario.dart';
import 'package:apply_uni_app/app/dev/saved_preview_page.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/widgets/src/country_row_skeleton.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/application_sent_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/apply_form_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/pick_universities_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/already_applied_notice.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/documents_needed_notice.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/in_application_card.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/offerings_limit_note.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/pick_universities_loading.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_sheet.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/send_failed_banner.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/domain/repositories/comparison_repository.dart';
import 'package:apply_uni_app/features/compare/presentation/pages/compare_page.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_add_programme_button.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_button.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_header_cell.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_needs_more_view.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_remove_button.dart';
import 'package:apply_uni_app/features/saved/data/saved_store.dart';
import 'package:apply_uni_app/features/saved/domain/repositories/saved_repository.dart';
import 'package:apply_uni_app/features/saved/presentation/pages/saved_page.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/heart_button.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_compare_bar.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_row.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_skeleton.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'applications_preview_tests.dart';
import 'dev_app_harness.dart';
import 'documents_preview_tests.dart';

Finder _row(String title) => find.byWidgetPredicate(
  (widget) => widget is AppListRow && widget.title == title,
  description: 'AppListRow "$title"',
);

// Android's back, which the app's router answers.
Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.navigation.name,
    SystemChannels.navigation.codec.encodeMethodCall(
      const MethodCall('popRoute'),
    ),
    (_) {},
  );
}

final AppLocalizations _enStrings = lookupAppLocalizations(const Locale('en'));

// The Saved and Compare entries' placeholders and spinner shimmer for ever,
// so those never settle.
Future<void> _settleScenario(
  WidgetTester tester,
  PreviewScenario scenario,
) async {
  final animates =
      scenario.list == PreviewList.loading ||
      (scenario.action == PreviewAction.pickAndCompare &&
          scenario.catalogue == PreviewReply.loading);
  if (animates) {
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  } else {
    await tester.pumpAndSettle();
  }
}

// The app's session, read from a page of the preview.
AuthState _authOf(WidgetTester tester, Type page) => tester
    .element(find.byType(page, skipOffstage: false))
    .read<AuthBloc>()
    .state;

/// The dev-only previews of spec 006 (T079): every entry of the Apply,
/// Saved and Compare screens opens its real screen in its state without
/// an exception or an overflow, on in-memory stubs. Nothing in the
/// service locator serves them here, so a screen reaching for it would
/// throw, and the app's own `AuthBloc` must stay as it was.
void main() {
  final harness = DevAppHarness();

  // The real names of the app's countries, read from the file: the asset
  // bundle is not served under the tests' fake clock.
  final names = CountryCatalog.fromJson(
    File('assets/data/countries.json').readAsStringSync(),
  );

  setUp(() {
    harness.setUp();
    ApplyPreviewKit.loadCountryNames = () async => names;
  });
  tearDown(() async {
    ApplyPreviewKit.loadCountryNames = () => CountryCatalog.load(rootBundle);
    await harness.tearDown();
  });

  group('apply', () {
    const pageOf = {
      ApplyPreviewScreen.programme: ProgrammeDetailsPage,
      ApplyPreviewScreen.university: UniversityDetailsPage,
      ApplyPreviewScreen.pick: PickUniversitiesPage,
      ApplyPreviewScreen.form: ApplyFormPage,
      ApplyPreviewScreen.review: ReviewPage,
      ApplyPreviewScreen.sent: ApplicationSentPage,
    };

    // What shows that an entry reached its state, beside its page.
    const markers = <String, Type>{
      'AP.2 Switch programme, some kept': AppConfirmSheet,
      'AP.2 Switch programme, none kept': AppConfirmSheet,
      'AP.5 Selection bar, in application': InApplicationCard,
      'AP.5 Selection bar, other university': SelectionBar,
      'AP.6 Your application (3)': SelectionSheet,
      'AP.6 Your application (5)': SelectionSheet,
      'AP.6 Your application (1)': SelectionSheet,
      'G.3 Sign in to apply': AppAccountPromptSheet,
      'AP.4 Pick universities, limit': OfferingsLimitNote,
      'AP.3 Pick universities, loading': PickUniversitiesLoading,
      'AP.3 Pick universities, error': AppErrorState,
      'AP.3 Pick universities, offline': AppOfflineState,
      'AP.8 Apply form, validation': AppBanner,
      'AP.8 Apply form, phone missing': AppBanner,
      'AP.8 Apply form, server rejected': AppBanner,
      'AP.7 token-drawn: country sheet, names only':
          AppCountryCodeSheet<String>,
      'AP.7 token-drawn: country sheet, loading': CountryRowSkeletons,
      'AP.7 token-drawn: country sheet, error': AppErrorState,
      'AP.7 token-drawn: country sheet, offline': AppOfflineState,
      'AP.8 Apply form, phone’s country not listed': AppBanner,
      'AP.8 Apply form, country rejected': AppBanner,
      'AP.9 Review, already applied': AlreadyAppliedNotice,
      'AP.9 token-drawn: documents needed, both': DocumentsNeededNotice,
      'AP.9 token-drawn: documents needed, passport': DocumentsNeededNotice,
      'AP.9 token-drawn: documents needed, attachment': DocumentsNeededNotice,
      'AP.11 Review, send failed': SendFailedBanner,
      'AP.12 Review, offline': SendFailedBanner,
    };

    Future<void> openPreview(
      WidgetTester tester,
      AppLanguage language, {
      double textScale = 1,
    }) async {
      await harness.pump(tester, language: language, textScale: textScale);
      // Not awaited: it completes when the page pops.
      unawaited(
        AppRouter.rootNavigatorKey.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const ApplyPreviewPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ApplyPreviewPage), findsOneWidget);
    }

    // The placeholders and the send's spinner never settle.
    Future<void> settle(WidgetTester tester, ApplyPreviewEntry entry) async {
      if (entry.animates) {
        for (var frame = 0; frame < 20; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      } else {
        await tester.pumpAndSettle();
      }
    }

    Future<void> openEntry(
      WidgetTester tester,
      ApplyPreviewEntry entry,
    ) async {
      final row = _row(entry.title);
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await settle(tester, entry);
    }

    AuthState appAuth(WidgetTester tester) => tester
        .element(find.byType(ApplyPreviewPage, skipOffstage: false))
        .read<AuthBloc>()
        .state;

    testWidgets('Dev tools links to it', (tester) async {
      final router = await harness.pump(tester);
      router.go('/dev');
      await tester.pumpAndSettle();
      final row = _row('Apply screens');
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(ApplyPreviewPage), findsOneWidget);
      expect(locationOf(router), '/dev/apply');
    });

    test("the app's selection is not in the service locator", () {
      expect(sl.isRegistered<SelectionStore>(), isFalse);
    });

    test('every frame is covered, and titles are unique', () {
      final titles = [for (final e in ApplyPreviewEntry.all) e.title];
      expect(titles.toSet(), hasLength(titles.length));
      for (var n = 1; n <= 13; n++) {
        expect(
          titles.any((title) => title.startsWith('AP.$n ')),
          isTrue,
          reason: 'AP.$n',
        );
      }
      expect(titles.any((title) => title.startsWith('G.3 ')), isTrue);
    });

    for (final language in AppLanguage.values) {
      for (final entry in ApplyPreviewEntry.all) {
        testWidgets('${language.name}: ${entry.title} opens without an '
            'exception, and back returns here', (tester) async {
          await openPreview(tester, language);
          await openEntry(tester, entry);

          if (entry.programmeGone) {
            // Review leaves for Explore, which closes the entry (FR-034).
            expect(find.byType(ApplyPreviewPage), findsOneWidget);
          } else {
            expect(find.byType(pageOf[entry.screen]!), findsWidgets);
          }
          final marker = markers[entry.title];
          if (marker != null) {
            expect(
              find.byWidgetPredicate((w) => w.runtimeType == marker),
              findsWidgets,
              reason: '$marker on ${entry.title}',
            );
          }
          expect(tester.takeException(), isNull);

          // Review is locked while it sends: the entry is left with the
          // test's own teardown.
          if (!entry.locksBack) {
            // A sheet closes first.
            for (var back = 0; back < 3; back++) {
              if (find.byType(ApplyPreviewPage).evaluate().isNotEmpty) break;
              await _systemBack(tester);
              await settle(tester, entry);
            }
            expect(find.byType(ApplyPreviewPage), findsOneWidget);
            expect(appAuth(tester), const AuthState.unauthenticated());
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    group('states that are told apart in English', () {
      final en = lookupAppLocalizations(const Locale('en'));
      Future<void> open(WidgetTester tester, String title) async {
        await openPreview(tester, AppLanguage.en);
        await openEntry(
          tester,
          ApplyPreviewEntry.all.firstWhere((e) => e.title == title),
        );
      }

      testWidgets('no mark without a duplicate', (tester) async {
        await open(tester, 'AP.9 Review');
        expect(find.byType(AlreadyAppliedNotice), findsNothing);
        // The universities the gone entry removes are there to begin with.
        expect(find.textContaining('UCSI'), findsOneWidget);
      });

      testWidgets('documents needed: each wording, and Send is unavailable', (
        tester,
      ) async {
        for (final (title, wording) in [
          (
            'AP.9 token-drawn: documents needed, both',
            en.applyDocumentsMissingBoth,
          ),
          (
            'AP.9 token-drawn: documents needed, passport',
            en.applyDocumentsMissingPassport,
          ),
          (
            'AP.9 token-drawn: documents needed, attachment',
            en.applyDocumentsMissingAttachment,
          ),
        ]) {
          await open(tester, title);
          expect(find.text(wording), findsOneWidget, reason: title);
          final send = find.widgetWithText(AppButton, en.applySendTo(3));
          expect(
            tester.widget<AppButton>(send).onPressed,
            isNull,
            reason: title,
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await harness.tearDown();
          harness.setUp();
        }
      });

      testWidgets('a failed duplicate check marks nothing', (tester) async {
        await open(tester, 'AP.9 Review, duplicate check failed');
        expect(find.byType(AlreadyAppliedNotice), findsNothing);
      });

      testWidgets('the country field starts on the phone’s country (EG)', (
        tester,
      ) async {
        await open(tester, 'AP.7 Apply form, country (starts on the phone’s)');
        final field = tester.widget<AppSelectField>(
          find.byType(AppSelectField),
        );
        expect(field.value, 'Egypt');
        expect(find.byType(AppBanner), findsNothing);
      });

      testWidgets(
        'the sheet lists the server’s countries by name, in the shown '
        'language',
        (tester) async {
          await open(tester, 'AP.7 token-drawn: country sheet, names only');
          expect(find.text(en.applyCountrySheetTitle), findsOneWidget);
          // The list is lazy: the first rows are Bahrain and Canada.
          expect(find.text('Bahrain'), findsOneWidget);
          expect(find.text('Serbia'), findsNothing);
        },
      );

      testWidgets('the error sheet has Try again', (tester) async {
        await open(tester, 'AP.7 token-drawn: country sheet, error');
        expect(find.text(en.applyCountriesLoadError), findsOneWidget);
        expect(find.text(en.catalogueTryAgain), findsOneWidget);
      });

      testWidgets('a +381 phone: the field is empty and says to choose', (
        tester,
      ) async {
        await open(tester, 'AP.8 Apply form, phone’s country not listed');
        expect(
          tester.widget<AppSelectField>(find.byType(AppSelectField)).value,
          isNull,
        );
        expect(find.text(en.applyErrorCountry), findsOneWidget);
        expect(find.text(en.applyFixCount(1)), findsOneWidget);
      });

      testWidgets('the rejected country says to choose again', (tester) async {
        await open(tester, 'AP.8 Apply form, country rejected');
        expect(find.text(en.applyErrorCountryRejected), findsOneWidget);
        expect(find.text(en.applyFixCount(1)), findsOneWidget);
      });

      testWidgets('Review’s country row shows the seeded pick', (tester) async {
        await open(tester, 'AP.9 Review, country row');
        expect(find.text(en.applyCountry), findsOneWidget);
        expect(find.text(isolate('Saudi Arabia')), findsOneWidget);
      });

      testWidgets('another university has no card', (tester) async {
        await open(tester, 'AP.5 Selection bar, other university');
        expect(find.text(en.applyInApplication), findsNothing);
      });

      // One university is removed, so the notice names it (Maro,
      // 2026-11-12: name one, count many); its row is gone.
      testWidgets('universities gone: UCSI is removed and named', (
        tester,
      ) async {
        await open(tester, 'AP.9 Review, universities gone');
        expect(
          find.text(en.leftCatalogueNotice(ltr('UCSI'))),
          findsOneWidget,
        );
        expect(find.text(isolate('UCSI')), findsNothing);
        expect(find.byType(ReviewPage), findsOneWidget);
      });

      // The notice is a snackbar, gone by the time the page settles.
      testWidgets('programme left the catalogue: Review is left', (
        tester,
      ) async {
        await open(tester, 'AP.9 token-drawn: programme left the catalogue');
        expect(find.byType(ReviewPage), findsNothing);
        expect(find.byType(ApplyPreviewPage), findsOneWidget);
      });

      testWidgets('sending locks Send', (tester) async {
        await open(tester, 'AP.10 Review, sending');
        expect(find.text(en.applyTryAgain), findsNothing);
        expect(find.byType(SendFailedBanner), findsNothing);
      });
    });

    testWidgets('every entry fits at text scale 1.3 in Arabic', (
      tester,
    ) async {
      for (final entry in ApplyPreviewEntry.all) {
        await openPreview(tester, AppLanguage.ar, textScale: 1.3);
        await openEntry(tester, entry);
        expect(tester.takeException(), isNull, reason: entry.title);
        // Another entry needs a fresh app.
        await tester.pumpWidget(const SizedBox.shrink());
        await harness.tearDown();
        harness.setUp();
      }
    });
  });

  group('saved', () {
    Future<void> openPreview(
      WidgetTester tester,
      AppLanguage language, {
      double textScale = 1,
    }) async {
      await harness.pump(tester, language: language, textScale: textScale);
      // Not awaited: it completes when the page pops.
      unawaited(
        AppRouter.rootNavigatorKey.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const SavedPreviewPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SavedPreviewPage), findsOneWidget);
    }

    Future<void> openEntry(
      WidgetTester tester,
      SavedPreviewEntry entry,
    ) async {
      final row = _row(entry.title);
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await _settleScenario(tester, entry.scenario);
    }

    // The page each entry opens, and what shows that it is in its state.
    final expected =
        <SavedPreviewEntry, (Type, Finder Function(AppLocalizations))>{
          SavedPreviewEntry.list: (SavedPage, (_) => find.byType(SavedRow)),
          SavedPreviewEntry.one: (SavedPage, (_) => find.byType(SavedRow)),
          SavedPreviewEntry.pending: (SavedPage, (_) => find.byType(SavedRow)),
          SavedPreviewEntry.empty: (
            SavedPage,
            (_) => find.byType(AppEmptyState),
          ),
          SavedPreviewEntry.loading: (
            SavedPage,
            (_) => find.byType(SavedSkeleton),
          ),
          SavedPreviewEntry.error: (
            SavedPage,
            (l) => find.text(l.savedErrorTitle),
          ),
          SavedPreviewEntry.offline: (
            SavedPage,
            (l) => find.text(l.savedOfflineTitle),
          ),
          SavedPreviewEntry.phoneOffline: (
            SavedPage,
            (_) => find.byType(OfflineBanner),
          ),
          SavedPreviewEntry.removed: (
            SavedPage,
            (l) => find.text(l.savedRemoved),
          ),
          SavedPreviewEntry.undoGone: (
            SavedPage,
            (l) => find.text(l.savedRemoved),
          ),
          SavedPreviewEntry.removeFailed: (
            SavedPage,
            (l) => find.text(l.savedRemoveFailed),
          ),
          SavedPreviewEntry.undoFailed: (
            SavedPage,
            (l) => find.text(l.savedRemoved),
          ),
          SavedPreviewEntry.removeOffline: (
            SavedPage,
            (l) => find.text(l.offlineBanner),
          ),
          SavedPreviewEntry.refreshFails: (
            SavedPage,
            (_) => find.byType(SavedRow),
          ),
          SavedPreviewEntry.pick: (
            SavedPage,
            (_) => find.byType(SavedCompareBar),
          ),
          SavedPreviewEntry.pickTwo: (
            SavedPage,
            (l) => find.text(l.savedCompareCount(2)),
          ),
          SavedPreviewEntry.pickThree: (
            SavedPage,
            (l) => find.text(l.savedCompareCount(3)),
          ),
          SavedPreviewEntry.comparing: (
            SavedPage,
            (_) => find.byType(SavedCompareBar),
          ),
          SavedPreviewEntry.compareFailed: (
            SavedPage,
            (_) => find.byType(SnackBar),
          ),
          SavedPreviewEntry.compareOffline: (
            SavedPage,
            (l) => find.text(l.offlineBanner),
          ),
          SavedPreviewEntry.compareGone: (
            SavedPage,
            (l) => find.text(l.savedCompareCount(2)),
          ),
          SavedPreviewEntry.hearted: (
            ProgrammeDetailsPage,
            (l) => find.text(l.savedAdded),
          ),
          SavedPreviewEntry.heartLive: (
            ProgrammeDetailsPage,
            (_) => find.byType(HeartButton),
          ),
          SavedPreviewEntry.heartFailed: (
            ProgrammeDetailsPage,
            (l) => find.text(l.savedSaveFailed),
          ),
          SavedPreviewEntry.heartOffline: (
            ProgrammeDetailsPage,
            (l) => find.text(l.offlineBanner),
          ),
          SavedPreviewEntry.heartGone: (
            ProgrammeDetailsPage,
            (_) => find.byType(SnackBar),
          ),
          SavedPreviewEntry.guestSheet: (
            ProgrammeDetailsPage,
            (_) => find.byType(AppAccountPromptSheet),
          ),
          SavedPreviewEntry.guestHeart: (
            ProgrammeDetailsPage,
            (_) => find.byType(HeartButton),
          ),
        };

    testWidgets('Dev tools links to it', (tester) async {
      final router = await harness.pump(tester);
      router.go('/dev');
      await tester.pumpAndSettle();
      final row = _row('Saved screens');
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(SavedPreviewPage), findsOneWidget);
      expect(locationOf(router), AppRoutes.devSavedPath);
    });

    test("the student's own Saved list is not in the service locator", () {
      expect(sl.isRegistered<SavedRepository>(), isFalse);
      expect(sl.isRegistered<SavedStore>(), isFalse);
    });

    test('every frame is covered, every entry is checked, titles are '
        'unique', () {
      expect(expected.keys, SavedPreviewEntry.values);
      final titles = [for (final e in SavedPreviewEntry.values) e.title];
      expect(titles.toSet(), hasLength(titles.length));
      for (var n = 1; n <= 9; n++) {
        expect(
          titles.any((title) => title.startsWith('F.$n ')),
          isTrue,
          reason: 'F.$n',
        );
      }
    });

    for (final language in AppLanguage.values) {
      for (final MapEntry(key: entry, value: (page, marker))
          in expected.entries) {
        testWidgets('${language.name}: ${entry.title} opens in its state, '
            'and back returns here', (tester) async {
          await openPreview(tester, language);
          await openEntry(tester, entry);

          expect(find.byType(page), findsWidgets);
          expect(
            marker(lookupAppLocalizations(Locale(language.name))),
            findsWidgets,
            reason: entry.title,
          );
          expect(tester.takeException(), isNull);

          // A sheet, and F.2's pick mode, close before the entry does.
          for (var back = 0; back < 3; back++) {
            if (find.byType(SavedPreviewPage).evaluate().isNotEmpty) break;
            await _systemBack(tester);
            await _settleScenario(tester, entry.scenario);
          }
          expect(find.byType(SavedPreviewPage), findsOneWidget);
          expect(tester.takeException(), isNull);
          expect(
            _authOf(tester, SavedPreviewPage),
            const AuthState.unauthenticated(),
          );
        });
      }
    }

    testWidgets('every entry fits at text scale 1.3 in Arabic', (
      tester,
    ) async {
      for (final entry in SavedPreviewEntry.values) {
        await openPreview(tester, AppLanguage.ar, textScale: 1.3);
        await openEntry(tester, entry);
        expect(tester.takeException(), isNull, reason: entry.title);
        // Another entry needs a fresh app.
        await tester.pumpWidget(const SizedBox.shrink());
        await harness.tearDown();
        harness.setUp();
      }
    });

    testWidgets('Undo brings the removed row back', (tester) async {
      await openPreview(tester, AppLanguage.en);
      await openEntry(tester, SavedPreviewEntry.removed);
      expect(find.byType(SavedRow), findsNWidgets(3));

      await tester.tap(find.text(_enStrings.savedUndo));
      await tester.pumpAndSettle();
      expect(find.byType(SavedRow), findsNWidgets(4));
    });

    testWidgets('F.2: Compare opens the comparison of the two ticked, and '
        'back returns to the picks', (tester) async {
      await openPreview(tester, AppLanguage.en);
      await openEntry(tester, SavedPreviewEntry.pickTwo);

      await tester.tap(find.text(_enStrings.savedCompareCount(2)));
      await tester.pumpAndSettle();
      expect(find.byType(ComparePage), findsOneWidget);
      expect(find.byType(CompareHeaderCell), findsNWidgets(2));

      await tester.tap(find.bySemanticsLabel(_enStrings.actionBack).first);
      await tester.pumpAndSettle();
      expect(find.byType(ComparePage), findsNothing);
      expect(find.byType(SavedPage), findsOneWidget);
    });

    testWidgets('F.2: a pick that left the catalogue opens C.6 with the '
        'one that is left', (tester) async {
      await openPreview(tester, AppLanguage.en);
      await openEntry(tester, SavedPreviewEntry.compareGone);

      await tester.tap(find.text(_enStrings.savedCompareCount(2)));
      await tester.pumpAndSettle();
      expect(find.byType(CompareNeedsMoreView), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets("F.9: the sheet's Sign in is a link out of the preview", (
      tester,
    ) async {
      await openPreview(tester, AppLanguage.en);
      await openEntry(tester, SavedPreviewEntry.guestSheet);

      await tester.tap(find.text(_enStrings.guestPromptSignIn));
      await tester.pumpAndSettle();
      expect(find.byType(PreviewDeadEnd), findsOneWidget);
      expect(find.textContaining(AppRoutes.signInPath), findsOneWidget);
      expect(
        _authOf(tester, SavedPreviewPage),
        const AuthState.unauthenticated(),
      );
    });
  });

  group('compare', () {
    Future<void> openPreview(
      WidgetTester tester,
      AppLanguage language, {
      double textScale = 1,
    }) async {
      await harness.pump(tester, language: language, textScale: textScale);
      // Not awaited: it completes when the page pops.
      unawaited(
        AppRouter.rootNavigatorKey.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const ComparePreviewPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ComparePreviewPage), findsOneWidget);
    }

    Future<void> openEntry(
      WidgetTester tester,
      ComparePreviewEntry entry,
    ) async {
      final row = _row(entry.title);
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await _settleScenario(tester, entry.scenario);
    }

    final expected =
        <ComparePreviewEntry, (Type, Finder Function(AppLocalizations))>{
          ComparePreviewEntry.three: (
            ComparePage,
            (_) => find.byType(CompareHeaderCell),
          ),
          ComparePreviewEntry.differences: (
            ComparePage,
            (_) => find.byType(CompareHeaderCell),
          ),
          ComparePreviewEntry.two: (
            ComparePage,
            (_) => find.byType(CompareAddProgrammeButton),
          ),
          ComparePreviewEntry.gone: (ComparePage, (_) => find.byType(SnackBar)),
          ComparePreviewEntry.offline: (
            ComparePage,
            (_) => find.byType(CompareHeaderCell),
          ),
          ComparePreviewEntry.refreshFails: (
            ComparePage,
            (_) => find.byType(CompareHeaderCell),
          ),
          ComparePreviewEntry.needsMoreNone: (
            ComparePage,
            (_) => find.byType(CompareNeedsMoreView),
          ),
          ComparePreviewEntry.needsMoreOne: (
            ComparePage,
            (_) => find.byType(CompareNeedsMoreView),
          ),
          ComparePreviewEntry.needsMoreGuest: (
            ComparePage,
            (_) => find.byType(CompareNeedsMoreView),
          ),
          ComparePreviewEntry.buttonEmpty: (
            ProgrammeDetailsPage,
            (_) => find.byType(CompareButton),
          ),
          ComparePreviewEntry.buttonFilled: (
            ProgrammeDetailsPage,
            (_) => find.byType(CompareButton),
          ),
          ComparePreviewEntry.added: (
            ProgrammeDetailsPage,
            (l) => find.text(l.compareAdded(2)),
          ),
          ComparePreviewEntry.addedThird: (
            ProgrammeDetailsPage,
            (l) => find.text(l.compareAdded(3)),
          ),
          ComparePreviewEntry.full: (
            ProgrammeDetailsPage,
            (l) => find.text(l.compareFull),
          ),
          ComparePreviewEntry.removed: (
            ProgrammeDetailsPage,
            (l) => find.text(l.compareRemoved),
          ),
        };

    testWidgets('Dev tools links to it', (tester) async {
      final router = await harness.pump(tester);
      router.go('/dev');
      await tester.pumpAndSettle();
      final row = _row('Compare screens');
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(ComparePreviewPage), findsOneWidget);
      expect(locationOf(router), AppRoutes.devComparePath);
    });

    test("the student's own comparison is not in the service locator", () {
      expect(sl.isRegistered<ComparisonRepository>(), isFalse);
      expect(sl.isRegistered<ComparisonStore>(), isFalse);
    });

    test('every frame is covered, every entry is checked, titles are '
        'unique', () {
      expect(expected.keys, ComparePreviewEntry.values);
      final titles = [for (final e in ComparePreviewEntry.values) e.title];
      expect(titles.toSet(), hasLength(titles.length));
      for (var n = 1; n <= 6; n++) {
        expect(
          titles.any((title) => title.startsWith('C.$n ')),
          isTrue,
          reason: 'C.$n',
        );
      }
    });

    for (final language in AppLanguage.values) {
      for (final MapEntry(key: entry, value: (page, marker))
          in expected.entries) {
        testWidgets('${language.name}: ${entry.title} opens in its state, '
            'and back returns here', (tester) async {
          await openPreview(tester, language);
          await openEntry(tester, entry);

          expect(find.byType(page), findsWidgets);
          expect(
            marker(lookupAppLocalizations(Locale(language.name))),
            findsWidgets,
            reason: entry.title,
          );
          expect(tester.takeException(), isNull);

          await _systemBack(tester);
          await _settleScenario(tester, entry.scenario);
          expect(find.byType(ComparePreviewPage), findsOneWidget);
          expect(tester.takeException(), isNull);
          expect(
            _authOf(tester, ComparePreviewPage),
            const AuthState.unauthenticated(),
          );
        });
      }
    }

    testWidgets('every entry fits at text scale 1.3 in Arabic', (
      tester,
    ) async {
      for (final entry in ComparePreviewEntry.values) {
        await openPreview(tester, AppLanguage.ar, textScale: 1.3);
        await openEntry(tester, entry);
        expect(tester.takeException(), isNull, reason: entry.title);
        // Another entry needs a fresh app.
        await tester.pumpWidget(const SizedBox.shrink());
        await harness.tearDown();
        harness.setUp();
      }
    });

    testWidgets('C.1: removing a column leaves two, and removing another '
        'leaves C.6', (tester) async {
      await openPreview(tester, AppLanguage.en);
      await openEntry(tester, ComparePreviewEntry.three);
      expect(find.byType(CompareHeaderCell), findsNWidgets(3));

      await tester.tap(find.byType(CompareRemoveButton).first);
      await tester.pumpAndSettle();
      expect(find.byType(CompareHeaderCell), findsNWidgets(2));

      await tester.tap(find.byType(CompareRemoveButton).first);
      await tester.pumpAndSettle();
      expect(find.byType(CompareNeedsMoreView), findsOneWidget);
    });

    testWidgets('C.6: a guest is not offered Open Saved, a student is', (
      tester,
    ) async {
      await openPreview(tester, AppLanguage.en);
      await openEntry(tester, ComparePreviewEntry.needsMoreGuest);
      expect(find.text(_enStrings.compareOpenSaved), findsNothing);

      await _systemBack(tester);
      await tester.pumpAndSettle();
      await openEntry(tester, ComparePreviewEntry.needsMoreOne);
      expect(find.text(_enStrings.compareOpenSaved), findsOneWidget);
    });

    testWidgets('C.4: View opens the comparison with the programme added', (
      tester,
    ) async {
      await openPreview(tester, AppLanguage.en);
      await openEntry(tester, ComparePreviewEntry.added);

      await tester.tap(find.text(_enStrings.compareView));
      await tester.pumpAndSettle();
      expect(find.byType(ComparePage), findsOneWidget);
      expect(find.byType(CompareHeaderCell), findsNWidgets(2));
    });
  });

  applicationsPreviewTests(harness);
  documentsPreviewTests(harness);
}
