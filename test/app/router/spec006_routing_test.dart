// Spec 006's router flows (contracts/routing-and-slots.md §1, T080) in one
// suite, on the app's real router: a guest's Continue through sign in or
// Create account to the form, F.9's pending save, Sent's back, the access of
// each new path, and a cold link with no selection. The longer variants of
// each flow live in the files named beside them.
import 'dart:async';
import 'dart:convert';

import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/saved_dependencies.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/application_sent_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/apply_form_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/pick_universities_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/account_created_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/heart_button.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/apply/apply_mocks.dart';
import '../../features/apply/apply_samples.dart';
import '../../features/auth/auth_api_harness.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/catalogue/catalogue_fixtures.dart';
import '../../features/saved/saved_fixtures.dart';
import '../../helpers/apply_flow_harness.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The programme in `program_by_id_200.json`.
const int _programmeId = 23;

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      ApplyParams(
        fullName: 'x',
        phoneE164: '+20',
        departmentId: 1,
        countryCode: 'EG',
        items: const [ApplyItem(programmeId: 1, universityId: 1)],
      ),
    );
  });

  group('access of each new path (accessOf)', () {
    test('pick universities, compare and P.1 with a pending save are '
        'guest-allowed', () {
      for (final path in [
        AppRoutes.pickUniversitiesPath,
        AppRoutes.comparePath,
        AppRoutes.programmeLocation(_programmeId),
        AppRoutes.programmeLocation(_programmeId, save: true),
        AppRoutes.programmeLocation(_programmeId, levelId: 6, save: true),
      ]) {
        expect(accessOf(path), RouteAccess.guestAllowed, reason: path);
      }
    });

    test('the form, Review and Sent are account-only; the query is '
        'ignored', () {
      for (final path in [
        AppRoutes.applyFormPath,
        AppRoutes.applyReviewPath,
        AppRoutes.applySentPath,
        '${AppRoutes.applyFormPath}?x=1',
      ]) {
        expect(accessOf(path), RouteAccess.accountOnly, reason: path);
      }
    });

    test('the removed apply segment (P.6) is just the catalogue again', () {
      expect(
        accessOf('${AppRoutes.programmeLocation(_programmeId)}/apply'),
        RouteAccess.guestAllowed,
      );
    });

    test('the form and a pending save are valid sign-in returns', () {
      bool route(String path) => const {
        AppRoutes.applyFormPath,
        '/explore/programme/$_programmeId',
      }.contains(Uri.parse(path).path);
      expect(isValidReturnPath(AppRoutes.applyFormPath, route), isTrue);
      expect(
        isValidReturnPath(
          AppRoutes.programmeLocation(_programmeId, save: true),
          route,
        ),
        isTrue,
      );
    });
  });

  group('the apply flow', () {
    late ApplyFlowHarness app;
    late MockSubmitApplicationUseCase submit;

    setUp(() async {
      app = ApplyFlowHarness()..setUp();
      // The harness's Review cubit sends through a bare mock; this one is
      // scripted, so the send can succeed.
      submit = MockSubmitApplicationUseCase();
      final watch = sl<WatchSelectionUseCase>();
      final labels = MockGetProgrammeLabelsUseCase();
      when(labels.call).thenAnswer((_) async => ProgrammeLabels.none);
      final findOfferings = MockFindOfferingsUseCase();
      when(() => findOfferings.cached(any())).thenReturn(const []);
      final checkDuplicates = MockCheckDuplicatesUseCase();
      when(
        () => checkDuplicates(any()),
      ).thenAnswer((_) async => DuplicateCheck.unchecked);
      await sl.unregister<ReviewCubit>();
      sl.registerFactoryParam<ReviewCubit, String, void>(
        (owner, _) => ReviewCubit(
          ownerUserId: owner,
          watchSelection: watch,
          getDraft: GetApplicationDraftUseCase(app.repository),
          submitApplication: submit,
          clearSelection: ClearSelectionUseCase(app.repository),
          removeUniversity: RemoveUniversityUseCase(app.repository),
          findMissing: MockFindMissingUniversitiesUseCase(),
          getLabels: labels,
          findOfferings: findOfferings,
          refreshSelection: RefreshSelectionUseCase(app.repository),
          checkDuplicates: checkDuplicates,
          findArrived: MockFindArrivedApplicationUseCase(),
          getProgramme: programmeStillListed(),
          loadCountries: ApplySamples.loadCountries(),
          getDocumentsStatus: documentsComplete(),
        ),
      );
    });

    tearDown(sl.reset);

    Finder button(String label) => find.widgetWithText(AppButton, label);

    /// A guest on Explore with three universities picked, who opens the
    /// selection sheet, taps Continue, and takes [choice] on G.3.
    Future<void> continueAsGuestAnd(WidgetTester tester, String choice) async {
      app.startSelection();
      await app.pump(tester);
      expect(find.byType(ExplorePage), findsOneWidget);
      await tester.tap(find.byType(SelectionBar));
      await tester.pumpAndSettle();
      await tester.tap(button(_en.applyContinue(3)));
      await tester.pumpAndSettle();
      expect(find.text(_en.applyPromptTitle), findsOneWidget);
      await tester.tap(button(choice));
      await tester.pumpAndSettle();
    }

    void expectFormWithSelection() {
      expect(app.location, AppRoutes.applyFormPath);
      expect(find.byType(ApplyFormPage), findsOneWidget);
      expect(find.text(_en.applySendingTo(3)), findsOneWidget);
      expect(app.repository.current?.count, 3);
    }

    testWidgets('guest Continue → Sign in → /apply with the selection', (
      tester,
    ) async {
      await continueAsGuestAnd(tester, _en.guestPromptSignIn);
      expect(find.byType(SignInPage), findsOneWidget);
      expect(
        app.location,
        AppRoutes.withFrom(AppRoutes.signInPath, AppRoutes.applyFormPath),
      );

      app.authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();

      expect(find.byType(SignInPage), findsNothing);
      expectFormWithSelection();
      expect(app.prefill?.ownerUserId, sampleSession.userId);
    });

    testWidgets('guest Continue → Create account → Account created → '
        '/apply with the selection', (tester) async {
      await continueAsGuestAnd(tester, _en.accountPromptCreateAccount);
      expect(find.byType(SignUpPage), findsOneWidget);
      expect(
        app.location,
        AppRoutes.withFrom(AppRoutes.signUpPath, AppRoutes.applyFormPath),
      );

      app.authBloc.add(AuthEvent.accountCreated(sampleSession));
      await tester.pumpAndSettle();
      expect(find.byType(AccountCreatedPage), findsOneWidget);
      await tester.tap(find.text(_en.accountCreatedStart));
      await tester.pumpAndSettle();

      expect(find.byType(AccountCreatedPage), findsNothing);
      expectFormWithSelection();
    });

    testWidgets('Sent → back exits to Explore, not Review', (tester) async {
      when(() => submit(any())).thenAnswer(
        (_) async => Right(
          ApplicationSent(applicationId: 1, universityIds: const [1, 2]),
        ),
      );
      app.startSelection([1, 2]);
      await app.pump(
        tester,
        initial: const AuthState.authenticated(student: sampleStudent),
      );
      app.router.go(AppRoutes.applyFormPath);
      await tester.pumpAndSettle();
      await tester.tap(button(_en.applyReview));
      await tester.pumpAndSettle();
      expect(find.byType(ReviewPage), findsOneWidget);
      await tester.tap(button(_en.applySendTo(2)));
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationSentPage), findsOneWidget);
      expect(app.location, AppRoutes.applySentPath);
      expect(app.router.canPop(), isFalse);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(ApplicationSentPage), findsNothing);
      expect(find.byType(ReviewPage), findsNothing);
      expect(find.byType(ExplorePage), findsOneWidget);
      expect(app.location, AppRoutes.explorePath);
    });

    testWidgets('a cold /apply with no selection goes to Explore', (
      tester,
    ) async {
      await app.pump(
        tester,
        initial: const AuthState.authenticated(student: sampleStudent),
      );
      expect(app.repository.current, isNull);

      app.router.go(AppRoutes.applyFormPath);
      await tester.pumpAndSettle();

      expect(find.byType(ApplyFormPage), findsNothing);
      expect(find.byType(ExplorePage), findsOneWidget);
      expect(app.location, AppRoutes.explorePath);
    });

    testWidgets('cold /apply/review and pick universities with no '
        'selection go to Explore', (tester) async {
      await app.pump(
        tester,
        initial: const AuthState.authenticated(student: sampleStudent),
      );

      for (final path in [
        AppRoutes.applyReviewPath,
        AppRoutes.pickUniversitiesPath,
      ]) {
        app.router.go(path);
        await tester.pumpAndSettle();
        expect(find.byType(ReviewPage), findsNothing, reason: path);
        expect(find.byType(PickUniversitiesPage), findsNothing, reason: path);
        expect(app.location, AppRoutes.explorePath, reason: path);
      }
    });
  });

  group('F.9: a guest saves a programme', () {
    late ApplyFlowHarness app;
    late AuthApiHarness api;
    final p1 = AppRoutes.programmeLocation(_programmeId);

    setUp(() async {
      app = ApplyFlowHarness()..setUp();
      api = AuthApiHarness();
      api.adapter
        ..onPath(
          ApiEndpoints.universities,
          catalogueResponse('universities_all_200'),
        )
        ..onPath('/api/departments', catalogueResponse('departments_list_200'))
        ..onPath('/api/degrees', catalogueResponse('degrees_list_200'))
        ..onPath(
          '/api/programs',
          catalogueResponse('programs_by_university_200'),
        )
        ..onPath(
          '/api/programs/$_programmeId',
          catalogueResponse('program_by_id_200'),
        )
        ..enqueueAll([
          savedResponse('wishlist_list_empty_200'),
          savedResponse('wishlist_add_200'),
          _listWithProgramme(),
        ]);
      final online = MockGetConnectivityStatusUseCase();
      when(
        () => online(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
      sl
        ..registerLazySingleton<ApiClient>(() => api.client)
        ..registerLazySingleton<GetConnectivityStatusUseCase>(() => online)
        ..registerLazySingleton<AppLogger>(MockAppLogger.new)
        ..registerLazySingleton<UserDataCleaner>(
          () => UserDataCleaner(logger: MockAppLogger()),
        );
      // The real catalogue stack, with the fake Explore put back on top.
      await unregisterFakeExplore();
      registerCatalogueDependencies(sl);
      await sl.unregister<ExploreCubit>();
      registerFakeExplore();
      registerSavedDependencies(sl);
    });

    tearDown(() async {
      await sl.reset();
      await api.dispose();
    });

    testWidgets('heart → Sign in → P.1 with the programme saved and the '
        'flag gone', (tester) async {
      // The test binding answers the pages' photos with 400.
      final original = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exception is NetworkImageLoadException) return;
        original?.call(details);
      };
      addTearDown(() => FlutterError.onError = original);

      await app.pump(tester);
      unawaited(app.router.push<void>(p1));
      await tester.pumpAndSettle();
      expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
      final heart = find.descendant(
        of: find.byType(HeartButton),
        matching: find.byType(AppIconButton),
      );

      await tester.tap(heart);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, _en.guestPromptSignIn));
      await tester.pumpAndSettle();
      expect(find.byType(SignInPage), findsOneWidget);
      expect(
        app.location,
        AppRoutes.withFrom(
          AppRoutes.signInPath,
          AppRoutes.programmeLocation(_programmeId, save: true),
        ),
      );

      app.authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();

      expect(find.byType(SignInPage), findsNothing);
      expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
      expect(app.location, p1, reason: 'the save flag is consumed once');
      expect(tester.widget<AppIconButton>(heart).selected, isTrue);
      expect(
        [
          for (final r in api.adapter.requests)
            if (r.uri.path.startsWith('/api/Wishlist'))
              '${r.method} ${r.uri.path}',
        ],
        [
          'GET /api/Wishlist',
          'POST /api/Wishlist/$_programmeId',
          'GET /api/Wishlist',
        ],
      );
    });
  });
}

/// `GET Wishlist` after the save: the captured list, whose first item is
/// the programme being saved.
FakeResponse _listWithProgramme() {
  final body =
      jsonDecode(jsonEncode(savedFixtureBody('wishlist_list_three_200')))
          as Map<String, dynamic>;
  final first = (body['data'] as List<dynamic>).first as Map<String, dynamic>;
  first['programId'] = _programmeId;
  (first['program'] as Map<String, dynamic>)['id'] = _programmeId;
  return FakeResponse.json(body);
}
