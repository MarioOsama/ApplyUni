/// Whether this is an internal crash-test build (`--dart-define=
/// APPLYUNI_CRASH_TEST=true`).
///
/// Only such a build shows the crash-test actions on the prod Profile (the
/// test-error button and the native-crash button), so Maro can prove that a
/// real Dart error and a real native crash reach Sentry scrubbed (spec 010
/// SC-007). It is never set for a build submitted to the stores: the default
/// is `false`, which lets the compiler drop those widgets and their strings
/// from the release binary.
const bool kCrashTestBuild = bool.fromEnvironment('APPLYUNI_CRASH_TEST');
