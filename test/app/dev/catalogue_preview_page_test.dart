import 'dart:async';

import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_dead_end.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_entry.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:apply_uni_app/app/dev/catalogue_preview_page.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/all_fields_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/apply_placeholder_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/field_results_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/universities_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_programmes_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/apply_placeholder_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/fee_card.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_grid.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_tile_grid.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_university_card.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/universities_list_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_details_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_header.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_programmes_skeleton.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dev_app_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

String _baseName(Type type) => '$type'.split('<').first;

Finder _row(String title) => find.byWidgetPredicate(
  (widget) => widget is AppListRow && widget.title == title,
  description: 'AppListRow "$title"',
);

/// What shows that each entry opened its page in its state.
const Map<CataloguePreviewEntry, (Type, Type)> _expected = {
  CataloguePreviewEntry.explore: (ExplorePage, FieldGrid),
  CataloguePreviewEntry.exploreLoading: (ExplorePage, CatalogueSkeleton),
  CataloguePreviewEntry.exploreOffline: (ExplorePage, AppOfflineState),
  CataloguePreviewEntry.exploreError: (ExplorePage, AppErrorState),
  CataloguePreviewEntry.universities: (UniversitiesPage, UniversitiesListView),
  CataloguePreviewEntry.searchResults: (
    UniversitiesPage,
    UniversitiesListView,
  ),
  CataloguePreviewEntry.searchNoResults: (UniversitiesPage, AppEmptyState),
  CataloguePreviewEntry.emptyCatalogue: (UniversitiesPage, AppEmptyState),
  CataloguePreviewEntry.universitiesLoading: (
    UniversitiesPage,
    CatalogueSkeleton,
  ),
  CataloguePreviewEntry.universitiesError: (UniversitiesPage, AppErrorState),
  CataloguePreviewEntry.universitiesOffline: (
    UniversitiesPage,
    AppOfflineState,
  ),
  CataloguePreviewEntry.field: (FieldResultsPage, FieldUniversityCard),
  CataloguePreviewEntry.fieldNoResults: (FieldResultsPage, AppEmptyState),
  CataloguePreviewEntry.fieldLoading: (FieldResultsPage, CatalogueSkeleton),
  CataloguePreviewEntry.fieldError: (FieldResultsPage, AppErrorState),
  CataloguePreviewEntry.fieldOffline: (FieldResultsPage, AppOfflineState),
  CataloguePreviewEntry.fields: (AllFieldsPage, FieldTileGrid),
  CataloguePreviewEntry.fieldsEmpty: (AllFieldsPage, AppEmptyState),
  CataloguePreviewEntry.fieldsLoading: (AllFieldsPage, CatalogueSkeleton),
  CataloguePreviewEntry.fieldsError: (AllFieldsPage, AppErrorState),
  CataloguePreviewEntry.fieldsOffline: (AllFieldsPage, AppOfflineState),
  CataloguePreviewEntry.university: (UniversityDetailsPage, UniversityHeader),
  CataloguePreviewEntry.universityBare: (
    UniversityDetailsPage,
    UniversityHeader,
  ),
  CataloguePreviewEntry.levelSheet: (UniversityDetailsPage, AppPickerSheet),
  CataloguePreviewEntry.universityLoading: (
    UniversityDetailsPage,
    UniversityDetailsSkeleton,
  ),
  CataloguePreviewEntry.universityError: (UniversityDetailsPage, AppErrorState),
  CataloguePreviewEntry.universityOffline: (
    UniversityDetailsPage,
    AppOfflineState,
  ),
  CataloguePreviewEntry.universityNotFound: (
    UniversityDetailsPage,
    NotFoundView,
  ),
  CataloguePreviewEntry.programmes: (UniversityProgrammesPage, AppListRow),
  CataloguePreviewEntry.programmesNone: (
    UniversityProgrammesPage,
    AppEmptyState,
  ),
  CataloguePreviewEntry.programmesLoading: (
    UniversityProgrammesPage,
    UniversityProgrammesSkeleton,
  ),
  CataloguePreviewEntry.programmesError: (
    UniversityProgrammesPage,
    AppErrorState,
  ),
  CataloguePreviewEntry.programmesOffline: (
    UniversityProgrammesPage,
    AppOfflineState,
  ),
  CataloguePreviewEntry.programme: (ProgrammeDetailsPage, ProgrammeDetailsView),
  CataloguePreviewEntry.programmeFull: (ProgrammeDetailsPage, FeeCard),
  CataloguePreviewEntry.programmeUnlisted: (
    ProgrammeDetailsPage,
    ProgrammeDetailsView,
  ),
  CataloguePreviewEntry.programmeLoading: (
    ProgrammeDetailsPage,
    ProgrammeDetailsSkeleton,
  ),
  CataloguePreviewEntry.programmeError: (ProgrammeDetailsPage, AppErrorState),
  CataloguePreviewEntry.programmeOffline: (
    ProgrammeDetailsPage,
    AppOfflineState,
  ),
  CataloguePreviewEntry.programmeNotFound: (
    ProgrammeDetailsPage,
    NotFoundView,
  ),
  CataloguePreviewEntry.accountSheet: (
    ProgrammeDetailsPage,
    AppAccountPromptSheet,
  ),
  CataloguePreviewEntry.apply: (ApplyPlaceholderPage, ApplyPlaceholderView),
};

/// The dev-only Catalogue screens (spec 005, T074): each entry opens its
/// real page in its state, on an in-memory catalogue. Nothing in the
/// service locator serves the catalogue here, so a page reaching for it
/// would throw, and the app's own `AuthBloc` must stay as it was.
void main() {
  final harness = DevAppHarness();

  setUp(harness.setUp);
  tearDown(harness.tearDown);

  Future<void> openPreview(WidgetTester tester, AppLanguage language) async {
    await harness.pump(tester, language: language);
    // Not awaited: it completes when the page pops.
    unawaited(
      AppRouter.rootNavigatorKey.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const CataloguePreviewPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CataloguePreviewPage), findsOneWidget);
  }

  // The placeholders shimmer for ever, so those pages never settle.
  Future<void> settle(WidgetTester tester, CataloguePreviewEntry entry) async {
    if (entry.reply == PreviewReply.loading) {
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    } else {
      // U.5 and U.6 wait out the search's debounce before they show.
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    }
  }

  // Android's back, which the app's router answers.
  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      SystemChannels.navigation.codec.encodeMethodCall(
        const MethodCall('popRoute'),
      ),
      (_) {},
    );
  }

  AuthState appAuth(WidgetTester tester) =>
      tester.element(find.byType(CataloguePreviewPage)).read<AuthBloc>().state;

  testWidgets('Dev tools links to it', (tester) async {
    final router = await harness.pump(tester);
    router.goNamed(AppRoutes.devTools);
    await tester.pumpAndSettle();
    final row = _row('Catalogue screens');
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(CataloguePreviewPage), findsOneWidget);
    expect(locationOf(router), AppRoutes.devCataloguePath);
  });

  test('the catalogue is not in the service locator', () {
    expect(sl.isRegistered<CatalogueRepository>(), isFalse);
  });

  test('every entry is checked', () {
    expect(_expected.keys, CataloguePreviewEntry.values);
  });

  for (final language in AppLanguage.values) {
    group(language.name, () {
      for (final MapEntry(key: entry, value: (page, marker))
          in _expected.entries) {
        testWidgets('${entry.title} opens its page in its state, and back '
            'returns here', (tester) async {
          await openPreview(tester, language);
          final row = _row(entry.title);
          await tester.ensureVisible(row);
          await tester.pumpAndSettle();
          await tester.tap(row);
          await settle(tester, entry);

          expect(find.byType(page), findsOneWidget);
          // By name, so AppPickerSheet<int> matches AppPickerSheet.
          expect(
            find.byWidgetPredicate(
              (w) => _baseName(w.runtimeType) == _baseName(marker),
            ),
            findsWidgets,
            reason: '$marker on ${entry.title}',
          );
          expect(tester.takeException(), isNull);

          // A sheet closes first.
          if (entry.sheet != PreviewSheet.none) {
            await systemBack(tester);
            await settle(tester, entry);
            expect(find.byType(page), findsOneWidget);
          }
          await systemBack(tester);
          await settle(tester, entry);
          expect(find.byType(page), findsNothing);
          expect(find.byType(CataloguePreviewPage), findsOneWidget);
          expect(appAuth(tester), const AuthState.unauthenticated());
        });
      }
    });
  }

  group('links out of an entry stay in it', () {
    testWidgets("U.7's back closes the entry", (tester) async {
      await openPreview(tester, AppLanguage.en);
      await tester.ensureVisible(_row(CataloguePreviewEntry.university.title));
      await tester.pumpAndSettle();
      await tester.tap(_row(CataloguePreviewEntry.university.title));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(find.byType(UniversityDetailsPage), findsNothing);
      expect(find.byType(CataloguePreviewPage), findsOneWidget);
    });

    testWidgets('a university card on U.4 shows where it would go; back '
        'returns to the list', (tester) async {
      await openPreview(tester, AppLanguage.en);
      await tester.tap(_row(CataloguePreviewEntry.universities.title));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppUniversityCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(CataloguePreviewDeadEnd), findsOneWidget);
      expect(
        find.textContaining(AppRoutes.universityLocation(1)),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(find.byType(CataloguePreviewDeadEnd), findsNothing);
      expect(find.byType(UniversitiesPage), findsOneWidget);
    });
  });
}
