import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:apply_uni_app/app/router/router_location.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/application_details_page.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/applied_university_row.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/applications/applications_mocks.dart';
import '../../features/applications/applications_samples.dart';
import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../features/catalogue/catalogue_mocks.dart';
import '../../features/notifications/notifications_mocks.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_applications.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// One application's route on the app's real router (spec 007 US2, T032;
/// contracts/routing-and-slots.md §1).
void main() {
  late AuthBloc authBloc;
  late GoRouter router;
  late MockGetApplicationUseCase getApplication;
  late MockGetApplicationLabelsUseCase getLabels;
  late MockGetUniversityRowsUseCase getRows;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late MockUniversityDetailsCubit universityCubit;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetApplicationParams(1));
    registerFallbackValue(const GetApplicationLabelsParams(departmentId: 1));
    registerFallbackValue(const GetUniversityRowsParams([]));
  });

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
    // The Applications tab, which "Go to Applications" lands on.
    registerNoApplications();

    getApplication = MockGetApplicationUseCase();
    getLabels = MockGetApplicationLabelsUseCase();
    getRows = MockGetUniversityRowsUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(() => getApplication(any())).thenAnswer(
      (_) async => Right(
        ApplicationFound(
          ApplicationDetails(
            summary: ApplicationsSamples.application(
              id: 25,
              universityCount: 2,
            ),
          ),
        ),
      ),
    );
    when(
      () => getLabels(any()),
    ).thenAnswer((_) async => const Right(ApplicationLabels.none));
    when(() => getRows(any())).thenAnswer(
      (_) async => const Right([
        UniversityRowInfo(name: 'APU', fee: r'5800$', opensDetails: true),
        UniversityRowInfo(name: 'Gone', opensDetails: false),
      ]),
    );
    sl.registerFactory<ApplicationDetailsCubit>(
      () => ApplicationDetailsCubit(
        getApplication: getApplication,
        getLabels: getLabels,
        getRows: getRows,
        getConnectivity: getConnectivity,
      ),
    );

    // U.7, a still state: the university a row opens.
    universityCubit = MockUniversityDetailsCubit();
    whenListen(
      universityCubit,
      const Stream<UniversityDetailsState>.empty(),
      initialState: const UniversityDetailsState(
        status: CatalogueStatus.notFound,
      ),
    );
    when(() => universityCubit.load(any(), any())).thenAnswer((_) async {});
    sl.registerFactory<UniversityDetailsCubit>(() => universityCubit);
  });

  tearDown(sl.reset);

  Future<void> pumpRouter(
    WidgetTester tester, {
    AuthState initial = const AuthState.authenticated(student: sampleStudent),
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

  Future<void> go(WidgetTester tester, String location) async {
    router.go(location);
    await tester.pumpAndSettle();
  }

  test(
    'an application is account-only, as the tab bar stays out of guests',
    () {
      expect(
        accessOf(AppRoutes.applicationDetailsPath(25)),
        RouteAccess.accountOnly,
      );
      expect(accessOf(AppRoutes.applicationsPath), RouteAccess.guestAllowed);
    },
  );

  test('the location builds from the pattern', () {
    expect(AppRoutes.applicationDetailsPath(25), '/applications/25');
    expect(AppRoutes.applicationDetailsPattern, '/applications/:id');
  });

  testWidgets('/applications/25 opens MA.2 over the tabs, and loads it', (
    tester,
  ) async {
    await pumpRouter(tester);
    await go(tester, '/applications/25');

    expect(find.byType(ApplicationDetailsPage), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
    expect(uri(), '/applications/25');
    verify(() => getApplication(const GetApplicationParams(25))).called(1);
    expect(find.byType(AppliedUniversityRow), findsNWidgets(2));
    expect(find.text(_en.applicationsDetailTitle), findsOneWidget);
    expect(find.text(_en.applicationsSentTo(2)), findsOneWidget);
  });

  testWidgets('a card of the list pushes it, and back returns to the list', (
    tester,
  ) async {
    await pumpRouter(tester);
    await go(tester, AppRoutes.applicationsPath);
    expect(find.byType(ApplicationsPage), findsOneWidget);

    unawaited(router.push(AppRoutes.applicationDetailsPath(25)));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationDetailsPage), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
    expect(uri(), AppRoutes.applicationsPath);
    expect(find.byType(ApplicationDetailsPage), findsNothing);
    expect(find.byType(ApplicationsPage), findsOneWidget);
  });

  testWidgets('/applications/abc is MA.7, and nothing is asked', (
    tester,
  ) async {
    await pumpRouter(tester);
    await go(tester, '/applications/abc');

    expect(find.byType(ApplicationDetailsPage), findsOneWidget);
    expect(find.text(_en.applicationsNotFoundTitle), findsOneWidget);
    verifyNever(() => getApplication(any()));
    verifyNever(() => getLabels(any()));
    verifyNever(() => getRows(any()));
  });

  testWidgets('an id the server has no application for is MA.7', (
    tester,
  ) async {
    when(
      () => getApplication(any()),
    ).thenAnswer((_) async => const Right(ApplicationNotFound()));
    await pumpRouter(tester);
    await go(tester, '/applications/99999999');

    expect(find.text(_en.applicationsNotFoundTitle), findsOneWidget);
    verify(
      () => getApplication(const GetApplicationParams(99999999)),
    ).called(1);
  });

  testWidgets("MA.7's button goes to the Applications tab", (tester) async {
    await pumpRouter(tester);
    await go(tester, '/applications/abc');

    await tester.tap(find.text(_en.applicationsGoToApplications));
    await tester.pumpAndSettle();

    expect(uri(), AppRoutes.applicationsPath);
    expect(find.byType(ApplicationDetailsPage), findsNothing);
    expect(find.byType(ApplicationsPage), findsOneWidget);
    expect(find.byType(AppTabBar), findsOneWidget);
  });

  testWidgets('a university row that opens goes to U.7 over MA.2', (
    tester,
  ) async {
    await pumpRouter(tester);
    await go(tester, '/applications/25');

    await tester.tap(find.byType(AppliedUniversityRow).first);
    await tester.pumpAndSettle();

    expect(find.byType(UniversityDetailsPage), findsOneWidget);
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      AppRoutes.universityLocation(100),
    );
    verify(() => universityCubit.load(100, null)).called(1);

    // Back returns to the application.
    router.pop();
    await tester.pumpAndSettle();
    expect(uri(), '/applications/25');
    expect(find.byType(ApplicationDetailsPage), findsOneWidget);
  });

  testWidgets('a row the catalogue lacks goes nowhere', (tester) async {
    await pumpRouter(tester);
    await go(tester, '/applications/25');

    await tester.tap(find.byType(AppliedUniversityRow).last);
    await tester.pumpAndSettle();

    expect(uri(), '/applications/25');
    expect(find.byType(UniversityDetailsPage), findsNothing);
  });

  testWidgets('a guest opening it lands on Sign in, with where from', (
    tester,
  ) async {
    await pumpRouter(tester, initial: const AuthState.guest());
    await go(tester, '/applications/25');

    expect(find.byType(ApplicationDetailsPage), findsNothing);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(uri(), '/sign-in?from=%2Fapplications%2F25');
    verifyNever(() => getApplication(any()));
  });

  // Spec 009 FR-059 (PROVISIONAL R16): a status notification in the list opens
  // its application over the list.
  group('from a status notification in the list', () {
    late MockNotificationsListCubit notifications;

    setUp(() {
      notifications = MockNotificationsListCubit();
      whenListen(
        notifications,
        const Stream<NotificationsListState>.empty(),
        initialState: const NotificationsListState(
          view: NotificationsListView.content,
          newItems: [
            AppNotification(
              id: 10,
              title: 'Status changed',
              body: 'Body',
              target: NotificationTarget.applicationStatus(25),
            ),
          ],
        ),
      );
      when(
        () => notifications.open(highlight: any(named: 'highlight')),
      ).thenAnswer((_) async {});
      when(() => notifications.tapRow(any())).thenAnswer((_) async {});
      when(notifications.refreshPermission).thenAnswer((_) async {});
      when(notifications.messageShown).thenReturn(null);
      sl.registerFactory<NotificationsListCubit>(() => notifications);
    });

    testWidgets('the tap marks the row and opens MA.2 over the list; back '
        'returns to the list', (tester) async {
      await pumpRouter(tester);
      await go(tester, AppRoutes.notificationsPath);

      await tester.tap(find.text('Status changed'));
      await tester.pumpAndSettle();

      verify(() => notifications.tapRow(10)).called(1);
      expect(find.byType(ApplicationDetailsPage), findsOneWidget);
      expect(uri(), AppRoutes.notificationsPath);
      expect(router.topLocation.path, '/applications/25');
      verify(() => getApplication(const GetApplicationParams(25))).called(1);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationDetailsPage), findsNothing);
      expect(find.text('Status changed'), findsOneWidget);
    });

    testWidgets('an application the server does not have shows the '
        'not-found state', (tester) async {
      when(
        () => getApplication(any()),
      ).thenAnswer((_) async => const Right(ApplicationNotFound()));
      await pumpRouter(tester);
      await go(tester, AppRoutes.notificationsPath);

      await tester.tap(find.text('Status changed'));
      await tester.pumpAndSettle();

      expect(find.text(_en.applicationsNotFoundTitle), findsOneWidget);
    });
  });
}
