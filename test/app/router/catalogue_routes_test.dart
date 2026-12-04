import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/notifications_guest_page.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/field_results_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/all_fields_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/field_results_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/universities_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_programmes_page.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/pre_prompt_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../features/catalogue/catalogue_mocks.dart';
import '../../features/catalogue/catalogue_samples.dart';
import '../../features/notifications/notifications_mocks.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The catalogue's routes on the app's real router (spec 005, T027;
/// contracts/catalogue-routing.md §1 and §4).
void main() {
  late AuthBloc authBloc;
  late GoRouter router;
  late MockUniversitiesBloc universitiesBloc;
  late MockFieldResultsCubit fieldCubit;
  late MockUniversityDetailsCubit detailsCubit;
  late MockUniversityProgrammesBloc programmesBloc;
  late MockProgrammeDetailsCubit programmeCubit;
  late MockNotificationsListCubit notificationsCubit;

  // U.3 at Bachelor: no placeholders to keep the frames busy, and a
  // "Keep {level}" button to close with.
  const fieldState = FieldResultsState(
    status: CatalogueStatus.empty,
    field: CatalogueSamples.accounting,
    levels: [CatalogueSamples.diploma, CatalogueSamples.bachelor],
    levelId: 5,
  );

  setUp(() {
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
    universitiesBloc = MockUniversitiesBloc();
    whenListen(
      universitiesBloc,
      const Stream<UniversitiesState>.empty(),
      initialState: const UniversitiesState(),
    );
    sl.registerFactory<UniversitiesBloc>(() => universitiesBloc);
    fieldCubit = MockFieldResultsCubit();
    whenListen(
      fieldCubit,
      const Stream<FieldResultsState>.empty(),
      initialState: fieldState,
    );
    when(() => fieldCubit.load(any(), any())).thenAnswer((_) async {});
    sl.registerFactory<FieldResultsCubit>(() => fieldCubit);
    // U.10: a still state (U.14's shimmer never settles).
    detailsCubit = MockUniversityDetailsCubit();
    whenListen(
      detailsCubit,
      const Stream<UniversityDetailsState>.empty(),
      initialState: const UniversityDetailsState(
        status: CatalogueStatus.notFound,
      ),
    );
    when(() => detailsCubit.load(any(), any())).thenAnswer((_) async {});
    sl.registerFactory<UniversityDetailsCubit>(() => detailsCubit);
    programmesBloc = MockUniversityProgrammesBloc();
    whenListen(
      programmesBloc,
      const Stream<UniversityProgrammesState>.empty(),
      initialState: const UniversityProgrammesState(
        status: CatalogueStatus.notFound,
      ),
    );
    sl.registerFactory<UniversityProgrammesBloc>(() => programmesBloc);
    // P.1: a still state (P.5's shimmer never settles).
    programmeCubit = MockProgrammeDetailsCubit();
    whenListen(
      programmeCubit,
      const Stream<ProgrammeDetailsState>.empty(),
      initialState: const ProgrammeDetailsState(
        status: CatalogueStatus.notFound,
      ),
    );
    when(() => programmeCubit.load(any())).thenAnswer((_) async {});
    sl.registerFactory<ProgrammeDetailsCubit>(() => programmeCubit);
    registerFakeSignIn(sl);
    // N.2: a still state (N.10's shimmer never settles).
    notificationsCubit = MockNotificationsListCubit();
    whenListen(
      notificationsCubit,
      const Stream<NotificationsListState>.empty(),
      initialState: const NotificationsListState(
        view: NotificationsListView.empty,
      ),
    );
    when(
      () => notificationsCubit.open(highlight: any(named: 'highlight')),
    ).thenAnswer((_) async {});
    sl.registerFactory<NotificationsListCubit>(() => notificationsCubit);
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

  Future<void> go(WidgetTester tester, String location) async {
    router.go(location);
    await tester.pumpAndSettle();
  }

  testWidgets('case 7: go builds Explore › U.7, and back returns to Explore', (
    tester,
  ) async {
    await pumpRouter(tester);
    await go(tester, '/explore/university/7');

    expect(find.byType(UniversityDetailsPage), findsOneWidget);
    verify(() => detailsCubit.load(7, null)).called(1);
    expect(find.byType(AppTabBar), findsNothing);

    router.pop();
    await tester.pumpAndSettle();
    expect(uri(), AppRoutes.explorePath);
    expect(find.byType(UniversityDetailsPage), findsNothing);
    expect(find.byType(ExplorePage), findsOneWidget);
  });

  testWidgets('case 8: go builds Explore › U.7 › P.2', (tester) async {
    await pumpRouter(tester);
    await go(tester, '/explore/university/7/programmes?level=6');

    expect(find.byType(UniversityProgrammesPage), findsOneWidget);
    verify(
      () => programmesBloc.add(
        const UniversityProgrammesEvent.started(universityId: 7, levelId: 6),
      ),
    ).called(1);
    expect(
      find.byType(UniversityDetailsPage, skipOffstage: false),
      findsOneWidget,
    );

    router.pop();
    await tester.pumpAndSettle();
    // go_router builds the parent with the link's query, so U.7 below a
    // linked P.2 starts on the same level.
    expect(uri(), '/explore/university/7?level=6');
    expect(find.byType(UniversityDetailsPage), findsOneWidget);
    expect(find.byType(UniversityProgrammesPage), findsNothing);
    verify(() => detailsCubit.load(7, 6)).called(1);
  });

  testWidgets('case 9: P.2 pushed from P.1 shows on top', (tester) async {
    await pumpRouter(tester);
    await go(tester, '/explore/programme/42');
    expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
    verify(() => programmeCubit.load(42)).called(1);

    unawaited(
      router.push(AppRoutes.universityProgrammesLocation(7, levelId: 6)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(UniversityProgrammesPage), findsOneWidget);
    verify(
      () => programmesBloc.add(
        const UniversityProgrammesEvent.started(universityId: 7, levelId: 6),
      ),
    ).called(1);
    expect(
      find.byType(ProgrammeDetailsPage, skipOffstage: false),
      findsOneWidget,
    );

    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
    expect(find.byType(UniversityProgrammesPage), findsNothing);
  });

  testWidgets('the field results stay in the branch, with the tab bar', (
    tester,
  ) async {
    await pumpRouter(tester);
    await go(tester, AppRoutes.fieldLocation(3, levelId: 6));

    expect(find.byType(FieldResultsPage), findsOneWidget);
    verify(() => fieldCubit.load(3, 6)).called(1);
    expect(find.byType(AppTabBar), findsOneWidget);
  });

  testWidgets('All fields stays in the branch, with the tab bar, and starts '
      'its own cubit on the level (FR-041)', (tester) async {
    await unregisterFakeExplore();
    final fields = MockExploreCubit();
    whenListen(
      fields,
      const Stream<ExploreState>.empty(),
      initialState: fakeExploreState,
    );
    when(fields.load).thenAnswer((_) async {});
    when(
      () => fields.load(levelId: any(named: 'levelId')),
    ).thenAnswer((_) async {});
    sl.registerFactory<ExploreCubit>(() => fields);

    await pumpRouter(tester);
    await go(tester, AppRoutes.fieldsLocation(levelId: 6));

    expect(find.byType(AllFieldsPage), findsOneWidget);
    expect(find.byType(AppTabBar), findsOneWidget);
    verify(() => fields.load(levelId: 6)).called(1);
  });

  testWidgets('a field id that is not a positive integer loads no field', (
    tester,
  ) async {
    await pumpRouter(tester);
    await go(tester, '/explore/field/abc');
    verify(() => fieldCubit.load(0, null)).called(1);
  });

  group('case 10: U.2 hands its level back to Explore', () {
    late MockExploreCubit explore;

    setUp(() async {
      await unregisterFakeExplore();
      explore = MockExploreCubit();
      whenListen(
        explore,
        const Stream<ExploreState>.empty(),
        initialState: fakeExploreState.copyWith(levelId: 6),
      );
      when(explore.load).thenAnswer((_) async {});
      when(() => explore.applyReturnedLevel(any())).thenReturn(null);
      sl.registerFactory<ExploreCubit>(() => explore);
    });

    Future<void> openField(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('field-1')));
      await tester.pumpAndSettle();
      expect(find.byType(FieldResultsPage), findsOneWidget);
      verify(() => fieldCubit.load(1, 6)).called(1);
    }

    testWidgets('on system back', (tester) async {
      await pumpRouter(tester);
      await openField(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(FieldResultsPage), findsNothing);
      expect(find.byType(ExplorePage), findsOneWidget);
      verify(() => explore.applyReturnedLevel(5)).called(1);
    });

    testWidgets("on the app bar's back", (tester) async {
      await pumpRouter(tester);
      await openField(tester);

      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorePage), findsOneWidget);
      verify(() => explore.applyReturnedLevel(5)).called(1);
    });

    testWidgets('on "Keep {level}, change field"', (tester) async {
      await pumpRouter(tester);
      await openField(tester);

      await tester.tap(
        find.widgetWithText(AppButton, _en.fieldKeepLevel(isolate('Bachelor'))),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExplorePage), findsOneWidget);
      verify(() => explore.applyReturnedLevel(5)).called(1);
    });

    testWidgets('not when the Explore tab is tapped again, and Explore '
        'still opens a field', (tester) async {
      await pumpRouter(tester);
      await openField(tester);

      await tester.tap(find.text(_en.tabExplore));
      await tester.pumpAndSettle();
      expect(find.byType(FieldResultsPage), findsNothing);
      verifyNever(() => explore.applyReturnedLevel(any()));

      await openField(tester);
    });
  });

  testWidgets('the universities list reads focus and level, and starts '
      'its bloc', (tester) async {
    await pumpRouter(tester);
    // Not settled: the list shimmers while it loads.
    router.go(AppRoutes.universitiesLocation(focus: true, levelId: 5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final page = tester.widget<UniversitiesPage>(find.byType(UniversitiesPage));
    expect(page.focus, isTrue);
    expect(page.levelId, 5);
    expect(find.byType(AppTabBar), findsNothing);
    verify(
      () => universitiesBloc.add(const UniversitiesEvent.started()),
    ).called(1);
  });

  group('catalogue slots (spec 006, routing-and-slots §2)', () {
    for (final (location, page) in [
      (AppRoutes.universitiesLocation(), UniversitiesPage),
      (AppRoutes.universityLocation(7), UniversityDetailsPage),
      (AppRoutes.universityProgrammesLocation(7), UniversityProgrammesPage),
      (AppRoutes.programmeLocation(42), ProgrammeDetailsPage),
    ]) {
      testWidgets('$location sits inside CatalogueSlots', (tester) async {
        await pumpRouter(tester);
        router.go(location);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(
          find.ancestor(
            of: find.byType(page),
            matching: find.byType(CatalogueSlots),
          ),
          findsOneWidget,
        );
      });
    }
  });

  group('a guest', () {
    for (final location in [
      AppRoutes.fieldLocation(3),
      AppRoutes.fieldsLocation(),
      AppRoutes.universitiesLocation(),
      AppRoutes.universityLocation(7),
      AppRoutes.universityProgrammesLocation(7),
      AppRoutes.programmeLocation(42),
      AppRoutes.notificationsPath,
    ]) {
      testWidgets('may open $location', (tester) async {
        await pumpRouter(tester);
        router.go(location);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(uri(), location);
        expect(
          find.byType(switch (location) {
            _ when location == AppRoutes.universitiesLocation() =>
              UniversitiesPage,
            _ when location == AppRoutes.fieldLocation(3) => FieldResultsPage,
            _ when location == AppRoutes.fieldsLocation() => AllFieldsPage,
            _ when location == AppRoutes.universityLocation(7) =>
              UniversityDetailsPage,
            _ when location == AppRoutes.universityProgrammesLocation(7) =>
              UniversityProgrammesPage,
            _ when location == AppRoutes.programmeLocation(42) =>
              ProgrammeDetailsPage,
            _ => NotificationsGuestPage,
          }),
          findsOneWidget,
        );
      });
    }

    testWidgets("P.6's old location is gone (spec 006): no page answers it", (
      tester,
    ) async {
      await pumpRouter(
        tester,
        initial: const AuthState.authenticated(student: sampleStudent),
      );
      await go(tester, '/explore/programme/42/apply?university=7');

      expect(find.byType(ProgrammeDetailsPage), findsNothing);
    });
  });

  group('notifications (spec 008 T028)', () {
    const signedIn = AuthState.authenticated(student: sampleStudent);

    testWidgets('a guest gets G.6 and no list is made', (tester) async {
      await pumpRouter(tester);
      await go(tester, AppRoutes.notificationsPath);

      expect(find.byType(NotificationsGuestPage), findsOneWidget);
      expect(find.byType(NotificationsPage), findsNothing);
      verifyNever(
        () => notificationsCubit.open(highlight: any(named: 'highlight')),
      );
    });

    testWidgets('a guest at G.6: only the guest state on screen, no unread '
        'badge, no push pre-prompt (T043, FR-032)', (tester) async {
      await pumpRouter(tester);
      await go(tester, AppRoutes.notificationsPath);

      // G.6 is the one and only body: no list, no N.6 pre-prompt (the slot
      // is Explore's, and builds nothing for a guest).
      expect(find.byType(NotificationsGuestPage), findsOneWidget);
      expect(find.byType(PrePromptSheet), findsNothing);
      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(find.byType(AppConfirmSheet), findsNothing);
      expect(find.byType(NotificationsPage), findsNothing);
      expect(find.bySemanticsLabel(_en.notificationsUnreadLabel), findsNothing);
      verifyNever(
        () => notificationsCubit.open(highlight: any(named: 'highlight')),
      );
    });

    testWidgets('a signed-in student gets the list, opened at once', (
      tester,
    ) async {
      await pumpRouter(tester, initial: signedIn);
      await go(tester, AppRoutes.notificationsPath);

      expect(find.byType(NotificationsPage), findsOneWidget);
      expect(find.byType(NotificationsGuestPage), findsNothing);
      verify(() => notificationsCubit.open()).called(1);
    });

    testWidgets("the link's highlight reaches the cubit", (tester) async {
      await pumpRouter(tester, initial: signedIn);
      await go(tester, AppRoutes.notificationsLocation(highlight: 42));
      verify(() => notificationsCubit.open(highlight: 42)).called(1);
    });

    testWidgets('a highlight that is not a positive integer is null', (
      tester,
    ) async {
      await pumpRouter(tester, initial: signedIn);
      await go(tester, '/notifications?highlight=abc');
      verify(() => notificationsCubit.open()).called(1);
    });

    testWidgets('back pops to what was below', (tester) async {
      await pumpRouter(tester, initial: signedIn);
      unawaited(router.push(AppRoutes.notificationsPath));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(uri(), AppRoutes.explorePath);
      expect(find.byType(NotificationsPage), findsNothing);
    });

    testWidgets('back opens Explore when the page is the first one', (
      tester,
    ) async {
      await pumpRouter(tester, initial: signedIn);
      await go(tester, AppRoutes.notificationsPath);
      expect(router.canPop(), isFalse);
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(uri(), AppRoutes.explorePath);
    });

    testWidgets('N.4 "Back to Explore" opens Explore', (tester) async {
      await pumpRouter(tester, initial: signedIn);
      await go(tester, AppRoutes.notificationsPath);
      await tester.tap(
        find.widgetWithText(AppButton, _en.catalogueBackToExplore),
      );
      await tester.pumpAndSettle();
      expect(uri(), AppRoutes.explorePath);
    });

    testWidgets(
      'signing out on the page leaves the list and closes the cubit',
      (
        tester,
      ) async {
        await pumpRouter(tester, initial: signedIn);
        await go(tester, AppRoutes.notificationsPath);
        expect(find.byType(NotificationsPage), findsOneWidget);

        authBloc.add(const AuthEvent.signOutRequested());
        await tester.pumpAndSettle();

        expect(find.byType(NotificationsPage), findsNothing);
        verify(() => notificationsCubit.close()).called(1);
      },
    );
  });

  group('ids that are not positive integers reach the page as null', () {
    for (final location in [
      '/explore/university/abc',
      '/explore/university/0',
      '/explore/university/-3',
    ]) {
      testWidgets(location, (tester) async {
        await pumpRouter(tester);
        await go(tester, location);

        expect(find.byType(NotFoundPage), findsNothing);
        expect(find.byType(UniversityDetailsPage), findsOneWidget);
        verify(() => detailsCubit.load(null, null)).called(1);
      });
    }

    testWidgets('/explore/university/abc/programmes', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/explore/university/abc/programmes');

      expect(find.byType(NotFoundPage), findsNothing);
      verify(
        () => programmesBloc.add(
          const UniversityProgrammesEvent.started(universityId: null),
        ),
      ).called(1);
    });

    for (final location in ['/explore/programme/1.5']) {
      testWidgets(location, (tester) async {
        await pumpRouter(tester);
        await go(tester, location);

        expect(find.byType(NotFoundPage), findsNothing);
        expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
        verify(() => programmeCubit.load(null)).called(1);
      });
    }

    testWidgets('a level that is not a positive integer is no level', (
      tester,
    ) async {
      await pumpRouter(tester);
      await go(tester, '/explore/university/7?level=x');

      verify(() => detailsCubit.load(7, null)).called(1);
    });
  });
}
