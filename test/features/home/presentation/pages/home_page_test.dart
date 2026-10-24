import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/widgets/offline_banner.dart';
import 'package:apply_uni_app/features/home/presentation/pages/home_page.dart';
import 'package:apply_uni_app/features/home/presentation/widgets/dev_language_switch.dart';
import 'package:apply_uni_app/features/home/presentation/widgets/test_error_button.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  late MockLocaleCubit localeCubit;
  late MockConnectivityCubit connectivityCubit;
  late MockErrorReporter reporter;

  setUp(() {
    localeCubit = MockLocaleCubit();
    connectivityCubit = MockConnectivityCubit();
    reporter = MockErrorReporter();
    whenListen(
      localeCubit,
      const Stream<LocaleState>.empty(),
      initialState: const LocaleState(),
    );
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
  });

  Future<void> pumpHome(
    WidgetTester tester, {
    required Flavor flavor,
    bool isRelease = false,
    Locale locale = const Locale('en'),
    double textScale = 1.0,
  }) {
    // In the app the home route provides the ConnectivityCubit; here a mock
    // stands in for it.
    return tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>.value(value: localeCubit),
          BlocProvider<ConnectivityCubit>.value(value: connectivityCubit),
        ],
        child: HomePage(
          flavor: flavor,
          errorReporter: reporter,
          isRelease: isRelease,
        ),
      ),
      locale: locale,
      textScale: textScale,
    );
  }

  setUpAll(() => registerFallbackValue(ReportLevel.warning));

  group('HomePage', () {
    testWidgets('dev shows the language switch', (tester) async {
      await pumpHome(tester, flavor: Flavor.dev);

      expect(find.byType(DevLanguageSwitch), findsOneWidget);
    });

    testWidgets('tapping العربية switches the language to Arabic', (
      tester,
    ) async {
      when(
        () => localeCubit.setLanguage(AppLanguage.ar),
      ).thenAnswer((_) async {});
      await pumpHome(tester, flavor: Flavor.dev);

      await tester.tap(find.text('العربية'));
      await tester.pump();

      verify(() => localeCubit.setLanguage(AppLanguage.ar)).called(1);
    });

    testWidgets('prod shows no language switch', (tester) async {
      await pumpHome(tester, flavor: Flavor.prod);

      expect(find.byType(DevLanguageSwitch), findsNothing);
    });

    testWidgets('a prod debug build shows the test error button', (
      tester,
    ) async {
      await pumpHome(tester, flavor: Flavor.prod);

      expect(find.byType(TestErrorButton), findsOneWidget);
    });

    testWidgets('a prod release build hides the test error button', (
      tester,
    ) async {
      await pumpHome(tester, flavor: Flavor.prod, isRelease: true);

      expect(find.byType(TestErrorButton), findsNothing);
    });

    testWidgets('dev hides the test error button', (tester) async {
      await pumpHome(tester, flavor: Flavor.dev);

      expect(find.byType(TestErrorButton), findsNothing);
    });

    testWidgets('the test error button reports through the given reporter', (
      tester,
    ) async {
      when(
        () => reporter.report(
          any(),
          any(),
          level: any(named: 'level'),
          hint: any(named: 'hint'),
        ),
      ).thenAnswer((_) => Future.value());
      await pumpHome(tester, flavor: Flavor.prod);

      await tester.tap(find.byType(TestErrorButton));
      await tester.pump();

      verify(
        () => reporter.report(
          any(),
          any(),
          level: any(named: 'level'),
          hint: any(named: 'hint'),
        ),
      ).called(2);
    });

    testWidgets('shows the English title and text', (tester) async {
      await pumpHome(tester, flavor: Flavor.prod);

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('The app foundation is ready.'), findsOneWidget);
    });

    testWidgets('shows the Arabic title and text', (tester) async {
      await pumpHome(
        tester,
        flavor: Flavor.prod,
        locale: const Locale('ar'),
      );

      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('أساس التطبيق جاهز.'), findsOneWidget);
    });

    testWidgets('offline shows the offline banner', (tester) async {
      whenListen(
        connectivityCubit,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(
          status: ConnectivityStatus.offline,
        ),
      );
      await pumpHome(tester, flavor: Flavor.prod);

      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.text("You're offline"), findsOneWidget);
    });

    testWidgets('online shows no offline banner', (tester) async {
      await pumpHome(tester, flavor: Flavor.prod);

      // The banner widget is always in the tree; online it renders nothing.
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.text("You're offline"), findsNothing);
    });

    testWidgets('does not overflow at text scale 1.3 in either language', (
      tester,
    ) async {
      // Dev shows the language switch and a prod debug build the test
      // error button, so between them every optional control is checked.
      for (final flavor in Flavor.values) {
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await pumpHome(
            tester,
            flavor: flavor,
            locale: locale,
            textScale: 1.3,
          );

          expect(
            tester.takeException(),
            isNull,
            reason: '${flavor.name} $locale',
          );
        }
      }
    });
  });
}
