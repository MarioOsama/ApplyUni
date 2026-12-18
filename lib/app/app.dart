import 'package:apply_uni_app/app/app_canvas.dart';
import 'package:apply_uni_app/app/push_tap_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/router_location.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Builds the in-app push banner host around the router's navigator (spec
/// 008 R13). `bootstrap` supplies it with the use cases; the app fills in
/// what only it knows: the session, the router's location and where a tap
/// goes.
typedef PushBannerHostBuilder =
    Widget Function({
      required bool signedIn,
      required bool Function() isListOpen,
      required void Function(PushMessage message) onTap,
      required Widget child,
    });

/// The root widget: global blocs, ScreenUtil, theme, localization and the
/// router.
///
/// Everything it needs is built by `bootstrap` and passed in, so tests can
/// pump it with fakes.
class App extends StatelessWidget {
  /// Creates the [App].
  const App({
    required this.env,
    required this.router,
    required this.localeCubit,
    required this.authBloc,
    this.lifecycleBinding,
    this.pushBannerHost,
    this.pushTapRouter,
    super.key,
  });

  /// The validated build configuration.
  final Env env;

  /// The app's router, from `AppRouter.create`.
  final GoRouter router;

  /// The app-language cubit, already initialised by `bootstrap`.
  final LocaleCubit localeCubit;

  /// The session bloc, started by `bootstrap` in the state found at launch.
  final AuthBloc authBloc;

  /// Wraps the app in the notifications lifecycle binding (spec 008 R19),
  /// which loads the list on start, resume, sign-in and reconnecting.
  ///
  /// `bootstrap` builds it from the service locator, so the app itself
  /// reads none; tests that don't care leave it null.
  final Widget Function(Widget child)? lifecycleBinding;

  /// Wraps the router's navigator in the host of N.8, the banner shown over
  /// any screen when a push arrives while the app is open (spec 008 R13).
  /// Null in tests that don't care.
  final PushBannerHostBuilder? pushBannerHost;

  /// Where a tap on the in-app banner goes (spec 008 R12): the same router
  /// as the taps on the phone's own push notifications. Null in tests that
  /// don't care; a banner tap then does nothing.
  final PushTapRouter? pushTapRouter;

  @override
  Widget build(BuildContext context) {
    // The app's two global blocs, above the router (CLAUDE.md §4); nothing
    // else belongs in this list.
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>.value(value: localeCubit),
        BlocProvider<AuthBloc>.value(value: authBloc),
      ],
      child: (lifecycleBinding ?? (child) => child)(
        ScreenUtilInit(
          designSize: const Size(402, 874),
          minTextAdapt: true,
          splitScreenMode: true,
          // The theme is built in this builder because its text styles are
          // ScreenUtil-scaled, and ScreenUtil is only ready from here down.
          builder: (_, _) => AppCanvas(
            // Built inside the canvas so that the scaled text styles read
            // ScreenUtil after the canvas has set it to the column's size.
            builder: (_) => BlocBuilder<LocaleCubit, LocaleState>(
              builder: (context, state) {
                // intl formats dates and numbers with its own default locale,
                // not MaterialApp's, so it must follow the active language
                // too (FR-024).
                Intl.defaultLocale = state.language.locale.languageCode;
                return MaterialApp.router(
                  onGenerateTitle: (context) => context.l10n.appTitle,
                  theme: AppTheme.light(state.language.locale),
                  // Light only in V1 (CLAUDE.md §8).
                  themeMode: ThemeMode.light,
                  locale: state.language.locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  routerConfig: router,
                  builder: _withPushBanner,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // Above every route and every dialog, below nothing (R13). The session is
  // read here, where the bloc is in scope, so the feature stays unaware of
  // auth.
  Widget _withPushBanner(BuildContext context, Widget? navigator) {
    final content = navigator ?? const SizedBox.shrink();
    final host = pushBannerHost;
    if (host == null) return content;
    return BlocSelector<AuthBloc, AuthState, bool>(
      selector: (state) => state.isSignedIn,
      builder: (_, signedIn) => host(
        signedIn: signedIn,
        isListOpen: _isListOpen,
        onTap: (message) => pushTapRouter?.handle(
          PushTapIntent(
            notificationId: message.notificationId,
            contentType: message.contentType,
            value: message.value,
          ),
        ),
        child: content,
      ),
    );
  }

  // The list is pushed on top of whatever was open, so what the student sees
  // is the top of the stack, not the router's own location.
  bool _isListOpen() => router.topLocation.path == AppRoutes.notificationsPath;
}
