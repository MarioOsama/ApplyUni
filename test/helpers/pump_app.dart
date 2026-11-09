import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_bloc_setup.dart';
import 'mocks.dart';

/// Pumps widgets inside the same shell the app uses: ScreenUtil, the light
/// theme and the generated localizations.
extension PumpApp on WidgetTester {
  /// Pumps [child] as the home of a [MaterialApp], then settles.
  ///
  /// [size] is the logical screen size; it defaults to the Claude Design
  /// frame, so ScreenUtil scales by exactly 1. [locale] picks the language,
  /// and with it the text direction and the theme's text styles.
  /// [textScale] is the system text scale, for the 1.3 overflow checks.
  ///
  /// With [settle] false it pumps a single frame instead of settling:
  /// indeterminate spinners and shimmer animate forever, so
  /// `pumpAndSettle` would time out.
  Future<void> pumpApp(
    Widget child, {
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1.0,
    bool settle = true,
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
          theme: AppTheme.light(locale),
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
    if (settle) {
      await pumpAndSettle();
    } else {
      await pump();
    }
  }
}

/// Pumps a [GoRouter] inside the same shell as [PumpApp.pumpApp], for tests
/// that need real navigation (guards, deep links, `context.go`).
extension PumpRouterApp on WidgetTester {
  /// Pumps a [MaterialApp.router] driven by [router], then settles.
  ///
  /// The caller owns [router] and disposes it, for example with
  /// `addTearDown(router.dispose)`. [locale], [size], [textScale] and
  /// [settle] work as in [PumpApp.pumpApp].
  ///
  /// [wrap] puts widgets above the app, as `App` puts its global blocs
  /// above the router (pages such as Sign in read `AuthBloc` there).
  ///
  /// An `AuthBloc` in [authState] and a `LocaleCubit` in [locale]'s
  /// language are always provided above [wrap], as `App` always provides
  /// them: the Profile tab reads both. A bloc that [wrap] provides is
  /// nearer, so it wins.
  Future<void> pumpRouterApp(
    GoRouter router, {
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1.0,
    bool settle = true,
    Widget Function(Widget app)? wrap,
    AuthState authState = const AuthState.unauthenticated(),
  }) async {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    final app = ScreenUtilInit(
      designSize: const Size(402, 874),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) => MaterialApp.router(
        theme: AppTheme.light(locale),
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
    );
    // The app's language as `App` provides it (a guest's Profile reads
    // it): fixed at [locale], so a pick changes nothing here.
    final language = MockLocaleCubit();
    whenListen(
      language,
      const Stream<LocaleState>.empty(),
      initialState: LocaleState(
        language: AppLanguage.tryParse(locale.languageCode) ?? AppLanguage.en,
      ),
    );
    await pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            // Built in the test body, so it lives in the test's fake-async
            // zone.
            create: (_) => testAuthBloc(authState),
          ),
          BlocProvider<LocaleCubit>.value(value: language),
        ],
        child: wrap == null ? app : wrap(app),
      ),
    );
    if (settle) {
      await pumpAndSettle();
    } else {
      await pump();
    }
  }
}
