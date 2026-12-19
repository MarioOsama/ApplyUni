// The Saved and Applications tabs' roots as the app builds them (spec 006
// T070, US7; spec 007 T027, US1): a signed-in student gets the `SavedPage` or
// the `ApplicationsPage` over a cubit that loads the list, a guest gets G.4
// or G.5 and asks the server nothing, and a Saved row opens P.1 over the tab
// bar. On the app's real router with the real saved, applications and
// catalogue stacks over the captured fixtures. No real network.
import 'package:apply_uni_app/app/di/applications_dependencies.dart';
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/documents_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/saved_dependencies.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/guest_tab_prompt.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_card.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_entry_row.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/connected_accounts_page.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/profile_card.dart';
import 'package:apply_uni_app/features/saved/data/saved_store.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/presentation/pages/saved_page.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_row.dart';
import 'package:apply_uni_app/features/settings/presentation/pages/guest_settings_page.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/guest_account_card.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/applications/applications_fixtures.dart';
import '../../features/auth/auth_api_harness.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/catalogue/catalogue_fixtures.dart';
import '../../features/contact/contact_test_setup.dart';
import '../../features/documents/documents_fixtures.dart';
import '../../features/profile/connected_accounts_test_setup.dart';
import '../../features/saved/saved_fixtures.dart';
import '../../helpers/apply_flow_harness.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fake_profile.dart';
import '../../helpers/fake_reach_us.dart';
import '../../helpers/fake_settings.dart';
import '../../helpers/mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const AuthState _signedIn = AuthState.authenticated(student: sampleStudent);

/// `wishlist_list_three_200`'s first row: programme 367, at "Mahsa".
const int _firstProgramme = 367;

const MethodChannel _filePickerChannel = MethodChannel(
  'miguelruivo.flutter.plugins.filepicker',
);

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

class _MockGetStudent extends Mock implements GetSignedInStudentUseCase {}

void main() {
  late ApplyFlowHarness app;
  late AuthApiHarness api;
  late FakeSettings settings;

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
    // The Applications cards look their level up by programme (29 and 469
    // are the captured applications' first programmes). Scripted by path,
    // so the lookups never take a response queued for another request.
    for (final id in [29, 469]) {
      api.adapter.onPath(
        '/api/programs/$id',
        catalogueResponse('program_by_id_200'),
      );
    }
    final online = MockGetConnectivityStatusUseCase();
    when(
      () => online(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    sl
      ..registerLazySingleton<ApiClient>(() => api.client)
      ..registerLazySingleton<GetConnectivityStatusUseCase>(() => online)
      // The documents upload store takes core's service when it is built.
      ..registerLazySingleton<ConnectivityService>(MockConnectivityService.new)
      ..registerLazySingleton<AppLogger>(MockAppLogger.new)
      ..registerLazySingleton<UserDataCleaner>(
        () => UserDataCleaner(logger: MockAppLogger()),
      );
    await unregisterFakeExplore();
    registerCatalogueDependencies(sl);
    await sl.unregister<ExploreCubit>();
    registerFakeExplore();
    registerSavedDependencies(sl);
    sl.registerLazySingleton<ApplicationsChangedNotifier>(
      ApplicationsChangedNotifier.new,
    );
    registerApplicationsDependencies(sl);
    // Sign-out reaches the upload store, which wipes the file picker's
    // cache; the plugin has no host here, and a call to it would never end.
    _messenger.setMockMethodCallHandler(_filePickerChannel, (_) async => true);
    registerDocumentsDependencies(sl);
    registerFakeProfile();
    registerFakeContact();
    // The Profile tab's settings rows: notification status, version, links.
    settings = registerFakeSettings(sl);
    // Sign-out clears the saved store too, as the real repository does.
    when(
      app.authRepository.signOut,
    ).thenAnswer((_) => sl<UserDataCleaner>().signedOut());
  });

  tearDown(() async {
    _messenger.setMockMethodCallHandler(_filePickerChannel, null);
    await sl.reset();
    await api.dispose();
  });

  /// The Wishlist calls the app made, as "GET /api/Wishlist".
  List<String> wishlistCalls() => [
    for (final r in api.adapter.requests)
      if (r.uri.path.startsWith('/api/Wishlist')) '${r.method} ${r.uri.path}',
  ];

  /// The Documents calls the app made, as "GET /api/Documents/mine".
  List<String> documentsCalls() => [
    for (final r in api.adapter.requests)
      if (r.uri.path.startsWith('/api/Documents/')) '${r.method} ${r.uri.path}',
  ];

  /// The Application calls the app made, as "GET /api/Application/mine".
  List<String> applicationCalls() => [
    for (final r in api.adapter.requests)
      if (r.uri.path.startsWith('/api/Application/'))
        '${r.method} ${r.uri.path}',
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

  group('Applications, signed in', () {
    flowTest('builds the ApplicationsPage and loads the list once', (
      tester,
    ) async {
      api.adapter.enqueue(applicationsResponse('mine_three_200'));
      await openTab(tester, AppTab.applications);

      expect(find.byType(ApplicationsPage), findsOneWidget);
      expect(find.byType(TabPlaceholderPage), findsNothing);
      expect(find.byType(GuestTabPrompt), findsNothing);
      expect(find.byType(SavedPage), findsNothing);
      expect(find.byType(ApplicationCard), findsNWidgets(3));
      expect(find.text(_en.applicationsSentCount(3)), findsOneWidget);
      // The server's order: the newest application first.
      expect(
        tester
            .widget<ApplicationCard>(find.byType(ApplicationCard).first)
            .application
            .id,
        8,
      );
      expect(find.byType(AppTabBar), findsOneWidget);
      expect(applicationCalls(), ['GET /api/Application/mine']);
      // Saved's list is not asked for from here.
      expect(wishlistCalls(), isEmpty);
    });

    flowTest('an empty list is MA.3, and its button opens Explore', (
      tester,
    ) async {
      api.adapter.enqueue(applicationsResponse('mine_empty_200'));
      await openTab(tester, AppTab.applications);

      expect(find.text(_en.applicationsEmptyTitle), findsOneWidget);
      await tester.tap(find.text(_en.applicationsEmptyAction));
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.explorePath);
    });

    flowTest('a failed load is MA.5, and Try again loads', (tester) async {
      api.adapter.enqueueAll([
        const FakeResponse(statusCode: 500, body: '{}'),
        applicationsResponse('mine_one_200'),
      ]);
      await openTab(tester, AppTab.applications);
      expect(find.text(_en.applicationsErrorTitle), findsOneWidget);

      await tester.tap(find.text(_en.applicationsTryAgain));
      await tester.pumpAndSettle();

      expect(find.byType(ApplicationCard), findsOneWidget);
      expect(applicationCalls(), [
        'GET /api/Application/mine',
        'GET /api/Application/mine',
      ]);
    });

    flowTest('a card pushes the route of its application', (tester) async {
      api.adapter.enqueue(applicationsResponse('mine_three_200'));
      await openTab(tester, AppTab.applications);

      await tester.tap(find.byType(ApplicationCard).first);
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.applicationDetailsPath(8));
      expect(tester.takeException(), isNull);
    });
  });

  group('Applications, as a guest', () {
    flowTest('G.5, and nothing asks the server for a list', (tester) async {
      await openTab(
        tester,
        AppTab.applications,
        initial: const AuthState.guest(),
      );

      expect(find.byType(GuestTabPrompt), findsOneWidget);
      expect(find.byType(ApplicationsPage), findsNothing);
      expect(find.byType(TabPlaceholderPage), findsNothing);
      expect(applicationCalls(), isEmpty);
    });

    flowTest('signing in while on it brings the ApplicationsPage, which '
        'loads', (tester) async {
      api.adapter.enqueue(applicationsResponse('mine_three_200'));
      await openTab(
        tester,
        AppTab.applications,
        initial: const AuthState.guest(),
      );
      expect(applicationCalls(), isEmpty);

      app.authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();
      // Sign in may leave the tab; the student goes back to it.
      if (find.byType(ApplicationsPage).evaluate().isEmpty) {
        app.router.go(AppTab.applications.path);
        await tester.pumpAndSettle();
      }

      expect(find.byType(GuestTabPrompt), findsNothing);
      expect(find.byType(ApplicationCard), findsNWidgets(3));
      expect(applicationCalls(), ['GET /api/Application/mine']);
    });
  });

  group('Profile, signed in', () {
    flowTest('builds the sign-out page with the My documents row, which '
        'reads the status once and says what is missing', (tester) async {
      api.adapter.onPath(
        ApiEndpoints.documentsMine,
        documentsResponse('mine_passport_only_200'),
      );
      await openTab(tester, AppTab.profile);

      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.byType(DocumentsEntryRow), findsOneWidget);
      expect(find.text(_en.documentsSummaryNoAttachment), findsOneWidget);
      expect(documentsCalls(), ['GET /api/Documents/mine']);
      // Nothing else of the signed-in tabs is asked for from here.
      expect(applicationCalls(), isEmpty);
      expect(wishlistCalls(), isEmpty);
    });

    flowTest('a failed read leaves the row with its title alone', (
      tester,
    ) async {
      api.adapter.onPath(
        ApiEndpoints.documentsMine,
        const FakeResponse(statusCode: 500, body: '{}'),
      );
      await openTab(tester, AppTab.profile);

      expect(find.byType(DocumentsEntryRow), findsOneWidget);
      expect(find.text(isolate(_en.documentsTitle)), findsOneWidget);
      expect(find.text(_en.documentsSummaryNone), findsNothing);
      expect(
        find.text(_en.documentsSummaryPassportAttachments(1)),
        findsNothing,
      );
    });
  });

  group('Profile, the hub (spec 009 US5)', () {
    flowTest('a password account: the card, every section in order, '
        'Change password and the session actions', (tester) async {
      api.adapter.onPath(
        ApiEndpoints.documentsMine,
        documentsResponse('mine_passport_only_200'),
      );
      await openTab(tester, AppTab.profile);

      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.byType(ProfileCard), findsOneWidget);
      final labels = [
        _en.settingsSectionAccount,
        _en.settingsSectionPreferences,
        _en.settingsSectionReachUs,
        _en.settingsSectionLegal,
        _en.settingsSectionAbout,
      ];
      final tops = <double>[];
      for (final label in labels) {
        final heading = find.text(label);
        await tester.ensureVisible(heading);
        await tester.pumpAndSettle();
        expect(heading, findsOneWidget);
        tops.add(tester.getTopLeft(heading).dy);
      }
      expect(find.text(isolate(_en.profileChangePassword)), findsOneWidget);
      expect(find.text(isolate(_en.profileSignOut)), findsOneWidget);
      expect(find.text(isolate(_en.deleteAccountTitle)), findsOneWidget);
      // My documents is a row of the Account card, not a card of its own.
      expect(find.byType(DocumentsEntryRow), findsOneWidget);
      expect(find.byType(AppListCard), findsNWidgets(7));
    });

    flowTest('a provider-only account never sees Change password '
        '(FR-036)', (tester) async {
      await sl.unregister<ProfileCubit>();
      registerFakeProfile(
        student: const Student(
          firstName: 'Layla',
          lastName: 'Al-Sayed',
          email: 'layla@example.com',
          userId: 'u9',
          hasPassword: false,
        ),
        methods: const SignInMethods(password: false, google: true),
      );
      await openTab(
        tester,
        AppTab.profile,
        initial: const AuthState.authenticated(
          student: Student(
            firstName: 'Layla',
            lastName: 'Al-Sayed',
            email: 'layla@example.com',
            userId: 'u9',
            hasPassword: false,
          ),
        ),
      );

      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.text(isolate(_en.profileChangePassword)), findsNothing);
      expect(find.text(isolate(_en.connectedTitle)), findsOneWidget);
      expect(find.text('Google'), findsWidgets);
    });

    flowTest('the card opens Profile details, and Delete account and '
        'Connected accounts open their routes', (tester) async {
      await openTab(tester, AppTab.profile);

      await tester.tap(find.byType(ProfileCard));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.profileDetailsPath);
      app.router.pop();
      await tester.pumpAndSettle();

      registerFakeConnectedAccounts(sl);
      await tester.tap(find.text(isolate(_en.connectedTitle)));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.connectedAccountsPath);
      expect(find.byType(ConnectedAccountsPage), findsOneWidget);
      app.router.pop();
      await tester.pumpAndSettle();

      final delete = find.text(isolate(_en.deleteAccountTitle));
      await tester.ensureVisible(delete);
      await tester.pumpAndSettle();
      await tester.tap(delete);
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.deleteAccountPath);
    });

    flowTest('a Connect on Connected accounts shows in the Profile chips when '
        'the page returns (US9)', (tester) async {
      var methods = const SignInMethods();
      registerFallbackValue(const NoParams());
      final getStudent = _MockGetStudent();
      when(
        () => getStudent(any()),
      ).thenAnswer((_) async => const Right(sampleStudent));
      final getMethods = MockGetSignInMethodsUseCase();
      when(() => getMethods(any())).thenAnswer((_) async => Right(methods));
      final watch = MockWatchConnectivityUseCase();
      when(() => watch(any())).thenAnswer((_) => const Stream.empty());
      await sl.unregister<ProfileCubit>();
      sl.registerFactory<ProfileCubit>(
        () => ProfileCubit(
          getStudent: getStudent,
          getMethods: getMethods,
          watchConnectivity: watch,
        ),
      );
      final connected = registerFakeConnectedAccounts(
        sl,
        available: const [SocialProvider.google],
      );
      await openTab(tester, AppTab.profile);
      expect(find.byType(AppProviderPill), findsNothing);

      await tester.tap(find.text(isolate(_en.connectedTitle)));
      await tester.pumpAndSettle();
      // The row's spinner turns while the sheet is open: no pumpAndSettle.
      Future<void> frames() async {
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await tester.tap(
        find.byWidgetPredicate((w) => w is AppProviderButton && w.compact),
      );
      await frames();
      await tester.enterText(find.byType(EditableText), 'pw');
      methods = const SignInMethods(google: true);
      connected.answerMethods(methods);
      await tester.tap(find.widgetWithText(AppButton, _en.connectedConnect));
      await frames();
      expect(find.text(_en.connectedStatus), findsNWidgets(2));

      app.router.pop();
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.profilePath);
      expect(find.byType(AppProviderPill), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    /// Scrolls to [label]'s row, as a student would.
    Future<void> reveal(WidgetTester tester, String label) async {
      final row = find.text(isolate(label));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
    }

    /// The app goes to the background and comes back.
    Future<void> leaveAndReturn(WidgetTester tester) async {
      [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await tester.pumpAndSettle();
    }

    flowTest('Notifications shows On, and a tap opens the phone settings '
        '(US10, FR-046)', (tester) async {
      await openTab(tester, AppTab.profile);
      await reveal(tester, _en.notificationsLabel);

      expect(find.text(_en.settingsNotificationsOn), findsOneWidget);
      expect(find.text(_en.settingsNotificationsOffHint), findsNothing);

      await tester.tap(find.text(isolate(_en.notificationsLabel)));
      await tester.pumpAndSettle();

      verify(() => settings.openSettings(any())).called(1);
    });

    flowTest('Notifications shows Off with its hint when the phone refuses, '
        'and On after the student allows it and comes back (US10, R13)', (
      tester,
    ) async {
      when(() => settings.permission(any())).thenAnswer(
        (_) async => const Right(NotificationPermission.deniedSettingsOnly),
      );
      await openTab(tester, AppTab.profile);
      await reveal(tester, _en.notificationsLabel);
      expect(find.text(_en.settingsNotificationsOff), findsOneWidget);
      expect(find.text(_en.settingsNotificationsOffHint), findsOneWidget);

      when(
        () => settings.permission(any()),
      ).thenAnswer((_) async => const Right(NotificationPermission.granted));
      await leaveAndReturn(tester);

      expect(find.text(_en.settingsNotificationsOn), findsOneWidget);
      expect(find.text(_en.settingsNotificationsOffHint), findsNothing);
    });

    flowTest('Privacy policy and Terms open in the in-app browser; a page '
        'that cannot open shows the toast (US10, FR-047)', (tester) async {
      await openTab(tester, AppTab.profile);
      await reveal(tester, _en.settingsPrivacyPolicy);

      await tester.tap(find.text(isolate(_en.settingsPrivacyPolicy)));
      await tester.pumpAndSettle();
      expect(
        settings.platform.launches.single.$1,
        AppLinks.privacyPolicy.toString(),
      );

      settings.platform.result = false;
      await tester.tap(find.text(isolate(_en.settingsTermsOfUse)));
      await tester.pumpAndSettle();
      expect(settings.platform.launches.last.$1, AppLinks.terms.toString());
      expect(find.text(_en.linkOpenFailed), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    flowTest('About shows the version and no Rate while there is no store '
        'id (US10, FR-049)', (tester) async {
      // The real set has the Play package since spec 010; the "no store id"
      // case needs an empty one.
      await sl.unregister<AppContacts>();
      sl.registerLazySingleton<AppContacts>(
        () => const AppContacts(playPackage: ''),
      );
      await openTab(tester, AppTab.profile);
      await reveal(tester, _en.settingsVersion);

      expect(find.text(ltr('1.0.0 (12)')), findsOneWidget);
      expect(find.text(isolate(_en.settingsRateApp)), findsNothing);
      verify(() => settings.version(any())).called(1);
    });

    flowTest('Reach us: WhatsApp and Call open their sheets, Email the mail '
        'app, and a refusal shows CT.8 (US8)', (tester) async {
      final platform = registerFakeReachUs(sl);
      await openTab(tester, AppTab.profile);

      final whatsApp = find.text(isolate(_en.reachUsWhatsApp));
      await tester.ensureVisible(whatsApp);
      await tester.pumpAndSettle();
      await tester.tap(whatsApp);
      await tester.pumpAndSettle();
      expect(find.byType(ReachUsSheet), findsOneWidget);
      await tester.tap(find.byIcon(AppIcons.x));
      await tester.pumpAndSettle();
      expect(platform.launches, isEmpty);

      final call = find.text(isolate(_en.reachUsCallUs));
      await tester.tap(call);
      await tester.pumpAndSettle();
      expect(find.text(_en.reachUsMainOffice), findsOneWidget);
      await tester.tap(find.byIcon(AppIcons.x));
      await tester.pumpAndSettle();

      platform.result = false;
      final email = find.text(isolate(_en.reachUsEmailUs));
      await tester.tap(email);
      await tester.pumpAndSettle();
      expect(platform.launches.single.$1, 'mailto:contact@applyuni.com');
      expect(
        find.text(_en.reachUsCouldNotOpenMail),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });

  group('Profile, as a guest', () {
    flowTest('ST.2 has no My documents row, and nothing asks for the '
        'documents', (tester) async {
      await openTab(tester, AppTab.profile, initial: const AuthState.guest());

      expect(find.byType(GuestSettingsPage), findsOneWidget);
      expect(find.byType(DocumentsEntryRow), findsNothing);
      expect(find.byType(ProfilePage), findsNothing);
      expect(documentsCalls(), isEmpty);
    });

    flowTest('ST.2 has the sign-in card, Language, Reach us, Legal and About, '
        'and none of the signed-in rows (FR-058)', (tester) async {
      await openTab(tester, AppTab.profile, initial: const AuthState.guest());

      expect(find.byType(GuestAccountCard), findsOneWidget);
      expect(find.byType(ProfileCard), findsNothing);
      expect(find.text(isolate(_en.languageRowLabel)), findsOneWidget);
      expect(find.text(isolate(_en.contactTitle)), findsOneWidget);
      for (final hidden in [
        _en.connectedTitle,
        _en.notificationsLabel,
        _en.profileSignOut,
        _en.deleteAccountTitle,
      ]) {
        final row = find.text(isolate(hidden));
        expect(row, findsNothing, reason: hidden);
      }
      await tester.tap(find.text(isolate(_en.contactTitle)));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.contactPath);
    });

    flowTest('ST.2: Privacy policy opens in the in-app browser, About shows '
        'the version and no Rate, and the permission is never read (US10, '
        'US11)', (tester) async {
      // The real set has the Play package since spec 010; the "no store id"
      // case needs an empty one.
      await sl.unregister<AppContacts>();
      sl.registerLazySingleton<AppContacts>(
        () => const AppContacts(playPackage: ''),
      );
      await openTab(tester, AppTab.profile, initial: const AuthState.guest());
      final privacy = find.text(isolate(_en.settingsPrivacyPolicy));
      await tester.ensureVisible(privacy);
      await tester.pumpAndSettle();

      await tester.tap(privacy);
      await tester.pumpAndSettle();

      expect(
        settings.platform.launches.single.$1,
        AppLinks.privacyPolicy.toString(),
      );
      expect(find.text(ltr('1.0.0 (12)')), findsOneWidget);
      expect(find.text(isolate(_en.settingsRateApp)), findsNothing);
      verifyNever(() => settings.permission(any()));
    });

    flowTest('ST.2: WhatsApp opens its sheet and the pick opens the chat '
        '(US8)', (tester) async {
      final platform = registerFakeReachUs(sl);
      await openTab(tester, AppTab.profile, initial: const AuthState.guest());

      final whatsApp = find.text(isolate(_en.reachUsWhatsApp));
      await tester.ensureVisible(whatsApp);
      await tester.pumpAndSettle();
      await tester.tap(whatsApp);
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(
              of: find.byType(ReachUsSheet),
              matching: find.byType(AppListRow),
            )
            .first,
      );
      await tester.pumpAndSettle();

      expect(platform.launches.single.$1, 'https://wa.me/966535233261');
      expect(app.location, AppTab.profile.path);
    });
  });

  group('another student after signing out', () {
    flowTest('the shell goes with the sign-out, and the next student gets '
        'their own list, never the first one', (tester) async {
      api.adapter.enqueueAll([
        applicationsResponse('mine_three_200'),
        applicationsResponse('mine_one_200'),
      ]);
      await openTab(tester, AppTab.applications);
      expect(find.byType(ApplicationCard), findsNWidgets(3));
      final firstCubit = BlocProvider.of<ApplicationsCubit>(
        tester.element(find.byType(ApplicationsPage)),
      );
      expect(firstCubit.isClosed, isFalse);

      app.authBloc.add(const AuthEvent.signOutRequested());
      await tester.pumpAndSettle();

      // Sign-in is a route outside the shell, so the shell, its
      // providers and the page are gone and the cubit is closed.
      expect(
        find.byType(ApplicationsPage, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(ApplicationCard, skipOffstage: false), findsNothing);
      // The provider closes it as it is disposed; the close ends after a
      // real turn of the event loop.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      expect(firstCubit.isClosed, isTrue);
      expect(tester.takeException(), isNull);

      await app.signInAs(tester, otherSession, returning: false);
      app.router.go(AppTab.applications.path);
      await tester.pumpAndSettle();

      expect(find.byType(ApplicationsPage), findsOneWidget);
      // The second student's one application, not the first student's
      // three, which would have come from a surviving cache.
      expect(find.byType(ApplicationCard), findsOneWidget);
      expect(find.text(_en.applicationsSentCount(1)), findsOneWidget);
      expect(
        tester
            .widget<ApplicationCard>(find.byType(ApplicationCard))
            .application
            .id,
        25,
      );
      expect(applicationCalls(), [
        'GET /api/Application/mine',
        'GET /api/Application/mine',
      ]);
      final secondCubit = BlocProvider.of<ApplicationsCubit>(
        tester.element(find.byType(ApplicationsPage)),
      );
      expect(identical(secondCubit, firstCubit), isFalse);
    });

    flowTest('with the list still reloading, the first student never shows', (
      tester,
    ) async {
      // The second student's answer is slow: until it arrives the page shows
      // placeholders, not the earlier cards.
      api.adapter.enqueueAll([
        applicationsResponse('mine_three_200'),
        applicationsResponse(
          'mine_one_200',
          delay: const Duration(seconds: 2),
        ),
      ]);
      await openTab(tester, AppTab.applications);
      app.authBloc.add(const AuthEvent.signOutRequested());
      await tester.pumpAndSettle();
      await app.signInAs(tester, otherSession, returning: false);
      app.router.go(AppTab.applications.path);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ApplicationCard), findsNothing);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationCard), findsOneWidget);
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
