import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/apply_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:apply_uni_app/app/router/shell_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_apply_countries_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/save_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/application_sent_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/apply_form_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/pick_universities_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/apply/apply_mocks.dart';
import '../../features/apply/apply_samples.dart';
import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_applications.dart';
import '../../helpers/pump_app.dart';

class _MockDocumentsCubit extends MockCubit<DocumentsState>
    implements DocumentsCubit {}

class _MockUploadFlowCubit extends MockCubit<UploadFlowState>
    implements UploadFlowCubit {}

class _MockSettingsOpener extends Mock implements AppSettingsOpener {}

/// The apply flow's routes on the app's real router (spec 006, T030 and
/// T049; contracts/routing-and-slots.md §1).
void main() {
  late AuthBloc authBloc;
  late GoRouter router;
  late MockPickUniversitiesCubit pickCubit;
  late MockWatchSelectionUseCase watch;
  Selection? selection;

  setUp(() {
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
    registerFakeSignIn(sl);
    // "Go to Applications" lands on the signed-in Applications tab.
    registerNoApplications();
    pickCubit = MockPickUniversitiesCubit();
    whenListen(
      pickCubit,
      const Stream<PickUniversitiesState>.empty(),
      initialState: PickUniversitiesState(
        status: PickUniversitiesStatus.failure,
        subject: ApplySamples.programme(),
        startUniversityId: 1,
      ),
    );
    when(() => pickCubit.load()).thenAnswer((_) async {});
    sl.registerFactory<PickUniversitiesCubit>(() => pickCubit);
    selection = ApplySamples.selection();
    watch = MockWatchSelectionUseCase();
    when(() => watch.current).thenAnswer((_) => selection);
    sl.registerSingleton<WatchSelectionUseCase>(watch);
  });

  tearDown(sl.reset);

  Future<void> pumpRouter(
    WidgetTester tester, {
    AuthState initial = const AuthState.guest(),
  }) async {
    authBloc = testAuthBloc(initial);
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    router = AppRouter.create(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      guards: [
        AuthGuard(
          authState: () => authBloc.state,
          onboarding: OnboardingStatus(seen: true),
          isDevFlavor: false,
        ),
      ],
      refreshListenable: refresh,
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: authBloc, child: app),
    );
  }

  String uri() => router.routerDelegate.currentConfiguration.uri.toString();

  test('guests may open it (rule 3)', () {
    expect(
      accessOf(AppRoutes.pickUniversitiesPath),
      RouteAccess.guestAllowed,
    );
  });

  testWidgets('a guest with a selection: AP.3 covers the tab bar and loads', (
    tester,
  ) async {
    await pumpRouter(tester);
    router.go(AppRoutes.pickUniversitiesPath);
    await tester.pumpAndSettle();

    expect(find.byType(PickUniversitiesPage), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
    expect(uri(), AppRoutes.pickUniversitiesPath);
    verify(() => pickCubit.load()).called(1);
  });

  testWidgets('a signed-in student opens it too', (tester) async {
    await pumpRouter(
      tester,
      initial: const AuthState.authenticated(student: sampleStudent),
    );
    router.go(AppRoutes.pickUniversitiesPath);
    await tester.pumpAndSettle();
    expect(find.byType(PickUniversitiesPage), findsOneWidget);
  });

  testWidgets('pushed from Explore, back returns there', (tester) async {
    await pumpRouter(tester);
    await tester.pumpAndSettle();
    expect(find.byType(ExplorePage), findsOneWidget);
    // Not awaited: a push ends only when the screen pops.
    unawaited(router.push(AppRoutes.pickUniversitiesPath));
    await tester.pumpAndSettle();
    expect(find.byType(PickUniversitiesPage), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(uri(), AppRoutes.explorePath);
  });

  testWidgets('no selection (a cold link, or one cleared): Explore', (
    tester,
  ) async {
    selection = null;
    await pumpRouter(tester);
    router.go(AppRoutes.pickUniversitiesPath);
    await tester.pumpAndSettle();
    expect(find.byType(PickUniversitiesPage), findsNothing);
    expect(uri(), AppRoutes.explorePath);
    verifyNever(() => pickCubit.load());
  });

  group('the form, Review and Sent (T049)', () {
    late SelectionRepositoryImpl repository;
    late MockSubmitApplicationUseCase submit;
    late MockGetDocumentsStatusUseCase getDocuments;
    ApplicantPrefill? prefill;
    String? reviewOwner;

    setUp(() async {
      repository = SelectionRepositoryImpl(SelectionStore())
        ..start(ApplySamples.selection([1, 2]));
      // The real selection, so the redirects, the form and Review agree.
      await sl.unregister<WatchSelectionUseCase>();
      sl.registerSingleton<WatchSelectionUseCase>(
        WatchSelectionUseCase(repository),
      );
      final loadCountries = MockLoadCountriesUseCase();
      when(
        () => loadCountries(any()),
      ).thenAnswer((_) async => const Left(Failure.network()));
      final getLabels = MockGetProgrammeLabelsUseCase();
      when(getLabels.call).thenAnswer((_) async => ProgrammeLabels.none);
      final findOfferings = MockFindOfferingsUseCase();
      when(() => findOfferings.cached(any())).thenReturn(const []);
      final checkDuplicates = MockCheckDuplicatesUseCase();
      when(
        () => checkDuplicates(any()),
      ).thenAnswer((_) async => DuplicateCheck.unchecked);
      submit = MockSubmitApplicationUseCase();
      getDocuments = documentsComplete();
      prefill = null;
      reviewOwner = null;
      sl
        ..registerFactoryParam<ApplyFormCubit, ApplicantPrefill, void>((
          p,
          _,
        ) {
          prefill = p;
          return ApplyFormCubit(
            prefill: p,
            watchSelection: sl(),
            getDraft: GetApplicationDraftUseCase(repository),
            saveDraft: SaveApplicationDraftUseCase(repository),
            loadCountries: loadCountries,
            getApplyCountries: GetApplyCountriesUseCase(
              FakeApplyCountriesRepository(),
            ),
          );
        })
        ..registerFactoryParam<ReviewCubit, String, void>((owner, _) {
          reviewOwner = owner;
          return ReviewCubit(
            ownerUserId: owner,
            watchSelection: sl(),
            getDraft: GetApplicationDraftUseCase(repository),
            submitApplication: submit,
            clearSelection: ClearSelectionUseCase(repository),
            removeUniversity: RemoveUniversityUseCase(repository),
            findMissing: MockFindMissingUniversitiesUseCase(),
            getLabels: getLabels,
            findOfferings: findOfferings,
            refreshSelection: RefreshSelectionUseCase(repository),
            checkDuplicates: checkDuplicates,
            findArrived: MockFindArrivedApplicationUseCase(),
            getProgramme: programmeStillListed(),
            loadCountries: ApplySamples.loadCountries(),
            getDocumentsStatus: getDocuments,
          );
        });
      // SelectionCubit is the fake Explore's (registerFakeExplore).
    });

    setUpAll(() {
      registerFallbackValue(const NoParams());
      registerFallbackValue(ApplySamples.selection());
      registerFallbackValue(
        ApplyParams(
          fullName: 'x',
          phoneE164: '+20',
          departmentId: 1,
          countryCode: 'EG',
          items: const [ApplyItem(programmeId: 1, universityId: 1)],
        ),
      );
      registerFallbackValue(
        FindOfferingsParams(
          subject: ApplySamples.programme(),
          startUniversityId: 1,
        ),
      );
    });

    Future<void> pumpSignedIn(WidgetTester tester) => pumpRouter(
      tester,
      initial: const AuthState.authenticated(student: sampleStudent),
    );

    SentApplication sentSample() => SentApplication(
      programmeName: 'Diploma in Accounting',
      universities: ApplySamples.selection([1, 2]).universities,
    );

    test('the three are account-only (rule 4)', () {
      for (final path in [
        AppRoutes.applyFormPath,
        AppRoutes.applyReviewPath,
        AppRoutes.applySentPath,
      ]) {
        expect(accessOf(path), RouteAccess.accountOnly, reason: path);
      }
    });

    testWidgets('a guest opening the form goes to Sign in', (tester) async {
      await pumpRouter(tester);
      router.go(AppRoutes.applyFormPath);
      await tester.pumpAndSettle();
      expect(find.byType(ApplyFormPage), findsNothing);
      expect(find.byType(SignInPage), findsOneWidget);
    });

    testWidgets("the form covers the tab bar and starts from the student's "
        'account (FR-011)', (tester) async {
      await pumpSignedIn(tester);
      router.go(AppRoutes.applyFormPath);
      await tester.pumpAndSettle();
      expect(find.byType(ApplyFormPage), findsOneWidget);
      expect(find.byType(AppTabBar), findsNothing);
      expect(prefill?.ownerUserId, sampleStudent.userId);
      expect(prefill?.fullName, 'Test Student');
      expect(prefill?.countryIso, 'EG');
      expect(prefill?.phoneDigits, '1000000000');
    });

    testWidgets('no selection: the form and Review go to Explore', (
      tester,
    ) async {
      repository.clear();
      await pumpSignedIn(tester);
      for (final path in [AppRoutes.applyFormPath, AppRoutes.applyReviewPath]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(uri(), AppRoutes.explorePath, reason: path);
      }
    });

    testWidgets("Review is pushed over the form with the student's id; its "
        'back returns to the form', (tester) async {
      await pumpSignedIn(tester);
      router.go(AppRoutes.applyFormPath);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Review'));
      await tester.pumpAndSettle();
      expect(find.byType(ReviewPage), findsOneWidget);
      expect(reviewOwner, sampleStudent.userId);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(ApplyFormPage), findsOneWidget);
      expect(uri(), AppRoutes.applyFormPath);
    });

    // Spec 007 US10, FR-023c: "Go to My documents" opens D.1 over Review,
    // so the selection, the draft and Review itself stay as they were; coming
    // back checks the documents again.
    testWidgets("Review's notice opens My documents over it; back keeps the "
        'selection, the draft and the page, and checks the documents again '
        'from the server', (tester) async {
      when(() => getDocuments(any())).thenAnswer(
        (_) async => const Right(DocumentsStatus(complete: false)),
      );
      final documents = _MockDocumentsCubit();
      whenListen(
        documents,
        const Stream<DocumentsState>.empty(),
        initialState: const DocumentsState.failure(Failure.network()),
      );
      when(documents.load).thenAnswer((_) async {});
      final upload = _MockUploadFlowCubit();
      whenListen(
        upload,
        const Stream<UploadFlowState>.empty(),
        initialState: const UploadFlowState.idle(),
      );
      sl
        ..registerLazySingleton<AppSettingsOpener>(_MockSettingsOpener.new)
        ..registerFactory<DocumentsCubit>(() => documents)
        ..registerFactory<UploadFlowCubit>(() => upload);
      repository.saveDraft(
        ApplicationDraft(
          ownerUserId: sampleStudent.userId,
          fullName: 'Layla Hassan',
          phoneDigits: '1012345678',
        ),
      );
      await pumpSignedIn(tester);
      router.go(AppRoutes.applyReviewPath);
      await tester.pumpAndSettle();
      final cubit = tester.element(find.byType(ReviewPage)).read<ReviewCubit>();
      expect(find.byType(ReviewPage), findsOneWidget);
      final notice = find.text('Upload your passport and an attachment first');
      expect(notice, findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, 'Go to My documents'));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentsPage), findsOneWidget);
      expect(router.canPop(), isTrue);
      // Nothing was cleared, and Review is still in the stack.
      expect(repository.current?.count, 2);
      expect(repository.draft, isNotNull);

      // The student uploads both, and goes back.
      when(() => getDocuments(any())).thenAnswer(
        (_) async => const Right(DocumentsStatus(complete: true)),
      );
      clearInteractions(getDocuments);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ReviewPage), findsOneWidget);
      expect(
        tester.element(find.byType(ReviewPage)).read<ReviewCubit>(),
        same(cubit),
      );
      verify(
        () => getDocuments(const GetDocumentsStatusParams(refresh: true)),
      ).called(1);
      expect(notice, findsNothing);
      expect(repository.current?.count, 2);
      expect(repository.draft, isNotNull);
      expect(cubit.state.needsDocuments, isFalse);
    });

    testWidgets('sent: Sent is alone in the history, so back leaves the '
        'flow; Keep exploring opens Explore (FR-015)', (tester) async {
      when(() => submit(any())).thenAnswer(
        (_) async => Right(
          ApplicationSent(applicationId: 1, universityIds: const [1, 2]),
        ),
      );
      await pumpSignedIn(tester);
      router.go(AppRoutes.applyFormPath);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Review'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(AppButton, 'Send to 2 universities'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationSentPage), findsOneWidget);
      expect(uri(), AppRoutes.applySentPath);
      expect(router.canPop(), isFalse);
      expect(repository.current, isNull);
      await tester.tap(find.widgetWithText(AppButton, 'Keep exploring'));
      await tester.pumpAndSettle();
      expect(uri(), AppRoutes.explorePath);
      expect(find.byType(ExplorePage), findsOneWidget);
    });

    testWidgets('Go to Applications opens the Applications tab', (
      tester,
    ) async {
      await pumpSignedIn(tester);
      router.go(AppRoutes.applySentPath, extra: sentSample());
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Go to Applications'));
      await tester.pumpAndSettle();
      expect(uri(), AppRoutes.applicationsPath);
    });

    testWidgets('Sent with nothing sent (a link): Explore', (tester) async {
      await pumpSignedIn(tester);
      router.go(AppRoutes.applySentPath);
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationSentPage), findsNothing);
      expect(uri(), AppRoutes.explorePath);
    });

    testWidgets("Review's universities Edit opens Pick universities over it, "
        'with no second shell; back returns to Review', (tester) async {
      await pumpSignedIn(tester);
      await tester.pumpAndSettle();
      // As the sheet's Continue opens it: pushed over Explore's shell.
      unawaited(router.push(AppRoutes.applyFormPath));
      await tester.pumpAndSettle();
      // Through the form, which keeps the draft Review shows.
      await tester.tap(find.widgetWithText(AppButton, 'Review'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Edit Universities\u00A0· 2'));
      await tester.pumpAndSettle();
      expect(find.byType(PickUniversitiesPage), findsOneWidget);
      expect(find.byType(ShellPage, skipOffstage: false), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ReviewPage), findsOneWidget);
      expect(find.byType(PickUniversitiesPage), findsNothing);
    });

    test('Review is a valid return after signing in again (R5); Sent is '
        'too, and its redirect then opens Explore', () {
      expect(isValidReturnPath(AppRoutes.applyReviewPath, (_) => true), isTrue);
      expect(isValidReturnPath(AppRoutes.applySentPath, (_) => true), isTrue);
    });

    testWidgets("opened straight, as the guard's return after an expiry: "
        "Review shows the student's draft, and back opens the form (R5)", (
      tester,
    ) async {
      repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: sampleUserId,
          fullName: 'Test Student',
          phoneDigits: '1000000000',
        ),
      );
      await pumpSignedIn(tester);
      router.go(AppRoutes.applyReviewPath);
      await tester.pumpAndSettle();
      expect(find.byType(ReviewPage), findsOneWidget);
      expect(
        find.widgetWithText(AppButton, 'Send to 2 universities'),
        findsOneWidget,
      );
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(ApplyFormPage), findsOneWidget);
      expect(uri(), AppRoutes.applyFormPath);
    });

    testWidgets("opened straight with another student's draft: the form "
        'opens fresh', (tester) async {
      repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'someone-else',
          fullName: 'Other',
          phoneDigits: '1000000000',
        ),
      );
      await pumpSignedIn(tester);
      router.go(AppRoutes.applyReviewPath);
      await tester.pumpAndSettle();
      expect(find.byType(ApplyFormPage), findsOneWidget);
      expect(prefill?.fullName, 'Test Student');
    });

    testWidgets("the sheet's Continue: a signed-in student goes on to the "
        'form', (tester) async {
      await pumpSignedIn(tester);
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(ExplorePage));
      await continueToApply(context);
      await tester.pumpAndSettle();
      expect(find.byType(ApplyFormPage), findsOneWidget);
    });
    // A guest's Continue asks for an account first: guest_apply_flow_test.dart.
  });
}
