import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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

  @override
  Widget build(BuildContext context) {
    // The app's two global blocs, above the router (CLAUDE.md §4); nothing
    // else belongs in this list.
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>.value(value: localeCubit),
        BlocProvider<AuthBloc>.value(value: authBloc),
      ],
      child: ScreenUtilInit(
        designSize: const Size(402, 874),
        minTextAdapt: true,
        splitScreenMode: true,
        // The theme is built in this builder because its text styles are
        // ScreenUtil-scaled, and ScreenUtil is only ready from here down.
        builder: (_, _) => BlocBuilder<LocaleCubit, LocaleState>(
          builder: (context, state) {
            // intl formats dates and numbers with its own default locale,
            // not MaterialApp's, so it must follow the active language too
            // (FR-024).
            Intl.defaultLocale = state.language.locale.languageCode;
            return MaterialApp.router(
              onGenerateTitle: (context) => context.l10n.appTitle,
              theme: AppTheme.light(state.language.locale),
              // Light only in V1 (CLAUDE.md §8).
              themeMode: ThemeMode.light,
              locale: state.language.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
