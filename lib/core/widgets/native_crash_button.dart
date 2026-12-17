import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Crashes the app from native code, to prove that a native crash reaches
/// Sentry without personal data or an install id (spec 010 SC-007).
///
/// Shown only on internal crash-test builds (`kCrashTestBuild`), never on a
/// build sent to the stores. Its label is a plain English constant, not an
/// ARB string: it is a developer action, and keeping it out of the ARB files
/// keeps it out of the release binary.
class NativeCrashButton extends StatelessWidget {
  /// Creates a [NativeCrashButton]; [crash] defaults to the Sentry SDK's
  /// native crash and is replaced in tests.
  const NativeCrashButton({this.crash = SentryFlutter.nativeCrash, super.key});

  /// Triggers the native crash.
  final FutureOr<void> Function() crash;

  /// The button's text, also its semantic label.
  static const label = 'Crash natively (crash-test build)';

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      // Padded explicitly, as in TestErrorButton: 48 x 48 minimum (§8).
      style: OutlinedButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      onPressed: () => unawaited(Future.sync(crash)),
      child: const Text(label),
    );
  }
}
