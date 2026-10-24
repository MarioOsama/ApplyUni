import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/features/home/presentation/pages/home_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show Intl;

import '../helpers/mocks.dart';

void main() {
  late MockLocaleCubit localeCubit;
  late Env env;

  setUp(() {
    localeCubit = MockLocaleCubit();
    env = Env.fromMap(
      const {'FLAVOR': 'prod', 'API_BASE_URL': 'https://api.example.com'},
      expected: Flavor.prod,
    );
    // The real router's home route reads its ConnectivityCubit from the
    // service locator; tearDown removes it so tests don't leak into each
    // other.
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
  });

  tearDown(() async {
    Intl.defaultLocale = null;
    await sl.unregister<ConnectivityCubit>();
  });

  Future<void> pumpApp(WidgetTester tester, AppLanguage language) async {
    // The Claude Design frame at a pixel ratio of 1, so ScreenUtil scales by
    // exactly 1.
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    whenListen(
      localeCubit,
      const Stream<LocaleState>.empty(),
      initialState: LocaleState(language: language),
    );
    final router = AppRouter.create(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      App(env: env, router: router, localeCubit: localeCubit),
    );
    await tester.pumpAndSettle();
  }

  TextDirection homeDirection(WidgetTester tester) =>
      Directionality.of(tester.element(find.byType(HomePage)));

  group('App', () {
    testWidgets('boots in English, left to right', (tester) async {
      await pumpApp(tester, AppLanguage.en);

      expect(homeDirection(tester), TextDirection.ltr);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('boots in Arabic, right to left', (tester) async {
      await pumpApp(tester, AppLanguage.ar);

      expect(homeDirection(tester), TextDirection.rtl);
      expect(find.text('الرئيسية'), findsOneWidget);
    });

    testWidgets('sets Intl.defaultLocale to ar in Arabic', (tester) async {
      await pumpApp(tester, AppLanguage.ar);

      expect(Intl.defaultLocale, 'ar');
    });

    testWidgets('sets Intl.defaultLocale to en in English', (tester) async {
      Intl.defaultLocale = 'ar';

      await pumpApp(tester, AppLanguage.en);

      expect(Intl.defaultLocale, 'en');
    });
  });
}
