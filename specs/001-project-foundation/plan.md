# Implementation Plan: Project Foundation

**Branch**: `001-project-foundation` | **Date**: 2026-10-22 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `specs/001-project-foundation/spec.md`

## Summary

This turns the generated Flutter project into the production-grade skeleton every V1 spec builds
on:

- dev and prod flavors on Android and iOS
- a bootstrap with Sentry for prod only, plus get_it and preferences
- one dio-based API layer:
  - Bearer auth with a public-endpoint allowlist
  - wrapper and problem-details parsing taken from real captured samples
  - typed exceptions → `Either<Failure, T>`
  - a latched session-expired signal
  - uploads with progress and cancel
- secure and preferences storage behind interfaces
- EN/AR localization with RTL and a global `LocaleCubit`
- connectivity with an offline banner
- a scrubbed logger and crash reporting
- go_router with guards and a 404 page
- light-only theme tokens with ScreenUtil at 402×874
- a native splash screen and icons
- CI with a codegen-diff check and a coverage gate

Research decisions are in [research.md](./research.md).

## Technical Context

**Language/Version**: Dart 3.9.2 / Flutter 3.35.5, pinned via FVM (`.fvmrc`, committed, read by
CI). On this development machine the global Flutter (exactly 3.35.5) is used without FVM, per
Maro's 2026-10-22 decision. CLAUDE.md v1.5 allows this when the version matches `.fvmrc`.

**Primary Dependencies** (resolved versions; reasons in research R1):

| Runtime | Version | Dev | Version |
|---|---|---|---|
| flutter_bloc | ^9.1.1 | freezed | ^3.2.3 |
| equatable | ^3.0.0 | build_runner | ^2.7.1 |
| get_it | ^9.3.0 | bloc_test | ^10.0.0 |
| dio | ^5.11.1 | mocktail | ^1.0.5 |
| go_router | ^17.2.3 | very_good_analysis | ^10.0.0 |
| fpdart | ^1.2.0 | flutter_test | sdk |
| freezed_annotation | ^3.1.0 | | |
| flutter_secure_storage | ^10.3.4 | | |
| shared_preferences | ^2.5.5 | | |
| flutter_localizations | sdk | | |
| intl | ^0.20.2 (pinned by SDK) | | |
| flutter_screenutil | ^5.9.3 | | |
| connectivity_plus | ^7.3.2 | | |
| sentry_flutter | ^9.30.1 | | |
| logger | ^2.8.0 | | |

Deferred to spec 003 (Maro, 2026-10-22): `json_serializable` (dev) and `json_annotation`. 001 has
no DTOs, so nothing here uses them; 003 adds them with its first DTO. (`json_annotation` still
arrives transitively through `freezed_annotation`, but 001 code never imports it.)

Removed: `flutter_lints` and `cupertino_icons` (approved 2026-10-22).

**Storage**:
- `flutter_secure_storage`: token and user id. Uses v10's default Keystore ciphers, because
  `encryptedSharedPreferences` is deprecated (R2).
- `shared_preferences`: language and first-launch flag.

**Testing**:
- `flutter_test`, `bloc_test`, `mocktail`.
- A fake dio `HttpClientAdapter`.
- Fixtures from the real captured samples.
- Coverage gate ≥80 % in CI (R13, R14).

**Target Platform**: Android 7.0+ (API 24), iOS 15+. Phones only. The web, windows, linux and
macos folders are removed.

**Project Type**: mobile app (Flutter, single project).

**Performance Goals**: from cold start, home appears within 3 s on a mid-range phone (SC-008).
The banner reacts within 2 s.

**Constraints**:
- Timeouts: connect 15 s, receive 30 s, send 30 s, upload send 120 s.
- No automatic retries.
- No raw server text shown to users.
- No personal data in logs or Sentry.
- Light theme only.

**Scale/Scope**: about 45 Dart source files, about 30 test files, 2 flavors × 2 platforms,
3 placeholder screens and 19 endpoint constants (none called).

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*
Constitution **v1.5.0** (amended 2026-10-22 during this plan: v1.4 added the global
`LocaleCubit`, `core/l10n/` and prod-only Sentry; v1.5 allows a global Flutter at exactly the
`.fvmrc` version).

**Scope & workflow**
- [x] The feature is spec 001, first in roadmap order.
- [x] `spec.md` is approved and contains no packages, classes or file paths. (The identifiers,
      header and status codes in it are API-contract facts.)
- [x] No `[NEEDS CLARIFICATION]` was guessed. The wrapper shapes come from real samples, and
      uncaptured shapes are marked PROVISIONAL.
- [x] Roadmap lists no endpoints for 001, and none is called. Constants are declared for V1
      endpoints only. No back-office or agent endpoint is declared.
- [x] Registration isn't touched. There are no agent features.

**Stack & dependencies**
- [x] Flutter 3.35.5 / Dart 3.9.2 via `.fvmrc` (global Flutter at that exact version locally,
      per CLAUDE.md v1.5).
- [x] Every added package is on the CLAUDE.md §3 stack, and Maro approved each one by name in the
      plan input. Purpose and maintenance status for each are in research R1. Removing
      `flutter_lints` and `cupertino_icons` was also approved. Both are recorded under
      Complexity Tracking.
- [x] Each package is added because this spec first uses it. `json_serializable` and
      `json_annotation` are deferred to 003 (no DTOs in 001). formz, shimmer, image_picker,
      file_picker, path_provider, dotted_border and firebase_* are deferred.

**Architecture & state**
- [x] Feature-first structure per Principle IV and v1.4 (`core/l10n/` added).
- [x] Domain is pure Dart. Repositories return `Future<Either<Failure, T>>` and never throw.
      Exceptions are mapped once.
- [x] Cubits depend on use cases only (`LocaleCubit` → language use cases, `ConnectivityCubit` →
      `WatchConnectivityUseCase`). There are no cross-feature imports.
- [x] Cubits are used for simple state, and states are freezed. There are no forms in this spec,
      so no `FormzInput`.
- [x] DI uses `registerXDependencies(GetIt sl)`: lazy singletons for services, repositories and
      use cases, factories for cubits. Exactly two global blocs (`LocaleCubit` now, `AuthBloc` in
      003).

**API contract & networking**
- [x] "Capture fixtures" is the first data-layer task. The 13 real samples (two capture files)
      become `test/fixtures/api/core/*.json`, each with a test. Back-office and agent responses
      are used for shape research only, named by case, and never called.
- [x] PROVISIONAL items are identified and listed as release blockers: `success:false` with 2xx,
      and 403/5xx bodies. 401 and 404 are now confirmed. Classification doesn't depend on any
      of them.
- [x] No integer enums in this spec.
- [x] Endpoints live in `core/network/api_endpoints.dart`, wrapper handling only in
      `ApiResponseParser`, and the base URL comes from `Env`.
- [x] 401 handling follows the rules: a signal only, no retries, no silent loop. Timeouts are
      15/30 s with a longer upload send. Interceptors: auth, logging (debug, redacted, no
      multipart), error mapping, connectivity.
- [x] Upload transport has progress, cancel and retry by the caller. Type and size validation is
      deferred to 008 (spec assumption).

**Security & privacy**
- [x] Token and user id are only in secure storage, with iOS `first_unlock_this_device` and no
      iCloud sync. No personal data is logged or sent to Sentry (shared `Redactor`).
- [x] No documents are handled yet, and nothing is cached.
- [x] No runtime permissions are needed. connectivity_plus needs only the normal
      `ACCESS_NETWORK_STATE`.
- [x] `env/*.json` is gitignored and `env/example.json` committed. No secrets.

**UI & localization**
- [x] No Claude Design exists for the 001 screens, and this was raised with Maro, who decided the
      splash/icon design: navy plus feather, following the ApplyUni Brand Book v2.0 rules.
      Colour tokens come from the brand book. The placeholder screens are token-only and replaced
      in 002. **The splash and icon tasks wait on the logo master files**, which are never
      extracted from the PDF.
- [x] Every screen covers its states: Home and NotFound load no data; the offline banner is
      demonstrated on Home.
- [x] Only tokens are used; ScreenUtil at 402×874; light theme only.
- [x] All strings are in ARB (EN + AR), the layout is directional, and formatting uses `intl`.
- [x] Accessibility: 48×48 targets, semantic labels, text scale 1.3, tested at 3 sizes.

**Testing & delivery**
- [x] Planned tests cover the core services, repositories, use cases, cubits, fixtures, the
      not-found and home pages, and boot in EN/AR.
- [x] Coverage ≥80 % is enforced by `tool/check_coverage.dart` in CI.
- [x] Branch `001-project-foundation`, Conventional Commits, one PR into `dev` (CLAUDE.md v1.6). The PR also
      carries the constitution and spec-kit commits, unless `docs/constitution-v1.3.0` is merged
      first.

**Result: PASS** (re-checked after Phase 1 design; no new violations). The one approval recorded
under Complexity Tracking is allowed by Governance §4.

## Project Structure

### Documentation (this feature)

```text
specs/001-project-foundation/
├── spec.md
├── api-samples-2026-10-22.json   # real captured responses (source for fixtures)
├── api-samples-2026-10-22b.json  # second capture: 401/404/not-found/validation edge shapes
├── plan.md                       # this file
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── api-layer.md
│   ├── env-config.md
│   └── app-shell.md
├── checklists/requirements.md
└── tasks.md                      # /speckit-tasks (not created here)
```

### Source Code (repository root)

```text
.fvmrc                                  # {"flutter": "3.35.5"}
.github/workflows/ci.yml                # checks (ubuntu) + ios-build (macos)
analysis_options.yaml                   # very_good_analysis; excludes *.g.dart, *.freezed.dart, lib/l10n/app_localizations*.dart
l10n.yaml                               # arb-dir lib/l10n, template app_en.arb, format: true
env/example.json                        # committed; dev.json / prod.json gitignored
tool/check_coverage.dart                # ≥80 % gate (plain Dart, no package)
README.md

android/app/build.gradle.kts            # namespace/appId com.abeereducation.applyuni, minSdk 24, flavors dev/prod
android/app/src/main/AndroidManifest.xml          # label @string/app_name; INTERNET permission declared explicitly (template only has it in debug/profile)
android/app/src/main/kotlin/com/abeereducation/applyuni/MainActivity.kt
android/app/src/main/res/{drawable,drawable-v21}/launch_background.xml
android/app/src/main/res/values-v31/styles.xml    # Android 12+ splash
android/app/src/main/res/mipmap-*/                # launcher + adaptive icons
ios/Podfile                             # platform 15.0, config map
ios/Flutter/{Debug,Release,Profile}-{dev,prod}.xcconfig
ios/Runner.xcodeproj/project.pbxproj    # 6 build configurations, deployment target 15.0
ios/Runner.xcodeproj/xcshareddata/xcschemes/{dev,prod}.xcscheme
ios/Runner/Info.plist                   # CFBundleDisplayName = $(APP_DISPLAY_NAME)
ios/Runner/Base.lproj/LaunchScreen.storyboard
ios/Runner/Assets.xcassets/{AppIcon.appiconset,LaunchImage.imageset}

lib/
├── main_dev.dart                       # bootstrap(Env.fromEnvironment(expected: Flavor.dev))
├── main_prod.dart
├── app/
│   ├── app.dart                        # MultiBlocProvider(LocaleCubit) → ScreenUtilInit → MaterialApp.router
│   ├── bootstrap.dart                  # env check → logger → Sentry (prod) → DI → error hooks → runApp
│   ├── di/injection.dart               # configureDependencies(env) → registerCoreDependencies, registerHomeDependencies…
│   └── router/
│       ├── app_router.dart             # AppRouter.create(flavor, errorReporter, guards, refreshListenable)
│       ├── app_routes.dart             # route names/paths
│       └── route_guard.dart            # extension point
├── core/
│   ├── config/{env.dart, flavor.dart}
│   ├── network/
│   │   ├── api_client.dart             # interface
│   │   ├── dio_api_client.dart         # impl
│   │   ├── api_endpoints.dart          # constants + publicEndpoints
│   │   ├── api_response_parser.dart    # only place that knows the wrapper / problem details
│   │   ├── session_expired_notifier.dart
│   │   ├── upload_outcome.dart
│   │   ├── upload_progress.dart
│   │   └── interceptors/{connectivity,auth,logging,error}_interceptor.dart
│   ├── error/
│   │   ├── exceptions.dart             # sealed AppException
│   │   ├── failures.dart               # freezed sealed Failure
│   │   ├── exception_to_failure.dart   # single mapping used by repositories
│   │   ├── error_reporter.dart         # interface + Sentry/no-op impls
│   │   └── failure_message_mapper.dart # Failure → AppLocalizations string
│   ├── storage/
│   │   ├── secure_storage_service.dart (+ _impl)
│   │   └── preferences_service.dart (+ _impl)
│   ├── l10n/                           # CLAUDE.md v1.4
│   │   ├── app_language.dart
│   │   ├── language_repository.dart (+ _impl)
│   │   ├── resolve_initial_language_usecase.dart
│   │   ├── set_language_usecase.dart
│   │   └── locale_cubit.dart (+ locale_state.dart)
│   ├── connectivity/
│   │   ├── connectivity_service.dart (+ _impl)
│   │   ├── watch_connectivity_usecase.dart
│   │   └── connectivity_cubit.dart (+ connectivity_state.dart)
│   ├── logging/{app_logger.dart, redactor.dart, sentry_scrubber.dart}
│   ├── theme/{app_colors,app_typography,app_spacing,app_radii,app_shadows,app_theme}.dart
│   ├── usecase/usecase.dart            # UseCase<T, P>, StreamUseCase<T, P>, NoParams
│   ├── widgets/{offline_banner.dart, app_scaffold.dart}
│   └── extensions/context_l10n.dart
├── features/
│   ├── home/presentation/{pages/home_page.dart, widgets/dev_language_switch.dart, widgets/test_error_button.dart}
│   └── not_found/presentation/pages/not_found_page.dart
└── l10n/{app_en.arb, app_ar.arb, app_localizations*.dart (generated, committed)}

test/
├── fixtures/api/core/                  # from api-samples-2026-10-22.json
├── helpers/{fake_http_client_adapter.dart, pump_app.dart, mocks.dart}
├── app/{app_boot_test.dart, router/app_router_test.dart}
├── core/{config,network,error,storage,l10n,connectivity,logging,widgets}/…_test.dart
└── features/{home,not_found}/presentation/pages/…_test.dart
```

Removed: `web/`, `windows/`, `linux/`, `macos/`, `lib/main.dart`, `test/widget_test.dart`.

**Structure Decision**: a single Flutter project following CLAUDE.md §4 (v1.4).

- Shared infrastructure goes in `core/`.
- The two placeholder screens are presentation-only features (`home`, `not_found`). They have no
  data or domain layers because they hold no data.
- The locale logic lives in `core/l10n/` because `LocaleCubit` is global and spec 010 (settings)
  must reach it without a cross-feature import.

## Phase notes for /speckit-tasks

1. **Order**:
   1. Platform cleanup and packages
   2. Lint and codegen config
   3. Env and flavors (Android, then iOS)
   4. Error types
   5. Storage
   6. "Capture fixtures" (copy the samples into `test/fixtures`)
   7. API layer
   8. Logging/Sentry
   9. l10n + LocaleCubit
   10. Connectivity
   11. Theme
   12. Router + pages
   13. Bootstrap/app
   14. Splash/icons (**blocked on the logo master files**)
   15. CI
   16. README
2. Each step's tests are written with it. Small Conventional Commits.
3. iOS: hand-edit the pbxproj and schemes, then Maro verifies on a Mac. CI `ios-build` must pass
   before the PR is merged.

## Open items / release blockers carried forward

- **Logo master files** (Maro): `applyuni_logo_reverse.png` and `applyuni_feather_mark.png` at
  ≥1024 px, or the SVG/AI master. Colours are already taken from the brand book. The brand book
  forbids re-exporting the logo from the PDF.
- **Sentry**: not needed to develop. A prod build without a DSN runs with reporting off and logs a
  warning. The project and DSN are needed to verify SC-007 (part of 001's Definition of Done)
  and before release (spec 011 enforces it).
- **PROVISIONAL response shapes**: 2xx with `success:false`, and 403/5xx bodies. Listed in the
  PR as release blockers until captured.
- **Brand book location**: `ApplyUni-Brand-Book-v2.pdf` is untracked at the repo root. Suggest
  moving it to `docs/design/brand/` and committing it, since CLAUDE.md §8 keeps design sources
  in `docs/design/`.
- **`public_member_api_docs`** is enabled by very_good_analysis, so every public API needs a doc
  comment. It's kept as-is (strictest). Relaxing it for app code would need a CLAUDE.md
  amendment.

## Complexity Tracking

| Deviation | Approval | Note |
|---|---|---|
| Add the 15 runtime and 5 dev packages listed under Technical Context | Maro, 2026-10-22, named each package in the `/speckit-plan` input | All are on the CLAUDE.md §3 stack. Purpose, maintenance status and versions (newest resolvable) are in R1. `json_serializable` and `json_annotation` were deferred to 003 by Maro on 2026-10-22, since 001 has no DTOs. |
| Remove `flutter_lints` and `cupertino_icons` from pubspec | Maro, 2026-10-22, in the `/speckit-plan` session ("Remove all") | Dependency removal is allowed with recorded approval (Governance §4) |
| Global `LocaleCubit` + `core/l10n/` | Resolved by amending CLAUDE.md to **v1.4** (Maro, 2026-10-22) | No longer a deviation |
