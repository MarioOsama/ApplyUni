// The Saved tab's root as the app builds it (spec 006 T070, US7): a
// signed-in student gets the `SavedPage` over a cubit that loads the list, a
// guest gets G.4 and asks the server nothing, and a row opens P.1 over the
// tab bar. On the app's real router with the real saved and catalogue stacks
// over the captured fixtures. No real network.
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/saved_dependencies.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/guest_tab_prompt.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/saved/data/saved_store.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/presentation/pages/saved_page.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_api_harness.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/catalogue/catalogue_fixtures.dart';
import '../../features/saved/saved_fixtures.dart';
import '../../helpers/apply_flow_harness.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const AuthState _signedIn = AuthState.authenticated(student: sampleStudent);

/// `wishlist_list_three_200`'s first row: programme 367, at "Mahsa".
const int _firstProgramme = 367;

void main() {
  late ApplyFlowHarness app;
  late AuthApiHarness api;

  setUpAll(() => registerFallbackValue(const NoParams()));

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
      // Any programme answers with the captured one: only the screen is
      // checked.
      ..onPath(
        '/api/programs/$_firstProgramme',
        catalogueResponse('program_by_id_200'),
      );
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
    await unregisterFakeExplore();
    registerCatalogueDependencies(sl);
    await sl.unregister<ExploreCubit>();
    registerFakeExplore();
    registerSavedDependencies(sl);
    // Sign-out clears the saved store too, as the real repository does.
    when(
      app.authRepository.signOut,
    ).thenAnswer((_) => sl<UserDataCleaner>().signedOut());
  });

  tearDown(() async {
    await sl.reset();
    await api.dispose();
  });

  /// The Wishlist calls the app made, as "GET /api/Wishlist".
  List<String> wishlistCalls() => [
    for (final r in api.adapter.requests)
      if (r.uri.path.startsWith('/api/Wishlist')) '${r.method} ${r.uri.path}',
  ];

  /// Runs [body] with image load failures ignored: the test binding answers
  /// every HTTP request with 400, and the logos and photos reach
  /// `FlutterError`.
  void flowTest(
    String description,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(description, (tester) async {
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception is NetworkImageLoadException) return;
      original?.call(details);
    };
    try {
      await body(tester);
    } finally {
      FlutterError.onError = original;
    }
  });

  /// The app as [initial], on the [tab] root.
  Future<void> openTab(
    WidgetTester tester,
    AppTab tab, {
    AuthState initial = _signedIn,
  }) async {
    await app.pump(tester, initial: initial);
    app.router.go(tab.path);
    await tester.pumpAndSettle();
  }

  group('Saved, signed in', () {
    flowTest('builds the SavedPage and loads the list once', (tester) async {
      api.adapter.enqueue(savedResponse('wishlist_list_three_200'));
      await openTab(tester, AppTab.saved);

      expect(find.byType(SavedPage), findsOneWidget);
      expect(find.byType(GuestTabPrompt), findsNothing);
      expect(find.byType(SavedRow), findsNWidgets(3));
      expect(find.text(_en.savedCount(3)), findsOneWidget);
      // Not picking: the tab bar, not F.2's Compare bar.
      expect(find.byType(AppTabBar), findsOneWidget);
      expect(find.byType(AppActionBar), findsNothing);
      expect(wishlistCalls(), ['GET /api/Wishlist']);
      expect(sl<SavedStore>().current, isA<SavedLoaded>());
    });

    flowTest('an empty list is F.3', (tester) async {
      api.adapter.enqueue(savedResponse('wishlist_list_empty_200'));
      await openTab(tester, AppTab.saved);

      expect(find.byType(SavedPage), findsOneWidget);
      expect(find.text(_en.savedEmptyTitle), findsOneWidget);
    });

    flowTest('a failed load is F.5, and Try again loads', (tester) async {
      api.adapter.enqueueAll([
        const FakeResponse(statusCode: 500, body: '{}'),
        savedResponse('wishlist_list_three_200'),
      ]);
      await openTab(tester, AppTab.saved);
      expect(find.text(_en.savedErrorTitle), findsOneWidget);

      await tester.tap(find.text(_en.savedTryAgain));
      await tester.pumpAndSettle();

      expect(find.byType(SavedRow), findsNWidgets(3));
      expect(wishlistCalls(), ['GET /api/Wishlist', 'GET /api/Wishlist']);
    });

    flowTest('Applications is still the placeholder', (tester) async {
      await openTab(tester, AppTab.applications);

      expect(find.byType(TabPlaceholderPage), findsOneWidget);
      expect(find.byType(SavedPage), findsNothing);
      // The shell's bottom slot on Saved reads no SavedCubit for a guest.
      expect(find.byType(AppTabBar), findsOneWidget);
      expect(wishlistCalls(), isEmpty);
    });
  });

  group('Saved, as a guest', () {
    flowTest('G.4, and nothing asks the server for a list', (tester) async {
      await openTab(tester, AppTab.saved, initial: const AuthState.guest());

      expect(find.byType(GuestTabPrompt), findsOneWidget);
      expect(find.byType(SavedPage), findsNothing);
      expect(wishlistCalls(), isEmpty);
    });

    flowTest('signing in while on it brings the SavedPage, which loads', (
      tester,
    ) async {
      api.adapter.enqueue(savedResponse('wishlist_list_three_200'));
      await openTab(tester, AppTab.saved, initial: const AuthState.guest());
      expect(wishlistCalls(), isEmpty);

      app.authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();
      // Sign in may leave the tab; the student goes back to it.
      if (find.byType(SavedPage).evaluate().isEmpty) {
        app.router.go(AppTab.saved.path);
        await tester.pumpAndSettle();
      }

      expect(find.byType(GuestTabPrompt), findsNothing);
      expect(find.byType(SavedPage), findsOneWidget);
      expect(find.byType(SavedRow), findsNWidgets(3));
      expect(wishlistCalls(), ['GET /api/Wishlist']);
    });
  });

  group('over the tab bar', () {
    flowTest('a row opens its P.1 on the root navigator; back returns to '
        'Saved with the list still there and no reload', (tester) async {
      api.adapter.enqueue(savedResponse('wishlist_list_three_200'));
      await openTab(tester, AppTab.saved);
      expect(find.byType(AppTabBar), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(SavedRow).first,
          matching: find.byType(AppListRow),
        ),
      );
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.programmeLocation(_firstProgramme));
      expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
      // Root navigator: the tab bar is not on this screen.
      expect(find.byType(AppTabBar), findsNothing);

      app.router.pop();
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.savedPath);
      expect(find.byType(ProgrammeDetailsPage), findsNothing);
      expect(find.byType(AppTabBar), findsOneWidget);
      expect(find.byType(SavedPage), findsOneWidget);
      expect(find.byType(SavedRow), findsNWidgets(3));
      expect(find.text(_en.savedCount(3)), findsOneWidget);
      // P.1's heart read the shared list and the tab did not ask again.
      expect(wishlistCalls(), ['GET /api/Wishlist']);
    });
  });

  group('signing out', () {
    flowTest('from the Saved tab: the store is cleared, the old page '
        'neither crashes nor asks the server again', (tester) async {
      api.adapter.enqueue(savedResponse('wishlist_list_three_200'));
      await openTab(tester, AppTab.saved);
      expect(find.byType(SavedRow), findsNWidgets(3));

      app.authBloc.add(const AuthEvent.signOutRequested());
      await tester.pumpAndSettle();

      expect(sl<SavedStore>().current, isA<SavedIdle>());
      expect(find.byType(SavedPage), findsNothing);
      expect(tester.takeException(), isNull);
      expect(wishlistCalls(), ['GET /api/Wishlist']);
    });
  });
}
