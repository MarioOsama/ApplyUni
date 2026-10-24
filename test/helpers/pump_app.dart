import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Pumps widgets inside the same shell the app uses: ScreenUtil, the light
/// theme and the generated localizations.
extension PumpApp on WidgetTester {
  /// Pumps [child] as the home of a [MaterialApp], then settles.
  ///
  /// [size] is the logical screen size; it defaults to the Claude Design
  /// frame, so ScreenUtil scales by exactly 1. [locale] picks the language
  /// and with it the text direction. [textScale] is the system text scale,
  /// for the 1.3 overflow checks.
  Future<void> pumpApp(
    Widget child, {
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1.0,
  }) async {
    // A device pixel ratio of 1 makes the logical size equal to [size].
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    await pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        minTextAdapt: true,
        splitScreenMode: true,
        // The theme is built here because ScreenUtil's fields are `late`:
        // the scaled text styles throw until ScreenUtil is initialised.
        builder: (_, _) => MaterialApp(
          theme: AppTheme.light(),
          themeMode: ThemeMode.light,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, navigator) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            // Safe: MaterialApp builds a Navigator and passes it as the
            // child whenever `home` is set, which it always is here.
            child: navigator!,
          ),
          home: child,
        ),
      ),
    );
    await pumpAndSettle();
  }
}

/// Pumps a [GoRouter] inside the same shell as [PumpApp.pumpApp], for tests
/// that need real navigation (guards, deep links, `context.go`).
extension PumpRouterApp on WidgetTester {
  /// Pumps a [MaterialApp.router] driven by [router], then settles.
  ///
  /// The caller owns [router] and disposes it, for example with
  /// `addTearDown(router.dispose)`. [locale], [size] and [textScale] work as
  /// in [PumpApp.pumpApp].
  Future<void> pumpRouterApp(
    GoRouter router, {
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1.0,
  }) async {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    await pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => MaterialApp.router(
          theme: AppTheme.light(),
          themeMode: ThemeMode.light,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            // Safe: MaterialApp.router always passes the router's widget as
            // the child.
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    );
    await pumpAndSettle();
  }
}
