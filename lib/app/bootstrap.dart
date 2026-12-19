import 'dart:async';

import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/font_licenses.dart';
import 'package:apply_uni_app/app/notifications_lifecycle_binding.dart';
import 'package:apply_uni_app/app/orientation.dart';
import 'package:apply_uni_app/app/push_highlight_channel.dart';
import 'package:apply_uni_app/app/push_tap_router.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/router_location.dart';
import 'package:apply_uni_app/app/session_at_launch.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/logging/sentry_scrubber.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/mark_onboarding_seen_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/firebase_push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/unavailable_push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/push_banner_host.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Starts the app: the single launch sequence shared by every flavor's
/// entry point (FR-006).
///
/// [loadEnv] builds and validates the configuration. Its errors are not
/// caught: a bad env must stop the launch before `runApp`.
///
/// [dev] adds the dev-only routes and the tab placeholders' "Dev tools"
/// entry. Only `main_dev.dart` passes it, since only it may import
/// `lib/app/dev/` (research R11); prod passes nothing, so the compiler
/// drops the dev pages from prod builds.
Future<void> bootstrap(
  Env Function() loadEnv, {
  DevRoutes Function(DevServices services)? dev,
}) async {
  // 1. Platform channels (preferences, secure storage) need the binding.
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Portrait only (FR-046). Here rather than in _start, so the Sentry and
  //    non-Sentry paths both get it, and before anything can draw.
  await lockPortrait();

  // 3. Validation errors propagate on purpose.
  final env = loadEnv();

  // 4. A logger for the steps before DI; DI registers its own instance.
  final logger = AppLogger(redactor: const Redactor())
    ..info('Starting the ${env.flavor.name} flavor');

  // 5. Crash reporting: Sentry starts first, so that from here on an
  //    uncaught error (in DI, for example) is already captured by its own
  //    handlers. Dev, and prod without a DSN, skip Sentry entirely, and DI
  //    then registers the no-op ErrorReporter.
  if (env.crashReportingEnabled) {
    await SentryFlutter.init(
      (options) => configureSentryOptions(options, env),
      appRunner: () => _start(env, logger, dev),
    );
  } else {
    if (env.isProd) {
      logger.warning('prod build without SENTRY_DSN: crash reporting disabled');
    }
    await _start(env, logger, dev);
  }
}

/// The scrubber every Sentry event and breadcrumb goes through.
const _sentryScrubber = SentryScrubber(Redactor());

/// Sets the Sentry options: personal data stays on the device (CLAUDE.md §6
/// and §7).
///
/// Only the options whose default could send personal data, or would skip
/// [_sentryScrubber], are changed. Tracing (`tracesSampleRate`) and session
/// replay (its sample rates) stay off by leaving them unset.
///
/// Public only so a test can check the options (T025).
@visibleForTesting
void configureSentryOptions(SentryFlutterOptions options, Env env) {
  options
    ..dsn = env.sentryDsn
    ..environment = env.flavor.name
    ..sendDefaultPii = false
    // Sessions carry the install id and the crash-free figure isn't worth
    // it: Maro dropped them (spec 010 R7, FR-016). Forwarded to Android and
    // iOS too.
    ..enableAutoSessionTracking = false
    // Both capture what is on screen: names, documents, form input.
    ..attachScreenshot = false
    ..attachViewHierarchy = false
    ..beforeSend = _sentryScrubber.beforeSend
    ..beforeBreadcrumb = _sentryScrubber.beforeBreadcrumb
    // They record the text and keys of tapped widgets, should a
    // SentryUserInteractionWidget ever be added.
    ..enableUserInteractionBreadcrumbs = false
    ..enableUserInteractionTracing = false
    // Native crash events are sent by the native SDK and skip beforeSend,
    // so native breadcrumbs (Android touches and system events, iOS UI
    // events) would reach Sentry unscrubbed.
    ..enableAutoNativeBreadcrumbs = false
    // On iOS these become native network breadcrumbs and failed-request
    // events with full URLs, which also skip beforeSend. Failed API
    // requests are reported, scrubbed, by the ApiClient instead.
    ..recordHttpBreadcrumbs = false
    ..captureFailedRequests = false
    // Release builds would turn every third-party debugPrint into a
    // breadcrumb.
    ..enablePrintBreadcrumbs = false;
}

/// Runs the launch from DI onwards: inside Sentry's `appRunner` when crash
/// reporting is on, directly otherwise.
Future<void> _start(
  Env env,
  AppLogger logger,
  DevRoutes Function(DevServices services)? dev,
) async {
  // 6. Push: Firebase starts after Sentry (a failure here is already
  //    captured by its handlers) and before DI, which registers the push
  //    service it yields.
  final push = await _initPush(logger);

  // 6b. Dependencies.
  await configureDependencies(env, pushDataSource: push);

  // 7. Uncaught errors from here on are logged and reported. This runs after
  //    Sentry init on purpose: see installErrorHooks.
  final reporter = sl<ErrorReporter>();
  installErrorHooks(logger, reporter);

  // 8. The start language must be resolved before runApp; otherwise the
  //    first frame is built in the default language and then switches.
  final localeCubit = sl<LocaleCubit>();
  await localeCubit.init(PlatformDispatcher.instance.locales);
  await _preparePush(localeCubit.state.language);

  // 9. The session, restored before runApp so the first frame is already
  //    the right screen: a saved session never flashes Sign in (FR-017).
  //    The use case never fails; a Left would start signed out.
  final launch = await sl<RestoreSessionUseCase>()(const NoParams());
  final session = SessionAtLaunch.from(
    launch.getOrElse((_) => const SignedOutAtLaunch(onboardingSeen: false)),
  );
  final onboarding = OnboardingStatus(
    seen: session.onboardingSeen,
    save: () => sl<MarkOnboardingSeenUseCase>()(const NoParams()),
  );
  final authBloc = sl<AuthBloc>(param1: session.authState);

  // 10. The single launch-decision point (FR-007): the auth guard sends the
  //     launch location to Sign in or Explore, and re-runs on every session
  //     change.
  final router = createSessionRouter(
    flavor: env.flavor,
    errorReporter: reporter,
    authBloc: authBloc,
    onboarding: onboarding,
    // The dev pages get their services here, after DI, so none of them
    // reads the service locator.
    dev: dev?.call(
      DevServices(
        simulateSessionExpiry: sl<SessionExpiredNotifier>().notifyExpired,
        // Only built when the dev flavor passes `dev`, so prod never reads
        // the token action's services.
        socialAuth: sl<SocialAuthService>(),
        push: DevPushServices(
          addressSent: () => sl<PreferencesService>().isPushAddressInUse(),
          address: () async {
            await sl<PushRepository>().prefetchAddress();
            return sl<PushAddressSource>().currentAddress();
          },
          showPrePromptAgain: () =>
              sl<PreferencesService>().clearNotificationsPrePromptShown(),
        ),
      ),
    ),
  );

  // 11. Bundled-font licences (FR-011). Only a collector is registered: the
  //     files are read when the licence page opens, not at launch.
  registerFontLicenses();

  // 11b. Taps on pushes (spec 008 R12): listening starts before the first
  //      frame, so no tap is lost, and the launch tap is handled after it.
  final pushTaps = PushTapRouter(
    router: router,
    authState: () => authBloc.state,
    push: sl<PushRepository>(),
    highlights: sl<PushHighlightChannel>(),
    rootNavigator: AppRouter.rootNavigatorKey,
  )..start();

  // 12. Start the UI.
  runApp(
    App(
      env: env,
      router: router,
      localeCubit: localeCubit,
      authBloc: authBloc,
      pushTapRouter: pushTaps,
      // Notifications load on start, resume, sign-in and reconnecting
      // (spec 008 R19); the use cases come from the locator here, the
      // composition root, so the app reads none.
      lifecycleBinding: (child) => NotificationsLifecycleBinding(
        loadNotifications: sl(),
        watchConnectivity: sl(),
        prefetchAddress: sl(),
        cancelPendingAddress: sl(),
        ensureChannel: sl(),
        // Explore coming on screen is read from the router, so neither the
        // catalogue nor the shell knows about push.
        locationChanges: router.routerDelegate,
        // The top of the stack: a list pushed over Explore is not Explore.
        currentPath: () => router.topLocation.path,
        child: child,
      ),
      // N.8 over every route: the pushes that arrive while the app is open
      // (spec 008 R13).
      pushBannerHost:
          ({
            required signedIn,
            required isListOpen,
            required onTap,
            required child,
          }) => PushBannerHost(
            signedIn: signedIn,
            watchMessages: sl(),
            loadNotifications: sl(),
            isListOpen: isListOpen,
            onTap: onTap,
            child: child,
          ),
    ),
  );

  // 13. Only once the app has actually drawn does the launch count.
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => unawaited(_markFirstLaunchDone(sl<PreferencesService>(), logger)),
  );
}

/// Builds the app's router with the session guard (contracts/auth-routing.md):
/// the [AuthGuard] reads [authBloc] and [onboarding], and every new session
/// state re-runs it. Reaching Sign in or Create account marks [onboarding]
/// as seen.
///
/// Public so the boot tests build the same router as the app.
GoRouter createSessionRouter({
  required Flavor flavor,
  required ErrorReporter errorReporter,
  required AuthBloc authBloc,
  required OnboardingStatus onboarding,
  DevRoutes? dev,
}) => AppRouter.create(
  flavor: flavor,
  errorReporter: errorReporter,
  guards: [
    AuthGuard(
      authState: () => authBloc.state,
      onboarding: onboarding,
      isDevFlavor: flavor == Flavor.dev,
    ),
  ],
  refreshListenable: AuthRefresh(authBloc),
  onboarding: onboarding,
  dev: dev,
);

/// Routes uncaught errors to [logger] and [reporter].
///
/// Covers both error paths: framework errors (build, layout, paint) through
/// [FlutterError.onError], and errors that escape to the root zone (for
/// example an unawaited future) through [PlatformDispatcher.onError].
///
/// Call it after Sentry init. Sentry installs its own handlers on both
/// paths, and these replace them on purpose rather than chain to them:
/// [reporter] already sends to Sentry in prod (`SentryErrorReporter`), so
/// chaining would report every error twice.
///
/// A [NetworkImageLoadException] is the one exception: it is logged as a
/// warning without its URL and not reported.
void installErrorHooks(AppLogger logger, ErrorReporter reporter) {
  // Framework errors. Debug builds also keep Flutter's own console report.
  FlutterError.onError = (details) {
    if (kDebugMode) FlutterError.presentError(details);
    // A catalogue photo that fails while its page is under another (Image
    // stops listening there) lands here, though the page shows its
    // placeholder. It is not a crash: a warning, without the URL, and no
    // report (spec 005 T079).
    if (details.exception case final NetworkImageLoadException failure) {
      logger.warning(
        'A network image failed to load (HTTP ${failure.statusCode})',
      );
      return;
    }
    logger.error(
      'Uncaught Flutter error',
      error: details.exception,
      stackTrace: details.stack,
    );
    unawaited(reporter.report(details.exception, details.stack));
  };

  // Errors outside the framework. Returning true marks them handled, so the
  // engine does not also print them.
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error(
      'Uncaught platform error',
      error: error,
      stackTrace: stackTrace,
    );
    unawaited(reporter.report(error, stackTrace));
    return true;
  };
}

/// Records the first launch. A failed write is only logged: at worst the
/// next launch counts as a first launch again, which is no reason to crash.
Future<void> _markFirstLaunchDone(
  PreferencesService preferences,
  AppLogger logger,
) async {
  try {
    await preferences.markFirstLaunchDone();
  } on AppException catch (e) {
    logger.warning('Could not record the first launch: ${e.runtimeType}');
  }
}

/// Starts Firebase and returns the push service the app will use (spec 008,
/// research R6).
///
/// No options are passed: `initializeApp` reads the per-flavor native config
/// (`google-services.json`, `GoogleService-Info.plist`). If it fails, the app
/// still runs without push: the unavailable service has no address and
/// shows no prompt, and the notification list and badge keep working. Only
/// the exception type is logged.
Future<PushMessagingDataSource> _initPush(AppLogger logger) async {
  try {
    await Firebase.initializeApp();
    return FirebasePushMessagingDataSource(logger: logger);
  } on Object catch (e) {
    logger.warning('Firebase could not start, push is off: ${e.runtimeType}');
    return const UnavailablePushMessagingDataSource();
  }
}

/// The start-up work the push service needs once the start language is
/// known: the repository's own set-up (the address flag, the address
/// refresh, iOS's foreground presentation, FR-023), then the Android channel,
/// named in that language. The repository never throws, so neither step is
/// guarded here.
Future<void> _preparePush(AppLanguage language) async {
  final push = sl<PushRepository>();
  await push.prepare();
  await push.ensureChannel(
    lookupAppLocalizations(language.locale).notificationsChannelName,
  );
}
