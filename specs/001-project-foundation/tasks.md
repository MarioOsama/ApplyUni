---

description: "Task list for 001 Project Foundation"
---

# Tasks: Project Foundation

**Input**: Design documents from `specs/001-project-foundation/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/ (api-layer.md,
env-config.md, app-shell.md), quickstart.md

**Tests**: Required. FR-042 and CLAUDE.md §10 both ask for them. In each story, write the test
tasks first and confirm they fail before implementing.

**Organization**: Tasks are grouped by user story, so each story can be implemented and verified
as its own increment.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, no dependency on an unfinished task)
- **[Story]**: the user story the task belongs to (US1–US6)
- **BLOCKED**: waits on something only Maro can provide. Skip it, leave it unchecked and carry on.
  It is listed as an open item in the PR. Never fake it.

## Standing rules (apply to every task)

- **Toolchain**: Flutter 3.35.5 / Dart 3.9.2. This machine uses the global `flutter`, not `fvm`,
  per Maro on 2026-10-22, which CLAUDE.md v1.5 allows because the version is exactly the
  `.fvmrc` version. Check with `flutter --version` before starting. `.fvmrc` is still committed
  for CI.
- **Dependencies**: add no package beyond the 15 runtime and 5 dev packages in plan.md. If a task
  seems to need another one, stop and ask Maro. In particular, use no `rxdart`,
  `stream_transform`, `fake_async`, `flutter_launcher_icons` or `flutter_native_splash`, and no
  `json_serializable` or `json_annotation` (deferred to spec 003).
- **Repositories** never throw: every repository method returns `Future<Either<Failure, T>>` and
  maps exceptions with `mapExceptionToFailure` (constitution Principle VI).
- **Docs**: `very_good_analysis` enables `public_member_api_docs`, so every public class, member
  and top-level function needs a `///` doc comment. Comments explain *why*.
- **TimeoutException clash**: `dart:async` also defines `TimeoutException`. Any file that imports
  both `dart:async` and `lib/core/error/exceptions.dart` uses
  `import 'dart:async' hide TimeoutException;`.
- **Code style**:
  - No `print` or `debugPrint`.
  - No `!` without a comment saying why it's safe.
  - No hardcoded user-facing strings, colours, font sizes or magic numbers in widgets.
  - Directional layout only: `EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end`.
- **Generated code**: after changing a `freezed` source, run
  `dart run build_runner build --delete-conflicting-outputs`. After changing an ARB file, run
  `flutter gen-l10n`. Commit the generated output.
- **Shared files**: these files are edited by several stories, so tasks that touch them are never
  `[P]` with each other:
  - `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, plus the generated `lib/l10n/app_localizations*.dart`
  - `lib/app/di/injection.dart`
  - `lib/app/router/app_router.dart`
  - `lib/features/home/presentation/pages/home_page.dart`
  - `lib/app/bootstrap.dart`
  - `lib/core/network/dio_api_client.dart`
- **Commits**: small Conventional Commits (`chore(setup): …`, `feat(core): …`, `test(network): …`)
  on branch `001-project-foundation`. Each commit must build and pass its tests.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: turn the default `flutter create` project into the pinned, lint-clean skeleton.

- [X] T001 Delete the unsupported platforms and the template entry point and test: `web/`, `windows/`, `linux/`, `macos/`, `lib/main.dart` and `test/widget_test.dart`.
- [X] T002 [P] Create `.fvmrc` containing `{"flutter": "3.35.5"}`.
- [X] T003 Rewrite `pubspec.yaml`:
  - Set `description: "ApplyUni: discover universities, apply and track applications."`.
  - Keep `environment: sdk: ^3.9.2`.
  - Remove `cupertino_icons` and `flutter_lints` (approved 2026-10-22).
  - Add the runtime dependencies: `flutter_localizations` (sdk), `flutter_bloc: ^9.1.1`, `equatable: ^3.0.0`, `get_it: ^9.3.0`, `dio: ^5.11.1`, `go_router: ^17.2.3`, `fpdart: ^1.2.0`, `freezed_annotation: ^3.1.0`, `flutter_secure_storage: ^10.3.4`, `shared_preferences: ^2.5.5`, `intl: ^0.20.2`, `flutter_screenutil: ^5.9.3`, `connectivity_plus: ^7.3.2`, `sentry_flutter: ^9.30.1`, `logger: ^2.8.0`.
  - Add the dev dependencies: `freezed: ^3.2.3`, `build_runner: ^2.7.1`, `bloc_test: ^10.0.0`, `mocktail: ^1.0.5`, `very_good_analysis: ^10.0.0`.
  - Under `flutter:`, set `generate: true` and `uses-material-design: true`.
  - Run `flutter pub get` and commit the updated `pubspec.lock`.
- [X] T004 [P] Replace `analysis_options.yaml`:
  - `include: package:very_good_analysis/analysis_options.yaml`.
  - `analyzer.exclude`: `**/*.g.dart`, `**/*.freezed.dart`, `lib/l10n/app_localizations*.dart`.
  - Disable no rules.
- [X] T005 [P] Create `lib/l10n/app_en.arb` (`@@locale: en`) and `lib/l10n/app_ar.arb` (`@@locale: ar`) with the key `appTitle` = "ApplyUni" in both, Latin script (clarification Q2). Give every key an `@key` description in the template. They exist from Phase 1 so `generate: true` (T003) and `l10n.yaml` (T006) never point at a missing template during T008. No `build.yaml` is needed: freezed works with its defaults, and the `json_serializable` options arrive with spec 003.
- [X] T006 [P] Create `l10n.yaml`: `arb-dir: lib/l10n`, `template-arb-file: app_en.arb`, `output-localization-file: app_localizations.dart`, `output-class: AppLocalizations`, `nullable-getter: false`, `format: true`. There's no `synthetic-package` key, because Flutter 3.35 removed it (research R7).
- [X] T007 [P] Add `env/*.json`, `!env/example.json` and `coverage/` to `.gitignore`. Create `env/example.json` with exactly `{"FLAVOR": "dev", "API_BASE_URL": "https://system.abeereducation.com", "SENTRY_DSN": "", "ENABLE_LOGGING": true}` (contracts/env-config.md). Create local, uncommitted `env/dev.json` and `env/prod.json` from it, with `FLAVOR` set to `dev` and `prod` respectively.
- [X] T008 Run `flutter pub get` and `flutter analyze` and confirm they finish without errors. The only acceptable output is "no issues", since `lib/` is still empty.

**Checkpoint**: the dependencies resolve and the lint config is active.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: the core building blocks that every story needs: config, errors, use-case base,
logging, storage, connectivity service, l10n scaffolding, theme tokens, DI and test helpers.

**⚠️ CRITICAL**: no user-story work starts until this phase is complete.

### Config

- [X] T009 [P] Create `lib/core/config/flavor.dart`: `enum Flavor { dev, prod }` with `static Flavor? tryParse(String value)`.
- [X] T010 [P] Write `test/core/config/env_test.dart` against `Env.fromMap`. Cover:
  - valid dev and prod maps
  - missing `FLAVOR`
  - `FLAVOR` that doesn't match the expected flavor (`main_dev` expects `dev`)
  - missing `API_BASE_URL`
  - an `http://` URL
  - a relative URL
  - a trailing slash
  - empty `SENTRY_DSN` in prod → `crashReportingEnabled == false`
  - non-empty DSN in prod → `true`
  - non-empty DSN in dev → `false`
  - `ENABLE_LOGGING` missing → `false`

  Each error case expects a `StateError` whose message names the key and contains "run with `--dart-define-from-file=env/<flavor>.json`; see README".
- [X] T011 Create `lib/core/config/env.dart` with an immutable `Env` (Equatable):
  - Fields: `flavor` (`Flavor`); `apiBaseUrl` (`Uri`, "Absolute and `https`, no trailing slash"); `sentryDsn` (`String?`, "Optional. Ignored in dev"); `enableLogging` (`bool`, default `false`, "Effective only in debug builds").
  - Getters: `isProd`, and `crashReportingEnabled` ("true only when `isProd` and `sentryDsn` is non-empty").
  - `factory Env.fromMap(Map<String, Object?> values, {required Flavor expected})` does all the validation.
  - `factory Env.fromEnvironment({required Flavor expected})` is a thin shell. It builds the map from `const String.fromEnvironment('FLAVOR')`, `'API_BASE_URL'`, `'SENTRY_DSN'` and `const bool.fromEnvironment('ENABLE_LOGGING')`. These only work in a const context, which is why the logic lives in `fromMap`.
  - Make T010 pass.

### Errors and use-case base

- [X] T012 [P] Create `lib/core/error/exceptions.dart`: `sealed class AppException implements Exception` with the subclasses `NetworkException`, `TimeoutException`, `UnauthorizedException`, `ServerException(int statusCode, String? message)`, `ValidationException(Map<String, List<String>> fieldErrors, String? traceId)`, `CacheException`, `ParseException`, `UnknownException` and `RequestCancelledException`. Each takes an optional `Object? cause`. `toString()` never includes `message` or field-error values (they may hold server text).
- [X] T013 [P] Create `lib/core/error/failures.dart` as a freezed sealed `Failure`, with the variants exactly as in data-model.md:
  - `NetworkFailure()`, `TimeoutFailure()`, `UnauthorizedFailure()`
  - `ServerFailure({required int statusCode, String? message})`
  - `ValidationFailure({required Map<String, List<String>> fieldErrors, String? traceId})`
  - `CacheFailure()`, `UnknownFailure()`

  Add to `ValidationFailure`:
  - `List<String> messagesFor(String field)`: a case-insensitive key lookup (`sheetId` matches `SheetId`).
  - `bool hasFieldErrorsOnly(Set<String> knownFields)`: false when any key (e.g. `""`, `model`, `id`) is not a known field.

  Run build_runner and commit `failures.freezed.dart`.
- [X] T014 [P] Write `test/core/error/failures_test.dart`. Cover `messagesFor` case-insensitivity and an unknown key → empty list, and `hasFieldErrorsOnly` with the keys `{"File","Name","SheetId"}` vs `{"", "model"}` vs `{"id"}`.
- [X] T015 [P] Write `test/core/error/exception_to_failure_test.dart`. Each `AppException` maps 1:1 to the Failure of the same name, keeping `statusCode`, `message`, `fieldErrors` and `traceId`. `ParseException` and `UnknownException` map to `UnknownFailure`. `RequestCancelledException` throws an `ArgumentError`, because it must never become a Failure (research R4).
- [X] T016 Create `lib/core/error/exception_to_failure.dart`: `Failure mapExceptionToFailure(AppException e)`, the single mapping used by every repository. Make T015 pass.
- [X] T017 [P] Create `lib/core/usecase/usecase.dart`:
  - `abstract interface class UseCase<T, P> { Future<Either<Failure, T>> call(P params); }`
  - `abstract interface class StreamUseCase<T, P> { Stream<T> call(P params); }`
  - `class NoParams extends Equatable`
- [X] T018 [P] Create `lib/core/error/error_reporter.dart`:
  - `enum ReportLevel { warning, error }`.
  - `abstract interface class ErrorReporter { Future<void> report(Object error, StackTrace? stackTrace, {ReportLevel level = ReportLevel.error, Map<String, Object?>? hint}); }`.
  - `class NoopErrorReporter implements ErrorReporter`. The Sentry implementation is added in US3.

### Logging

- [X] T019 [P] Write `test/core/logging/redactor_test.dart`:
  - Key-based redaction is case-insensitive, on nested maps, lists, headers and query parameters, for `authorization`, `token`, `password*`, `otp`, `code`, `email`, `phone*`, `mobile`, `devicetoken`, `fcmtoken`, `name`, `filename` and `file`. Each value becomes `[REDACTED]`.
  - Free-text patterns: a JWT (`eyJ…`), an email address and a run of 8+ digits are replaced.
  - A `FormData` value becomes `<multipart: N fields, M files>`.
  - Non-sensitive keys (e.g. `status`, `traceId`) are kept.
- [X] T020 Create `lib/core/logging/redactor.dart`:
  - `class Redactor` with `Object? redact(Object? value)`, `String redactText(String text)` and `Uri redactUri(Uri uri)` (redacts every query value).
  - The rules are as in research R9.
  - It's the single redaction source for logging and Sentry.
  - Make T019 pass.
- [X] T021 [P] Write `test/core/logging/app_logger_test.dart`, with an injected `LogOutput` that captures lines:
  - In release mode (`isRelease: true`), `debug` and `info` are dropped and `warning` and `error` are emitted.
  - In debug mode all levels are emitted.
  - Messages pass through `Redactor.redactText`, so an email in a message never reaches the output.
- [X] T022 Create `lib/core/logging/app_logger.dart`, wrapping `logger`'s `Logger`:
  - Constructor: `AppLogger({required Redactor redactor, bool isRelease = kReleaseMode, LogOutput? output})`.
  - Level is `Level.trace` in debug and `Level.warning` in release.
  - Methods: `debug`, `info`, `warning`, `error(message, {error, stackTrace})`.
  - Every message and error string is redacted.
  - Make T021 pass.

### Storage

- [X] T023 [P] Write `test/core/storage/secure_storage_service_impl_test.dart` with a mocktail `FlutterSecureStorage`:
  - read, write and delete for the keys `auth_token` and `user_id`
  - `clear()` deletes both
  - a `PlatformException` on read returns `null` (the session is treated as absent, and the app keeps launching)
  - a `PlatformException` on write or delete throws `CacheException`
- [X] T024 Create `lib/core/storage/secure_storage_service.dart` (abstract) and `lib/core/storage/secure_storage_service_impl.dart`:
  - Methods: `readToken`, `writeToken`, `readUserId`, `writeUserId`, `clear`.
  - Key constants are exactly `auth_token` and `user_id`.
  - Construct `FlutterSecureStorage` with `AndroidOptions(resetOnError: true, migrateOnAlgorithmChange: true)`. Don't use the deprecated `encryptedSharedPreferences` (research R2).
  - Use `IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device, synchronizable: false)`.
  - Make T023 pass.
- [X] T025 [P] Write `test/core/storage/preferences_service_impl_test.dart` using `SharedPreferences.setMockInitialValues`:
  - `readLanguageCode` / `writeLanguageCode` for key `app_language`
  - `isFirstLaunchDone` / `markFirstLaunchDone` for key `first_launch_done` (`bool`, default `false`)
  - a stored value of the wrong type returns `null` or `false`
- [X] T026 Create `lib/core/storage/preferences_service.dart` (abstract) and `lib/core/storage/preferences_service_impl.dart`, wrapping a `SharedPreferences` instance passed into the constructor. Key constants are exactly `app_language` (`'en'` | `'ar'`) and `first_launch_done`. Write errors throw `CacheException`. Make T025 pass.

### Connectivity service (used by the API layer in US2 and the cubit in US4)

- [X] T027 [P] Write `test/core/connectivity/connectivity_service_impl_test.dart` with a mocktail `Connectivity`:
  - `[none]` → offline
  - `[]` → offline
  - `[wifi]` → online
  - `[mobile, none]` → online
  - `currentStatus()` reads `checkConnectivity()`
  - `onStatusChanged` maps `onConnectivityChanged`
- [X] T028 Create `lib/core/connectivity/connectivity_status.dart` (`enum ConnectivityStatus { online, offline }`) and `lib/core/connectivity/connectivity_service.dart` (abstract: `Future<ConnectivityStatus> currentStatus()`, `Stream<ConnectivityStatus> get onStatusChanged`) plus `lib/core/connectivity/connectivity_service_impl.dart` over `connectivity_plus` 7.x. Offline means the list is empty or contains only `none`. Make T027 pass.

### Localization scaffolding

- [X] T029 Run `flutter gen-l10n` on the ARB files from T005 and commit `lib/l10n/app_localizations.dart`, `app_localizations_en.dart` and `app_localizations_ar.dart`.
- [X] T030 Create `lib/core/extensions/context_l10n.dart`: `extension ContextL10n on BuildContext { AppLocalizations get l10n => AppLocalizations.of(this); }`.

### Theme tokens (needed by app.dart in US1; verified in US5)

- [X] T031 [P] Create `lib/core/theme/app_colors.dart` from ApplyUni Brand Book v2.0 §12:
  - `primary` `#DF416A`
  - `primaryAccessible` `#B82F53` (small text and controls on light backgrounds)
  - `navy` `#182841`
  - `ink` `#110C2D`
  - `body` `#737477` (only on pure white)
  - `surface` `#F9F8FF`
  - `tint` `#FFF5F8`
  - `white` `#FFFFFF`

  Leave out the plumage colours and Rose `#FF6B96`, which is for gradients only.
- [X] T032 [P] Create `lib/core/theme/app_typography.dart`: placeholder text styles using the default font (Cairo is bundled in spec 002), with sizes in `.sp`.
- [X] T033 [P] Create `lib/core/theme/app_spacing.dart`: placeholder `xs/sm/md/lg/xl` getters returning `.w`-scaled values.
- [X] T034 [P] Create `lib/core/theme/app_radii.dart`: placeholder `sm/md/lg` getters returning `.r`-scaled `Radius` and `BorderRadius` values.
- [X] T035 [P] Create `lib/core/theme/app_shadows.dart`: a placeholder `card` `List<BoxShadow>` built from `AppColors`.
- [X] T036 Create `lib/core/theme/app_theme.dart`: `AppTheme.light()` builds `ThemeData(useMaterial3: true, brightness: Brightness.light, colorScheme: …, textTheme: …)` from the tokens only (depends on T031–T035).
- [X] T037 Create `lib/core/widgets/app_scaffold.dart` (after T033): a shared `Scaffold` wrapper with an optional `top` slot (for `OfflineBanner` in US4), body padding through `EdgeInsetsDirectional` and `AppSpacing`, and `SafeArea`.

### DI and test helpers

- [X] T038 Create `lib/app/di/injection.dart`:
  - `final GetIt sl = GetIt.instance;`
  - `Future<void> configureDependencies(Env env)` loads `SharedPreferences.getInstance()` and calls `registerCoreDependencies(sl, env, prefs)`.
  - `registerCoreDependencies` registers, all with `registerLazySingleton` (CLAUDE.md §4 DI):
    - `Env` (instance)
    - `Redactor`, `AppLogger`
    - `SecureStorageService`, `PreferencesService`
    - `ConnectivityService`
    - `ErrorReporter` (`NoopErrorReporter` for now)
- [X] T039 Create `test/helpers/mocks.dart` (after T018, T022, T024, T026, T028) with mocktail mocks for `SecureStorageService`, `PreferencesService`, `ConnectivityService`, `ErrorReporter`, `FlutterSecureStorage`, `Connectivity` and `AppLogger`.
- [X] T040 Create `test/helpers/pump_app.dart` (after T029, T036) with `extension PumpApp on WidgetTester { Future<void> pumpApp(Widget child, {Locale locale = const Locale('en'), Size size = const Size(402, 874), double textScale = 1.0}); }`. It wraps the child in `ScreenUtilInit(designSize: Size(402, 874), minTextAdapt: true, splitScreenMode: true)`, `MaterialApp` with `AppTheme.light()`, `themeMode: ThemeMode.light`, `AppLocalizations` delegates and supported locales, and a `MediaQuery` text scaler. It sets the physical size and resets it in `addTearDown`.
- [X] T041 Run `flutter analyze --fatal-infos` and `flutter test` and confirm both pass. Commit Phase 2.

**Checkpoint**: the foundation is ready. US1 and US2 can now proceed in parallel.

---

## Phase 3: User Story 1 - Launch a correctly configured, localized app (Priority: P1) 🎯 MVP

**Goal**: dev and prod builds install side by side, launch through the bootstrap to a placeholder
home screen, and open in English, or in Arabic (RTL) on an Arabic device. A language chosen on the
dev-only switch persists across restarts.

**Independent Test**: build both Android flavors and install them on one device. Launch under
English, French and Arabic device languages. Check the app name, the language and the direction,
then switch the language on the dev build and restart. Automated: `test/core/l10n/`,
`test/app/app_boot_test.dart`, `test/features/home/`.

**Checkpoint criteria exclude** T075 (iOS verification), T076–T079 (splash and icons) and the
README (US6), which are BLOCKED or belong to other stories.

### Tests for User Story 1 ⚠️ write first, confirm they fail

- [X] T042 [P] [US1] Write `test/core/l10n/language_repository_impl_test.dart` with a mocked `PreferencesService`. The repository never throws:
  - saved `'ar'` → `Right(AppLanguage.ar)`
  - saved `'en'` → `Right(AppLanguage.en)`
  - saved `'fr'` or garbage → `Right(null)` ("A saved value that is missing or invalid is ignored")
  - `save(AppLanguage.ar)` writes `'ar'` under `app_language` and returns `Right(unit)`
  - a `CacheException` from `PreferencesService` on read or write → `Left(CacheFailure())`, with no exception escaping
- [X] T043 [P] [US1] Write `test/core/l10n/resolve_initial_language_usecase_test.dart`:
  - valid saved `en` with device `ar` → `en` (the saved choice wins)
  - nothing saved, device `[ar_EG]` → `ar`
  - nothing saved, device `[ar_SA, en]` → `ar`
  - nothing saved, device `[fr]` → `en`
  - nothing saved, device `[en, ar]` → `en` (only the first preferred locale counts)
  - nothing saved, empty device list → `en`
  - an invalid saved value falls back to the device rule
  - `readSaved()` returning `Left(CacheFailure())` falls back to the device rule (the language still resolves)
- [X] T044 [P] [US1] Write `test/core/l10n/set_language_usecase_test.dart` with a mocked `LanguageRepository`: the use case passes the explicit choice to `save` and returns its result unchanged, so `Right(unit)` stays `Right(unit)` and `Left(CacheFailure())` stays `Left(CacheFailure())`.
- [X] T045 [P] [US1] Write `test/core/l10n/locale_cubit_test.dart` with `bloc_test` and mocked use cases:
  - `init` with device `ar` → `LocaleState(language: ar)`
  - `init` with device `fr` → `en`
  - a saved choice wins
  - `setLanguage(ar)` emits `ar` and calls `SetLanguageUseCase`
  - on a `CacheFailure` from `setLanguage`, the state still switches (in-memory) and the failure is logged
- [X] T046 [P] [US1] Write `test/app/app_boot_test.dart`:
  - Pump `App` with a fake `LocaleCubit` in `en` → `Directionality.of(homeContext) == TextDirection.ltr` and the localized home title is shown.
  - In `ar` → `TextDirection.rtl` and the Arabic text is shown.
  - After building in `ar`, `Intl.defaultLocale == 'ar'`; after building in `en`, it's `'en'` (FR-024).
- [X] T047 [P] [US1] Write `test/features/home/presentation/pages/home_page_test.dart`:
  - The dev flavor shows `DevLanguageSwitch`, and tapping "العربية" calls `LocaleCubit.setLanguage(AppLanguage.ar)`.
  - The prod flavor shows no switch.
  - The title and the "foundation ready" text come from l10n in both locales.

### Implementation for User Story 1

- [X] T048 [P] [US1] Create `lib/core/l10n/app_language.dart`: `enum AppLanguage { en, ar }` with `Locale get locale`, `TextDirection get direction` and `static AppLanguage? tryParse(String? code)`. `en` is the default.
- [X] T049 [US1] Create `lib/core/l10n/language_repository.dart` (abstract: `Future<Either<Failure, AppLanguage?>> readSaved()`, `Future<Either<Failure, Unit>> save(AppLanguage language)`) and `lib/core/l10n/language_repository_impl.dart` over `PreferencesService`. The implementation catches `AppException` and maps it with `mapExceptionToFailure`, so it never throws (Principle VI). Make T042 pass.
- [X] T050 [P] [US1] Create `lib/core/l10n/resolve_initial_language_usecase.dart`, implementing the data-model.md rule: "1. A valid saved value wins. 2. Otherwise, if the device's first preferred locale has `languageCode == 'ar'`, use `ar`. 3. Otherwise use `en`." Params: `List<Locale> deviceLocales`. It returns `Future<AppLanguage>` and never fails: a `Left` from `readSaved()` is treated as "nothing saved". Make T043 pass.
- [X] T051 [P] [US1] Create `lib/core/l10n/set_language_usecase.dart`, a `UseCase<Unit, AppLanguage>` that returns `LanguageRepository.save(language)` as-is (`Future<Either<Failure, Unit>>`). It persists only explicit choices, never the auto-detected language (research R7). Make T044 pass.
- [X] T052 [US1] Create `lib/core/l10n/locale_state.dart` (freezed, `AppLanguage language`) and `lib/core/l10n/locale_cubit.dart`:
  - It depends only on `ResolveInitialLanguageUseCase` and `SetLanguageUseCase`, plus `AppLogger`.
  - Methods: `Future<void> init(List<Locale> deviceLocales)` and `Future<void> setLanguage(AppLanguage)`.
  - Run build_runner. Make T045 pass.
- [X] T053 [US1] Add to `lib/app/di/injection.dart` a `registerLocaleDependencies(GetIt sl)` function: lazy singletons for `LanguageRepository` and both use cases, and a factory for `LocaleCubit`. Call it from `configureDependencies`.
- [X] T054 [US1] Add the home strings to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`: `homeTitle`, `homeFoundationReady`, `languageSwitchLabel`, `languageEnglish` ("English" / "English") and `languageArabic` ("العربية" in both files). Give each an `@` description. Run `flutter gen-l10n` and commit the output.
- [X] T055 [US1] Create `lib/app/router/app_routes.dart` (`AppRoutes.home = 'home'`, `AppRoutes.homePath = '/'`) and `lib/app/router/app_router.dart`:
  - `AppRouter.create({required Flavor flavor})` returns a `GoRouter` with `initialLocation: AppRoutes.homePath` and one `GoRoute` for home, whose builder returns `HomePage(flavor: flavor)` (contracts/app-shell.md).
  - Guards, `refreshListenable` and the not-found screen are added in US4.
- [X] T056 [P] [US1] Create `lib/features/home/presentation/widgets/dev_language_switch.dart`:
  - A `SegmentedButton<AppLanguage>` (or two buttons) with localized labels.
  - Min 48×48 targets and a `Semantics` label from `languageSwitchLabel`.
  - It reads and writes `LocaleCubit` through `context.read`/`watch`.
- [X] T057 [US1] Create `lib/features/home/presentation/pages/home_page.dart`:
  - `AppScaffold` with `homeTitle` and `homeFoundationReady` from `context.l10n`.
  - `DevLanguageSwitch` is shown only when the injected `Flavor` is `dev`. `HomePage` takes `Flavor flavor` as a constructor argument from the route builder, so widgets never call `getIt`.
  - Tokens only. Make T047 pass.
- [X] T058 [US1] Create `lib/app/app.dart`:
  - `App({required Env env, required GoRouter router, required LocaleCubit localeCubit})`.
  - `MultiBlocProvider(providers: [BlocProvider.value(value: localeCubit)])` sits above the router. It is the place where spec 003 adds `AuthBloc`.
  - Below it: `ScreenUtilInit(designSize: Size(402, 874), minTextAdapt: true, splitScreenMode: true)` → `BlocBuilder<LocaleCubit, LocaleState>` → `MaterialApp.router`.
  - `MaterialApp.router` gets `onGenerateTitle` from l10n, `theme: AppTheme.light()`, `themeMode: ThemeMode.light`, no `darkTheme`, `locale: state.language.locale`, `supportedLocales: AppLocalizations.supportedLocales`, `localizationsDelegates: AppLocalizations.localizationsDelegates` and `routerConfig: router`.
  - Set `Intl.defaultLocale = state.language.locale.languageCode` on each build, so dates and numbers follow the active language (FR-024).
  - Make T046 pass.
- [X] T059 [US1] Create `lib/app/bootstrap.dart` with `Future<void> bootstrap(Env Function() loadEnv)`. Steps, in FR-006 order:
  1. `WidgetsFlutterBinding.ensureInitialized()`.
  2. `final env = loadEnv()`. Validation errors propagate before `runApp`.
  3. Create `AppLogger`.
  4. Crash reporting. Sentry is added in US3; for now, leave a clearly marked `// Crash reporting (US3)` step.
  5. `await configureDependencies(env)`.
  6. `installErrorHooks(logger, reporter)` sets `FlutterError.onError` and `PlatformDispatcher.instance.onError` (which returns `true`) to log and report.
  7. Create `LocaleCubit` from `sl` and `await cubit.init(PlatformDispatcher.instance.locales)`.
  8. Build the router with `AppRouter.create(flavor: env.flavor)`. This is the single launch-decision step that spec 003 extends (FR-007).
  9. `runApp(App(...))`.
  10. After the first frame, `PreferencesService.markFirstLaunchDone()` (key `first_launch_done`).
- [X] T060 [P] [US1] Create `lib/main_dev.dart` (`bootstrap(() => Env.fromEnvironment(expected: Flavor.dev))`) and `lib/main_prod.dart` (`expected: Flavor.prod`).
- [X] T061 [US1] Edit `android/app/build.gradle.kts`:
  - `namespace = "com.abeereducation.applyuni"`, `applicationId = "com.abeereducation.applyuni"`, `minSdk = 24`.
  - `flavorDimensions += "env"`.
  - `productFlavors { create("dev") { dimension = "env"; applicationIdSuffix = ".dev"; resValue("string", "app_name", "ApplyUni Dev") }; create("prod") { dimension = "env"; resValue("string", "app_name", "ApplyUni") } }`.
  - Keep the template's debug signing for release for now. Signing is spec 011.
- [X] T062 [US1] Move `android/app/src/main/kotlin/com/example/apply_uni_app/MainActivity.kt` to `android/app/src/main/kotlin/com/abeereducation/applyuni/MainActivity.kt`, set `package com.abeereducation.applyuni`, and delete the old directories.
- [X] T063 [US1] Edit `android/app/src/main/AndroidManifest.xml`:
  - `android:label="@string/app_name"`.
  - Add `<uses-permission android:name="android.permission.INTERNET"/>` explicitly, since the template only declares it in the debug and profile manifests.
  - Add no other permissions. `ACCESS_NETWORK_STATE` comes from connectivity_plus's manifest.
- [X] T064 [US1] Build and verify Android. Run `flutter build apk --debug --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` and the same for prod with `env/prod.json`. Install both on one Android 7.0+ emulator or device. Confirm "ApplyUni Dev" and "ApplyUni" sit side by side, each opens home, the dev build shows the switch, and the prod build doesn't (quickstart steps 1–3).
- [X] T065 [P] [US1] Create the iOS flavor xcconfigs `ios/Flutter/Debug-dev.xcconfig`, `Release-dev.xcconfig`, `Profile-dev.xcconfig`, `Debug-prod.xcconfig`, `Release-prod.xcconfig` and `Profile-prod.xcconfig`. Each one:
  - includes `Generated.xcconfig` and the matching `Pods/Target Support Files/Pods-Runner/Pods-Runner.<config>.xcconfig` (with `#include?`)
  - sets `PRODUCT_BUNDLE_IDENTIFIER` (`com.abeereducation.applyuni` or `.dev`), `APP_DISPLAY_NAME` (`ApplyUni` or `ApplyUni Dev`) and `FLAVOR`
- [X] T066 [US1] Edit `ios/Runner.xcodeproj/project.pbxproj`:
  - Add six `XCBuildConfiguration` entries (Debug-dev, Release-dev, Profile-dev, Debug-prod, Release-prod, Profile-prod) for both the project and the Runner target. Each is based on the matching xcconfig from T065.
  - Set `IPHONEOS_DEPLOYMENT_TARGET = 15.0` in every configuration.
  - Remove the hardcoded `PRODUCT_BUNDLE_IDENTIFIER = com.example.applyUniApp`.
  - Keep the original Debug, Release and Profile configurations so `flutter` tooling still resolves.
- [X] T067 [US1] Create shared schemes `ios/Runner.xcodeproj/xcshareddata/xcschemes/dev.xcscheme` and `prod.xcscheme`, copied from `Runner.xcscheme`. Launch and Test use `Debug-<flavor>`, Profile uses `Profile-<flavor>`, and Archive uses `Release-<flavor>`.
- [X] T068 [US1] Edit `ios/Runner/Info.plist`: `CFBundleDisplayName` = `$(APP_DISPLAY_NAME)`, and keep `CFBundleName` as is. Add no permission strings, since none are needed in 001.
- [X] T069 [US1] Create `ios/Podfile` by hand:
  - `platform :ios, '15.0'`
  - `project 'Runner', { 'Debug-dev' => :debug, 'Profile-dev' => :release, 'Release-dev' => :release, 'Debug-prod' => :debug, 'Profile-prod' => :release, 'Release-prod' => :release, 'Debug' => :debug, 'Profile' => :release, 'Release' => :release }`
  - the standard `flutter_root` / `flutter_install_all_ios_pods` block
  - a `post_install` hook forcing `IPHONEOS_DEPLOYMENT_TARGET = '15.0'` on every pod target
- [X] T070 [US1] Update `ios/Flutter/AppFrameworkInfo.plist` `MinimumOSVersion` to `15.0`, if the file sets it.
- [X] T071 [US1] Run `test/core/l10n/`, `test/app/app_boot_test.dart` and `test/features/home/` and confirm they pass. Then run `flutter analyze --fatal-infos`.
- [X] T072 [US1] Manual Android check of persistence (quickstart step 3). On the dev build in English, switch to Arabic, kill and relaunch. It should open in Arabic RTL. Then set the device to French and Arabic in turn and clear the app data each time to check first-launch behaviour. Record the result in the PR notes for `specs/001-project-foundation/quickstart.md` step 3.
- [X] T073 [US1] Manual missing-config check (FR-004, quickstart step 4). Run `flutter run --flavor dev -t lib/main_dev.dart` without `--dart-define-from-file`. Confirm the app stops before the UI with a `StateError` naming `FLAVOR`/`API_BASE_URL` and pointing to the README.
- [X] T074 [US1] Update `specs/001-project-foundation/quickstart.md` so the step 1–3 commands show both forms: `fvm flutter …`, and plain `flutter …` for machines whose global Flutter is 3.35.5.
- [ ] T075 [US1] **BLOCKED (Maro, on a Mac)**: run `pod install`, then `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` and the same for prod on an iOS 15+ simulator. Confirm both install side by side as "ApplyUni Dev" and "ApplyUni". Fix `ios/Runner.xcodeproj/project.pbxproj` and the schemes if anything breaks.

### Splash screen and icons (BLOCKED on the logo master files)

The files needed are `applyuni_logo_reverse.png` and `applyuni_feather_mark.png` at ≥1024 px, or
the SVG/AI master. Per the brand book, never extract them from the PDF or a screenshot. Size the
images with a local tool outside the project, and add no package.

- [X] T076 [US1] **BLOCKED (logo files)**: Android below 12. Set `android/app/src/main/res/drawable/launch_background.xml` and `drawable-v21/launch_background.xml` to a navy `#182841` layer with the reverse lockup centred (≥140 dp wide, with clear space). Add `res/values/colors.xml` with `splash_background` `#182841`, and add the lockup PNGs to `drawable-mdpi` … `drawable-xxxhdpi`.
- [X] T077 [US1] **BLOCKED (logo files)**: Android 12+. Create `android/app/src/main/res/values-v31/styles.xml` with `LaunchTheme` items `android:windowSplashScreenBackground` = `@color/splash_background` and `android:windowSplashScreenAnimatedIcon` = the feather drawable inside the 2/3 safe circle. Keep `NormalTheme` as generated.
- [X] T078 [US1] **BLOCKED (logo files)**: iOS. Edit `ios/Runner/Base.lproj/LaunchScreen.storyboard` to have a navy background and a centred `LaunchImage`. Add the reverse lockup @1x/@2x/@3x to `ios/Runner/Assets.xcassets/LaunchImage.imageset/`.
- [X] T079 [US1] **BLOCKED (logo files)**: app icons, the feather on navy, the same for both flavors.
  - Android: an adaptive icon at `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` (navy background layer, feather foreground within the 66 dp safe zone), plus legacy `mipmap-*/ic_launcher.png`.
  - iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/` (1024 px master, no transparency).

**Checkpoint**: US1 is verified on Android (T064, T071–T073). iOS and splash verification are
tracked as BLOCKED open items.

---

## Phase 4: User Story 2 - One consistent way to talk to the Abeer System API (Priority: P1)

**Goal**: one `ApiClient` that attaches the Bearer token except on the five public paths, unwraps
the `{success, message, data}` envelope in one place, maps every failure to a typed `Failure` with a
localized message, emits exactly one session-expired signal, and uploads with progress and cancel.

**Independent Test**: `flutter test test/core/network test/core/error`, run against the fake
adapter. This doesn't depend on US1's UI.

### Capture fixtures (first data-layer task, CLAUDE.md §5)

- [X] T080 [US2] Copy all 13 captured samples into `test/fixtures/api/core/`. Each file is `{"status": <int>, "headers": {<only headers in the sample>}, "body": <body or null>}`, and the body is copied byte-for-byte from the capture. There is no personal data in the samples (traceIds are already masked).

  From `api-samples-2026-10-22.json`:
  1. `envelope_success_list.json`: `/api/Universities`, 200
  2. `envelope_success_empty_list.json`: `/api/Notifications/GetNotifications`, 200, `data: []`
  3. `rejected_400_no_application.json`: `/api/Application/mine`, 400
  4. `validation_problem_missing_query.json`: `/api/Data/files` without `sheetId`, 400
  5. `validation_problem_upload.json`: empty multipart to `/api/Data/upload`, 400, keys `File/Name/SheetId`

  From `api-samples-2026-10-22b.json` (shape research only; these endpoints are never called):
  6. `unauthorized_401_no_token.json`: header `WWW-Authenticate: Bearer`
  7. `unauthorized_401_invalid_token.json`: header with `error="invalid_token"`
  8. `not_found_404_empty.json`
  9. `not_found_rejected_400_a.json`
  10. `not_found_rejected_400_b.json`
  11. `not_found_empty_success_200.json`
  12. `validation_problem_bad_path_param.json`: key `id`
  13. `validation_problem_malformed_body.json`: keys `""` and `model`

  Add `test/fixtures/api/core/README.md` listing each file's source capture and case.
- [X] T081 [P] [US2] Create `test/helpers/fixture.dart`: `Map<String, Object?> fixture(String path)` reads `test/fixtures/api/<path>` as JSON.
- [X] T082 [P] [US2] Create `test/helpers/fake_http_client_adapter.dart`, a `FakeHttpClientAdapter implements HttpClientAdapter`:
  - It holds a queue or route map of scripted responses: status, headers, a body string or bytes, an optional delay, and an optional `DioExceptionType` to throw (e.g. `connectionTimeout`, `receiveTimeout`, `connectionError`).
  - It records each `RequestOptions` (path and headers).
  - For upload bodies, it consumes `requestStream` in chunks so `onSendProgress` fires several times.
  - It honours `cancelFuture` by stopping consumption and throwing.
  - `ResponseBody.fromString` is used for JSON. A `null` body becomes an empty string.

### Tests for User Story 2 ⚠️ write first, confirm they fail

- [X] T083 [P] [US2] Write `test/core/network/api_response_parser_test.dart`, replaying all 13 fixtures from T080 against `ApiResponseParser` (research R3 table):
  - `envelope_success_list` and `envelope_success_empty_list` → the `data` passed to `parse`. The test never sees the wrapper.
  - `not_found_empty_success_200` → success with empty data.
  - `rejected_400_no_application`, `not_found_rejected_400_a` and `_b` → `ServerException(400, message)`.
  - All four `validation_problem_*` → `ValidationException` with the exact `errors` map and `traceId`.
  - Both `unauthorized_401_*` → `UnauthorizedException`.
  - `not_found_404_empty` → `ServerException(404, null)`.

  Also cover these synthetic cases:
  - 2xx with `success: false` → `ServerException(status, message)`, marked `// PROVISIONAL: not yet captured`.
  - 2xx without a `success` key and `unwrap: true` → `ParseException`.
  - 2xx without a wrapper and `unwrap: false` → the raw JSON is passed to `parse` (FR-015a).
  - A non-JSON body → `ParseException`.
  - `parse` throwing anything (e.g. a `TypeError` or `FormatException`) → `ParseException`. This also covers the DTO parsing errors that spec 003 brings with `json_serializable`.
  - 403 and 503 with empty or unknown bodies → `ServerException(status)`, marked PROVISIONAL.
  - 418 → `ServerException(418)`.
  - 302 → `UnknownException`.
  - 422 with an `errors` map → `ValidationException`.
- [X] T084 [P] [US2] Write `test/core/network/session_expired_notifier_test.dart`. It checks the latch transitions `active --401 (non-public)--> expired --reset()--> active`:
  - The first `notifyExpired()` emits once and sets `isExpired`.
  - A second and third call emit nothing.
  - After `reset()` the next call emits again.
  - The stream is broadcast, so two listeners both receive the event.
- [X] T085 [P] [US2] Write `test/core/network/auth_interceptor_test.dart` with a mocked `SecureStorageService` and the fake adapter:
  - A stored token on `/api/Application/mine` → `Authorization: Bearer <token>`.
  - Each of the five public paths (`/api/Auth/login`, `/api/Auth/create`, `/api/Auth/forgot-password`, `/api/Auth/verify-otp`, `/api/Auth/reset-password`, also in other casing such as `/api/auth/LOGIN`) → no `Authorization` header, even if the caller set one.
  - No stored token → no header and no crash.
  - A token read that throws → no header.
- [X] T086 [P] [US2] Write `test/core/network/dio_api_client_test.dart`, using a real `Dio` with the fake adapter, all interceptors, and a mocked `ConnectivityService`:
  1. Offline → `NetworkException` and the adapter receives 0 requests.
  2. `connectionTimeout` / `receiveTimeout` / `sendTimeout` → `TimeoutException`.
  3. 401 on `/api/Application/mine` → `UnauthorizedException` and exactly 1 session-expired emission.
  4. Three concurrent requests, all 401 (`Future.wait`) → exactly 1 emission.
  5. 401 on `/api/Auth/login` → `UnauthorizedException` and 0 emissions.
  6. 400 validation fixture → `ValidationException`.
  7. 400 rejected fixture → `ServerException(400, "No application yet.")`.
  8. 500 with an empty body → `ServerException(500)`.
  9. Unparseable 200 → `ParseException`.
  10. `connectionError` → `NetworkException`.
  11. Success fixture → the parsed `T`.
  12. No exception type other than `AppException` ever escapes (`throwsA(isA<AppException>())`).
  13. The base URL, the 15 s connect and 30 s receive and send timeouts are applied on the `BaseOptions`.
  14. No automatic retry: a 500 hits the adapter once.
- [X] T087 [P] [US2] Write `test/core/network/dio_api_client_upload_test.dart`:
  - Uploading a 1 MB `FormData` reports progress at least 5 times, monotonically, ending at `sent == total`.
  - The send timeout for uploads is 120 s.
  - `cancelToken.cancel()` mid-way throws `RequestCancelledException` within 1 s, with no `onProgress` call after the cancel (SC-006).
  - A connection drop mid-upload → `NetworkException` or `TimeoutException`, not a hang.
- [X] T088 [P] [US2] Write `test/core/network/upload_progress_test.dart`:
  - `UploadProgress(sent: 50, total: 100).fraction == 0.5`
  - `total: -1` → `fraction == null` ("-1 if unknown")
  - `total: 0` → `null`
  - `sent < 0` fails an assert ("≥ 0")
- [X] T089 [P] [US2] Write `test/core/error/failure_message_mapper_test.dart`. For each Failure, check the ARB key per contracts/api-layer.md in both `en` and `ar` (via `lookupAppLocalizations`):
  - `ServerFailure(statusCode: 4xx)` → `errorRequestRejected`
  - `ServerFailure(statusCode: 5xx)` → `errorServer`
  - Every other variant → its own key

  The text is never the raw `message`, and every Arabic string is non-empty and different from the English one.

### Implementation for User Story 2

- [X] T090 [P] [US2] Create `lib/core/network/api_endpoints.dart`:
  - `abstract final class ApiEndpoints` with the 19 constants and paths exactly as in contracts/api-layer.md.
  - `static const Set<String> publicEndpoints` holding the five auth paths, plus `static bool isPublic(String path)`. Matching is exact on the path (query stripped) and case-insensitive.
  - Declare no back-office or agent endpoint.
- [X] T091 [P] [US2] Create `lib/core/network/session_expired_notifier.dart`: `Stream<void> get stream` (broadcast), `bool get isExpired`, `void notifyExpired()` (a no-op while latched) and `void reset()`. It never touches storage (clarification Q3). Make T084 pass.
- [X] T092 [P] [US2] Create `lib/core/network/upload_progress.dart` (Equatable): `sent` (`int`, "≥ 0"), `total` (`int`, "-1 if unknown"), and `double? get fraction` ("`sent / total` when total > 0, otherwise null"). Make T088 pass.
- [X] T093 [P] [US2] Create `lib/core/network/upload_outcome.dart`: `sealed class UploadOutcome<T>` with `UploadCompleted<T>(T value)` and `UploadCancelled<T>()`, both Equatable.
- [X] T094 [US2] Create `lib/core/network/api_response_parser.dart`. It's the **only** code that knows about the envelope and problem details, with the logic in the research R3 table:
  - `T parseSuccess<T>(Response response, T Function(Object?) parse, {required bool unwrap})`
  - `AppException exceptionFromResponse(Response? response)`

  Mark the 2xx `success:false` and 403/5xx body handling `// PROVISIONAL (FR-015): not captured yet, release blocker`. Make T083 pass.
- [X] T095 [US2] Create `lib/core/network/interceptors/connectivity_interceptor.dart`: in `onRequest`, if `ConnectivityService.currentStatus()` is offline, `handler.reject(DioException(requestOptions: o, error: NetworkException()))` so nothing is sent.
- [X] T096 [US2] Create `lib/core/network/interceptors/auth_interceptor.dart`:
  - On public paths (`ApiEndpoints.isPublic`), remove `Authorization`.
  - Otherwise read `SecureStorageService.readToken()` and, if non-empty, set `Authorization: Bearer <token>`.
  - A read failure means no header.
  - Make T085 pass.
- [X] T097 [US2] Test first: write `test/core/network/logging_interceptor_test.dart` with a capturing `AppLogger` and the fake adapter, and confirm it fails. It checks (FR-016):
  - an `Authorization: Bearer <jwt>` header and a JSON body with `email`, `password` and `otp` are logged only as `[REDACTED]`
  - a query `?sheetId=123` is logged with the value redacted
  - an upload's `FormData` is logged only as `<multipart: N fields, M files>`, never field values or file names
  - with `enableLogging: false`, or when not in debug mode (inject `isDebug` for the test), the interceptor isn't added and nothing is logged

  Then create `lib/core/network/interceptors/logging_interceptor.dart` and make the test pass:
  - It is added only when `kDebugMode && env.enableLogging`.
  - It logs the method, `Redactor.redactUri(uri)`, status and duration through `AppLogger.debug`.
  - Headers and JSON bodies pass through `Redactor.redact`.
  - `FormData` is never serialised, only the `<multipart: N fields, M files>` summary.
- [X] T098 [US2] Create `lib/core/network/interceptors/error_interceptor.dart`:
  - `onError` maps the `DioException` with `ApiResponseParser.exceptionFromResponse`, or by `DioExceptionType`:
    - timeouts → `TimeoutException`
    - `connectionError` → `NetworkException`
    - `cancel` → `RequestCancelledException`
    - `badCertificate` and `unknown` → `UnknownException`
  - On a 401 for a non-public path, call `SessionExpiredNotifier.notifyExpired()`.
  - Reject with `DioException(error: <AppException>)`.
  - Import with `import 'dart:async' hide TimeoutException;` if `dart:async` is needed.
- [X] T099 [US2] Create `lib/core/network/api_client.dart` (the interface exactly as in contracts/api-layer.md: `get/post/put/delete/upload` with `parse` and `unwrap`) and `lib/core/network/dio_api_client.dart`:
  - `DioApiClient(Dio dio, ApiResponseParser parser)`.
  - Interceptor order: Connectivity → Auth → Logging → Error.
  - `upload` uses `Options(sendTimeout: const Duration(seconds: 120))`, wires `onSendProgress` to `UploadProgress` and passes the `cancelToken`.
  - Every call is wrapped in a `try/catch` as the final mapping step. A `DioException` whose `error` is already an `AppException` is rethrown. Anything else is mapped with the same table. This is needed because an `onRequest` rejection skips later interceptors' `onError`.
  - Make T086 and T087 pass.
- [X] T100 [US2] Add the eight error strings from contracts/api-layer.md to `lib/l10n/app_en.arb` and add their Arabic translations to `lib/l10n/app_ar.arb`: `errorNetwork`, `errorTimeout`, `errorUnauthorized`, `errorRequestRejected`, `errorServer`, `errorValidation`, `errorStorage`, `errorUnknown`. Run `flutter gen-l10n` and commit the output.
- [X] T101 [US2] Create `lib/core/error/failure_message_mapper.dart`: `String failureMessage(Failure failure, AppLocalizations l10n)`, an exhaustive `switch` over the sealed `Failure`. A `ServerFailure` with status ≥500 → `errorServer`, otherwise `errorRequestRejected`. It never returns `message`. Make T089 pass.
- [X] T102 [US2] Add to `lib/app/di/injection.dart` a `registerNetworkDependencies(GetIt sl, Env env)` function:
  - A `Dio` lazy singleton with `BaseOptions(baseUrl: env.apiBaseUrl.toString(), connectTimeout: 15 s, receiveTimeout: 30 s, sendTimeout: 30 s, contentType: Headers.jsonContentType, responseType: ResponseType.plain)`. Plain response type means the parser owns JSON decoding, so unparseable bodies reach `ParseException`.
  - The four interceptors, in order.
  - Lazy singletons for `ApiResponseParser`, `SessionExpiredNotifier` and `ApiClient` → `DioApiClient`.
  - Call it from `configureDependencies`.
- [X] T103 [US2] Run `flutter test test/core/network test/core/error` and `flutter analyze --fatal-infos` and confirm both pass (quickstart step 5).

**Checkpoint**: the API layer is complete and verified against all 13 captured shapes. US1 and US2
are both done, which is the MVP.

---

## Phase 5: User Story 3 - Privacy-safe crash and error reporting (Priority: P2)

**Goal**: in prod with a DSN, uncaught errors and failed requests reach Sentry scrubbed of
personal data. Dev sends nothing and logs readably. Release builds log warning and above only.

**Depends on**: US1 (`bootstrap.dart`, `home_page.dart`) and US2 (`dio_api_client.dart`).

**Independent Test**: `flutter test test/core/logging test/core/error
test/core/network/dio_api_client_reporting_test.dart test/app/error_hooks_test.dart`. The manual
SC-007 check is BLOCKED on the DSN.

### Tests for User Story 3 ⚠️ write first, confirm they fail

- [X] T104 [P] [US3] Write `test/core/logging/sentry_scrubber_test.dart`. Build a `SentryEvent` containing:
  - a request with an `Authorization` header, cookies, a query `?email=a@b.com&sheetId=123` and a body
  - an exception message containing a JWT, an email, the phone `01012345678`, `password=Secret1` and `otp=123456`
  - extra/contexts with `fcmToken` and `fileName: passport.pdf`
  - a breadcrumb with an email
  - user data

  Then `SentryScrubber.beforeSend` returns an event where every one of those values is `[REDACTED]`, the request body (`data`) and cookies are removed, `user` is null, and `traceId` is kept. `beforeBreadcrumb` redacts its message and data.
- [X] T105 [P] [US3] Write `test/core/error/sentry_error_reporter_test.dart` with a mocktail `Hub`: `report(e, st, level: warning)` calls `hub.captureException` with `SentryLevel.warning`, and `level: error` maps to `SentryLevel.error`. The `hint` map passes through redaction.
- [X] T106 [P] [US3] Write `test/core/network/dio_api_client_reporting_test.dart` with a mocked `ErrorReporter`:
  - A 500 on `GET /api/Data/files?sheetId=123` with a stored token → exactly one `report` with `ReportLevel.error`. The hint has `method: GET`, path `/api/Data/files?sheetId=[REDACTED]`, `status: 500` and `exception: ServerException`, and contains no header value or body.
  - `ParseException` and `UnknownException` → `error`.
  - Offline, timeout, 401, validation and a 400 rejection → `warning`.
  - A cancelled upload → no report.
- [X] T107 [P] [US3] Write `test/app/error_hooks_test.dart`. After `installErrorHooks(logger, reporter)`:
  - `FlutterError.onError(details)` logs at error level and calls `reporter.report`.
  - `PlatformDispatcher.instance.onError(e, st)` does the same and returns `true`.

  Restore the original handlers in `tearDown`.
- [X] T108 [P] [US3] Write `test/features/home/presentation/widgets/test_error_button_test.dart`. The button is shown only when `flavor == prod && !kReleaseMode`. Inject `isRelease` for the test. Tapping it calls `ErrorReporter.report` twice:
  - once with a `StateError` whose message contains a fake token, email, phone, password and file name
  - once with a simulated `ServerException(500)` hint for `GET /api/Data/files?sheetId=123`, built by the same `buildRequestReportHint` helper that `DioApiClient` uses

  No network call is made.

### Implementation for User Story 3

- [X] T109 [US3] Create `lib/core/logging/sentry_scrubber.dart`: `SentryScrubber(Redactor)` with `SentryEvent? beforeSend(SentryEvent event, Hint hint)` and `Breadcrumb? beforeBreadcrumb(Breadcrumb? crumb, Hint hint)`:
  - drops `request.data` and `request.cookies`
  - redacts `request.headers`, the `request.url` query and `queryString`
  - redacts the exception values and messages, `extra`, `contexts` and `tags`
  - sets `user` to null
  - keeps `traceId`

  Make T104 pass.
- [X] T110 [US3] Add `SentryErrorReporter implements ErrorReporter` to `lib/core/error/error_reporter.dart`. It takes a `Hub` (default `HubAdapter()`), and `report` calls `hub.captureException(error, stackTrace: st, hint: Hint.withMap(redacted))` with `withScope` setting the level. Make T105 pass.
- [X] T111 [US3] Add `Map<String, Object?> buildRequestReportHint(RequestOptions o, AppException e, Redactor r)` and the report call to `lib/core/network/dio_api_client.dart`:
  - In the final `catch`, report every `AppException` except `RequestCancelledException`.
  - Level `error` for `ServerException` with status ≥500, `ParseException` and `UnknownException`. `warning` for everything else.
  - The hint holds the method, the redacted path and query, the status and the exception type. It never holds bodies or headers.
  - Inject `ErrorReporter` and `Redactor` through the constructor and update the registration in `lib/app/di/injection.dart`.
  - Make T106 pass.
- [X] T112 [US3] Edit `lib/app/bootstrap.dart`:
  - Extract `void installErrorHooks(AppLogger logger, ErrorReporter reporter)` and make T107 pass.
  - When `env.crashReportingEnabled`, wrap the remaining steps in `SentryFlutter.init((o) { … }, appRunner: …)` with:
    - `o.dsn = env.sentryDsn` and `o.environment = env.flavor.name`
    - `o.sendDefaultPii = false`, `o.attachScreenshot = false`, `o.attachViewHierarchy = false`
    - `o.beforeSend = scrubber.beforeSend` and `o.beforeBreadcrumb = scrubber.beforeBreadcrumb`
  - Register `SentryErrorReporter` as the `ErrorReporter`. Otherwise keep `NoopErrorReporter`.
  - When `env.isProd` with an empty DSN, log `warning`: "prod build without SENTRY_DSN: crash reporting disabled".
  - Install the error hooks **after** Sentry init.
  - Order: env → logger → Sentry → DI → hooks → runApp (FR-006).
- [X] T113 [US3] Add `testErrorButtonLabel` ("Send test error") to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb` and run `flutter gen-l10n`. Create `lib/features/home/presentation/widgets/test_error_button.dart` (48×48 minimum, with a semantic label). Show it in `lib/features/home/presentation/pages/home_page.dart` only for `prod && !kReleaseMode`. Make T108 pass.
- [X] T114 [US3] Confirm that no file under `lib/` uses `print(` or `debugPrint(`, and that the network logging path never logs `FormData` (see `lib/core/network/interceptors/logging_interceptor.dart`).
- [X] T115 [US3] quickstart step 7. Run the prod flavor in debug mode with the real DSN in `env/prod.json` and tap "Send test error". Within 5 minutes, both events appear in Sentry with every planted value `[REDACTED]` and no screenshot or view hierarchy. The same tap in a dev build sends nothing. Record the result in the PR (SC-007).
  - **Result (2026-10-24, Android emulator, Sentry project `mario-osama/apply-uni-app`, US region)**: both events arrived within seconds. No planted value, request body, IP, device name or attachment reached Sentry, and the `report` context holds method, the redacted path, status and exception class. A native crash (`adb shell am crash`) also had no device name.
  - Found and fixed: Sentry overwrites a context's `type` key, so the hint key is now `exception`; a server-side sensitive field `sheetId` blanked the whole path, so it was removed.
  - Project settings: Prevent Storing of IP Addresses on, data scrubber and its defaults on, extra sensitive fields (otp, email, phone, phoneNumber, deviceToken, fcmToken, passport, fileName, filename).
  - Open for Maro: every event carries Sentry's random per-install ID (`device.id`, and `user.id` on native crashes) and a country/city derived from the IP before it is dropped.

**Checkpoint**: reporting and scrubbing are verified by automated tests and against the real Sentry project (SC-007).

---

## Phase 6: User Story 4 - Navigation and connectivity awareness (Priority: P2)

**Goal**: route guards (the extension point for 003), a 404 screen, deep-link-ready routing, a
debounced connectivity state, and a reusable offline banner shown on home.

**Depends on**: US1 (`app_router.dart`, `home_page.dart`, `app.dart`).

**Independent Test**: `flutter test test/app/router test/features/not_found test/core/connectivity
test/core/widgets`, plus the manual airplane-mode check.

### Tests for User Story 4 ⚠️ write first, confirm they fail

- [X] T116 [P] [US4] Write `test/app/router/app_router_test.dart`:
  - `router.go('/does-not-exist')` → `NotFoundPage`.
  - A test guard redirecting `/` → `/x`, and the redirect target is shown.
  - With two guards, the first non-null result wins.
  - A guard returning null → no redirect.
  - A `ValueNotifier` passed as `refreshListenable` → the guards are re-evaluated when it changes.
  - Deep link: `await tester.binding.handlePushRoute('/')` shows `HomePage`, and an unknown path shows `NotFoundPage` (FR-032).
- [X] T117 [P] [US4] Write `test/features/not_found/presentation/pages/not_found_page_test.dart`:
  - The localized title is shown in `en` and `ar`.
  - The "Go home" button navigates to `/`.
  - `expect(tester, meetsGuideline(androidTapTargetGuideline))` passes.
- [X] T118 [P] [US4] Write `test/core/connectivity/watch_connectivity_usecase_test.dart`, using `testWidgets` and `tester.pump(Duration)` for fake time (no `fake_async` package):
  - The initial status is emitted immediately.
  - offline → online within 0.5 s → nothing is emitted ("Changes shorter than 1 s are ignored").
  - offline held for 1 s → `offline` is emitted at 1 s.
  - Duplicates are suppressed (`distinct`).
- [X] T119 [P] [US4] Write `test/core/connectivity/connectivity_cubit_test.dart` with `bloc_test` and a mocked `WatchConnectivityUseCase` stream: it emits `ConnectivityState(status)` for each status, and `close()` cancels the subscription.
- [X] T120 [P] [US4] Write `test/core/widgets/offline_banner_test.dart`:
  - `offline` → the localized "You're offline" strip is visible, with a semantics label.
  - `online` → nothing is rendered (`SizedBox.shrink`).
  - In `ar`, the strip is laid out RTL.

### Implementation for User Story 4

- [X] T121 [P] [US4] Create `lib/app/router/route_guard.dart`: `abstract class RouteGuard { String? redirect(BuildContext context, GoRouterState state); }`, with the contract in contracts/app-shell.md.
- [X] T122 [US4] Add `notFoundTitle` ("Page not found"), `notFoundMessage` and `goHome` ("Go home") to `lib/l10n/app_en.arb` and add their Arabic translations to `lib/l10n/app_ar.arb`. Run `flutter gen-l10n`.
- [X] T123 [US4] Create `lib/features/not_found/presentation/pages/not_found_page.dart`: `AppScaffold` with the localized title and message and a "Go home" `FilledButton` (min 48×48) that calls `context.go(AppRoutes.homePath)`. Tokens only. Make T117 pass.
- [X] T124 [US4] Extend `lib/app/router/app_router.dart` from T055 to `AppRouter.create({required Flavor flavor, required ErrorReporter errorReporter, List<RouteGuard> guards = const [], Listenable? refreshListenable})` (`errorReporter` was added in US3), matching contracts/app-shell.md:
  - `redirect` runs the guards in order, and the first non-null result wins.
  - `errorBuilder` → `NotFoundPage`.
  - `refreshListenable` is passed through.
  - Flutter's default deep linking stays enabled. URL schemes are added by spec 009.
  - Leave the call in `lib/app/bootstrap.dart` as `AppRouter.create(flavor: env.flavor, errorReporter: reporter)`: passing `guards: const []` repeats the default and fails `avoid_redundant_argument_values`. A comment there says spec 003 adds `guards: [AuthGuard(...)]`.
  - Make T116 pass.
- [X] T125 [US4] Create `lib/core/connectivity/watch_connectivity_usecase.dart` as a `StreamUseCase<ConnectivityStatus, NoParams>` over `ConnectivityService`:
  - It emits `currentStatus()` immediately.
  - It applies a **hand-written** 1 s debounce: a `StreamTransformer` with a `Timer` that is restarted on each change and emits only if the value is still current after 1 s. Use no `rxdart` or `stream_transform`.
  - It then applies `distinct()`.
  - The debounce `Duration` is injectable, with a default of 1 s.
  - Use `import 'dart:async' hide TimeoutException;` if the error exceptions are imported.
  - Make T118 pass.
- [X] T126 [US4] Create `lib/core/connectivity/connectivity_state.dart` (freezed, `ConnectivityStatus status`, initial `online`) and `lib/core/connectivity/connectivity_cubit.dart`, which depends only on `WatchConnectivityUseCase`, subscribes in its constructor and cancels in `close()`. Run build_runner. Make T119 pass.
- [X] T127 [US4] Add `offlineBanner` ("You're offline") to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb` and run `flutter gen-l10n`. Create `lib/core/widgets/offline_banner.dart`: a `BlocBuilder<ConnectivityCubit, ConnectivityState>` showing a token-styled strip with `Semantics(liveRegion: true)` when offline. Make T120 pass.
- [X] T128 [US4] Add to `lib/app/di/injection.dart` a `registerConnectivityDependencies(GetIt sl)` function: a lazy singleton for `WatchConnectivityUseCase` and a factory for `ConnectivityCubit`. Call it from `configureDependencies`.
- [X] T129 [US4] Edit `lib/app/router/app_router.dart` and `lib/features/home/presentation/pages/home_page.dart`. The home `GoRoute` builder wraps `HomePage` in `BlocProvider(create: (_) => sl<ConnectivityCubit>())`, which is the only allowed `getIt` call site. `HomePage` puts `OfflineBanner` in `AppScaffold.top`.
- [X] T130 [US4] Manual check (quickstart steps 6 and 8) on the Android dev build:
  - Airplane mode on → the banner appears within 2 s. Off → it disappears within 2 s.
  - A quick Wi-Fi→mobile hand-off shows no banner.
  - `flutter run … --route=/does-not-exist` → `NotFoundPage`, and "Go home" returns to home.

**Checkpoint**: navigation and connectivity are complete. Spec 003 can plug an `AuthGuard` into
`AppRouter.create(guards:)`.

---

## Phase 7: User Story 5 - Consistent theming and responsive sizing (Priority: P3)

**Goal**: prove that every placeholder screen draws only from tokens, scales from 402×874 without
overflow, stays light in system dark mode, and meets the accessibility baseline.

**Depends on**: US1 (home) and US4 (not-found, offline banner).

**Independent Test**: `flutter test test/core/theme test/app/responsive_layout_test.dart`.

### Tests for User Story 5 ⚠️ write first, confirm they fail

- [X] T131 [P] [US5] Write `test/core/theme/app_theme_test.dart`. Build the theme inside a pumped widget (e.g. `pumpApp`), or call `ScreenUtil.init` first: `AppTheme.light()` and the spacing/radii/shadow tokens read ScreenUtil's `late` fields and throw `LateInitializationError` if ScreenUtil isn't initialised. Assert:
  - `AppTheme.light().brightness == Brightness.light`.
  - `colorScheme.primary == AppColors.primary` (`#DF416A`), and the other mapped roles equal their tokens.
  - Each `AppColors` constant equals its brand-book hex from T031.
- [X] T132 [P] [US5] Write `test/app/responsive_layout_test.dart`. Render `HomePage` (dev and prod) and `NotFoundPage`, with the offline banner forced visible, for every combination of:
  - surface sizes `Size(360, 780)`, `Size(402, 874)` and `Size(430, 932)`
  - text scale `1.0` and `1.3`
  - locales `en` and `ar`

  Each render expects `tester.takeException()` to be null (no `RenderFlex` overflow). Each also expects `meetsGuideline(androidTapTargetGuideline)`, `meetsGuideline(labeledTapTargetGuideline)` and `meetsGuideline(textContrastGuideline)` (SC-009, FR-036).
- [X] T133 [P] [US5] Write `test/app/theme_mode_test.dart`: with `platformBrightnessTestValue = Brightness.dark`, the full `App` still uses `AppTheme.light()`, and `MaterialApp.darkTheme` is null (FR-033).

### Implementation for User Story 5

- [X] T134 [US5] Fix any overflow, contrast or tap-target failures from T132 in `lib/features/home/presentation/pages/home_page.dart`, `lib/features/not_found/presentation/pages/not_found_page.dart`, `lib/core/widgets/offline_banner.dart` and `lib/core/widgets/app_scaffold.dart`. Use token changes or `Flexible`/scroll wrapping only, with no hardcoded values. Use `AppColors.primaryAccessible` for small text on light backgrounds.
  - Result: the only failures were contrast at 360 wide, where `.sp` shrank the 14 px bold button labels to about 12.5 px, below the large-text size: "Send test error" (primary on surface, 3.9:1) and "Go home" (white on primary, 4.1:1). Maro chose to keep the brand primary on buttons, so `AppTypography.labelLarge` never goes below 14 px (a documented unscaled minimum) and bold labels stay large text (3:1). Note: this passes Flutter's `textContrastGuideline`; strict WCAG counts bold text as large only from about 18.7 px, so spec 002 should revisit it.
  - Follow-up for spec 002 (seen in the T147 screenshots): Arabic button labels render in regular weight on Android, because the system fallback Arabic font has no bold. Regular-weight labels aren't large text, so white on primary (about 4.1:1) fails the 4.5:1 that smaller text needs. Bundling Cairo with a real bold weight should fix it. Verify on a device, since the widget tests don't render real fonts.
- [X] T135 [US5] Audit `lib/features/` and `lib/core/widgets/` for literal `Color(`, `Colors.`, `fontSize:`, `EdgeInsets.` (non-directional), `Alignment.` (non-directional), `left:`/`right:`, and bare numeric sizes without `.w/.h/.r/.sp`. Move every hit into `lib/core/theme/` tokens.
- [X] T136 [US5] Confirm FR-034. Temporarily change `AppColors.primary` in `lib/core/theme/app_colors.dart`, run `test/core/theme/app_theme_test.dart`, and check that only the token test changes while every widget follows the token. Then revert.
  - Result: changing `primary` to a low-contrast colour failed the brand-hex test and the button contrast checks, and no other test: every widget takes the colour from the token. Reverted.

**Checkpoint**: the theme foundation is verified, and spec 002 only needs to replace token values
and add components.

---

## Phase 8: User Story 6 - Developer onboarding and automated quality gate (Priority: P3)

**Goal**: a README a new developer can follow, plus a CI gate that fails on formatting, analysis,
stale codegen, failing tests and coverage below 80 %.

**Independent Test**: open the PR and watch both jobs pass. Then push three throwaway commits
(format error, analyzer warning, failing test) and watch `checks` fail on each.

- [X] T137 [P] [US6] Create `tool/check_coverage.dart`, a plain Dart script with no package beyond the SDK:
  - It parses `coverage/lcov.info`.
  - It computes **two separate totals**, one per target in constitution Principle XI:
    - **domain + data**: `lib/features/**/domain/**`, `lib/features/**/data/**` and core's non-UI logic `lib/core/{network,error,storage,config,l10n,connectivity,logging}/**`, excluding every `*_cubit.dart`, `*_bloc.dart` and `*_state.dart`
    - **blocs**: every `*_cubit.dart` / `*_bloc.dart` under `lib/`
  - Both exclude `*.g.dart`, `*.freezed.dart`, `lib/l10n/**`, `lib/core/theme/**` and `lib/core/widgets/**`.
  - It prints per-file coverage and both totals, and exits with code 1 when **either** total is below 80.0 %. A group with no files counts as passing.
  - Result: exit code 2 for a missing or malformed `lcov.info` or wrong arguments, so a broken pipeline isn't mistaken for a coverage drop. `\` paths (Windows lcov) and absolute paths are normalized. Pass/fail uses integers (`hit * 100 >= found * 80`). On this tree: domain + data 98.3 % (582/592), blocs 100 % (20/20). Known limit: lcov lists only files some test imports, so a file no test loads can't lower a total.
- [X] T138 [P] [US6] Write `test/tool/check_coverage_test.dart`, feeding sample lcov strings to the script's pure `computeCoverage(String lcov)` function, which returns both totals. Cover:
  - include and exclude filtering, and which group each file lands in (`locale_cubit.dart` → blocs only)
  - domain + data at 79.9 % → fail; 80.0 % → pass
  - domain + data at 95 % but blocs at 70 % → fail (the case a single combined total would hide)
  - a missing `lcov.info` → a clear error
- [X] T139 [US6] Create `.github/workflows/ci.yml`, triggered `on: pull_request` and `push` to `main`. Pin third-party actions to commit SHAs.
  - Job `checks` (`ubuntu-latest`):
    1. checkout
    2. `kuhnroyal/flutter-fvm-config-action` to read `.fvmrc`
    3. `subosito/flutter-action` with that version and `cache: true`
    4. `flutter pub get`
    5. `dart run build_runner build --delete-conflicting-outputs`
    6. `flutter gen-l10n`
    7. `git diff --exit-code` (stale generated code fails the build)
    8. `dart format --output=none --set-exit-if-changed lib test tool`
    9. `flutter analyze --fatal-infos --fatal-warnings`
    10. `flutter test --coverage`
    11. `dart run tool/check_coverage.dart`
    12. `flutter build apk --debug --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/example.json`
  - Job `ios-build` (`macos-latest`): the same setup, then `flutter build ios --simulator --debug --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/example.json`. No signing.
  - Result (deviations, recorded in R13): step 2 uses `kuhnroyal/flutter-fvm-config-action/config`, because the root action calls its own steps by floating tags. A `setup-java` step (temurin 17) was added for AGP 8.9.1. Step 7 fails on a non-empty `git status --porcelain`, so never-committed generated files fail too. Also added `permissions: contents: read`, a concurrency group and `persist-credentials: false`. Every action is pinned to a SHA with a version comment.
- [X] T140 [US6] Rewrite `README.md` (FR-037, FR-038). Sections:
  - **Prerequisites**: Flutter 3.35.5 via FVM (`fvm install`), or a global 3.35.5; Android Studio; Xcode 16+ for iOS.
  - **Environment files**: copy `env/example.json` to `env/dev.json` and `env/prod.json`, with the key table from contracts/env-config.md. Never commit real values.
  - **Run and build per flavor**: the CLAUDE.md §13 commands, with both the `fvm flutter` and `flutter` forms.
  - **iOS first run**: `cd ios && pod install`.
  - **Code generation**: build_runner and gen-l10n, and the fact that generated files are committed.
  - **Tests**: `flutter test --coverage` and `dart run tool/check_coverage.dart`.
  - **Lint**: very_good_analysis, with zero warnings.
  - **Folder structure**: the CLAUDE.md §4 tree, annotated.
  - **Where to plug in**: the extension points from contracts/app-shell.md (`RouteGuard`, `SessionExpiredNotifier`, `registerXDependencies`, `ErrorReporter`, `ApiClient`).
  - **Troubleshooting**: the missing `--dart-define-from-file` error.
  - Result: written from the code, not only the contracts. Where they disagreed, the contracts and quickstart were updated to match the code: the `SENTRY_DSN` shape is checked in dev too, `ENABLE_LOGGING` works in debug builds only, `ErrorReporter.report` takes `level`, the `upload`/`UploadOutcome` split is spelled out, and the missing-config error names `FLAVOR`.
- [X] T141 [US6] Push the branch and open the PR into `dev` (originally `main`; retargeted per CLAUDE.md v1.6). Confirm the `checks` and `ios-build` jobs in `.github/workflows/ci.yml` both pass. **Ask Maro before pushing**, since that's an outward-facing action.
  - Result: Maro approved. Draft PR #1 (draft until Phase 9). Run 40080908648: `checks` and `ios-build` both passed. That was the branch's first iOS compile, so the `dev` scheme and `Debug-dev` configuration build.
- [X] T142 [US6] Verify the gate (SC-010, quickstart step 11). On a throwaway branch off `001-project-foundation`, push three commits one at a time and confirm `checks` in `.github/workflows/ci.yml` fails for each, then delete the branch:
  - a misformatted line in `lib/app/app.dart`
  - an unused import (analyzer warning)
  - a deliberately failing `expect` in `test/core/config/env_test.dart`
  - Result: the CI only runs on `pull_request`, so the throwaway branch `ci-gate-check` had a draft PR (#2) into `001-project-foundation`. Each breakage was reverted before the next, so each run tested one check alone. `checks` failed at exactly the right step each time: run 40081839426 at "Check formatting", 40082091684 at "Analyze", 40082220231 at "Run tests with coverage". `ios-build` passed in all three. PR #2 is closed and the branch deleted.

**Checkpoint**: onboarding and the quality gate are in place.

---

## Phase 9: Polish & Cross-Cutting Concerns

- [X] T143 Run the full local gate from the repo root and fix anything it reports: `dart run build_runner build --delete-conflicting-outputs`, `flutter gen-l10n`, `git diff --exit-code`, `dart format --output=none --set-exit-if-changed lib test tool`, `flutter analyze --fatal-infos --fatal-warnings`, `flutter test --coverage` and `dart run tool/check_coverage.dart`.
  - Result: nothing to fix. Codegen wrote 0 outputs and `git status` stayed clean (the CI check is `git status --porcelain`, see T139). Format: 0 changed. Analyze: no issues. 529 tests pass. Coverage: domain + data 98.3 %, blocs 100 %.
- [X] T144 [P] Grep `lib/` for each of these and fix every hit:
  - hardcoded user-facing strings (any `Text('`)
  - `print(` and `debugPrint(`
  - an unexplained `!`
  - `getIt`/`sl<` outside route builders and `lib/app/`
  - any `features/*` importing another feature's `data/` or `presentation/`
  - any `domain/` importing `package:flutter`, `dio` or `json_annotation`
  - Result: no hits to fix.
    - Every `Text(` uses l10n. Other literals are logs, keys, paths or the fake test-error payload.
    - No `print` or `debugPrint`.
    - Two `!`, each with a comment (`error_reporter.dart`, `sentry_scrubber.dart`).
    - get_it is used only in `lib/app/`, including the route builder.
    - No cross-feature imports. No `domain/` folder exists yet.
- [X] T145 [P] Confirm `lib/core/network/api_endpoints.dart` declares no back-office or agent endpoint from CLAUDE.md §1 ("Endpoints never used by the V1 app"), and that no code under `lib/` sends a request (001 calls no endpoint).
  - Result: all 19 constants are V1-allowed, and `publicEndpoints` holds exactly the five auth paths. The only `_dio.request` is inside `DioApiClient`. Nothing in `lib/` resolves `ApiClient` or `Dio`, so neither is ever built. "Send test error" only builds a report hint locally and makes no request.
- [X] T146 [P] Fix the duplicated "The automated part is …" lines in `specs/001-project-foundation/quickstart.md` step 7 so they read as one sentence naming both `dio_api_client_reporting_test.dart` and `sentry_scrubber_test.dart`.
- [X] T147 Run every step in `specs/001-project-foundation/quickstart.md` on Android. Record pass or fail per step in the PR description. Steps that depend on T075 (iOS), T076–T079 (logo) or T115 (DSN) are listed as open.
  - Result: emulator API 35. Steps 1–11 pass on Android, and only step 1's iOS half is open (T075). Step 7 cites T115 and was not re-sent.
    - Step 6, banner hiding: measured from the airplane-off toggle it took 2.3–2.4 s, but the emulator itself needs about 1.1 s to reconnect. Measured from Android reporting the network, as the spec's "when connectivity returns" means, it is 1.1–1.3 s, so it passes. The quickstart now says to time it that way.
    - Low emulator storage forced release x64 builds for steps 4, 6, 9 and 10.
    - Missing config leaves the native splash on screen, because it throws before `runApp`.
    - The per-step table is in the PR description.
- [X] T148 Write the PR description: a link to `specs/001-project-foundation/spec.md`, what changed, EN and AR screenshots of home and not-found, test notes, and the **release blockers**:
  - PROVISIONAL shapes: 2xx `success:false` and 403/5xx bodies
  - logo master files (T076–T079)
  - Sentry DSN (T115)
  - iOS verification on a Mac (T075)
  - Result: PR #1's description now has the per-step quickstart table, test notes and blockers. The logo (T076–T079) and the DSN (T115) are done, so the release blockers are the PROVISIONAL shapes and T075. The four screenshots are in `build/pr-screenshots/` for Maro to drag in, because the GitHub API can't attach images.
- [X] T149 **Ask Maro first** (this edits CLAUDE.md): once the Definition of Done in `CLAUDE.md` §14 is met, or Maro accepts the open blockers, update the 001 status in the `CLAUDE.md` §15 roadmap table and regenerate `.specify/memory/constitution.md` if he approves.
  - Result: Maro chose 🟡 (in review) while T075 is open. CLAUDE.md v1.6 adds the status legend and sets 001 to 🟡. In the same amendment, Maro made `dev` the integration branch. The constitution was regenerated as 1.6.0, CI runs on pushes to `dev`, and PR #1 now targets `dev`.

---

## Dependencies & Execution Order

### Phase dependencies

- **Setup (Phase 1)**: no dependencies.
- **Foundational (Phase 2)**: needs Setup. Blocks every story.
- **US1 (Phase 3)** and **US2 (Phase 4)**: both need only Foundational, so they can run in
  parallel. Together they are the MVP.
- **US3 (Phase 5)**: needs US1 (`bootstrap.dart`, `home_page.dart`) and US2
  (`dio_api_client.dart`).
- **US4 (Phase 6)**: needs US1 (router, home page, app). It's independent of US2 and US3.
- **US5 (Phase 7)**: needs US1 and US4, because it tests the not-found page and the banner.
- **US6 (Phase 8)**: T137–T140 can be written any time after Phase 1. T141–T142 need every story
  to be green.
- **Polish (Phase 9)**: needs everything above.

### Story dependency graph

```text
Setup → Foundational ─┬─ US1 ─┬─ US4 ── US5 ─┐
                      │       └──────┐       │
                      └─ US2 ────────┴─ US3 ─┴─ US6 (CI green) → Polish
```

### Within each story

- Tests first, and confirm they fail.
- Value types, then services and use cases, then cubits, then widgets and pages, then DI and
  wiring.
- Edits to a shared file (ARB, `injection.dart`, `app_router.dart`, `home_page.dart`,
  `bootstrap.dart`, `dio_api_client.dart`) happen one at a time.
- Commit after each task or logical group.

### BLOCKED tasks (don't stall on them)

| Task | Waiting on |
|---|---|
| T075 | Maro: iOS run on a Mac |
| T076–T079 | Maro: logo master files (`applyuni_logo_reverse.png`, `applyuni_feather_mark.png`, ≥1024 px or SVG) |
| T115 | Maro: Sentry project and prod `SENTRY_DSN` |
| T141, T149 | Maro's go-ahead (pushing; editing CLAUDE.md) |

---

## Parallel Examples

### Phase 2

```text
T009 flavor.dart · T012 exceptions.dart · T013 failures.dart · T017 usecase.dart · T018 error_reporter.dart
T019 redactor_test · T021 app_logger_test · T023 secure_storage test · T025 preferences test · T027 connectivity test
T031–T035 theme token files
```

T029–T030, T036–T037 and T038–T040 then run in order, because they depend on the files above.

### US1 + US2 side by side (after Phase 2)

```text
Developer A (US1): T042–T047 tests → T048–T052 l10n → T056 switch → T061–T063 Android → T065 iOS xcconfigs
Developer B (US2): T080 fixtures → T081–T082 helpers → T083–T089 tests → T090–T093 value types → T094–T099 client
```

### US2 tests

```text
T083 api_response_parser_test · T084 session_expired_notifier_test · T085 auth_interceptor_test
T086 dio_api_client_test · T087 dio_api_client_upload_test · T088 upload_progress_test · T089 failure_message_mapper_test
```

### US4 tests

```text
T116 app_router_test · T117 not_found_page_test · T118 watch_connectivity_usecase_test
T119 connectivity_cubit_test · T120 offline_banner_test
```

---

## Implementation Strategy

### MVP first (US1 + US2, both P1)

1. Phase 1, Setup.
2. Phase 2, Foundational.
3. Phase 3, US1. Stop and validate on Android: both flavors side by side, EN/AR, persistence.
4. Phase 4, US2. Stop and validate with `flutter test test/core/network test/core/error`.
5. The MVP is a running, localized two-flavor app with a verified API layer that spec 003 can
   start on.

### Incremental delivery

1. US3: reporting and scrubbing (SC-007 waits on the DSN).
2. US4: guards, 404 and the offline banner, which unblocks spec 003's `AuthGuard`.
3. US5: the responsive, accessibility and theme proof.
4. US6: CI and README, then open the PR.
5. Polish, then run the quickstart and hand off the blocker list.

---

## Notes

- `[P]` means a different file and no dependency on an unfinished task. Shared files are never
  `[P]` with each other.
- Each story's checkpoint is verifiable on its own. BLOCKED items never gate a checkpoint.
- If reality diverges from plan.md, update plan.md first, then the code (CLAUDE.md §2.7).
- Check off tasks in this file as they finish.
