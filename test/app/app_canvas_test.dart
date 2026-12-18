import 'dart:async';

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
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show Intl;

import '../features/auth/auth_bloc_setup.dart';
import '../helpers/fake_explore.dart';
import '../helpers/mocks.dart';

/// Spec 010: on a screen wider than a phone the app sits in a centred
/// column and ScreenUtil measures the column, not the screen.
void main() {
  late MockLocaleCubit localeCubit;
  late Env env;

  setUp(() {
    localeCubit = MockLocaleCubit();
    env = Env.fromMap(
      const {'FLAVOR': 'prod', 'API_BASE_URL': 'https://api.example.com'},
      expected: Flavor.prod,
    );
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
  });

  tearDown(() async {
    Intl.defaultLocale = null;
    await sl.unregister<ConnectivityCubit>();
    await unregisterFakeExplore();
  });

  /// Pumps the real [App] at a logical [size] (pixel ratio 2 for iPad-like
  /// sizes, so the physical size is what a device reports).
  Future<void> pumpApp(
    WidgetTester tester,
    Size size, {
    AppLanguage language = AppLanguage.en,
  }) async {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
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
    final authBloc = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(authBloc.close);

    await tester.pumpWidget(
      App(
        env: env,
        router: router,
        localeCubit: localeCubit,
        authBloc: authBloc,
      ),
    );
    await tester.pumpAndSettle();
  }

  Rect pageRect(WidgetTester tester) =>
      tester.getRect(find.byType(ExplorePage));

  // The whole app (router, shell, tab bar), which the page alone does not
  // fill: the tab bar takes the bottom.
  Rect appRect(WidgetTester tester) => tester.getRect(find.byType(MaterialApp));

  group('on a phone', () {
    for (final size in const [Size(402, 874), Size(440, 956)]) {
      testWidgets('${size.width.toInt()} wide: full width, as before', (
        tester,
      ) async {
        await pumpApp(tester, size);

        expect(pageRect(tester).width, size.width);
        expect(pageRect(tester).left, 0);
        expect(
          MediaQuery.sizeOf(tester.element(find.byType(ExplorePage))),
          size,
        );
        expect(ScreenUtil().scaleWidth, size.width / 402);
      });
    }

    testWidgets('exactly the maximum width still gets the whole screen', (
      tester,
    ) async {
      await pumpApp(tester, const Size(AppSizes.maxContentWidth, 900));

      expect(pageRect(tester).width, AppSizes.maxContentWidth);
      expect(ScreenUtil().scaleWidth, AppSizes.maxContentWidth / 402);
    });
  });

  group('on an iPad Pro 13-inch', () {
    const ipad = Size(1032, 1376);
    const columnLeft = (1032 - AppSizes.maxContentWidth) / 2;
    const columnRight = columnLeft + AppSizes.maxContentWidth;

    testWidgets('the content is a centred column of the maximum width', (
      tester,
    ) async {
      await pumpApp(tester, ipad);

      final rect = appRect(tester);
      expect(rect.width, AppSizes.maxContentWidth);
      expect(rect.height, ipad.height);
      expect(rect.center.dx, closeTo(ipad.width / 2, 0.01));
      expect(pageRect(tester).width, AppSizes.maxContentWidth);

      final context = tester.element(find.byType(ExplorePage));
      final media = MediaQuery.of(context);
      expect(media.size, const Size(AppSizes.maxContentWidth, 1376));
      expect(media.padding.horizontal, 0);
    });

    testWidgets('ScreenUtil measures the column, not the screen', (
      tester,
    ) async {
      await pumpApp(tester, ipad);

      expect(ScreenUtil().scaleWidth, closeTo(600 / 402, 1e-9));
      expect(ScreenUtil().screenWidth, AppSizes.maxContentWidth);
      // minTextAdapt: text follows the smaller of the two scales.
      expect(ScreenUtil().scaleText, closeTo(600 / 402, 1e-9));
      expect(100.w, closeTo(100 * 600 / 402, 1e-9));
    });

    testWidgets('the sides show the background colour', (tester) async {
      await pumpApp(tester, ipad);

      final fill = tester.widget<ColoredBox>(
        find
            .ancestor(
              of: find.byType(MaterialApp),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(fill.color, AppColors.ghost);
      final side = tester.getRect(
        find
            .ancestor(
              of: find.byType(MaterialApp),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(side, Offset.zero & ipad);
    });

    testWidgets('stays centred in Arabic (RTL)', (tester) async {
      await pumpApp(tester, ipad, language: AppLanguage.ar);

      final context = tester.element(find.byType(ExplorePage));
      expect(Directionality.of(context), TextDirection.rtl);
      final rect = pageRect(tester);
      expect(rect.width, AppSizes.maxContentWidth);
      expect(rect.center.dx, closeTo(ipad.width / 2, 0.01));
    });

    testWidgets('a dialog stays inside the column', (tester) async {
      await pumpApp(tester, ipad);

      final context = tester.element(find.byType(ExplorePage));
      unawaited(
        showDialog<void>(
          context: context,
          builder: (_) => const AlertDialog(
            key: Key('dialog'),
            content: SizedBox(key: Key('content'), width: 500, height: 40),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dialog = tester.getRect(find.byKey(const Key('content')));
      expect(dialog.left, greaterThanOrEqualTo(columnLeft));
      expect(dialog.right, lessThanOrEqualTo(columnRight));
    });

    testWidgets('a bottom sheet stays inside the column', (tester) async {
      await pumpApp(tester, ipad);

      final context = tester.element(find.byType(ExplorePage));
      unawaited(
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useRootNavigator: true,
          builder: (_) => const SizedBox(key: Key('sheet'), height: 200),
        ),
      );
      await tester.pumpAndSettle();

      final sheet = tester.getRect(find.byKey(const Key('sheet')));
      expect(sheet.left, greaterThanOrEqualTo(columnLeft));
      expect(sheet.right, lessThanOrEqualTo(columnRight));
      expect(sheet.bottom, ipad.height);
    });

    testWidgets('the keyboard inset reaches the column; sides do not', (
      tester,
    ) async {
      await pumpApp(tester, ipad);
      tester.view.viewInsets = const FakeViewPadding(bottom: 600);
      addTearDown(tester.view.resetViewInsets);
      await tester.pump();

      final media = MediaQuery.of(tester.element(find.byType(Navigator).first));
      expect(media.viewInsets.bottom, 300);
      expect(media.viewInsets.horizontal, 0);
    });
  });
}
