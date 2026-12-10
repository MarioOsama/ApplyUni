import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_apply_countries_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/save_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/submit_application_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart' show Locale, Size;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../features/apply/apply_mocks.dart';
import '../features/apply/apply_samples.dart';
import '../features/auth/auth_bloc_setup.dart';
import '../features/auth/auth_samples.dart';
import '../features/auth/sign_in_test_setup.dart';
import '../features/auth/sign_up_test_setup.dart';
import 'fake_explore.dart';
import 'fake_settings.dart';
import 'mocks.dart';
import 'pump_app.dart';

/// A second student, for the account-switch tests.
const Student otherStudent = Student(
  firstName: 'Other',
  lastName: 'Person',
  email: 'other@example.com',
  phoneNumber: '01100000000',
  userId: '00000000-0000-0000-0000-000000000002',
);

/// [otherStudent]'s session.
final Session otherSession = Session(
  token: 'other.token.sig',
  userId: otherStudent.userId,
  expiresAt: sampleExpiresAt,
  student: otherStudent,
);

/// The app's real router, `AuthBloc` and apply feature over a real
/// selection store, with the network, the labels and the send mocked (spec
/// 006, US6: T058 and T059).
///
/// The real [UserDataCleaner] is wired into the mocked auth repository's
/// sign-out and expiry, as `AuthRepositoryImpl` wires it, so signing out
/// clears the selection and expiring keeps it. Call [setUp] from the
/// test's `setUp` and [pump] from each test.
final class ApplyFlowHarness {
  /// The selection and draft store the app keeps for the process.
  final SelectionStore store = SelectionStore();

  /// The repository over [store].
  late final SelectionRepositoryImpl repository = SelectionRepositoryImpl(
    store,
  );

  /// The auth repository's mock.
  late MockAuthRepository authRepository;

  /// The sign-up fake behind the Create account screen.
  late FakeSignUp signUp;

  /// The session signal the `AuthBloc` listens to.
  late StreamController<void> expiry;

  /// The app's `AuthBloc`.
  late AuthBloc authBloc;

  /// The app's router.
  late GoRouter router;

  /// The prefill the form was last opened with.
  ApplicantPrefill? prefill;

  /// The send Review uses, when a test wants a real chain behind it (spec
  /// 007 T050); a mock that answers nothing by default. Set before [pump].
  SubmitApplicationUseCase? submitApplication;

  /// Registers the apply flow's dependencies with `sl`. Call in `setUp`.
  void setUp() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(ApplySamples.selection());
    registerFallbackValue(
      FindOfferingsParams(
        subject: ApplySamples.programme(),
        startUniversityId: 1,
      ),
    );
    final cleaner = UserDataCleaner(logger: MockAppLogger())..register(store);
    authRepository = quietAuthRepository();
    when(authRepository.signOut).thenAnswer((_) => cleaner.signedOut());
    when(
      authRepository.expireSession,
    ).thenAnswer((_) => cleaner.sessionExpired());

    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    final labels = MockGetProgrammeLabelsUseCase();
    when(labels.call).thenAnswer((_) async => ProgrammeLabels.none);
    final loadCountries = MockLoadCountriesUseCase();
    when(
      () => loadCountries(any()),
    ).thenAnswer((_) async => const Left(Failure.network()));
    final findOfferings = MockFindOfferingsUseCase();
    when(() => findOfferings.cached(any())).thenReturn(const []);
    final checkDuplicates = MockCheckDuplicatesUseCase();
    when(
      () => checkDuplicates(any()),
    ).thenAnswer((_) async => DuplicateCheck.unchecked);

    // The Profile tab's settings rows (spec 009 US10).
    registerFakeSettings(sl);
    final watch = WatchSelectionUseCase(repository);
    sl
      ..registerFactory<ConnectivityCubit>(() => connectivityCubit)
      // Before the fake Explore, which would register one of its own.
      ..registerFactory<SelectionCubit>(
        () => SelectionCubit(
          watchSelection: watch,
          removeUniversity: RemoveUniversityUseCase(repository),
          clearSelection: ClearSelectionUseCase(repository),
          getLabels: labels,
        ),
      )
      ..registerSingleton<WatchSelectionUseCase>(watch)
      ..registerFactoryParam<ApplyFormCubit, ApplicantPrefill, void>((p, _) {
        prefill = p;
        return ApplyFormCubit(
          prefill: p,
          watchSelection: watch,
          getDraft: GetApplicationDraftUseCase(repository),
          saveDraft: SaveApplicationDraftUseCase(repository),
          loadCountries: loadCountries,
          getApplyCountries: GetApplyCountriesUseCase(
            FakeApplyCountriesRepository(),
          ),
        );
      })
      ..registerFactoryParam<ReviewCubit, String, void>(
        (owner, _) => ReviewCubit(
          ownerUserId: owner,
          watchSelection: watch,
          getDraft: GetApplicationDraftUseCase(repository),
          submitApplication:
              submitApplication ?? MockSubmitApplicationUseCase(),
          clearSelection: ClearSelectionUseCase(repository),
          removeUniversity: RemoveUniversityUseCase(repository),
          findMissing: MockFindMissingUniversitiesUseCase(),
          getLabels: labels,
          findOfferings: findOfferings,
          refreshSelection: RefreshSelectionUseCase(repository),
          checkDuplicates: checkDuplicates,
          findArrived: MockFindArrivedApplicationUseCase(),
          getProgramme: programmeStillListed(),
          loadCountries: ApplySamples.loadCountries(),
          getDocumentsStatus: documentsComplete(),
        ),
      );
    registerFakeExplore();
    registerFakeSignIn(sl);
    signUp = registerFakeSignUp(sl);
  }

  /// Starts a selection of "Diploma in Accounting" with [universityIds]
  /// picked, as Pick universities leaves it.
  void startSelection([List<int> universityIds = const [1, 2, 3]]) =>
      repository.start(ApplySamples.selection(universityIds));

  /// Pumps the app's router with the session guard, as [initial], in
  /// [locale], on a screen of [size] with text at [textScale].
  Future<void> pump(
    WidgetTester tester, {
    AuthState initial = const AuthState.guest(),
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1.0,
  }) async {
    // In the test body, so the stream lives in the test's fake-async zone.
    expiry = StreamController<void>.broadcast();
    addTearDown(expiry.close);
    when(() => authRepository.sessionExpired).thenAnswer((_) => expiry.stream);
    authBloc = testAuthBloc(initial, repository: authRepository);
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
      locale: locale,
      size: size,
      textScale: textScale,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: authBloc, child: app),
    );
  }

  /// The full location of the screen on top, with its query.
  String get location => router.routerDelegate.state.uri.toString();

  /// The session expires: the signal a late `401` sends.
  Future<void> expire(WidgetTester tester) async {
    expiry.add(null);
    await tester.pumpAndSettle();
  }

  /// [session] signs in; [returning] is whether it is the student whose
  /// session expired.
  Future<void> signInAs(
    WidgetTester tester,
    Session session, {
    required bool returning,
  }) async {
    when(
      () => authRepository.isReturningStudent(any()),
    ).thenAnswer((_) async => returning);
    authBloc.add(AuthEvent.signedIn(session));
    await tester.pumpAndSettle();
  }
}
