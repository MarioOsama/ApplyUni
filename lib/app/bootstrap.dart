import 'dart:async';

import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Starts the app: the single launch sequence shared by every flavor's
/// entry point (FR-006).
///
/// [loadEnv] builds and validates the configuration. Its errors are not
/// caught: a bad env must stop the launch before `runApp`.
Future<void> bootstrap(Env Function() loadEnv) async {
  // 1. Platform channels (preferences, secure storage) need the binding.
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Validation errors propagate on purpose.
  final env = loadEnv();

  // 3. A logger for the steps before DI; DI registers its own instance.
  AppLogger(redactor: const Redactor()).info(
    'Starting the ${env.flavor.name} flavor',
  );

  // 4. Crash reporting (US3): Sentry is initialised here, prod only, before
  //    anything else can fail.

  // 5. Dependencies.
  await configureDependencies(env);

  // 6. Uncaught errors from here on are logged and reported.
  final logger = sl<AppLogger>();
  installErrorHooks(logger, sl<ErrorReporter>());

  // 7. The start language must be resolved before runApp; otherwise the
  //    first frame is built in the default language and then switches.
  final localeCubit = sl<LocaleCubit>();
  await localeCubit.init(PlatformDispatcher.instance.locales);

  // 8. The single launch-decision point (FR-007). Spec 003 extends it with
  //    an auth guard, so launch lands on login or home.
  final router = AppRouter.create(flavor: env.flavor);

  // 9. Start the UI.
  runApp(App(env: env, router: router, localeCubit: localeCubit));

  // 10. Only once the app has actually drawn does the launch count.
  final preferences = sl<PreferencesService>();
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => unawaited(_markFirstLaunchDone(preferences, logger)),
  );
}

/// Routes uncaught errors to [logger] and [reporter].
///
/// Covers both error paths: framework errors (build, layout, paint) through
/// [FlutterError.onError], and errors that escape to the root zone (for
/// example an unawaited future) through [PlatformDispatcher.onError].
void installErrorHooks(AppLogger logger, ErrorReporter reporter) {
  // Framework errors. Debug builds also keep Flutter's own console report.
  FlutterError.onError = (details) {
    if (kDebugMode) FlutterError.presentError(details);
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
