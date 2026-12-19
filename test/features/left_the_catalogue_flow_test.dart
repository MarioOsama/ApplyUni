// FR-034 end to end (spec 006 T077): a programme or university the catalogue
// no longer has leaves the selection, the comparison and the Saved view, with
// the localized notice. Each place runs its real page, cubit, use cases and
// repository over a real store; only the edges are mocked (the catalogue
// repository, the apply repository, the wishlist data source). No network.
//
// Covered elsewhere, not repeated here: Saved's "Compare {n}" hand-off with a
// programme that left (`test/app/router/saved_compare_flow_test.dart`).
//
// Saved's load-time case rests on a wishlist item with `program: null`, a
// shape never captured (PROVISIONAL, Maro 2026-11-12): the row is dropped,
// and the notice shows only when the previous list can name the programme.
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_missing_universities_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/submit_application_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/data/repositories/comparison_repository_impl.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/update_compared_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/pages/compare_page.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_item_model.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_program_model.dart';
import 'package:apply_uni_app/features/saved/data/repositories/saved_repository_impl.dart';
import 'package:apply_uni_app/features/saved/data/saved_store.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/remove_saved_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/watch_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/pages/saved_page.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';
import 'apply/apply_mocks.dart';
import 'apply/apply_samples.dart';
import 'apply/presentation/selection_harness.dart';
import 'catalogue/catalogue_mocks.dart';
import 'catalogue/catalogue_samples.dart';
import 'compare/compare_samples.dart';
import 'saved/saved_fixtures.dart';
import 'saved/saved_mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const ApplicationDraft _draft = ApplicationDraft(
  ownerUserId: 'user-1',
  fullName: 'Layla Al-Sayed',
  phoneDigits: '1012345678',
);

/// Lets a snackbar come in.
Future<void> _showSnack(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const LoadSavedParams());
    registerFallbackValue(const ProgrammeParams(programmeId: 1));
    registerFallbackValue(const RefreshParams());
    registerFallbackValue(
      ApplyParams(
        fullName: 'x',
        phoneE164: '+20',
        departmentId: 1,
        countryCode: 'EG',
        items: const [ApplyItem(programmeId: 1, universityId: 1)],
      ),
    );
    registerFallbackValue(sampleSelection());
    registerFallbackValue(
      FindOfferingsParams(
        subject: sampleSelection().subject,
        startUniversityId: 1,
      ),
    );
    registerFallbackValue(<Offering>[]);
  });

  group('the selection: universities the catalogue no longer has', () {
    late SelectionRepositoryImpl selection;
    late MockApplyRepository apply;
    late MockCatalogueRepository catalogue;
    late int selectionGone;

    setUp(() {
      selection = SelectionRepositoryImpl(SelectionStore())
        ..start(sampleSelection())
        ..saveDraft(_draft);
      apply = MockApplyRepository();
      catalogue = MockCatalogueRepository();
      selectionGone = 0;
      // Review looks its programme up as it opens (FR-034): still listed.
      when(() => catalogue.getProgramme(any(), refresh: true)).thenAnswer(
        (_) async => Right(ProgrammeFound(sampleSelection().subject, null)),
      );
      // The send is answered, by the server, that some universities don't
      // exist (400 "One or more selected universities were not found.").
      when(
        () => apply.submit(any()),
      ).thenAnswer((_) async => const Right(UniversitiesGone()));
    });

    /// What the universities list says now: the universities with [ids].
    void listUniversities(List<int> ids) =>
        when(
          () => catalogue.getUniversities(refresh: true),
        ).thenAnswer(
          (_) async => Right([
            for (final id in ids) CatalogueSamples.university(id: id),
          ]),
        );

    Future<void> pumpReview(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
    }) async {
      final online = MockGetConnectivityStatusUseCase();
      when(
        () => online(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
      final getLabels = MockGetProgrammeLabelsUseCase();
      when(getLabels.call).thenAnswer((_) async => ProgrammeLabels.none);
      final findOfferings = MockFindOfferingsUseCase();
      when(() => findOfferings.cached(any())).thenReturn(const []);
      final checkDuplicates = MockCheckDuplicatesUseCase();
      when(
        () => checkDuplicates(any()),
      ).thenAnswer((_) async => DuplicateCheck.unchecked);
      final cubit = ReviewCubit(
        ownerUserId: 'user-1',
        watchSelection: WatchSelectionUseCase(selection),
        getDraft: GetApplicationDraftUseCase(selection),
        submitApplication: SubmitApplicationUseCase(apply, online),
        clearSelection: ClearSelectionUseCase(selection),
        removeUniversity: RemoveUniversityUseCase(selection),
        findMissing: FindMissingUniversitiesUseCase(catalogue),
        getLabels: getLabels,
        findOfferings: findOfferings,
        refreshSelection: RefreshSelectionUseCase(selection),
        checkDuplicates: checkDuplicates,
        findArrived: MockFindArrivedApplicationUseCase(),
        getProgramme: GetProgrammeUseCase(catalogue),
        loadCountries: ApplySamples.loadCountries(),
        getDocumentsStatus: documentsComplete(),
      );
      addTearDown(cubit.close);
      final router = GoRouter(
        initialLocation: AppRoutes.explorePath,
        routes: [
          GoRoute(
            path: AppRoutes.explorePath,
            builder: (_, _) => BlocProvider<ReviewCubit>.value(
              value: cubit,
              child: ReviewPage(
                onToForm: (_) {},
                onEditUniversities: () {},
                onSent: (_) {},
                onSelectionGone: () => selectionGone++,
                onOpenDocuments: () async {},
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouterApp(router, locale: locale);
    }

    List<int> pickedIds() => [
      for (final o in selection.current?.universities ?? const <Offering>[])
        o.universityId,
    ];

    Finder sendButton(int count) => find.text(_en.applySendTo(count));

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('${locale.languageCode}: one university left: the notice, '
          'its row goes from the page and the selection, the others stay', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(locale);
        listUniversities([1, 3]);
        await pumpReview(tester, locale: locale);
        expect(find.text(isolate('University 2')), findsOneWidget);

        await tester.tap(find.text(l10n.applySendTo(3)));
        await _showSnack(tester);
        await tester.pumpAndSettle();

        expect(
          find.text(l10n.leftCatalogueNotice(ltr('University 2'))),
          findsOneWidget,
        );
        expect(pickedIds(), [1, 3]);
        expect(find.text(isolate('University 2')), findsNothing);
        expect(find.text(isolate('University 1')), findsOneWidget);
        expect(find.text(isolate('University 3')), findsOneWidget);
        expect(selectionGone, 0, reason: 'Review stays for the others');
        // The server was asked once; the list was read again, not cached.
        verify(() => apply.submit(any())).called(1);
        verify(() => catalogue.getUniversities(refresh: true)).called(1);
      });
    }

    testWidgets('every university left: the notice, the selection is gone and '
        'Review leaves', (tester) async {
      listUniversities(const []);
      await pumpReview(tester);

      await tester.tap(sendButton(3));
      await _showSnack(tester);

      expect(find.text(_en.applyUniversitiesGone(3)), findsOneWidget);
      expect(selection.current, isNull);
      expect(selection.draft, isNull, reason: 'the draft goes with it');
      await tester.pumpAndSettle();
      expect(selectionGone, 1);
    });

    testWidgets('a university that never was on the list is not judged '
        'missing', (tester) async {
      selection.replace(
        sampleSelection().withUniversities([
          for (final o in sampleSelection().universities)
            if (o.universityId == 3) _unlisted(o) else o,
        ]),
      );
      listUniversities([1]);
      await pumpReview(tester);

      await tester.tap(sendButton(3));
      await _showSnack(tester);

      // 2 was on the list and is gone; 3 never was, so it stays.
      expect(
        find.text(_en.leftCatalogueNotice(ltr('University 2'))),
        findsOneWidget,
      );
      expect(pickedIds(), [1, 3]);
    });

    testWidgets('the list cannot be read: nothing is removed, no notice, the '
        'send failed banner shows', (tester) async {
      when(
        () => catalogue.getUniversities(refresh: true),
      ).thenAnswer((_) async => const Left(Failure.network()));
      await pumpReview(tester);

      await tester.tap(sendButton(3));
      await tester.pumpAndSettle();

      expect(pickedIds(), [1, 2, 3]);
      expect(
        find.text(_en.leftCatalogueNotice(ltr('University 2'))),
        findsNothing,
      );
      expect(find.text(_en.applySendFailedTitle), findsOneWidget);
      expect(selectionGone, 0);
    });

    testWidgets('the catalogue still has them all: nothing is removed, no '
        'notice', (tester) async {
      listUniversities([1, 2, 3]);
      await pumpReview(tester);

      await tester.tap(sendButton(3));
      await tester.pumpAndSettle();

      expect(pickedIds(), [1, 2, 3]);
      expect(
        find.text(_en.leftCatalogueNotice(ltr('University 2'))),
        findsNothing,
      );
      expect(find.text(_en.applySendFailedTitle), findsOneWidget);
    });
  });

  group('the selection: the selected programme left the catalogue', () {
    late SelectionRepositoryImpl selection;
    late MockApplyRepository apply;
    late MockCatalogueRepository catalogue;
    late int selectionGone;

    setUp(() {
      selection = SelectionRepositoryImpl(SelectionStore())
        ..start(sampleSelection())
        ..saveDraft(_draft);
      apply = MockApplyRepository();
      catalogue = MockCatalogueRepository();
      selectionGone = 0;
    });

    /// Answers `programs/{id}` for the selected programme.
    void lookup(Either<Failure, ProgrammeLookup> reply) => when(
      () => catalogue.getProgramme(
        sampleSelection().subject.id,
        refresh: true,
      ),
    ).thenAnswer((_) async => reply);

    Future<void> openReview(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
    }) async {
      final online = MockGetConnectivityStatusUseCase();
      when(
        () => online(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
      final getLabels = MockGetProgrammeLabelsUseCase();
      when(getLabels.call).thenAnswer((_) async => ProgrammeLabels.none);
      final findOfferings = MockFindOfferingsUseCase();
      when(() => findOfferings.cached(any())).thenReturn(const []);
      final checkDuplicates = MockCheckDuplicatesUseCase();
      when(
        () => checkDuplicates(any()),
      ).thenAnswer((_) async => DuplicateCheck.unchecked);
      final cubit = ReviewCubit(
        ownerUserId: 'user-1',
        watchSelection: WatchSelectionUseCase(selection),
        getDraft: GetApplicationDraftUseCase(selection),
        submitApplication: SubmitApplicationUseCase(apply, online),
        clearSelection: ClearSelectionUseCase(selection),
        removeUniversity: RemoveUniversityUseCase(selection),
        findMissing: FindMissingUniversitiesUseCase(catalogue),
        getLabels: getLabels,
        findOfferings: findOfferings,
        refreshSelection: RefreshSelectionUseCase(selection),
        checkDuplicates: checkDuplicates,
        findArrived: MockFindArrivedApplicationUseCase(),
        getProgramme: GetProgrammeUseCase(catalogue),
        loadCountries: ApplySamples.loadCountries(),
        getDocumentsStatus: documentsComplete(),
      );
      addTearDown(cubit.close);
      final router = GoRouter(
        initialLocation: AppRoutes.explorePath,
        routes: [
          GoRoute(
            path: AppRoutes.explorePath,
            builder: (_, _) => BlocProvider<ReviewCubit>.value(
              value: cubit,
              child: ReviewPage(
                onToForm: (_) {},
                onEditUniversities: () {},
                onSent: (_) {},
                onSelectionGone: () => selectionGone++,
                onOpenDocuments: () async {},
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouterApp(router, locale: locale);
      // The route's own start-up, as the app's route runs it.
      unawaited(cubit.init());
    }

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('${locale.languageCode}: not found: the notice names the '
          'programme, the selection and draft clear, Review leaves', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(locale);
        lookup(const Right(ProgrammeNotFound()));
        await openReview(tester, locale: locale);
        await _showSnack(tester);

        expect(
          find.text(
            l10n.leftCatalogueNotice(ltr(sampleSelection().subject.name)),
          ),
          findsOneWidget,
        );
        expect(selection.current, isNull);
        expect(selection.draft, isNull, reason: 'the draft goes with it');
        await tester.pumpAndSettle();
        expect(selectionGone, 1);
        verifyNever(() => apply.submit(any()));
      });
    }

    testWidgets('the lookup fails: nothing is said, everything is kept', (
      tester,
    ) async {
      lookup(const Left(Failure.network()));
      await openReview(tester);
      await _showSnack(tester);
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(selection.current?.count, 3);
      expect(selection.draft, _draft);
      expect(selectionGone, 0);
    });

    testWidgets('the programme is still listed: Review stays as it was', (
      tester,
    ) async {
      lookup(Right(ProgrammeFound(sampleSelection().subject, null)));
      await openReview(tester);
      await _showSnack(tester);
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(selection.current?.count, 3);
      expect(find.text(_en.applySendTo(3)), findsOneWidget);
      expect(selectionGone, 0);
    });
  });

  group('the comparison: a programme the catalogue no longer has', () {
    late ComparisonStore store;
    late MockCatalogueRepository catalogue;
    late MockGetExploreOverviewUseCase getOverview;

    setUp(() {
      store = ComparisonStore();
      catalogue = MockCatalogueRepository();
      getOverview = MockGetExploreOverviewUseCase();
      when(
        () => getOverview(any()),
      ).thenAnswer((_) async => Right(CatalogueSamples.overview()));
    });

    /// Answers `programs/{id}` with [reply] when the page looks it up again.
    void lookup(int id, Either<Failure, ProgrammeLookup> reply) => when(
      () => catalogue.getProgramme(id, refresh: true),
    ).thenAnswer((_) async => reply);

    Either<Failure, ProgrammeLookup> found(int id) =>
        Right(ProgrammeFound(CatalogueSamples.programme(id: id), null));

    Future<void> pumpCompare(
      WidgetTester tester,
      List<int> ids, {
      Locale locale = const Locale('en'),
    }) async {
      store.set(
        Comparison.of([for (final id in ids) CompareSamples.entry(id)]),
      );
      final repository = ComparisonRepositoryImpl(store);
      final cubit = CompareCubit(
        watchComparison: WatchComparisonUseCase(repository),
        removeFromComparison: RemoveFromComparisonUseCase(repository),
        updateComparedProgramme: UpdateComparedProgrammeUseCase(repository),
        getProgramme: GetProgrammeUseCase(catalogue),
        getOverview: getOverview,
      );
      addTearDown(cubit.close);
      final router = GoRouter(
        initialLocation: AppRoutes.comparePath,
        routes: [
          GoRoute(
            path: AppRoutes.explorePath,
            builder: (_, _) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.comparePath,
            builder: (_, _) => BlocProvider<CompareCubit>.value(
              value: cubit,
              child: const ComparePage(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouterApp(router, locale: locale);
      // What the route does once the page is on screen.
      await cubit.refresh();
      await tester.pumpAndSettle();
    }

    List<int> stored() => [for (final e in store.current.entries) e.id];

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('${locale.languageCode}: the programme leaves the '
          'comparison and its column, with its name in the notice', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(locale);
        lookup(1, found(1));
        lookup(2, const Right(ProgrammeNotFound()));
        lookup(3, found(3));
        await pumpCompare(tester, [1, 2, 3], locale: locale);

        expect(stored(), [1, 3]);
        expect(find.text(l10n.compareTitle(2)), findsOneWidget);
        expect(
          find.text(l10n.leftCatalogueNotice(ltr('Diploma in Accounting'))),
          findsOneWidget,
        );
      });
    }

    testWidgets('two of three left: one is kept, C.6 shows and each notice '
        'is shown', (tester) async {
      lookup(1, const Right(ProgrammeNotFound()));
      lookup(2, found(2));
      lookup(3, const Right(ProgrammeNotFound()));
      await pumpCompare(tester, [1, 2, 3]);

      expect(stored(), [2]);
      expect(find.text(_en.compareNeedsMoreTitle), findsOneWidget);
      // The last notice stays on screen.
      expect(
        find.text(_en.leftCatalogueNotice(ltr('Diploma in Accounting'))),
        findsOneWidget,
      );
    });

    testWidgets('a lookup that fails is not a programme that left: it stays '
        'and nothing is said', (tester) async {
      lookup(1, found(1));
      lookup(2, const Left(Failure.network()));
      lookup(3, const Left(Failure.timeout()));
      await pumpCompare(tester, [1, 2, 3]);

      expect(stored(), [1, 2, 3]);
      expect(find.text(_en.compareTitle(3)), findsOneWidget);
      expect(find.textContaining('no longer in the catalogue'), findsNothing);
    });
  });

  group('Saved: a programme the catalogue no longer has', () {
    late MockSavedRemoteDataSource remote;
    late SavedStore store;
    late SavedCubit cubit;

    setUp(() {
      remote = MockSavedRemoteDataSource();
      store = SavedStore();
    });

    Future<void> pumpSaved(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
    }) async {
      final repository = SavedRepositoryImpl(
        remote: remote,
        store: store,
        logger: MockAppLogger(),
      );
      final online = MockGetConnectivityStatusUseCase();
      when(
        () => online(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
      cubit = SavedCubit(
        watchSaved: WatchSavedUseCase(repository),
        loadSaved: LoadSavedUseCase(repository),
        saveProgramme: SaveProgrammeUseCase(repository, online),
        removeSavedProgramme: RemoveSavedProgrammeUseCase(repository, online),
      );
      addTearDown(cubit.close);
      await cubit.start();
      final connectivity = MockConnectivityCubit();
      whenListen(
        connectivity,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(),
      );
      final router = GoRouter(
        initialLocation: AppRoutes.savedPath,
        routes: [
          GoRoute(
            path: AppRoutes.savedPath,
            builder: (_, _) => BlocProvider<SavedCubit>.value(
              value: cubit,
              child: const SavedPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.explorePath,
            builder: (_, _) => const SizedBox.shrink(),
            routes: [
              GoRoute(
                path: 'programme/:id',
                builder: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouterApp(
        router,
        locale: locale,
        wrap: (app) => BlocProvider<ConnectivityCubit>.value(
          value: connectivity,
          child: app,
        ),
      );
    }

    /// `GET Wishlist` answering the items of the fixture [name].
    void listFixture(String name) => when(() => remote.list()).thenAnswer(
      (_) async => WishlistItemModel.listFromData(
        (savedFixtureBody(name)! as Map)['data'],
      ),
    );

    /// `GET Wishlist` answering one item per entry of [names] (id → name);
    /// a null name is an item with no programme details (PROVISIONAL).
    void listNamed(Map<int, String?> names) =>
        when(() => remote.list()).thenAnswer(
          (_) async => [
            for (final MapEntry(:key, :value) in names.entries)
              WishlistItemModel(
                id: 1000 + key,
                programId: key,
                createdDate: '2026-11-10T14:30:31',
                program: value == null
                    ? null
                    : WishlistProgramModel(
                        id: key,
                        name: value,
                        universityId: 1,
                        universityName: 'APU',
                      ),
              ),
          ],
        );

    testWidgets('a first load has no previous list to name it from: the item '
        'whose programme is gone is dropped silently, without a crash '
        '(PROVISIONAL shape)', (tester) async {
      listFixture('wishlist_item_null_program_PROVISIONAL');
      await pumpSaved(tester);

      expect(find.byType(SavedRow), findsNWidgets(2));
      expect(find.byKey(const ValueKey(367)), findsOneWidget);
      expect(find.byKey(const ValueKey(29)), findsOneWidget);
      expect(find.byKey(const ValueKey(272)), findsNothing);
      expect(find.text(_en.savedCount(2)), findsOneWidget);
      expect(find.textContaining('no longer in the catalogue'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('${locale.languageCode}: a refresh where a held programme '
          'comes back with no details: its row goes and the notice names it '
          'as the list had it (PROVISIONAL shape)', (tester) async {
        final l10n = lookupAppLocalizations(locale);
        listNamed({
          367: 'Alpha Programme',
          29: 'Bravo Programme',
          272: 'Charlie Programme',
        });
        await pumpSaved(tester, locale: locale);
        expect(find.byType(SavedRow), findsNWidgets(3));
        expect(find.textContaining('no longer in the catalogue'), findsNothing);

        listNamed({
          367: 'Alpha Programme',
          29: null,
          272: 'Charlie Programme',
        });
        await cubit.refresh();
        await _showSnack(tester);

        expect(find.byKey(const ValueKey(29)), findsNothing);
        expect(find.byType(SavedRow), findsNWidgets(2));
        expect(find.text(l10n.savedCount(2)), findsOneWidget);
        expect(
          find.text(l10n.leftCatalogueNotice(ltr('Bravo Programme'))),
          findsOneWidget,
        );
      });
    }

    testWidgets('two held programmes left in one refresh: a notice for each, '
        'the last on screen', (tester) async {
      listNamed({1: 'One', 2: 'Two', 3: 'Three'});
      await pumpSaved(tester);

      listNamed({1: 'One', 2: null, 3: null});
      await cubit.refresh();
      await _showSnack(tester);

      expect(find.byType(SavedRow), findsOneWidget);
      expect(find.text(_en.leftCatalogueNotice(ltr('Three'))), findsOneWidget);
    });

    testWidgets('a refresh where the item no longer comes back at all '
        '(removed on another phone): its row goes, with no notice', (
      tester,
    ) async {
      listNamed({1: 'One', 2: 'Two', 3: 'Three'});
      await pumpSaved(tester);

      listNamed({1: 'One', 3: 'Three'});
      await cubit.refresh();
      await _showSnack(tester);

      expect(find.byType(SavedRow), findsNWidgets(2));
      expect(find.textContaining('no longer in the catalogue'), findsNothing);
    });

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets(
        '${locale.languageCode}: Undo of a removal when the programme '
        'left meanwhile: not saved again, and the notice names it',
        (
          tester,
        ) async {
          final l10n = lookupAppLocalizations(locale);
          listFixture('wishlist_list_three_200');
          when(() => remote.remove(any())).thenAnswer((_) async {});
          // 400 "Program not found." (the data source's null).
          when(() => remote.add(any())).thenAnswer((_) async => null);
          await pumpSaved(tester, locale: locale);
          expect(find.byType(SavedRow), findsNWidgets(3));

          await tester.tap(
            find.descendant(
              of: find.byKey(const ValueKey(29)),
              matching: find.byType(AppBareIconButton),
            ),
          );
          await _showSnack(tester);
          expect(find.text(l10n.savedUndo), findsOneWidget);
          await tester.tap(find.text(l10n.savedUndo));
          await _showSnack(tester);

          expect(find.byKey(const ValueKey(29)), findsNothing);
          expect(find.text(l10n.savedCount(2)), findsOneWidget);
          // The name is the one the row had (the fixture names them alike).
          expect(
            find.text(l10n.leftCatalogueNotice(ltr('Diploma in Accounting'))),
            findsOneWidget,
          );
          verify(() => remote.add(29)).called(1);
        },
      );
    }
  });
}

Offering _unlisted(Offering o) => Offering(
  universityId: o.universityId,
  universityName: o.universityName,
  location: o.location,
  isListed: false,
  programme: o.programme,
);
