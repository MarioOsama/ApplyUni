// Switching language from Explore (spec 005 US10, T067): the U.1 pill on
// the app's real router, in `App` as bootstrap builds it, with a real
// LocaleCubit and Explore's real cubit (created by its route) over stub use
// cases.
import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/level_chip_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/no_selection.dart';
import '../../../auth/auth_bloc_setup.dart';
import '../../../auth/auth_samples.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

void main() {
  late MockGetExploreOverviewUseCase getOverview;
  late MockSetLanguageUseCase setLanguage;
  late ExploreOverview overview;

  setUpAll(() {
    registerFallbackValue(const RefreshParams());
    registerFallbackValue(const NoParams());
    registerFallbackValue(AppLanguage.en);
    registerFallbackValue(<Locale>[]);
  });

  setUp(() {
    overview = CatalogueSamples.overview();
    getOverview = MockGetExploreOverviewUseCase();
    when(() => getOverview(any())).thenAnswer((_) async => Right(overview));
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
      ..registerLazySingleton<GetExploreOverviewUseCase>(() => getOverview)
      ..registerLazySingleton<GetConnectivityStatusUseCase>(
        () => getConnectivity,
      )
      ..registerFactory<ConnectivityCubit>(() => connectivityCubit)
      // The app's own factory (catalogue_dependencies.dart).
      ..registerFactory<ExploreCubit>(
        () => ExploreCubit(getOverview: sl(), getConnectivity: sl()),
      );
    registerNoSelection();
  });

  tearDown(() async {
    Intl.defaultLocale = null;
    await sl.reset();
  });

  /// Boots `App` on the app's router under [authState], landed on Explore,
  /// with a real [LocaleCubit] in English that saves through
  /// [setLanguage].
  Future<void> boot(WidgetTester tester, AuthState authState) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final resolve = MockResolveInitialLanguageUseCase();
    when(() => resolve(any())).thenAnswer((_) async => AppLanguage.en);
    setLanguage = MockSetLanguageUseCase();
    when(() => setLanguage(any())).thenAnswer((_) async => right(unit));
    final localeCubit = LocaleCubit(
      resolveInitialLanguage: resolve,
      setLanguage: setLanguage,
      logger: MockAppLogger(),
    );
    addTearDown(localeCubit.close);
    await localeCubit.init(const []);

    final authBloc = testAuthBloc(authState);
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    final router = AppRouter.create(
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

    await tester.pumpWidget(
      App(
        env: Env.fromMap(
          const {'FLAVOR': 'prod', 'API_BASE_URL': 'https://api.example.com'},
          expected: Flavor.prod,
        ),
        router: router,
        localeCubit: localeCubit,
        authBloc: authBloc,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ExplorePage), findsOneWidget);
  }

  ExploreCubit exploreCubit(WidgetTester tester) =>
      tester.element(find.byType(ExplorePage)).read<ExploreCubit>();

  TextDirection direction(WidgetTester tester) =>
      Directionality.of(tester.element(find.byType(ExplorePage)));

  Future<void> tapPill(WidgetTester tester, AppLocalizations l10n) async {
    await tester.tap(find.bySemanticsLabel(l10n.switchLanguageLabel));
    await tester.pumpAndSettle();
  }

  for (final (who, authState) in [
    ('a guest', const AuthState.guest()),
    (
      'a signed-in student',
      const AuthState.authenticated(student: sampleStudent),
    ),
  ]) {
    testWidgets('$who: the pill switches to Arabic, right to left, and back, '
        'saving each choice; the same cubit keeps the level and the '
        'overview, with no reload (US10 #1)', (tester) async {
      await boot(tester, authState);
      expect(find.text(_en.exploreTitle), findsOneWidget);
      expect(direction(tester), TextDirection.ltr);
      // "EN · ع" in both languages, as U.1 draws it.
      expect(find.text(_en.exploreLanguageToggle), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(LevelChipRow),
          matching: find.textContaining(CatalogueSamples.bachelor.nameEn),
        ),
      );
      await tester.pumpAndSettle();
      final cubit = exploreCubit(tester);
      expect(cubit.state.levelId, CatalogueSamples.bachelor.id);

      await tapPill(tester, _en);

      expect(find.text(_ar.exploreTitle), findsOneWidget);
      expect(find.text(_en.exploreTitle), findsNothing);
      expect(direction(tester), TextDirection.rtl);
      expect(find.text(_ar.exploreLanguageToggle), findsOneWidget);
      expect(exploreCubit(tester), same(cubit), reason: 'not recreated');
      expect(cubit.isClosed, isFalse);
      expect(cubit.state.levelId, CatalogueSamples.bachelor.id);
      expect(cubit.state.overview, same(overview));
      expect(
        tester.widget<LevelChipRow>(find.byType(LevelChipRow)).selectedId,
        CatalogueSamples.bachelor.id,
      );
      verify(() => setLanguage(AppLanguage.ar)).called(1);

      await tapPill(tester, _ar);

      expect(find.text(_en.exploreTitle), findsOneWidget);
      expect(direction(tester), TextDirection.ltr);
      expect(exploreCubit(tester), same(cubit));
      expect(cubit.state.levelId, CatalogueSamples.bachelor.id);
      verify(() => setLanguage(AppLanguage.en)).called(1);
      // One load, at launch: switching asked the server for nothing.
      verify(() => getOverview(any())).called(1);
      expect(tester.takeException(), isNull);
    });
  }
}
