// A guest taps the heart on P.1, signs in, and the programme is saved (spec
// 006 US7, T065 – T067), on the app's real router with the real catalogue
// and saved stacks over the captured fixtures. The sign-in and Create
// account screens are the real pages over stub use cases. No real network.
import 'dart:async';
import 'dart:convert';

import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/saved_dependencies.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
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
const String _programmeName =
    'Diploma in Information & Communication Technology';

/// P.1 as a guest asks to open it.
final String _p1 = AppRoutes.programmeLocation(_programmeId);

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
      ..onPath(
        '/api/programs/$_programmeId',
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
    // The harness's Explore is the fake; the catalogue's real cubits come
    // with the real stack, so Explore's is put back after it.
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

  /// The server's answers to the Wishlist calls, in the order the app makes
  /// them (the queue serves what no path is scripted for): the list when
  /// the heart first asks, then [add]'s reply to the save, and the list
  /// with the programme, which the save asks for quietly afterwards
  /// (the catalogue's programme has no university logo).
  void scriptWishlist({FakeResponse? add}) => api.adapter.enqueueAll([
    savedResponse('wishlist_list_empty_200'),
    add ?? savedResponse('wishlist_add_200'),
    // A failed save does not ask again.
    if (add == null) _listWithProgramme(),
  ]);

  /// The Wishlist calls the app made, as "GET /api/Wishlist".
  List<String> wishlistCalls() => [
    for (final r in api.adapter.requests)
      if (r.uri.path.startsWith('/api/Wishlist')) '${r.method} ${r.uri.path}',
  ];

  /// Runs [body] with image load failures ignored: the test binding answers
  /// every HTTP request with 400 and the pages' photos reach `FlutterError`.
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

  /// A guest on Explore who opens P.1.
  Future<void> openProgramme(
    WidgetTester tester, {
    String? location,
    AuthState initial = const AuthState.guest(),
  }) async {
    await app.pump(tester, initial: initial);
    expect(find.byType(ExplorePage), findsOneWidget);
    unawaited(app.router.push<void>(location ?? _p1));
    await tester.pumpAndSettle();
    expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
  }

  Finder heart() => find.descendant(
    of: find.byType(HeartButton),
    matching: find.byType(AppIconButton),
  );

  bool heartIsFilled(WidgetTester tester) =>
      tester.widget<AppIconButton>(heart()).selected ?? false;

  Finder promptButton(String label) => find.widgetWithText(AppButton, label);

  Future<void> tapHeart(WidgetTester tester) async {
    await tester.tap(heart());
    await tester.pumpAndSettle();
  }

  void expectPrompt() {
    expect(find.text(_en.savedPromptTitle), findsOneWidget);
    expect(
      find.text(
        _en.savedPromptMessage(ltr(_programmeName)),
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AppAccountPromptSheet),
        matching: find.byIcon(AppIcons.heart),
      ),
      findsOneWidget,
    );
    for (final label in [
      _en.guestPromptSignIn,
      _en.accountPromptCreateAccount,
      _en.savedPromptNotNow,
    ]) {
      expect(promptButton(label), findsOneWidget);
    }
    expect(promptButton(_en.accountPromptStay), findsNothing);
  }

  void expectSavedAndAnnounced(WidgetTester tester) {
    expect(app.location, _p1, reason: 'the flag is gone');
    expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
    expect(heartIsFilled(tester), isTrue);
    expect(find.text(_en.savedAdded), findsOneWidget);
    expect(wishlistCalls(), [
      'GET /api/Wishlist',
      'POST /api/Wishlist/$_programmeId',
      'GET /api/Wishlist',
    ]);
  }

  group('a guest', () {
    flowTest('opens P.1 with no Wishlist request: nothing of a guest asks '
        'the server for a list (it answers 401 without a session)', (
      tester,
    ) async {
      await openProgramme(tester);

      expect(find.byType(HeartButton), findsOneWidget);
      expect(heartIsFilled(tester), isFalse);
      expect(wishlistCalls(), isEmpty);
    });

    flowTest('a link with save=1 saves nothing and asks nothing', (
      tester,
    ) async {
      await openProgramme(
        tester,
        location: AppRoutes.programmeLocation(_programmeId, save: true),
      );

      expect(heartIsFilled(tester), isFalse);
      expect(find.text(_en.savedAdded), findsNothing);
      expect(wishlistCalls(), isEmpty);
    });

    flowTest('the heart asks to sign in (F.9): the programme, the heart, '
        'the three choices, "Not now" instead of "Stay as a guest"', (
      tester,
    ) async {
      await openProgramme(tester);
      await tapHeart(tester);

      expectPrompt();
      expect(app.location, _p1);
      expect(wishlistCalls(), isEmpty);
    });

    flowTest('"Not now" closes the sheet: nothing saved, no request, still '
        'a guest on P.1', (tester) async {
      await openProgramme(tester);
      await tapHeart(tester);
      await tester.tap(promptButton(_en.savedPromptNotNow));
      await tester.pumpAndSettle();

      expect(find.byType(AppAccountPromptSheet), findsNothing);
      expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
      expect(heartIsFilled(tester), isFalse);
      expect(app.location, _p1);
      expect(app.authBloc.state, isA<Guest>());
      expect(wishlistCalls(), isEmpty);
    });

    flowTest('Sign in carries P.1 and the pending save in `from`, keeping '
        'the level', (tester) async {
      await openProgramme(
        tester,
        location: AppRoutes.programmeLocation(_programmeId, levelId: 6),
      );
      await tapHeart(tester);
      await tester.tap(promptButton(_en.guestPromptSignIn));
      await tester.pumpAndSettle();

      expect(find.byType(SignInPage), findsOneWidget);
      expect(
        app.location,
        AppRoutes.withFrom(
          AppRoutes.signInPath,
          AppRoutes.programmeLocation(_programmeId, levelId: 6, save: true),
        ),
      );
      expect(wishlistCalls(), isEmpty);
    });

    flowTest('Sign in → back on P.1 with the programme saved: the server '
        'got the POST, F.7 shows, and the flag is gone', (tester) async {
      scriptWishlist();
      await openProgramme(tester);
      await tapHeart(tester);
      await tester.tap(promptButton(_en.guestPromptSignIn));
      await tester.pumpAndSettle();

      app.authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();

      expect(find.byType(SignInPage), findsNothing);
      expectSavedAndAnnounced(tester);
    });

    flowTest('the level survives the round trip, the flag does not', (
      tester,
    ) async {
      scriptWishlist();
      await openProgramme(
        tester,
        location: AppRoutes.programmeLocation(_programmeId, levelId: 6),
      );
      await tapHeart(tester);
      await tester.tap(promptButton(_en.guestPromptSignIn));
      await tester.pumpAndSettle();
      app.authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();

      expect(
        app.location,
        AppRoutes.programmeLocation(_programmeId, levelId: 6),
      );
      expect(heartIsFilled(tester), isTrue);
    });

    flowTest('Create an account → Account created → Continue: P.1 with '
        'the programme saved', (tester) async {
      scriptWishlist();
      await openProgramme(tester);
      await tapHeart(tester);
      await tester.tap(promptButton(_en.accountPromptCreateAccount));
      await tester.pumpAndSettle();
      expect(find.byType(SignUpPage), findsOneWidget);
      expect(
        app.location,
        AppRoutes.withFrom(
          AppRoutes.signUpPath,
          AppRoutes.programmeLocation(_programmeId, save: true),
        ),
      );

      app.authBloc.add(AuthEvent.accountCreated(sampleSession));
      await tester.pumpAndSettle();
      expect(find.byType(AccountCreatedPage), findsOneWidget);
      expect(wishlistCalls().where((c) => c.startsWith('POST')), isEmpty);

      await tester.tap(find.text(_en.accountCreatedStart));
      await tester.pumpAndSettle();

      expect(find.byType(AccountCreatedPage), findsNothing);
      expectSavedAndAnnounced(tester);
    });

    flowTest('back from P.1 afterwards leaves for Explore and does not save '
        'twice', (tester) async {
      scriptWishlist();
      await openProgramme(tester);
      await tapHeart(tester);
      await tester.tap(promptButton(_en.guestPromptSignIn));
      await tester.pumpAndSettle();
      app.authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();
      expectSavedAndAnnounced(tester);

      await tester.tap(find.bySemanticsLabel(_en.actionBack).first);
      await tester.pumpAndSettle();

      expect(find.byType(ProgrammeDetailsPage), findsNothing);
      expect(find.byType(ExplorePage), findsOneWidget);
      expect(
        wishlistCalls().where((call) => call.startsWith('POST')),
        hasLength(1),
      );
    });

    flowTest('a failed pending save: F.8 shows after the flag is taken '
        'off, the heart stays empty, and Retry saves', (tester) async {
      scriptWishlist(add: const FakeResponse(statusCode: 500, body: '{}'));
      await openProgramme(tester);
      await tapHeart(tester);
      await tester.tap(promptButton(_en.guestPromptSignIn));
      await tester.pumpAndSettle();
      app.authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();

      expect(app.location, _p1);
      expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
      expect(heartIsFilled(tester), isFalse);
      expect(find.text(_en.savedSaveFailed), findsOneWidget);
      expect(
        wishlistCalls().where((call) => call.startsWith('POST')),
        hasLength(1),
      );

      // Retry: the same save, answered now.
      api.adapter.enqueueAll([
        savedResponse('wishlist_add_200'),
        _listWithProgramme(),
      ]);
      await tester.tap(find.text(_en.savedRetry));
      await tester.pumpAndSettle();

      expect(heartIsFilled(tester), isTrue);
      expect(find.text(_en.savedAdded), findsOneWidget);
      expect(
        wishlistCalls().where((call) => call.startsWith('POST')),
        hasLength(2),
      );
    });
  });

  group('a signed-in student', () {
    const signedIn = AuthState.authenticated(student: sampleStudent);

    flowTest('P.1 with save=1 (a link) saves once, shows F.7 and takes '
        'the flag off', (tester) async {
      scriptWishlist();
      await openProgramme(
        tester,
        initial: signedIn,
        location: AppRoutes.programmeLocation(_programmeId, save: true),
      );

      expectSavedAndAnnounced(tester);
    });

    flowTest('the heart: asks for the list when P.1 opens, a tap saves with '
        'F.7 and View opens Saved; a second tap removes with no '
        'message', (tester) async {
      scriptWishlist();
      await openProgramme(tester, initial: signedIn);
      expect(wishlistCalls(), ['GET /api/Wishlist']);
      expect(heartIsFilled(tester), isFalse);

      await tapHeart(tester);
      expect(heartIsFilled(tester), isTrue);
      expect(find.text(_en.savedAdded), findsOneWidget);
      expect(wishlistCalls(), [
        'GET /api/Wishlist',
        'POST /api/Wishlist/$_programmeId',
        'GET /api/Wishlist',
      ]);

      // Removing: no message of its own.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      api.adapter.enqueue(savedResponse('wishlist_remove_200'));
      await tapHeart(tester);
      expect(heartIsFilled(tester), isFalse);
      expect(find.text(_en.savedAdded), findsNothing);
      expect(
        wishlistCalls().last,
        'DELETE /api/Wishlist/$_programmeId',
      );
    });

    flowTest('F.7\'s "View" opens the Saved tab', (tester) async {
      scriptWishlist();
      await openProgramme(tester, initial: signedIn);
      await tapHeart(tester);
      await tester.tap(find.text(_en.savedView));
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.savedPath);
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
