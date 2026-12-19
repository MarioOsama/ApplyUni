// What a student types in the universities search never reaches the log
// (spec 005 FR-040, T069): Explore → the list → type → open → back, on the
// app's real router and catalogue stack, with request logging on and the
// app's own AppLogger writing every level.
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/universities_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/no_selection.dart';
import '../../helpers/pump_app.dart';
import '../auth/auth_api_harness.dart';
import '../auth/auth_bloc_setup.dart';
import 'catalogue_fixtures.dart';

// Spellings the search matches but no captured reply holds (the request log
// prints reply bodies, which name the universities): "apu" in mixed case,
// and "University of Malaya" with the taa marbuta typed as haa.
const String _typedLatin = 'aPu';
const String _typedArabic = 'جامعه مالايا';

/// Every line the app's logger wrote, as the console would show it.
class _Recorder extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);
}

void main() {
  late AuthApiHarness api;
  late _Recorder recorder;
  late GoRouter router;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    recorder = _Recorder();
    final logger = AppLogger(
      redactor: const Redactor(),
      // Every level, as in a debug build.
      output: recorder,
    );
    api = AuthApiHarness(logger: logger);
    api.adapter
      ..onPath(
        ApiEndpoints.universities,
        catalogueResponse('universities_all_200'),
      )
      ..onPath('/api/departments', catalogueResponse('departments_list_200'))
      ..onPath('/api/degrees', catalogueResponse('degrees_list_200'))
      ..onPath('/api/programs', catalogueResponse('programs_page1_200'));

    final getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl
      ..registerLazySingleton<AppLogger>(() => logger)
      ..registerLazySingleton<ApiClient>(() => api.client)
      ..registerLazySingleton<GetConnectivityStatusUseCase>(
        () => getConnectivity,
      )
      ..registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerCatalogueDependencies(sl);
    registerNoSelection();
  });

  tearDown(() async {
    await sl.reset();
    await api.dispose();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final authBloc = testAuthBloc(const AuthState.guest());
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
    expect(find.byType(ExplorePage), findsOneWidget);
  }

  /// Types [text] into the list's field, lets the debounce pass, opens the
  /// one result, [name], and comes back.
  Future<void> searchAndOpen(
    WidgetTester tester,
    String text,
    String name,
  ) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.text(isolate(name)));
    await tester.pumpAndSettle();
    expect(find.byType(UniversityDetailsPage), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(UniversitiesPage), findsOneWidget);
  }

  testWidgets('Explore → the list → a Latin and an Arabic search → open → '
      'back: no log line holds the typed text (FR-040)', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byType(AppSearchField));
    await tester.pumpAndSettle();
    expect(find.byType(UniversitiesPage), findsOneWidget);

    await searchAndOpen(tester, _typedLatin, 'جامعة APU');
    await searchAndOpen(tester, _typedArabic, 'جامعة مالايا (UM)');

    // Requests were logged, so the check isn't vacuous.
    final log = recorder.lines.join('\n');
    expect(
      log,
      contains('--> GET https://api.example.com${ApiEndpoints.universities}'),
    );
    expect(log, contains('--> GET https://api.example.com/api/programs'));
    for (final line in recorder.lines) {
      for (final typed in [_typedLatin, _typedArabic]) {
        expect(
          line.contains(typed),
          isFalse,
          reason: 'a log line holds "$typed": $line',
        );
      }
    }
  });
}
