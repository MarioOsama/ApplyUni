# Research: Project Foundation (001)

All decisions below were checked against the pinned toolchain (Flutter 3.35.5 / Dart 3.9.2,
verified locally with `flutter --version`). Package versions were resolved on 2026-10-22 in a
scratch project with `flutter pub add` + `flutter pub upgrade`, which picks the newest versions
that are mutually compatible with this SDK.

---

## R1. Package versions

**Decision**: pin these with caret ranges and commit `pubspec.lock`.

Purpose: the use of the package in 001. All of them are on the CLAUDE.md §3 stack, so "why the
current set can't do it" is answered by the stack itself. Maintenance comes from the pub.dev API
on 2026-10-22: the verified publisher and the date of the newest release. None is discontinued.

| Package | Resolved | Kind | Purpose in 001 | Maintenance (publisher · latest release) | Why not newer |
|---|---|---|---|---|---|
| flutter_bloc | 9.1.1 | runtime | `LocaleCubit`, `ConnectivityCubit`, `BlocProvider` | bloclibrary.dev · 9.1.1, 2025-05-02 | latest |
| bloc (transitive) | 9.2.1 | — | — | bloclibrary.dev | latest |
| equatable | 3.0.0 | runtime | value equality for `Env`, `UploadProgress`, `NoParams` | fluttercommunity.dev · 3.0.0, 2026-09-15 | latest |
| get_it | 9.3.0 | runtime | DI container | flutter-it.dev · 9.3.0, 2026-09-19 | latest |
| dio | 5.11.1 | runtime | HTTP client, interceptors, multipart, progress, cancel | flutter.cn · 5.11.1, 2026-09-04 | latest |
| go_router | 17.2.3 | runtime | routes, guards, 404, deep links | flutter.dev · 18.1.1, 2026-10-20 | 18.x needs Dart ≥3.12 / Flutter ≥3.44 |
| fpdart | 1.2.0 | runtime | `Either<Failure, T>` | sandromaglione.com · 1.2.0, 2025-10-29 | latest |
| freezed_annotation | 3.1.0 | runtime | annotations for `Failure` and cubit states | dash-overflow.net · 3.1.0, 2025-07-02 | latest compatible with freezed 3.2.3 |
| flutter_secure_storage | 10.3.4 | runtime | token and user id store | steenbakker.dev · 11.2.0, 2026-09-16 | 11.x needs win32 6 → Dart ≥3.10 |
| shared_preferences | 2.5.5 | runtime | language and first-launch flag | flutter.dev · 2.5.6, 2026-10-05 | 2.5.6 not resolvable with this SDK |
| flutter_localizations | SDK | runtime | Material/Cupertino/Widgets localizations, RTL | Flutter SDK | — |
| intl | 0.20.2 | runtime | gen-l10n runtime, locale-aware formatting | dart.dev · 0.20.3, 2026-06-25 | **pinned by flutter_localizations**; 0.20.3 conflicts |
| flutter_screenutil | 5.9.3 | runtime | 402×874 scaling (`.w/.h/.r/.sp`) | **no verified publisher** · 5.9.3, 2024-05-31 | latest |
| connectivity_plus | 7.3.2 | runtime | online/offline status | fluttercommunity.dev · 7.3.2, 2026-10-01 | latest compatible |
| sentry_flutter | 9.30.1 | runtime | crash and failed-request reporting (prod) | sentry.io · 10.1.0, 2026-10-15 | 10.x needs Dart ≥3.12 / Flutter ≥3.44 |
| logger | 2.8.0 | runtime | backend of `AppLogger` | sourcehorizon.org · 2.8.0, 2026-09-05 | latest |
| freezed | 3.2.3 | dev | code generation for `Failure` and states | dash-overflow.net · 4.0.3, 2026-10-17 | 4.x needs newer analyzer / Dart |
| build_runner | 2.7.1 | dev | runs freezed | tools.dart.dev · 2.17.1, 2026-10-14 | newer needs Dart ≥3.10 |
| bloc_test | 10.0.0 | dev | cubit tests | bloclibrary.dev · 10.0.0, 2025-01-12 | latest |
| mocktail | 1.0.5 | dev | mocks | felangel.dev · 1.0.5, 2026-04-10 | latest |
| very_good_analysis | 10.0.0 | dev | lint rules | verygood.ventures · 11.0.0, 2026-09-03 | 10.1+ needs Dart ≥3.10 |
| flutter_test | SDK | dev | widget and unit tests | Flutter SDK | — |

**Maintenance risk**: `flutter_screenutil` has had no release since 2024-05-31 and has no
verified publisher. It still resolves and works on Flutter 3.35.5, and it's on the approved
stack, so it stays. If a later Flutter upgrade breaks it, replacing it needs Maro's approval
(a dependency swap).

**Deferred to spec 003** (Maro, 2026-10-22): `json_serializable` 6.11.2 (dev) and
`json_annotation` 4.9.0. 001 has no DTOs, and CLAUDE.md §3 adds packages with the spec that first
uses them. The versions above are what resolved on 2026-10-22; 003 re-resolves them.

**Removed** (approved by Maro on 2026-10-22): `flutter_lints` (replaced by
`very_good_analysis`) and `cupertino_icons` (unused, not on the approved list).

**Rationale**: CLAUDE.md §3 says to use the latest versions compatible with Dart 3.9.2. Every
ceiling above comes from the resolver itself, not from choice.

**Alternatives considered**: none. Upgrading Flutter would be a constitution change.

---

## R2. Secure storage on Android: `encryptedSharedPreferences` is deprecated

**Finding**: in flutter_secure_storage 10.x, `AndroidOptions.encryptedSharedPreferences` is
`@Deprecated` and will be removed in v11 (Google deprecated Jetpack Security). Version 10 instead
uses its own Keystore-backed ciphers by default (RSA-OAEP key wrapping + AES-GCM). Using the
deprecated flag would also trip `deprecated_member_use` under very_good_analysis.

**Decision**: use the v10 defaults with `resetOnError: true` and
`migrateOnAlgorithmChange: true`. If the keystore is corrupted, the value is wiped and the
session is treated as absent (spec edge case). On iOS use
`KeychainAccessibility.first_unlock_this_device` with `synchronizable: false`, so the token
never syncs to iCloud or migrates to another device.

**Deviation from the plan input**: the input asked for `encryptedSharedPreferences`. The
replacement is the package's current recommended secure default.

---

## R3. Response wrapper and error mapping

**Finding**: the shapes come from the real samples (`api-samples-2026-10-22.json`). Swagger
documents the auth scheme as `Authorization: <JWT>` in a header. CLAUDE.md requires the
`Bearer ` prefix, so we send `Bearer <jwt>`.

**Decision**: `ApiResponseParser` is the only code that knows about the wrapper:

| Response | Recognised by | Result |
|---|---|---|
| 2xx + `{success: true, data}` | map with bool `success == true` | `data` is passed to the caller's `fromJson` |
| 2xx + `{success: true, data: []}` for a missing item | — | Success with empty data. Deciding that this means "not found" is the feature's job |
| 2xx + `{success: false, message}` | map with bool `success == false` | `ServerException(status, message)`. **PROVISIONAL** (not observed yet) |
| 2xx without wrapper, when `unwrap: false` | caller opted out | raw JSON is passed to `fromJson` (FR-015a) |
| 2xx without wrapper, when `unwrap: true` | no `success` key | `ParseException` → `UnknownFailure` |
| 400/422 + `errors` map | map with `errors` as `Map<String, List>` | `ValidationException(fieldErrors, traceId)` |
| 400 + `{success: false, message}` | wrapper with `success == false` | `ServerException(400, message)`. This includes "not found by id" |
| 401 (body `null`, `WWW-Authenticate: Bearer[ error="invalid_token"]`) | status only | `UnauthorizedException`, plus a session-expired emission when the endpoint isn't public. Confirmed |
| 404 (body `null`) | status only | `ServerException(404, null)`. Confirmed |
| other 4xx/5xx | status only | `ServerException(status, message?)`. The body is read only if it's a recognisable wrapper (**PROVISIONAL** for 403/5xx) |
| 1xx/3xx and other unclassified statuses | — | `UnknownException` |
| body that isn't JSON when JSON is expected | `FormatException` / type error | `ParseException` → `UnknownFailure` |

Field names in validation errors keep the server's casing. `ValidationFailure.messagesFor(field)`
looks them up case-insensitively (`sheetId` vs `SheetId`).

The server's validation messages are English-only (e.g. "The sheetId field is required."). The
constitution forbids showing raw server text unless it is confirmed localized. So
`ValidationFailure` tells a feature **which** fields failed, and the feature shows its own
localized message per field. `ValidationFailure.hasFieldErrorsOnly(knownFields)` lets a form
decide whether to fall back to the generic `errorValidation` message. Keys that aren't form
fields, such as `""` and `model` (malformed body) or `id` (bad path parameter), always fall back.

Sources: `api-samples-2026-10-22.json` (5 samples) and `api-samples-2026-10-22b.json`
(8 samples). The second capture used back-office and agent endpoints **for shape research
only**. The app never calls them, and their fixtures are named by case (e.g.
`not_found_rejected_400.json`), not by endpoint.

**Alternatives considered**: generic `ApiResponse<T>` DTOs per feature. Rejected because they leak
the wrapper into every feature (FR-015).

---

## R4. Cancelled uploads are not failures

**Finding**: the constitution's Failure list has no "cancelled" type, and the spec says a cancel
reports "a cancellation (not an error message)".

**Decision**: `ApiClient.upload` maps `DioExceptionType.cancel` to `RequestCancelledException`.
Repositories turn that into a **result**, not a Failure: upload use cases return
`Either<Failure, UploadOutcome<T>>`, where `UploadOutcome` is sealed `completed(T)` |
`cancelled()`. The Failure list stays exactly as in the constitution.

**Alternatives considered**: a `CancelledFailure` type (rejected: it would change the
constitution's Failure list), or mapping cancel to `UnknownFailure` (rejected: it violates the
spec).

---

## R5. Single session-expired signal: latch, not debounce

**Decision**: `SessionExpiredNotifier` is a latch. The first 401 on a non-public endpoint emits
once on a broadcast stream and sets `isExpired = true`. Later 401s are ignored until `reset()` is
called (spec 003 calls it after a successful login). It never touches storage (clarification Q3).

**Rationale**: a time-based debounce (as in the plan input) can still emit twice if 401s arrive
further apart than the window, for example a slow request finishing late. A latch guarantees
"exactly one" (FR-014, SC-004) regardless of timing.

---

## R6. Connectivity

**Decision**: `ConnectivityService` (core) wraps `connectivity_plus` 7.x, which emits
`List<ConnectivityResult>`. Offline means the list is empty or contains only `none`.

- `WatchConnectivityUseCase` exposes `Stream<ConnectivityStatus>` with `distinct()` and a
  **1 s debounce** (a change must last 1 s before it's emitted). The initial status is read
  immediately, without the debounce.
- `ConnectivityCubit` (core, route-scoped, created by each page's builder) depends on that use
  case. `OfflineBanner` (core/widgets) reads the cubit.
- Timing: changes shorter than 1 s are ignored, and the banner shows or hides 1 s after a real
  change, within the 2 s limit (clarification Q5).
  - On Android, connectivity_plus waits 500 ms after `onLost` before it reports, so going
    offline takes about 1.5 s. Measured on the emulator (T130) from logcat: offline was emitted
    1.49 s after Android's disconnect broadcast, and online 1.0 s after connect.
  - Raw events are made `distinct` before the debounce. The plugin repeats unchanged values
    (`onCapabilitiesChanged` fires again when a network validates), and each repeat would
    otherwise restart the 1 s window and push hiding the banner past 2 s.
- Tests: never `await` a real `ConnectivityCubit.close()` or a subscription `cancel()` inside
  `testWidgets`, because it hangs under the fake clock. Page tests use `MockConnectivityCubit`.
- `ConnectivityInterceptor` checks the current status before each request and rejects it with
  `NetworkException` without sending when offline (spec US2 scenario 3).

**Note**: connectivity_plus reports network interfaces, not real internet reachability. The spec
assumption ("online" means a usable network; server reachability is reported through request
failures) covers this.

---

## R7. Language

**Decision** (core/l10n, per CLAUDE.md v1.4):

- `LanguageRepository` (abstract) and `LanguageRepositoryImpl` over `PreferencesService` (key
  `app_language`, value `en` | `ar`).
- `ResolveInitialLanguageUseCase(deviceLocales)`: a saved, valid choice wins. Otherwise Arabic if
  the device's first preferred locale has `languageCode == 'ar'` (any region), else English. A
  saved value that is missing or invalid is ignored.
- `SetLanguageUseCase` persists an **explicit** choice only. The auto-detected language isn't
  saved, so until the user picks, the device rule is re-evaluated on each launch. That's
  equivalent on first launch and follows "the saved choice wins".
- `LocaleCubit` is global and provided above `MaterialApp.router`. `MaterialApp.locale` comes
  from its state. Arabic sets `Directionality.rtl` automatically through
  `GlobalWidgetsLocalizations`.

**gen-l10n**: Flutter 3.35 removed the synthetic package (verified in the flutter_tools source).
`l10n.yaml` uses `arb-dir: lib/l10n`, `template-arb-file: app_en.arb`, and
`output-localization-file: app_localizations.dart`. Output goes to `lib/l10n/` (the default
output dir is the arb dir) with `format: true`, and it is committed like other generated files.

---

## R8. Environments and flavors

**Android** (`android/app/build.gradle.kts`):

- `namespace` and `applicationId` = `com.abeereducation.applyuni` (clarification Q2). The
  `MainActivity.kt` package moves to match.
- `flavorDimensions += "env"`, with flavors:
  - `dev`: `applicationIdSuffix = ".dev"`, `resValue("string","app_name","ApplyUni Dev")`
  - `prod`: `resValue("string","app_name","ApplyUni")`
  - Names follow the brand book's one-word spelling and are not localized (Maro, 2026-10-22).
- `android:label="@string/app_name"`.
- `minSdk = 24` set explicitly (Android 7.0; it's also Flutter 3.35's default).

**iOS** (hand-edited on Windows; Maro verifies on a Mac, and a CI macOS job builds it):

- Build configurations `Debug-dev`, `Release-dev`, `Profile-dev`, `Debug-prod`, `Release-prod`
  and `Profile-prod` in `project.pbxproj`. Each is based on an xcconfig in `ios/Flutter/`
  (`Debug-dev.xcconfig`, …) that includes `Generated.xcconfig`, the matching CocoaPods xcconfig,
  and the flavor's values: `PRODUCT_BUNDLE_IDENTIFIER`, `APP_DISPLAY_NAME`, `FLAVOR`.
- Shared schemes `dev.xcscheme` and `prod.xcscheme`, because `flutter --flavor X` uses the scheme
  named X.
- `Info.plist` uses `CFBundleDisplayName = $(APP_DISPLAY_NAME)`.
- The `Podfile` is written by hand: `platform :ios, '15.0'`, the configuration→build-type map,
  and a `post_install` hook that forces a deployment target of 15.0.
- `IPHONEOS_DEPLOYMENT_TARGET = 15.0` in every configuration.

**Dart config**: `--dart-define-from-file=env/<flavor>.json` → `Env.fromEnvironment()` reads
`String.fromEnvironment` / `bool.fromEnvironment` for the keys `FLAVOR`, `API_BASE_URL`,
`SENTRY_DSN` and `ENABLE_LOGGING`.

- Validation is fail-fast (FR-004): `FLAVOR` must match the entry point (`main_dev` expects
  `dev`), and `API_BASE_URL` must be an absolute `https` URL. Amended 2026-11-05: dev also accepts
  `http`, because the dev server has no TLS (Maro); prod stays `https` only.
- `SENTRY_DSN` is optional. It's ignored for dev. For prod, an empty value means crash reporting
  is off, and a `warning` is logged at startup ("prod build without SENTRY_DSN: crash reporting
  disabled"). This lets development continue before the Sentry project exists (Maro,
  2026-10-22). Spec 011 adds a release-build check that refuses a store build with an empty DSN.
- On failure, a clear `StateError` names the missing key and the command to fix it, before
  `runApp`.
- `env/*.json` is gitignored except `env/example.json`.

**Server**: both flavors used `https://system.abeereducation.com` at first (clarification). Since
2026-11-05 dev uses its own server, over `http` only: dev builds send the test account's
credentials, tokens and codes unencrypted, so use only test accounts on dev (Maro accepted this).

---

## R9. Bootstrap and crash reporting

**Decision**: `bootstrap(Env env)` runs in this order (FR-006):

1. `WidgetsFlutterBinding.ensureInitialized()`
2. Validate `Env`.
3. Create `AppLogger`. Its level is `trace` in debug builds and `warning` in release builds.
4. Crash reporting:
   - prod with a DSN: `SentryFlutter.init(options…, appRunner: …)`, with:
     - `dsn` and `environment = flavor`
     - `sendDefaultPii = false`
     - `attachScreenshot = false` and `attachViewHierarchy = false` (both can capture on-screen
       personal data)
     - `beforeSend` and `beforeBreadcrumb` running through `SentryScrubber` (which uses
       `Redactor`)
   - dev, or prod without a DSN: Sentry is skipped entirely, and `ErrorReporter` is the no-op.
5. `configureDependencies(env)` (get_it), which loads `SharedPreferences` (preferences).
6. Error hooks:
   - `FlutterError.onError` → `AppLogger.error` plus `ErrorReporter.report`.
   - `PlatformDispatcher.instance.onError` → the same, returning `true`.
   - `ErrorReporter` is a no-op in dev and calls `Sentry.captureException` in prod.
   - The hooks are set **after** Sentry init, so they wrap it instead of being overwritten by it.
7. `runApp(App(...))`.

**Failed requests** (FR-027, US3 scenario 2): the ApiClient's final mapping step reports **every**
failed request to `ErrorReporter`. Cancellations aren't failures and aren't reported.

- Level `error`: `ServerException` with status ≥500, `ParseException` and `UnknownException`.
- Level `warning`: offline, timeout, 401, validation and other 4xx errors. These are expected
  outcomes, so the lower level keeps them filterable in Sentry.
- Each event carries the method, the path (query values redacted), the status and the exception
  type. It never carries request or response bodies.

If this proves too noisy in production, narrowing it is a spec change to FR-027.

**Not added**: `sentry_dio`. Reporting is done manually in the interceptor, so no new package is
needed.

**`Redactor`** is shared by `LoggingInterceptor`, `AppLogger` and `SentryScrubber`:

- Key-based redaction (case-insensitive) on maps, headers and query parameters. A key is
  sensitive when it **contains** any of `authorization`, `token`, `password`, `otp`, `email`,
  `phone`, `mobile`, `name`, `file` or `cookie` (so `newPassword`, `accessToken`, `fcmToken`,
  `mobileNumber`, `fullName`, `fileName` and `Set-Cookie` are all caught), or when it
  **equals** `code` (exact, so `statusCode` and `errorCode` stay readable). Over-redacting a
  diagnostic key is acceptable; leaking personal data isn't. (Changed 2026-10-23 during
  implementation: exact and prefix matching missed spec 004's `newPassword`/`confirmPassword`
  fields; `cookie` was added in US3 because `Cookie` headers were logged in full.)
- Pattern-based redaction on free text: JWTs (`eyJ…`), email addresses, phone-like digit runs of
  8 or more, the value after a sensitive key written as `key=value` or `key: value` (so
  `password=Secret1` and `otp=123456` in an exception message are caught), and file names with
  a document or image extension (`pdf`, `jpg`, `jpeg`, `png`, `heic`, `heif`, `doc`, `docx`).
  (Added 2026-10-23 in US3: the Sentry scrubber test showed these passed through free text.)
- Multipart (`FormData`) bodies are never serialised. They're replaced by
  `<multipart: N fields, M files>`.

**Sentry specifics** (found in sentry_flutter 9.30.1 during US3):

- The `Hint` passed to `captureException` is never uploaded. `SentryErrorReporter` therefore also
  puts the redacted hint in a `report` context on the event's scope, which `beforeSend` redacts
  again. This is how the failed-request method, path, status and exception class reach Sentry.
  The class is under `exception`, not `type`: Sentry reserves `type` in every context and
  replaced it with `default` (found in T115).
- The SDK fails open: if `beforeSend` throws, it sends the unscrubbed event. `SentryScrubber`
  catches every error and returns `null`, so an event it can't scrub is dropped instead.
- Clearing `user` doesn't stop Sentry from inferring the IP address server-side. The Sentry
  project must have "Prevent Storing of IP Addresses" enabled (checked in T115).

---

## R10. Native splash and icons (no splash package)

**Source**: ApplyUni Brand Book v2.0 (`ApplyUni-Brand-Book-v2.pdf`).

- §10: on navy `#182841`, use the **reverse** version (feather keeps its colours, wordmark
  white).
- §10: the **feather alone** is for avatars and favicons, with a 24 px minimum.
- §11: the full lockup must be at least 140 px wide (digital), with clear space of 1× the
  cap-height of the A.
- §11 and §19: **never re-export the logo from a screenshot or a PDF**.

**Decision** (Maro chose "Navy + feather"):

- Android below 12: `launch_background.xml` (in `drawable` and `drawable-v21`) is a navy
  `#182841` layer with the reverse lockup centred. The bitmap is at least 140 dp wide, with
  clear space.
- Android 12+: `values-v31/styles.xml` sets `windowSplashScreenBackground = #182841` and
  `windowSplashScreenAnimatedIcon` = the feather mark inside the 2/3 safe circle. The platform
  allows only an icon, so the feather alone is used.
- `LaunchTheme` → `NormalTheme` is kept as generated.
- iOS: `LaunchScreen.storyboard` has a navy background and a centred `LaunchImage` (the reverse
  lockup @1x/@2x/@3x).
- App icons:
  - The feather on navy, which the brand book uses for every avatar.
  - Android: an adaptive icon (navy background layer, feather foreground within the 66 dp safe
    zone) plus legacy mipmaps.
  - iOS: `AppIcon.appiconset` (1024 px master, no transparency, as App Store icons require).
  - The sizes are generated once with a local tool. It's not a project dependency.
- **Blocked on Maro (files only, the colour is known)**:
  - `applyuni_logo_reverse.png`
  - `applyuni_feather_mark.png`
  - ideally the SVG/AI vector master
  - The rasters must be at least 1024 px on the long edge. The brand book notes the site's raster
    is only 350×128, which is too small for icons.

---

## R11. Routing

**Decision**: go_router 17.

- `AppRouter.create({required Flavor flavor, required ErrorReporter errorReporter,
  List<RouteGuard> guards = const [], Listenable? refreshListenable})`:
  - `initialLocation: AppRoutes.homePath`
  - `redirect` runs the guards in order, and the first non-null result wins.
  - `errorBuilder` → `NotFoundPage`.
- `RouteGuard` is an abstract class with `String? redirect(BuildContext, GoRouterState)`. It's
  the single extension point for the launch decision (FR-007) and for the auth guard in spec 003.
  Spec 003 adds an `AuthGuard` and passes `AuthBloc`'s stream (as a `Listenable`) as
  `refreshListenable`.
- Deep links: Flutter's default deep linking is left enabled, so go_router receives
  platform-pushed routes. URL schemes and domains are added by spec 009.
- Tests drive external routes with `tester.binding.handlePushRoute(...)`.

---

## R12. Theme and sizing

**Decision**:

- `core/theme/`: `AppColors`, `AppTypography`, `AppSpacing`, `AppRadii`, `AppShadows` (the
  constitution lists shadows as tokens). `AppTheme.light()` builds `ThemeData` from the tokens
  only.
- **`AppColors` uses the brand book's core palette now** (§12; no reason to keep placeholders
  for known values):
  - `primary` Raspberry `#DF416A`
  - `primaryAccessible` Raspberry Deep `#B82F53`, for small text and controls on light
  - `navy` `#182841`
  - `ink` `#110C2D`
  - `body` `#737477`, only on pure white
  - `surface` Ghost `#F9F8FF`
  - `tint` Blush `#FFF5F8`
  - `white`
  - The plumage colours are **not** UI colours (§12) and are left out until a spec needs journey
    visuals.
- `AppTypography`, spacing, radii and shadows stay placeholders. The brand font **Cairo** (§14)
  is bundled by spec 002 as font assets (no package).
- `MaterialApp.router(theme: AppTheme.light(), themeMode: ThemeMode.light)`, with no `darkTheme`.
- `ScreenUtilInit(designSize: Size(402, 874), minTextAdapt: true, splitScreenMode: true)` wraps
  the app in `app.dart`.
- Widgets size with `.w/.h/.r/.sp` from the tokens. Spacing and radii tokens return
  ScreenUtil-scaled values.

---

## R13. CI (GitHub Actions)

**Decision**: `.github/workflows/ci.yml` on `pull_request` (and pushes to `main`).

- Job **checks** (`ubuntu-latest`):
  1. Checkout.
  2. Read the Flutter version from `.fvmrc` (`kuhnroyal/flutter-fvm-config-action/config`: the
     root action is a composite that calls its own steps by floating tags, so it can't be pinned).
  3. `subosito/flutter-action` with that version and caching, then `actions/setup-java`
     (temurin 17), because AGP 8.9.1 needs JDK 17 to run Gradle.
  4. `flutter pub get`.
  5. `dart run build_runner build --delete-conflicting-outputs`.
  6. `flutter gen-l10n`.
  7. Fail if `git status --porcelain` is non-empty, so generated output that is changed or was
     never committed fails the build (FR-041). `git diff --exit-code` alone misses new files.
  8. `dart format --output=none --set-exit-if-changed lib test tool`.
  9. `flutter analyze --fatal-infos --fatal-warnings`.
  10. `flutter test --coverage`.
  11. `dart run tool/check_coverage.dart`, two separate ≥80 % gates, one per constitution target
      (both must pass):
      - domain and data code: `lib/features/**/{domain,data}/**`, plus core's non-UI logic in
        `lib/core/{network,error,storage,config,l10n,connectivity,logging}/**`, excluding cubits,
        blocs and their states
      - blocs: every `*_cubit.dart` / `*_bloc.dart`

      Theme tokens, widgets and generated files are excluded. It's a plain Dart script with no
      new package.
  12. `flutter build apk --debug --flavor dev -t lib/main_dev.dart` using `env/example.json`.
- Job **ios-build** (`macos-latest`, clarification answer):
  `flutter build ios --simulator --debug --flavor dev -t lib/main_dev.dart`
  `--dart-define-from-file=env/example.json`. No signing.
- Every action is pinned to a commit SHA with a `# vX.Y.Z` comment. `subosito/flutter-action`
  still calls `actions/cache` by tag inside itself, so pinning holds at the workflow level only.

---

## R14. Testing approach

- **HTTP**: a `FakeHttpClientAdapter` (test helper implementing dio's `HttpClientAdapter`) returns
  scripted responses and captures request headers.
  - Upload progress: the adapter consumes the request stream in chunks, so `onSendProgress`
    fires several times.
  - Cancel: the adapter waits on `cancelFuture`.
- **Captured samples**: all 13 samples from both capture files are copied to
  `test/fixtures/api/core/`, named by case (`envelope_success_list.json`,
  `rejected_400_no_application.json`, `not_found_rejected_400.json`,
  `validation_problem_upload.json`, `validation_problem_malformed_body.json`,
  `unauthorized_401_empty.json`, `not_found_404_empty.json`, …). Each one has a parsing or
  classification test.
- **Storage**:
  - `FlutterSecureStorage` is mocked with mocktail.
  - `SharedPreferences.setMockInitialValues` is used for the preferences service.
- **Blocs**: `bloc_test` for `LocaleCubit` (device `ar` → `ar`; device `fr` → `en`; a saved choice
  wins; invalid saved value → device rule) and `ConnectivityCubit` (debounce, distinct, initial
  state).
- **Widgets**:
  - The app boots in `en` (LTR) and `ar` (RTL).
  - Unknown route → `NotFoundPage`.
  - `OfflineBanner` visibility.
  - Language switch visible for dev only.
  - Every placeholder page renders without overflow at 360×780, 402×874 and 430×932, at text
    scale 1.0 and 1.3.
