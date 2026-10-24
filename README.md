# Apply Uni

Apply Uni is the Android and iOS app of Abeer Education. Students use it to find universities,
apply to programs, upload their documents and follow the status of their applications.

Version 1 is for students only. The app talks to the existing Abeer System API, which this repo
does not own or change.

Repo: https://github.com/MarioOsama/ApplyUni

The project rules are in [CLAUDE.md](CLAUDE.md), the project constitution. Every feature starts
as a spec in [`specs/`](specs/) (GitHub spec-kit). Read CLAUDE.md §2 before you start a feature.

## Contents

- [Prerequisites](#prerequisites)
- [Environment files](#environment-files)
- [First run](#first-run)
- [Run and build per flavor](#run-and-build-per-flavor)
- [Code generation](#code-generation)
- [Tests and coverage](#tests-and-coverage)
- [Lint and format](#lint-and-format)
- [CI](#ci)
- [Folder structure](#folder-structure)
- [Where to plug in](#where-to-plug-in)
- [Troubleshooting](#troubleshooting)

## Prerequisites

- **Flutter 3.35.5** (Dart 3.9.2). The version is pinned in `.fvmrc`.
  - With [FVM](https://fvm.app): run `fvm install` in the repo root. It reads `.fvmrc`.
  - Without FVM: a global Flutter is fine if it is **exactly** 3.35.5. Check with
    `flutter --version`.
- **Android**: Android Studio with the Android SDK. Gradle runs with AGP 8.9, which needs
  **JDK 17** or newer. The JDK bundled with Android Studio is enough. Minimum device: Android 7.0
  (API 24).
- **iOS** (macOS only): **Xcode 16** or newer, and [CocoaPods](https://cocoapods.org). Minimum
  device: iOS 15.

## Environment files

Build-time settings are passed with `--dart-define-from-file=env/<flavor>.json`. Create the two
local files from the committed example:

```bash
cp env/example.json env/dev.json
cp env/example.json env/prod.json
```

Then set `"FLAVOR": "prod"` in `env/prod.json`. Ask the project owner for the real values.

| Key              | Required             | Rule                                                                                                                                                              |
| ---------------- | -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `FLAVOR`         | yes                  | `dev` or `prod`. Must match the entry point (`main_dev.dart` or `main_prod.dart`).                                                                               |
| `API_BASE_URL`   | yes                  | Absolute `https` URL with no trailing slash.                                                                                                                      |
| `SENTRY_DSN`     | no                   | Used in prod only. Empty means crash reporting is off, with a warning at startup. If set, it must look like `https://<key>@<host>/<project id>`, or launch stops. |
| `ENABLE_LOGGING` | no (default `false`) | Logs network requests (redacted). Works in debug builds only.                                                                                                    |

Rules:

- `env/dev.json` and `env/prod.json` are gitignored (`env/*.json`, except `env/example.json`).
  Never commit real values, and never put real values in `env/example.json`.
- Crash reporting (Sentry) runs in the **prod** flavor only, and only when `SENTRY_DSN` is set.
  Dev never sends anything.
- CI builds and tests with `env/example.json`.

The two flavors:

|                             | dev                               | prod                          |
| --------------------------- | --------------------------------- | ----------------------------- |
| Entry point                 | `lib/main_dev.dart`               | `lib/main_prod.dart`          |
| Android flavor / iOS scheme | `dev`                             | `prod`                        |
| App name                    | ApplyUni Dev                      | ApplyUni                      |
| App identifier              | `com.abeereducation.applyuni.dev` | `com.abeereducation.applyuni` |
| Crash reporting             | off                               | on when `SENTRY_DSN` is set   |

Both flavors can be installed on one device side by side.

## First run

```bash
fvm install                 # skip if your global Flutter is exactly 3.35.5
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
```

### iOS first run

Run `pub get` first: the Podfile needs `ios/Flutter/Generated.xcconfig`, which `pub get`
creates. Then install the pods:

```bash
cd ios && pod install && cd ..
```

Run `pod install` again after a dependency with native iOS code is added or updated.

## Run and build per flavor

The commands below use FVM. If your global Flutter is exactly the `.fvmrc` version, drop the
`fvm` prefix: `fvm flutter …` becomes `flutter …` and `fvm dart …` becomes `dart …`. CI always
uses the `.fvmrc` version.

```bash
# Run (Android or iOS, whichever device is selected)
fvm flutter run --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
fvm flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json

# Store builds
fvm flutter build appbundle --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
fvm flutter build ipa       --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json

# Debug APKs (for example to install both flavors on one device)
fvm flutter build apk --debug --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
fvm flutter build apk --debug --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

The same commands without FVM:

```bash
flutter run --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
flutter build appbundle --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
flutter build ipa       --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

Release signing is not set up yet. Android release builds are signed with the debug key, and
iOS signing is not configured. Store signing comes with spec 011 (release readiness).

The repo has no IDE run configurations. If you use an IDE Run button, add the `--flavor`, `-t`
and `--dart-define-from-file` arguments to its configuration yourself.

## Code generation

Two generators. Run both after you change a model, a `freezed` class or an ARB file:

```bash
fvm dart run build_runner build --delete-conflicting-outputs   # freezed (and json_serializable once a spec adds it)
fvm flutter gen-l10n                                           # lib/l10n/app_*.arb -> lib/l10n/app_localizations*.dart
```

- Generated files are **committed**: `*.freezed.dart`, `*.g.dart` and
  `lib/l10n/app_localizations*.dart`.
- CI runs both generators and then fails if `git status` shows any change or new file. If the
  committed files are stale, run the generators and commit the result.
- User-facing strings live in `lib/l10n/app_en.arb` (the template) and `lib/l10n/app_ar.arb`.
  Every key must exist in both.

## Tests and coverage

```bash
fvm flutter test --coverage
fvm dart run tool/check_coverage.dart
```

- `flutter test --coverage` writes `coverage/lcov.info`.
- `tool/check_coverage.dart` reads that file and checks two totals. Each must be at least 80 %:
  - **domain + data**: feature `domain/` and `data/` code, plus core's non-UI logic.
  - **blocs**: every `*_cubit.dart` and `*_bloc.dart`.
- It prints per-file coverage and both totals, and exits with code 1 if either total is below
  80 %. It exits with code 2 if `coverage/lcov.info` is missing, so run the tests first.
- Tests never use the real network. Mocks use `mocktail`. Real API responses used by parsing
  tests are in `test/fixtures/api/` (see `test/fixtures/api/core/README.md`).

## Lint and format

- Lints: `very_good_analysis`, with no rules disabled. The rule is zero analyzer issues.
- Format every file with `dart format`.

These are the exact checks CI runs:

```bash
fvm dart format --output=none --set-exit-if-changed lib test tool
fvm flutter analyze --fatal-infos --fatal-warnings
```

To fix formatting locally: `fvm dart format lib test tool`.

## CI

The workflow is `.github/workflows/ci.yml`. It runs on every pull request and on every push to
`dev` or `main`. Flutter is installed at the `.fvmrc` version.

- **`checks`** (Ubuntu):
  1. `flutter pub get`
  2. codegen (`build_runner`, `gen-l10n`), then a clean `git status` check for stale generated files
  3. format check
  4. analyze
  5. tests with coverage, then the coverage gate (`tool/check_coverage.dart`)
  6. Android dev debug APK, built with `env/example.json`
- **`ios-build`** (macOS): iOS simulator debug build of the dev flavor, with `env/example.json`.
  No signing.

## Folder structure

Clean Architecture, feature first. Dependencies point inward:
`presentation -> domain <- data`. The full rules are in CLAUDE.md §4.

Folders marked _(later)_ do not exist yet. The spec that first needs them adds them.

```text
lib/
  main_dev.dart, main_prod.dart   # flavor entry points; both call app/bootstrap.dart
  app/
    app.dart                      # MaterialApp.router, theme, l10n, ScreenUtilInit, global blocs
    bootstrap.dart                # launch: env check, Sentry, DI, error hooks, start language
    di/injection.dart             # get_it setup (`sl`); calls each register*Dependencies function
    router/                       # AppRouter, route names and paths, RouteGuard
  core/
    config/                       # Env (validated build-time settings) and Flavor
    network/                      # ApiClient, endpoints, interceptors/, envelope parsing, upload types
    error/                        # exceptions, Failures, failure -> message mapping, ErrorReporter
    storage/                      # SecureStorageService, PreferencesService
    theme/                        # tokens: colors, typography, spacing, radii, shadows
    widgets/                      # shared components (AppScaffold, OfflineBanner)
    usecase/                      # UseCase<Type, Params> base
    l10n/                         # LocaleCubit and the app-language use cases
    logging/                      # AppLogger, Redactor, Sentry scrubber
    connectivity/                 # ConnectivityCubit and service (offline state)
    extensions/                   # context.l10n
    utils/                        # (later)
  features/<feature>/
    data/                         # (later) datasources/, models/ (DTOs), repositories/ (*RepositoryImpl)
    domain/                       # (later) entities/, repositories/ (contracts), usecases/
    presentation/                 # bloc/ (later), pages/, widgets/
  l10n/                           # app_en.arb, app_ar.arb and the generated app_localizations*.dart
test/                             # mirrors lib/
  helpers/                        # pumpApp, shared mocks, fake HTTP adapter, fixture loader
  fixtures/api/                   # real captured API responses (JSON), one folder per area
tool/                             # check_coverage.dart (coverage gate)
env/                              # example.json (committed); dev.json, prod.json (local only)
specs/                            # one folder per spec (spec.md, plan.md, tasks.md, contracts/)
docs/design/                      # Claude Design exports, one folder per feature
```

Today `lib/features/` holds `home` and `not_found`. Both are presentation only.

## Where to plug in

These are the extension points later specs use. They are listed in
`specs/001-project-foundation/contracts/app-shell.md`.

### `RouteGuard` (`lib/app/router/route_guard.dart`)

A guard can redirect navigation before a page is shown. Guards run in registration order, and
the first non-null result wins. They are passed to `AppRouter.create`, which `bootstrap.dart`
calls. When `refreshListenable` notifies, the guards run again on the current location.

```dart
class AuthGuard implements RouteGuard {
  @override
  String? redirect(BuildContext context, GoRouterState state) {
    // Return a location to redirect there, or null to let navigation continue.
    // Return null once you are already at the target, or the router loops.
  }
}

final router = AppRouter.create(
  flavor: env.flavor,
  errorReporter: reporter,
  guards: [AuthGuard(...)],
  refreshListenable: sessionListenable,
);
```

### `SessionExpiredNotifier` (`lib/core/network/session_expired_notifier.dart`)

The error interceptor calls `notifyExpired()` on a 401 from a non-public endpoint. `stream`
emits once, then the notifier latches: later 401s are ignored until `reset()` is called, after
the next successful login. The stream is broadcast and does not buffer, so a listener that
subscribes late misses the event (check `isExpired`). The notifier never touches storage.
Clearing the session is the auth feature's job.

### `registerXDependencies` (`lib/app/di/injection.dart`)

Each feature exposes one registration function and adds a call to it in
`configureDependencies`, after the core and network registrations. The locator is `sl`.

```dart
// Example for a future feature; the class names are illustrative.
void registerUniversitiesDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<UniversitiesRemoteDataSource>(() => UniversitiesRemoteDataSourceImpl(sl()))
    ..registerLazySingleton<UniversitiesRepository>(() => UniversitiesRepositoryImpl(sl()))
    ..registerLazySingleton<GetUniversitiesUseCase>(() => GetUniversitiesUseCase(sl()))
    ..registerFactory<UniversitiesBloc>(() => UniversitiesBloc(getUniversities: sl()));
}
```

Datasources, repositories and use cases are lazy singletons. Blocs and cubits are factories.
Widgets don't read `sl`. Only route builders do, to create a route's bloc.

### `ErrorReporter` (`lib/core/error/error_reporter.dart`)

Use it to report unexpected errors:
`report(error, stackTrace, {level, hint})`, where `level` is a `ReportLevel` (default `error`).
In prod with a `SENTRY_DSN`, it sends a scrubbed Sentry event. Otherwise it does nothing.
Never put personal data in `hint`. Uncaught errors are already reported by the hooks in
`bootstrap.dart`.

### `ApiClient` (`lib/core/network/api_client.dart`)

The only way datasources call the API: `get`, `post`, `put`, `delete` and `upload`.

- `path` is relative to `API_BASE_URL`. Use the constants in `ApiEndpoints`.
- `parse` receives the `data` field of the API's `{ success, message, data }` envelope. Pass
  `unwrap: false` to get the raw JSON instead.
- Every method returns the parsed value or throws an `AppException`. Repositories catch it and
  map it to a `Failure`.
- `upload` sends multipart data with a 120 s send timeout and reports progress. A cancel throws
  `RequestCancelledException`, which repositories turn into `UploadCancelled` (see
  `UploadOutcome`).
- The Bearer token, logging, connectivity check and error mapping are handled by the
  interceptors.

```dart
// In a remote datasource. UniversityModel is an example DTO (spec 005).
final universities = await apiClient.get(
  ApiEndpoints.universities,
  query: {'category': category},
  parse: (json) => [
    for (final item in json as List<Object?>)
      UniversityModel.fromJson(item as Map<String, Object?>),
  ],
);
```

## Troubleshooting

**The app stops at launch with `Bad state: Invalid environment: …`.** The build-time settings
are missing or wrong. The launch stops before any UI is shown, and the error is printed in the
console. With no `--dart-define-from-file` at all, the message is:

```text
Bad state: Invalid environment: FLAVOR is missing. run with `--dart-define-from-file=env/dev.json`; see README
```

(It says `env/prod.json` for the prod entry point.) Run with the flags shown in
[Run and build per flavor](#run-and-build-per-flavor), and check that the env file exists.

Other messages of the same kind:

- `FLAVOR is "dev" but this entry point needs "prod"`: the env file does not match the entry
  point. Use `env/prod.json` with `lib/main_prod.dart`, and `env/dev.json` with
  `lib/main_dev.dart`.
- `API_BASE_URL must not end with a slash`: remove the trailing `/`.
- `API_BASE_URL must use https` or `must be an absolute URL`: fix the value in the env file.
- `SENTRY_DSN must be a Sentry DSN (https://<key>@<host>/<id>)`: fix the value, or leave it
  empty. This check runs in dev too.

**Odd build or analyzer errors after a fresh clone.** Check `flutter --version` (or
`fvm flutter --version`). It must be 3.35.5. Other versions are not supported.

**iOS build fails with missing pods or a missing `Generated.xcconfig`.** Run
`fvm flutter pub get`, then `cd ios && pod install`.

**CI fails on "Check generated code is committed".** The committed generated files are stale. Run both
generators (see [Code generation](#code-generation)) and commit the result.

**CI fails on formatting.** Run `fvm dart format lib test tool` and commit.
