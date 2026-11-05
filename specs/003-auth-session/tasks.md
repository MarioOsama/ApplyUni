---

description: "Task list for spec 003: authentication & session"
---

# Tasks: Authentication & Session

**Input**: Design documents from `specs/003-auth-session/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md),
[data-model.md](data-model.md), [contracts/auth-api.md](contracts/auth-api.md),
[contracts/network-changes.md](contracts/network-changes.md),
[contracts/auth-routing.md](contracts/auth-routing.md),
[contracts/shared-components.md](contracts/shared-components.md), [quickstart.md](quickstart.md),
[api-samples-2026-10-26.json](api-samples-2026-10-26.json),
[api-samples-2026-10-26-account.json](api-samples-2026-10-26-account.json)

**Tests**: requested. CLAUDE.md §10 requires them, and the spec's success criteria are checked by
them (quickstart §2). Each task names its source file **and** its test file; the test is part of
the task.

**Organization**: grouped by user story. Sign in (US2) comes before Create account (US1). Both
are P1, and Create account needs the Sign in screen for its "created but sign-in failed" path.
The remaining stories follow the spec's priorities: US3, US4 (P1), US5, US6, US8 (P2), US7 (P3).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel with the other [P] tasks of its phase (different files, no
  dependency on an unfinished task).
- **[Story]**: the user story the task belongs to (US1–US8, as numbered in spec.md).
- Paths are relative to the repo root. `features/auth/` means `lib/features/auth/`.

## Rules every task must meet (definition of a finished task)

A task is checked off only when all of these hold. They are not repeated in each task.

1. `flutter analyze --fatal-infos --fatal-warnings` is clean (`very_good_analysis`, doc comments
   on public members). Comments explain *why* (CLAUDE.md §11).
2. `dart format --output=none --set-exit-if-changed lib test tool` passes.
3. `dart run tool/check_design_tokens.dart` reports `0 violations`. No literal colors, sizes or
   ScreenUtil outside `lib/core/theme/`; `lib/app/dev/` imported only by `main_dev.dart` and
   itself.
4. `flutter test --exclude-tags golden` is green on the whole suite.
5. One public widget per file, about 300 lines at most. Domain files import no Flutter, `dio`,
   `json_*` or `data/` (CLAUDE.md §4). Repositories never throw.
6. RTL-safe layout. User-facing text only from `context.l10n`. Emails, `+20` and phone numbers
   are wrapped with 002's `bidi` helpers (`isolate()` / `ltr()`).
7. Nothing personal is logged. Log state or outcome **types** only, never emails, names,
   phones, passwords or tokens (FR-037).
8. Generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`) are
   regenerated and left in the working tree.
9. **No request to the real server** from tests or tools. All replies are already captured
   (contracts/auth-api.md); tests use `test/helpers/fake_http_client_adapter.dart` and fixtures.
10. Nothing is committed unless Maro asks (see Notes).

## Page test standard (PTS)

Every page test in `test/features/auth/presentation/pages/` covers:

1. `en` (LTR) and `ar` (RTL), each at 360 × 640 with text scale 1.3: `tester.takeException()` is
   `null`, both with the keyboard closed and with `MediaQuery.viewInsets.bottom` set to 300. With
   the inset, the focused field and the submit button are on screen (FR-035, SC-007).
   Accepted exception (Maro, 2026-10-27): on Create account at this size, the names and the
   email are too far above the button to share the screen with it, so the focused input is
   shown alone; the phone and the password do show with the button (T044).
2. Each submit state: loading (button `isLoading`, second tap sends nothing), error (values kept),
   and offline (banner shown, nothing sent) (FR-034).
3. Semantics: every control has a label, tap targets are ≥ `AppSizes.minTapTarget`, and the
   reading order is sensible in both directions (FR-038).
4. Keyboard actions: "next" moves to the next field; "done" on the last field submits.

Component tests in `test/core/widgets/` use 002's `test/helpers/component_harness.dart` and its
component test standard (002 tasks.md, "CTS").

---

## Phase 1: Setup (packages, assets, strings)

**Purpose**: add the approved packages, the country asset and its licence, the Android
`<queries>` entries, and every auth string. Nothing in the app uses them yet.

- [X] T001 Add the five approved packages to `pubspec.yaml` (Maro, 2026-10-26, research R15):
  `formz: ^0.8.0`, `json_annotation: ^4.9.0`, `phone_numbers_parser: ^9.0.28`,
  `url_launcher: ^6.3.2` under `dependencies`, and `json_serializable: ^6.11.2` under
  `dev_dependencies`.
  - Run `flutter pub get`. Confirm `pubspec.lock` resolves formz 0.8.0, json_annotation 4.9.0,
    json_serializable 6.11.2, phone_numbers_parser 9.0.28 and url_launcher 6.3.2. If any other
    version resolves, stop and tell Maro.
  - Add `assets/data/` under `flutter: assets:`.
- [X] T002 [P] Write `tool/generate_countries.dart`, its output `assets/data/countries.json`, and
  `test/tool/generate_countries_test.dart` (research R8, data-model §10).
  - Generate mode: `dart run tool/generate_countries.dart --en <path>/en/territories.json
    --ar <path>/ar/territories.json`. The inputs are CLDR 48.2.3 `cldr-localenames-full`
    `main/{en,ar}/territories.json`. Download them into a new, empty folder under the scratchpad,
    never into the repo.
  - Keep only the ISO 3166 alpha-2 codes `phone_numbers_parser` knows (`IsoCode.values`). Drop
    regions, numeric codes and `-alt-` variants, and prefer the plain name over `-alt-short`.
  - Output: a JSON array `[{"iso":"EG","en":"Egypt","ar":"مصر"}, …]`, sorted by `iso`, UTF-8 with
    a trailing newline. The dial code is **not** stored.
  - `--check` mode (no network, no inputs): fails if the asset's ISO set differs from the
    parser's, or if any entry lacks a non-empty `en` or `ar`. The test runs `--check` logic on the
    committed asset and on small broken samples.
  - Put a header comment in the tool with the CLDR version, the source URL and the date.
- [X] T003 [P] Add `assets/licenses/cldr-unicode-3.0.txt` (the Unicode License v3 text that
  ships with CLDR 48). Register it in `lib/app/font_licenses.dart` next to the Cairo and Lucide
  licences, with the package name `CLDR`. Extend `test/app/font_licenses_test.dart` to expect it.
- [X] T004 [P] Add the `<queries>` entries that url_launcher documents for Android 11+ to
  `android/app/src/main/AndroidManifest.xml` (research R9): an intent with `action VIEW`,
  `category BROWSABLE` and `data scheme="https"`, plus the
  `android.support.customtabs.action.CustomTabsService` action. Touch nothing else in the
  manifest (no permissions, no signing).
- [X] T005 Add every 003 string to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, with a
  `@key` description each (002's style), then run `flutter gen-l10n`.
  - **Copy comes from the designs**: `docs/design/auth/Auth Screens.dc.html` (A.1–A.5) and
    `docs/design/auth/Auth Additions.dc.html` (A.10–A.13), EN and AR. When the export has no
    text for a key (errors, semantics), write it in the export's tone, and list those keys in
    `specs/003-auth-session/strings-for-review.md` (key, EN, AR). Maro reviews them in T077, and
    the PR links the list (T078).
  - Keys, by group:
    - shared fields: `authEmailLabel`, `authEmailHint`, `authPasswordLabel`, `authPasswordHint`,
      `authShowPassword`, `authHidePassword`, `authContinueAsGuest`;
    - field errors: `errorNameEmpty`, `errorNameTooLong` ("at most 50 characters"),
      `errorEmailEmpty`, `errorEmailInvalid`, `errorEmailTooLong`, `errorPhoneEmpty`,
      `errorPhoneInvalid`, `errorPhoneTooLong`, `errorPasswordEmpty`, `errorPasswordTooShort`
      ("at least 6 characters"), `errorPasswordTooLong`, `errorFieldRejected`;
    - Sign in: `signInTitle`, `signInSubtitle`, `signInButton`, `signInForgotPassword`,
      `signInNoAccount`, `signInCreateAccountLink`, `signInInvalidCredentials`,
      `signInTooManyAttempts`, `signInWaitCountdown` (`{seconds}` int), `signInExpiredBanner`
      ("Your session has expired. Please sign in again."), `signInAccountCreatedBanner`;
    - Create account: `signUpTitle`, `signUpSubtitle`, `signUpFirstNameLabel`,
      `signUpLastNameLabel`, `signUpPhoneLabel`, `signUpPhoneHint`, `signUpCountryCodeLabel`
      (semantics), `signUpButton`, `signUpConsent` (`{terms}` and `{privacy}` placeholders),
      `signUpConsentTerms`, `signUpConsentPrivacy`, `signUpHaveAccount`, `signUpSignInLink`,
      `signUpEmailTaken`, `signUpEmailTakenAction`, `signUpGeneralError`, `linkOpenFailed`;
    - country sheet: `countrySheetTitle`, `countrySheetSearchHint`, `countrySheetSelected`,
      `countrySheetAll`, `countrySheetNoResults`, `countrySheetClose`;
    - Account created: `accountCreatedTitle` (`{firstName}`), `accountCreatedSignedInAs`
      (`{email}`), `accountCreatedBody` (and any further design lines), `accountCreatedStart`;
    - Welcome and How it works: every line on A.1 and A.2, plus `welcomeStepOf` (`{step}`,
      `{total}`, "1 of 3") and `stepCounter` (`{step}`, `{total}`, "2 / 3"). Digits are Western
      in both languages (002 decision);
    - sign out: `profileSignOut`, `signOutSheetTitle`, `signOutSheetBody`, `signOutConfirm`,
      `signOutCancel`;
    - guest prompts: `guestPromptSavedBody`, `guestPromptApplicationsBody`,
      `guestPromptProfileBody`, `guestPromptSignIn`, `guestPromptCreateAccount`;
    - placeholders: `forgotPasswordTitle`, `forgotPasswordPlaceholderBody`;
    - general: `errorServerGeneric` if 001 has no equivalent (reuse 001's `errorNetwork`,
      `errorTimeout` and friends where they fit).
  - Extend the existing ARB parity test (EN and AR have the same keys and placeholders) if it
    doesn't already cover new keys automatically.
  - Done 2026-10-26: no parity test existed, so `test/l10n/arb_parity_test.dart` was added. Keys
    reused from 002 or renamed to fit the designs are listed in `strings-for-review.md`
    (`welcomeStepOf` → `stepOfTotal`, `signUpCountryCodeLabel` → `selectCountryCodeLabel`,
    `countrySheetClose` → `actionClose`, `signInExpiredBanner` → `…Title` + `…Body`; no
    `signInNoAccount`, `authPasswordHint` or `errorServerGeneric`).

**Checkpoint**: `flutter pub get`, `flutter gen-l10n` and `flutter analyze` are clean.

---

## Phase 2: Foundational (core changes, domain, data, global session)

**Purpose**: everything every story needs: storage keys, the `post(headers:)` change, the
password field, fixtures, entities, use cases, DTOs, repositories, DI, `AuthBloc` and the route
table with its guard.

**⚠️ CRITICAL**: no user story work can start until this phase is complete.

### Core changes (contracts/network-changes.md)

- [X] T006 [P] Extend `SecureStorageService` (`lib/core/storage/secure_storage_service.dart` and
  `secure_storage_service_impl.dart`), network-changes §3:
  - new keys `session_details` and `expired_student_marker`;
  - `readSessionDetails()` / `writeSessionDetails(String json)`,
    `readExpiredStudentMarker()` / `writeExpiredStudentMarker(String)` /
    `deleteExpiredStudentMarker()`;
  - `clear()` now deletes `auth_token`, `user_id` and `session_details`, and **keeps** the
    marker; the new `clearAll()` also deletes the marker. Neither uses `deleteAll`.
  - Tests in `test/core/storage/secure_storage_service_impl_test.dart`: each read/write pair;
    `clear()` keeps the marker; `clearAll()` removes it; neither touches an unknown key.
- [X] T007 [P] Extend `PreferencesService` (`lib/core/storage/preferences_service.dart` and
  `preferences_service_impl.dart`), network-changes §4: `onboarding_seen` (bool,
  `isOnboardingSeen` / `markOnboardingSeen`), `guest_mode` (bool, `isGuestMode` /
  `setGuestMode({required bool value})`), `sign_in_failures` (int, default 0) and
  `sign_in_wait_until` (int epoch ms, nullable; writing `null` removes it). `app_language` and
  `first_launch_done` are untouched. Tests in
  `test/core/storage/preferences_service_impl_test.dart`.
- [X] T008 [P] Add the optional `Map<String, String>? headers` parameter to `ApiClient.post`
  only (`lib/core/network/api_client.dart`), merged into `Options.headers` in
  `lib/core/network/dio_api_client.dart` (network-changes §2). Update fakes and mocks that
  implement `ApiClient` (`test/helpers/mocks.dart` and any others). Tests in
  `test/core/network/dio_api_client_test.dart`: the header reaches the adapter.
  `test/core/network/auth_interceptor_test.dart`: with storage empty, a caller `Authorization`
  header is kept; with a stored token, the stored token replaces it (add the case if missing).
- [X] T009 [P] Add SC-008 redactor tests to `test/core/logging/redactor_test.dart` and
  `test/core/logging/sentry_scrubber_test.dart`. Run the real request bodies through the
  `Redactor` and assert that no email, name, phone, password or token survives:
  - the sign-up body: all `AddUserExternalDto` keys with sample values, including `+20…`;
  - the sign-in body: `{email, password, deviceToken: null}`;
  - the login success body: step 3 of `specs/003-auth-session/api-samples-2026-10-26-account.json`.
  Change `lib/core/logging/redactor.dart` only if a test fails (research R14 found no gap).

### Shared component used by Sign in and Create account

- [X] T010 Add `bool obscureText = false` and `Widget? suffix` (end side, inside the border) to
  `lib/core/widgets/src/field_frame.dart` (shared-components). Existing callers are unchanged.
  Extend `test/core/widgets/src/field_frame_test.dart` (create it if missing): obscured text,
  the suffix at the end in LTR and RTL.
- [X] T011 Write `AppPasswordField` in `lib/core/widgets/app_password_field.dart` and export it
  from `lib/core/widgets/widgets.dart` (shared-components). Parameters: `label`, `controller`,
  `hint`, `helperText`, `errorText`, `enabled`, `textInputAction`, `onChanged`, `onSubmitted`,
  `focusNode`, `autofillHints`.
  - It owns its visibility and starts hidden.
  - The eye toggle is an icon button with a 48 × 48 target, labelled
    `l10n.authShowPassword` / `l10n.authHidePassword`.
  - `autocorrect: false`, `enableSuggestions: false`; the value is never trimmed.
  - Test `test/core/widgets/app_password_field_test.dart` (CTS): toggle, labels, error, disabled,
    RTL eye position, 360 × 640 × 1.3.
  - Add specimens to `lib/app/dev/gallery/sections/fields_section.dart`.

### Fixtures

- [X] T012 [P] Create `test/fixtures/api/auth/README.md`. It says where each fixture came from
  (the two `api-samples-2026-10-26*.json` files, with dates) and how values are masked.
- [X] T013 Create the fixtures in `test/fixtures/api/auth/`, in the `{status, headers, body}`
  shape of `test/fixtures/api/core/` with lower-case header names. Copy each body from the
  masked samples **unchanged**:
  - `login_validation_400.json`, `login_invalid_credentials_400.json`,
    `create_validation_400.json` and `logout_no_token_302.json`, from
    `specs/003-auth-session/api-samples-2026-10-26.json`;
  - `login_success_200.json` (step 3), `login_wrong_password_400.json` (step 4),
    `logout_with_token_302.json` (step 5), `create_email_taken_400.json` (step "1 (= 2)") and
    `create_success_200.json` (step C1), from `api-samples-2026-10-26-account.json`.
  - In `login_success_200.json`, keep the masked token as it is. Its payload decodes to the real
    claim names, with `exp` 4102531200 and the fake GUID. Set `data.expiration` to
    `2100-01-02T00:00:00Z`, the same instant as the token's `exp` 4102531200 (research R4 says the
    two match), so tests don't depend on the capture date and the `exp` fallback test is real.
  - No fixture has `_provisional`: all are captured.

### Domain (`features/auth/domain/`)

- [X] T014 [P] Write the entities in `features/auth/domain/entities/` (data-model §1), with
  tests in `test/features/auth/domain/entities/`:
  - `student.dart`: `Student(firstName, lastName, email)`, Equatable.
  - `session.dart`: `Session(token, userId, expiresAt, student)` with
    `bool isExpiredAt(DateTime now) => expiresAt != null && !now.isBefore(expiresAt!)`. Its
    `toString` never prints the token or the student.
  - `sign_in_attempts.dart`: `SignInAttempts(failures, waitUntil)` with `remaining(now)` and
    `isWaiting(now)`, plus the constants `maxFailures = 5` and `wait = Duration(seconds: 30)`.
    "`failures` 0–4; set `waitUntil` when `failures` reaches 5, then `failures` → 0."
- [X] T015 [P] Write the sealed outcomes in `features/auth/domain/entities/` (data-model §1):
  `sign_in_outcome.dart` (`SignedIn(Session) | InvalidCredentials | TooManyAttempts`),
  `create_account_outcome.dart`
  (`AccountCreated(Session) | EmailAlreadyUsed | CreatedButSignInFailed(email)`) and
  `launch_state.dart` (`SignedInAtLaunch(Session) | ExpiredAtLaunch | GuestAtLaunch |
  SignedOutAtLaunch(onboardingSeen)`). Also write the params `SignInParams(email, password)` and
  `CreateAccountParams(firstName, lastName, email, phoneE164, password)` in
  `features/auth/domain/entities/auth_params.dart`. Equality tests in the matching test folder.
- [X] T016 Write the contracts `features/auth/domain/repositories/auth_repository.dart` and
  `auth_preferences_repository.dart`, exactly as in data-model §2: `signIn`, `createAccount`,
  `signOut`, `restoreSession`, `expireSession`, `sessionExpired`, `isReturningStudent`,
  `currentStudent`; `continueAsGuest`, `leaveGuestMode`, `markOnboardingSeen`, `readAttempts`,
  `recordFailure(DateTime now)`, `clearAttempts`.
- [X] T017 Write the 11 use cases in `features/auth/domain/usecases/`, one public `call` each,
  on 001's `UseCase` / `StreamUseCase` (`lib/core/usecase/usecase.dart`), as listed in
  data-model §3. Tests with mocktail in `test/features/auth/domain/usecases/`, one file per use
  case. In particular:
  - `SignInUseCase`: on `SignedIn`, calls `leaveGuestMode` and `clearAttempts`; on
    `InvalidCredentials`, calls `recordFailure(now)`; on any `Failure` or `TooManyAttempts`,
    changes no attempt state. Time comes from an injected `DateTime Function() now`.
  - `CreateAccountUseCase`: on `AccountCreated`, calls `leaveGuestMode`.
  - The rest pass straight through.

### Data (`features/auth/data/`)

- [X] T018 [P] Write the request DTOs in `features/auth/data/models/`, with
  `@JsonSerializable(createFactory: false)` (data-model §4), then run `build_runner`:
  - `login_request_model.dart`: `email`, `password`, `deviceToken` (nullable, always `null` in
    003, FR-015), serialised with `includeIfNull: true`;
  - `create_account_request_model.dart`: `email`, `userName`, `firstName`, `lastName`,
    `password`, `phoneNumber`, `userType` (= `2`), built from `CreateAccountParams`.
    `userName` = `email` (already trimmed and lower-cased). `AddUserExternalDto` has
    `additionalProperties: false`: no other key.
  - Tests in `test/features/auth/data/models/`: the exact key sets match Swagger's
    `LoginRequest` and `AddUserExternalDto`; `userType` is `2`; the password is sent as given.
- [X] T019 [P] Write the response DTOs in `features/auth/data/models/` (freezed +
  json_serializable, data-model §4):
  - `login_response_model.dart`: `token`, `expiration` (`DateTime`, parsed with its offset) and
    `user`;
  - `login_user_model.dart`: `id`, `role`, `firstName`, `lastName`, `phoneNumber?`, `email`,
    `referralCode?`. `toEntity()` builds `Session` and `Student` with trimmed names and a
    lower-cased email. `role`, `phoneNumber` and `referralCode` don't reach the entity;
  - `create_account_response_model.dart`: `id`, `userName`, `email`.
  - Parsing tests in `test/features/auth/data/models/` against `login_success_200.json` and
    `create_success_200.json`, through 001's `ApiResponseParser` (envelope `data`).
- [X] T020 [P] Write the helpers in `features/auth/data/datasources/` (research R4 and R7):
  - `jwt_claims.dart`: `int? readExpSeconds(String token)` and `String? readUserId(String
    token)` (the `…/nameidentifier` claim), base64url with padding, `dart:convert` only. Returns
    `null` on any malformed input and never throws.
  - `student_marker.dart`: `String studentMarker(String userId)`, FNV-1a 64-bit over the UTF-8
    bytes of the lower-cased id, 16 lower-case hex digits.
  - Tests in `test/features/auth/data/datasources/`: the fixture token gives `exp` 4102531200 and
    the fake GUID; garbage, two segments and bad base64 give `null`; known FNV-1a-64 vectors
    (`""` → `cbf29ce484222325`, `"a"` → `af63dc4c8601ec8c`).
- [X] T021 Write `features/auth/data/datasources/auth_remote_data_source.dart` (data-model §4)
  on 001's `ApiClient` and the `ApiEndpoints` constants `authLogin`, `authCreate`, `authLogout`:
  - `login(LoginRequestModel)` → `LoginResponseModel`;
  - `create(CreateAccountRequestModel)` → `CreateAccountResponseModel`;
  - `logout(String token)` posts the body `""` with `headers: {'Authorization': 'Bearer
    $token'}` and returns nothing.
  - Typed 001 exceptions pass through. Tests in
    `test/features/auth/data/datasources/auth_remote_data_source_test.dart` with
    `fake_http_client_adapter.dart` and every T013 fixture: 200s parse; the 400 wrappers become
    `ServerException(400, …)`; the problem details become `ValidationException` with their keys;
    the 302s become `UnknownException`.
- [X] T022 Write `features/auth/data/datasources/auth_local_data_source.dart` over
  `SecureStorageService` and `PreferencesService` (data-model §5). It provides:
  - `saveSession(Session)`: the token, `user_id`, and `session_details` as JSON
    `{firstName, lastName, email, expiresAt}` with `expiresAt` in ISO 8601 UTC or `null`;
  - `readSession()`, which returns `null` when the token is missing or any read throws;
  - `clearSession()` (→ `clear()`), `clearEverything()` (→ `clearAll()`), the marker
    read/write/delete, and the T007 prefs.
  - Tests in `test/features/auth/data/datasources/auth_local_data_source_test.dart`: a round
    trip; a corrupt `session_details` with a readable token still gives a session with an empty
    `Student` (data-model §6); a throwing storage gives `null`.
- [X] T023 Write `features/auth/data/repositories/auth_repository_impl.dart` for **sign-in, create
  account and current student** (`signIn`, `createAccount`, `currentStudent`; the other methods
  come in their stories). Mapping, per research R2 and R3:
  - Login 200 → save the session → `SessionExpiredNotifier.reset()` (001's latch, so the next
    expiry is heard) → `SignedIn`. The create path saves through the same method.
  - Login `ServerException(400)` (any non-validation 400) → `InvalidCredentials`. The message is
    **not** compared.
  - Login 429 → `TooManyAttempts`.
  - `ValidationException` → `ValidationFailure`. Network, timeout, other server errors and
    unknown errors → their core `Failure`s.
  - `createAccount`: create → then `login` with the same email and password → save →
    `AccountCreated`. The follow-up login failing for any reason → `CreatedButSignInFailed(email)`.
    A create `ServerException(400)` whose message, lower-cased, contains `"already exists"` and
    also `"email"` or `"user"` → `EmailAlreadyUsed`. Any other create 400 wrapper →
    `ServerFailure(400, …)`. Problem details → `ValidationFailure` (keys kept for the page).
  - Never throws.
  - Tests in `test/features/auth/data/repositories/auth_repository_impl_test.dart`: every branch,
    using the fixtures (`login_wrong_password_400` and `login_invalid_credentials_400` both give
    `InvalidCredentials`, SC-009) and a synthetic 429.
- [X] T024 Write `features/auth/data/repositories/auth_preferences_repository_impl.dart` over the
  local data source. `recordFailure(now)` increments `sign_in_failures`; on reaching 5 it writes
  `sign_in_wait_until = now + 30 s` and resets the count to 0. `readAttempts()` clears an end
  time that has passed. Tests in
  `test/features/auth/data/repositories/auth_preferences_repository_impl_test.dart` with a fixed
  clock.
- [X] T025 Write `lib/app/di/auth_dependencies.dart` with `registerAuthDependencies(GetIt sl)`
  (CLAUDE.md v1.11 §4: feature DI files live in `app/di/`), and call it from
  `configureDependencies` in `lib/app/di/injection.dart`. Datasources,
  repositories and use cases are lazy singletons; `AuthBloc`, `SignInCubit` and `SignUpCubit`
  are factories as they are added. Register `DateTime Function()` as `DateTime.now` once, unless
  001 already has a clock. Extend `test/app/di/injection_test.dart`.

### Global session and routing

- [X] T026 Write `AuthBloc` in `features/auth/presentation/bloc/auth_bloc.dart`,
  `auth_event.dart` and `auth_state.dart` (freezed, data-model §7). The **states** are complete
  now: `unauthenticated({UnauthReason reason = none, String? prefillEmail})` with
  `UnauthReason { none, signedOut, expired, accountCreated }`, `guest()`, and
  `authenticated({required Student student, bool isNewAccount = false, bool returnAllowed = true})`,
  plus the getters `isSignedIn`, `isGuest` and `student`. The **events** for now are
  `signedIn(Session)`, `accountCreated(Session)`, `createdButSignInFailed(email)` and
  `welcomeAcknowledged`, with the transitions in data-model §7. The bloc depends on use cases
  only (CLAUDE.md §4); the expiry latch is reset by the repository when it saves a session
  (T023). Every handler checks the current state
  first, so a repeat does nothing. The constructor takes `required AuthState initial`. Tests with
  `bloc_test` in `test/features/auth/presentation/bloc/auth_bloc_test.dart`.
- [X] T027 [P] Add the auth routes to `lib/app/router/app_routes.dart` (auth-routing "Routes
  added"): `welcome` `/welcome`, `howItWorks` `/welcome/how-it-works`, `signUp` `/sign-up`,
  `accountCreated` `/account-created`, `signIn` `/sign-in`, `forgotPassword`
  `/forgot-password`. Also add the query keys `from`, `reason` (value `expired`) and `step`.
  Extend `test/app/router/app_routes_test.dart`.
- [X] T028 [P] Write `lib/app/router/route_access.dart`: `enum RouteAccess { public, guestAllowed,
  accountOnly }` and `RouteAccess accessOf(String path)`. Auth routes are `public`. The four tab
  roots are `guestAllowed`. Anything not in the table, including `/account-created`, is
  `accountOnly`. Add `bool isValidReturnPath(String? from, RouteMatcher matches)`. It is true only
  when all of these hold:
  - `from` parses as a URI with no scheme and no host;
  - it isn't an auth route and isn't `/account-created` (that would make rule 3 loop);
  - `matches(from)` is true. `RouteMatcher` is `bool Function(String path)`; the guard passes
    one that asks go_router's configuration
    (`GoRouter.of(context).configuration.findMatch(Uri.parse(path))` has no error). A path with
    no route is dropped (US4 #3).

  Test `test/app/router/route_access_test.dart` with a fake matcher.
- [X] T029 Write `lib/app/router/auth_refresh.dart` (a `ChangeNotifier` that notifies on
  **every** new `AuthBloc` state, data-model §9, and cancels its subscription in `dispose`) and
  `lib/app/router/onboarding_status.dart` (an in-memory `bool seen`, with `markSeen()`). Tests in
  `test/app/router/`.
- [X] T030 Write `lib/app/router/auth_guard.dart`, implementing 001's `RouteGuard`
  (auth-routing "Guard rules"). Implement rules 1, 2, 3, 4, 7 and 10 now; the others arrive with
  their stories:
  - rule 3 sends to `from` when `isValidReturnPath(from, matcher)` and `returnAllowed`, else
    `/explore`. The matcher is built from the `GoRouterState`'s router configuration;
  - rule 10 sends to `/sign-in`.
  Constructor: `AuthGuard({required AuthState Function() authState, required OnboardingStatus
  onboarding, required bool isDevFlavor})`. Test `test/app/router/auth_guard_test.dart`, one test
  per rule (a table-driven test is fine).
- [X] T031 Wire the session into the app:
  - `lib/app/bootstrap.dart` creates `AuthBloc(initial: const AuthState.unauthenticated())` and
    `OnboardingStatus(seen: await isOnboardingSeen())`. US3 replaces the initial state.
  - It passes `guards: [AuthGuard(...)]` and `refreshListenable: AuthRefresh(authBloc)` to
    `AppRouter.create`.
  - `lib/app/app.dart` provides `AuthBloc` next to `LocaleCubit` in the `MultiBlocProvider`,
    replacing 002's comment.
  - `lib/app/router/app_router.dart` puts the auth routes on the **root navigator**, outside the
    shell. Their pages are temporary `AppEmptyState` stubs until their stories.
  - Update `test/app/app_boot_test.dart` and `test/app/router/app_router_test.dart`: the app boots
    and a cold start with no session lands on `/sign-in`. Seed `onboarding_seen = true` in these
    tests, so they still hold once T067 sends a first launch to `/welcome`.

**Checkpoint**: domain, data and blocs ≥ 80 % coverage
(`dart run tool/check_coverage.dart`). The app boots to a Sign in stub.

---

## Phase 3: User Story 2 — Sign in (Priority: P1) 🎯 MVP

**Goal**: a returning student signs in with email and password and lands in the shell. Wrong
credentials get one message, five in a row start a 30-second wait, and "Forgot password?" opens
a placeholder.

**Independent Test**: launch the dev flavor and sign in with `student@example.com` or
`student+003@example.com` (password in `env/capture.json`) → Explore. A wrong password and an
unknown email show the same message, and the password is cleared. After 5 failures the button
counts down 30 s, and the wait survives a relaunch.

- [X] T032 [P] [US2] Write the formz inputs `EmailInput` and `RequiredPasswordInput` in
  `features/auth/presentation/bloc/email_input.dart` and `required_password_input.dart` (research
  R10, data-model §8):
  - `EmailInput` errors are `empty`, `invalid` and `tooLong` (> 254). `normalized` = trimmed and
    lower-cased. Use a simple `local@domain.tld` pattern with no spaces.
  - `RequiredPasswordInput` has the error `empty` and is never trimmed.
  - Tests in `test/features/auth/presentation/bloc/`: spaces and capitals, 254 vs 255
    characters, Arabic text rejected as an email.
- [X] T033 [P] [US2] Write `AppLanguagePill` in `lib/core/widgets/app_language_pill.dart` and
  export it (shared-components): a globe icon and a label, a `lineStrong` border, full radius,
  48 minimum height. Its semantics are `l10n.languageSwitchLabel` plus the target language.
  - Test `test/core/widgets/app_language_pill_test.dart` (CTS).
  - Add a specimen to `lib/app/dev/gallery/sections/nav_bars_section.dart`.
  - Done 2026-10-26: the semantic label is `switchLanguageLabel` ("Switch language"), then the
    target language. `languageSwitchLabel` ("App language") names the settings row, not the
    action.
- [X] T034 [P] [US2] Write `AppStepHeader` in `lib/core/widgets/app_step_header.dart` and export
  it (shared-components): `AppStepHeader({VoidCallback? onBack, int? step, int? total})`.
  - A back control, mirrored in RTL. When `step` and `total` are given, it also shows the
    `l10n.stepCounter` text and an `AppProgressSegments` line.
  - Test `test/core/widgets/app_step_header_test.dart` (CTS).
  - Add a specimen to `nav_bars_section.dart`.
  - Done 2026-10-26: the line is the header's own single navy fill on a Line-coloured track
    (new token `AppSizes.stepProgress`, 4), not `AppProgressSegments`, which is the
    multi-colour tracker. The back control is a 44 Ghost circle, as in A.2 and A.3.
- [X] T035 [US2] Write `SignInCubit` and `SignInState` in
  `features/auth/presentation/bloc/sign_in_cubit.dart` and `sign_in_state.dart` (freezed,
  data-model §8). Dependencies: `SignInUseCase`, `GetSignInAttemptsUseCase`,
  `GetConnectivityStatusUseCase` and `DateTime Function() now`: use cases only, never
  `ConnectivityService` (CLAUDE.md §4; analyze C1).
  - First write `lib/core/connectivity/get_connectivity_status_usecase.dart`:
    `GetConnectivityStatusUseCase extends UseCase<ConnectivityStatus, NoParams>`, returning
    `ConnectivityService.currentStatus()`, next to 001's `watch_connectivity_usecase.dart`.
    Register it as a lazy singleton in `registerConnectivityDependencies`
    (`lib/app/di/injection.dart`). Test
    `test/core/connectivity/get_connectivity_status_usecase_test.dart`.
  - Register `SignInCubit` as a factory in `registerAuthDependencies`.
  - State: `email`, `password`, `touched`, `passwordVisible`, `status`
    (`FormzSubmissionStatus`), `error` (`invalidCredentials`, `tooManyAttempts`, `offline`,
    `timeout`, `server`, `unknown`), `waitRemaining` (`Duration?`), `banner` (`expired` or
    `accountCreated`), and `session` (`Session?`, set on success, memory only, read by the page
    for `AuthEvent.signedIn`).
  - Override `toString` on the state to print only `status`, `error` and `waitRemaining`.
    freezed's generated `toString` would print the email, the password and the token
    (FR-037). Test it.
  - `init({SignInBanner? banner, String? prefillEmail})` reads the attempts. If it is waiting,
    it starts a `Timer.periodic(1 s)` that updates `waitRemaining` and stops at zero.
  - `submit()`:
    - ignored while `inProgress` or waiting;
    - marks all inputs touched and stops if any is invalid;
    - offline → `error: offline`, nothing sent;
    - otherwise `inProgress` → the use case → the outcome. On `InvalidCredentials`, clear the
      password (FR-013) and re-read the attempts, which may start the wait. `SignedIn` →
      `success`; the bloc event is sent by the page.
  - `close()` cancels the timer.
  - Tests `test/features/auth/presentation/bloc/sign_in_cubit_test.dart` (bloc_test, fake clock,
    `fakeAsync`):
    - 10 rapid `submit()` calls send 1 request (SC-006);
    - the 5th failure starts a 30 s wait;
    - a new cubit created during the wait still waits (SC-012);
    - offline sends nothing;
    - the password is cleared after a wrong attempt.
  - Done 2026-10-26:
    - no `passwordVisible` field: `AppPasswordField` owns its visibility (T010);
    - added `fieldLeft(field)`: a field is marked touched when it loses focus, so errors
      show after leaving a field, not on the first key;
    - the timer tests use `testWidgets` with a manual clock and `tester.pump`, since
      `fake_async` is only a transitive dependency and adding it needs approval;
    - a synchronous guard is set before the first await, so rapid taps can't race the
      connectivity check; the countdown is computed from `waitUntil - now()` on each tick.
- [X] T036 [P] [US2] Write `ForgotPasswordPlaceholderPage` in
  `features/auth/presentation/pages/forgot_password_placeholder_page.dart` (FR-014):
  `AppScaffold` with a back app bar, and `AppEmptyState` with `forgotPasswordTitle` /
  `forgotPasswordPlaceholderBody`. Route it at `/forgot-password` in `app_router.dart`.
  Test in `test/features/auth/presentation/pages/` (PTS 1 and 3).
  - Done 2026-10-26: the back bar is `AuthTopBar.back` (the same `AppStepHeader` back as the
    other auth screens) rather than `AppAppBar.back`, to match A.5's top row.
- [X] T037 [US2] Write `SignInPage` in `features/auth/presentation/pages/sign_in_page.dart`,
  with page-private parts in `features/auth/presentation/widgets/` (A.5 and A.10). The route
  builder creates the cubit with `getIt` and calls
  `init(banner: …, prefillEmail: …)` from `AuthState` and the `reason` query (contracts:
  prefill only from the bloc state, never from the URL).
  - Top row:
    - when `GoRouter.of(context).canPop()` is false → `AppLanguagePill`, toggling `LocaleCubit`
      (FR-032; typed values stay);
    - when it is true → `AppStepHeader(onBack: pop)`.
  - Banners: `AppBanner.tint` with the clock icon, `signInExpiredBannerTitle` and
    `signInExpiredBannerBody` for `expired`; the
    `signInAccountCreatedBanner` for `accountCreated`. Each shows once; leaving the screen
    doesn't bring it back.
  - Fields: email (`AutofillHints.email`, `TextInputAction.next`) and `AppPasswordField`
    (`AutofillHints.password`, `done` → submit).
  - Below the fields: "Forgot password?" pushes `/forgot-password`. The error text appears above
    the button.
  - `AppButton.primary`:
    - `isLoading` while in progress;
    - disabled while waiting, with the `signInWaitCountdown` label inside a
      `Semantics(liveRegion: true)` (FR-044).
  - "Create an account" does `pushReplacement` to `/sign-up`, keeping `from`.
  - `PopScope` ignores back while in progress.
  - On `success`, add `AuthEvent.signedIn(state.session!)`, with a comment that success always
    carries the session; the guard routes on.
  - Leave a `SizedBox.shrink()` slot for "Continue as guest" (US8 fills it).
  - Route it at `/sign-in` in `app_router.dart`, replacing the T031 stub.
  - Test `test/features/auth/presentation/pages/sign_in_page_test.dart` (PTS):
    - root mode shows the pill and no back; pushed mode the reverse;
    - the expired banner appears;
    - a wrong password shows one message and an empty password field;
    - the countdown is disabled and announced;
    - the language switch keeps the values.
  - Done 2026-10-26:
    - `AppScaffold` gained a `background` colour (the auth screens are white, A.5);
    - new typography role `authTitle` (30, extra bold, boosted in Arabic) for "Welcome back";
    - new shared component `AppTextLink` (raspberry text link with a 48 target) for "Forgot
      password?", with a gallery specimen in `buttons_section.dart` and a CTS test;
    - the keyboard (FR-035): on focus and on `didChangeMetrics` the page calls the new
      `core/utils/reveal_above_keyboard.dart`, which scrolls as little as possible to keep the
      button and the focused input in view, and the field's label too when there is room;
    - `isRoot` is passed in by the route (`!router.canPop()`), so the page doesn't read the
      router; the guest slot is a comment, not a `SizedBox.shrink()`;
    - test helpers: `pumpRouterApp` takes a `wrap` for the global blocs, and the route stub
      lost its unused `devEntry` parameter.
    - "each banner shows once": the route sends the new `AuthEvent.signInNoticeShown` once
      the cubit has the banner, which resets `unauthenticated(expired | accountCreated)` to
      `unauthenticated()` (data-model §7). Tested in `auth_bloc_test.dart`, and in
      `app_router_test.dart` for Sign in → Create account → Sign in with each banner.
- [X] T038 [US2] End-to-end sign-in test `test/features/auth/sign_in_flow_test.dart`: a full
  `App` with the real router, guard and bloc, and the fake HTTP adapter serving
  `login_success_200.json`. Sign in → `/explore`, and back doesn't return to Sign in. With
  `login_wrong_password_400.json`, you stay on Sign in with the message. The session is saved in
  a fake secure storage.
  - Done 2026-10-26: the storage is the harness's mocked `SecureStorageService` (writes
    verified) and the real `PreferencesServiceImpl` over mock shared preferences. The test also
    checks the request body: email trimmed and lower-cased, password untouched.

**Checkpoint**: US2 works on its own (quickstart §3 step 8, without the relaunch part).

Device check 2026-10-26, `ApplyUni_API_35` emulator, dev debug build against production:
- passed: step 8 without the relaunch (test account → Explore; back leaves the app) and step 4
  (5 failures → countdown; the wait is on disk and a relaunch inside it still counts down).
  Also passed: empty-field messages, the wrong-password message with the password cleared,
  offline (banner and message, no request sent), EN/AR with values kept, the RTL back on
  Forgot password, and 360 × 640 at 1.3 with the keyboard (field and button visible);
- the log has no email, password, phone or token. It logged the user `id` (a GUID), so the
  `Redactor` now hides GUIDs in text and `userId` / `user_id` keys (research R14);
- the password label slid half under the top bar when the page was scrolled before focus.
  Fixed: the reveal brings the label back when there is room. On a 360 × 640 phone at 1.3 with
  a status bar and a two-line error, there is no room and the label can still be cut;
- open: iOS simulator, a real Android device, Maro's design review.

---

## Phase 4: User Story 1 — Create a student account (Priority: P1)

**Goal**: a new student creates an account (first name, last name, email, phone with country
code, password), is signed in automatically and sees Account created, then the shell.

**Independent Test**: dev flavor, Sign in → "Create an account". Invalid values show messages
under their fields. An email that already has an account (`student@example.com`) gets the
"already exists" message pointing to Sign in. The country code starts on +20 and the sheet
searches in EN and AR. **Creating a new account on the server needs Maro's approval** (it creates
data on production). Otherwise check the success path with the T046 test.

- [X] T039 [P] [US1] Write the country helpers in `lib/core/utils/`, flat files (data-model §10),
  with tests in `test/core/utils/`:
  - `arabic_folding.dart`: `String foldArabic(String)`. It folds أ إ آ → ا, ى → ي and ة → ه,
    strips tatweel and diacritics, and drops a leading "ال" for **sorting** (a separate
    `sortKeyArabic`).
  - `country_option.dart`: `CountryOption(iso, dialCode, nameEn, nameAr)`, Equatable, and
    `name(Locale)`.
  - `country_catalog.dart`: `CountryCatalog.load(AssetBundle)` reads `assets/data/countries.json`
    once. The dial code comes from `phone_numbers_parser`'s metadata. It provides `all(Locale)`,
    sorted by name in the active language (Arabic with `sortKeyArabic`), `search(query, Locale)`
    matching the folded name, the ISO code or the dial-code digits (a leading `+` and `00` are
    ignored), `byIso` and `defaultCountry` (EG, +20).
  - `load_countries_usecase.dart`: `LoadCountriesUseCase extends UseCase<CountryCatalog,
    NoParams>`. It loads the catalog once and caches it, so cubits never touch the asset bundle
    or the catalog's loader (CLAUDE.md §4; analyze C1). Register it, and `CountryCatalog`'s
    loader, as lazy singletons in `registerAuthDependencies`.
  - `phone_rules.dart`: `bool isValid(String iso, String input)`, `String? toE164(String iso,
    String input)` and `int digitCountWithCode(...)`, on
    `PhoneNumber.parse(input, callerCountry: IsoCode.values.byName(iso))`, with the parsed
    country code required to equal the selected one (amended 2026-10-27, approved by Maro;
    `destinationCountry` read a pasted "+971 …" as Egyptian). It rejects letters and accepts
    Eastern Arabic digits, spaces, dashes and brackets, drops Egypt's leading 0, and recognises a
    pasted `+20 …`.
  - Tests: "010 1234 5678" with EG → `+201012345678`; "٠١٠١٢٣٤٥٦٧٨" → the same; "+20 10 1234
    5678" → the same, not doubled; letters → invalid; searching "مصر", "egy", "20" and "+20"
    finds Egypt; أ/ا folding.
  - Done 2026-10-27:
    - `PhoneRules` parses with `callerCountry` and then requires the parsed country code to
      match the selected one (data-model §10). The task first said `destinationCountry`, which
      silently read a pasted "+971 …" as Egyptian; Maro approved the change on 2026-10-27 and
      the text above is amended. Letters make the number invalid instead of being dropped.
    - `sortKeyArabic` drops a leading bare «ال» (so «ألبانيا» sorts under أ, after «أفغانستان»).
      English sorting and search fold Latin accents ("aland" finds Åland).
    - `LoadCountriesUseCase` returns `CacheFailure` when the asset can't be read, and forgets
      the failed load so the next call tries again. The loader is registered only when a test
      hasn't registered its own.
- [X] T040 [P] [US1] Write `lib/core/config/app_links.dart`, holding the Terms
  (`https://abeereducation.com/terms`) and Privacy Policy
  (`https://abeereducation.com/privacy-policy`) URLs, the same in both languages (FR-010). Doc
  comment: change them here only.
  - Done 2026-10-27. Nothing opens these URLs in tests; whether the pages exist is for Maro's
    review.
- [X] T041 [P] [US1] Write `AppCountryCodeSheet` in `lib/core/widgets/app_country_code_sheet.dart`
  and export `showAppCountryCodeSheet<T>` and `AppCountryItem<T>` (shared-components, A.13).
  - A tall sheet at about 90 % of the height, with a title, a close X labelled
    `actionClose` (002's key, reused by T005), and a ghost search field.
  - A "Selected" row with a check, then "All countries".
  - Search results replace the list; no results → `AppEmptyState`.
  - Dial codes are shown LTR. Returns the picked value, or `null`.
  - Test `test/core/widgets/app_country_code_sheet_test.dart` (CTS, plus search and selection).
  - Add a specimen to a new `lib/app/dev/gallery/sections/sheets_section.dart`, registered in
    the gallery's section list (T056 adds the confirm sheet to it): a still preview of the sheet
    that ignores touches, and a button that opens the real one.
  - Done 2026-10-27:
    - "no results" takes `noResultsTitle` + `noResultsBody` (new key
      `countrySheetNoResultsTitle`), because `AppEmptyState` has a title and a body; contract
      updated.
    - New tokens `AppSizes.sheetHandleWidth/Height` (36 × 5) for the grabber (data-model §11).
    - Private parts in `core/widgets/src/`: `sheet_handle.dart`, `country_search_field.dart`,
      `country_sheet_entry.dart`, `country_row.dart`. The rows are built lazily.
    - The gallery's Sheets section shows the sheet inline at 60 % of the screen, inside
      `IgnorePointer` and `ExcludeSemantics` (its list would catch the gallery's drags, and its
      close button would pop the gallery), plus a button that opens the real, interactive
      sheet. An interactive inline specimen broke the gallery's scroll test.
- [X] T042 [P] [US1] Write the formz inputs in `features/auth/presentation/bloc/`, with tests
  (research R10, data-model §8):
  - `name_input.dart`: errors `empty` and `tooLong`, "required after trimming, at most 50
    characters, any script". "Al-Sayed", "O'Brien" and "ليلى" are valid.
  - `phone_input.dart`: value `PhoneValue(iso, digits)`, pure `EG` / `''`. Errors `empty`,
    `invalid` (per `phone_rules`) and `tooLong` ("at most 15 digits including the country
    code").
  - `new_password_input.dart`: errors `tooShort` (< 6) and `tooLong` (> 100), never trimmed.
    Phase 4's follow-up added `weak` and `PasswordRule` (the server's rules; see the device
    check after the Phase 4 checkpoint).
  - Done 2026-10-27. Lengths count UTF-16 code units, as .NET does. `PhoneInput` checks
    `tooLong` before `invalid`, and its value's `toString` hides the digits.
- [X] T043 [US1] Write `SignUpCubit` and `SignUpState` in
  `features/auth/presentation/bloc/sign_up_cubit.dart` and `sign_up_state.dart` (data-model §8).
  Dependencies: `CreateAccountUseCase`, `GetConnectivityStatusUseCase` and
  `LoadCountriesUseCase`: use cases only (analyze C1). Register it as a factory in
  `registerAuthDependencies`.
  - State (amended 2026-10-27, approved by Maro): `firstName`, `lastName`, `email`, `phone`,
    `password`, `touched`, `status`, `serverFieldErrors` (`Set<SignUpField>`), `generalError`
    (`offline`, `timeout`, `server`, `unknown`, `rejected`), `emailTaken`, `country`, and the
    outcome fields read by the page: `session` (`Session?`, on `AccountCreated`) and
    `createdEmail` (`String?`, on `CreatedButSignInFailed`), both memory only.
  - Override `toString` to print only `status`, `generalError` and `emailTaken` (FR-037). Test it.
  - `init()` loads the catalog through `LoadCountriesUseCase`; the country starts on EG. The
    page builds the sheet's items from the catalog in the state.
  - `selectCountry` revalidates the phone.
  - Editing a field clears its server error, and `emailTaken` for the email.
  - `submit()`:
    - ignored while in progress;
    - marks everything touched and stops if anything is invalid;
    - offline → nothing sent;
    - otherwise sends trimmed names, the normalised email, `toE164` for the phone, and the
      password as typed.
  - Outcome mapping:
    - `AccountCreated` → success;
    - `EmailAlreadyUsed` → `emailTaken`;
    - `CreatedButSignInFailed` → `success` with `createdEmail` set and no `session`;
    - `ValidationFailure` keys go to fields, case-insensitively (`FirstName`, `LastName`,
      `Email`, `UserName` → email, `PhoneNumber` → phone, `Password`), others →
      `generalError: rejected`.
  - Tests `test/features/auth/presentation/bloc/sign_up_cubit_test.dart`:
    - SC-006 (10 taps → 1 request);
    - "010 1234 5678" is sent as `+201012345678`;
    - an email with spaces and capitals is sent trimmed and lower-cased;
    - the `create_validation_400` keys map to fields;
    - the email-taken path.
  - Done 2026-10-27. Three points differed from the first text and were approved by Maro on
    2026-10-27, so the text above is amended (data-model §8):
    - no `passwordVisible`: `AppPasswordField` owns it, as on Sign in;
    - `serverFieldErrors` is a `Set<SignUpField>`: a rejected field shows `errorFieldRejected`,
      never the server's text;
    - `CreatedButSignInFailed` is `success` with `createdEmail` set, not a distinct status;
    - editing a field also clears `generalError` and turns a failure back to `initial`. A
      validation reply with no keys, or any key not on the form, is `rejected`.
- [X] T044 [US1] Write `SignUpPage` in `features/auth/presentation/pages/sign_up_page.dart`,
  with parts in `features/auth/presentation/widgets/` (A.3; `consent_line.dart` and others).
  - Header: `AppStepHeader`, showing `step: 3, total: 3` only when the `step=3` query is present
    (plan assumption), and back when it can pop.
  - Fields, in the design's order: first name, last name, email, then `AppPhoneField`, whose
    country code opens `showAppCountryCodeSheet` with `CountryCatalog` items. The code is
    isolated LTR.
  - `AppPasswordField` with `AutofillHints.newPassword`.
  - Field messages show only once a field has been left or after a submit (FR-008).
  - A failed submit moves focus to the first invalid field.
  - Consent line (FR-010): `signUpConsent` with tappable `signUpConsentTerms` /
    `signUpConsentPrivacy` spans. They call `launchUrl(…, mode: LaunchMode.inAppBrowserView)`
    with `AppLinks`; a failed launch shows `linkOpenFailed`, and the values stay.
  - Email taken → `signUpEmailTaken` under the email field, with a `signUpEmailTakenAction` link
    to Sign in.
  - `createdEmail` set → `AuthEvent.createdButSignInFailed(createdEmail)`, then `pushReplacement`
    to `/sign-in`, keeping `from` (auth-routing nav table).
  - "Already have an account? Sign in" → `pushReplacement` to `/sign-in`, keeping `from`.
  - Back is ignored while in progress. Success → `AuthEvent.accountCreated(state.session!)`.
  - Leave the "Continue as guest" slot for US8.
  - Route it at `/sign-up`.
  - Test `test/features/auth/presentation/pages/sign_up_page_test.dart` (PTS):
    - the messages' timing;
    - +20 by default;
    - the sheet changes the code;
    - email taken;
    - the consent links launch (mock the `url_launcher` platform with
      `UrlLauncherPlatform.instance` fake);
    - the "3 / 3" header only with `step=3`.
  - Done 2026-10-27:
    - Parts in `widgets/`: `sign_up_form_fields.dart`, `sign_up_submit.dart`,
      `consent_line.dart`, `pick_country_code.dart`, and two shared with Sign in:
      `auth_title.dart` (Sign in's private title moved there) and `auth_switch_line.dart`.
      `AuthTopBar.back` takes the step. `AppTextField` gained `onSubmitted`, so "next" on the
      email skips the country code box.
    - The consent links are `AppTextLink`s inside the sentence (`WidgetSpan`), so each keeps its
      48 target. A line that holds a link is 48 tall, taller than the design's 13 / 1.5 line;
      Maro kept it that way (2026-10-27).
    - Links open through an `openLink` callback the route passes
      (`launchUrl(url, mode: LaunchMode.inAppBrowserView)`). The page test fakes the callback;
      `app_router_test.dart` installs a fake `UrlLauncherPlatform.instance`
      (`test/helpers/fake_url_launcher.dart`) and checks the route launches both URLs in an
      in-app browser view, and that a refusal shows the message. That needs the dev dependency
      `url_launcher_platform_interface` ^2.3.2, approved by Maro on 2026-10-27. A launch that
      returns false or throws shows `linkOpenFailed` inline, in a live region; there is no
      snackbar component yet.
    - "Created but not signed in": the page adds the event, then opens Sign in only once
      `AuthBloc` holds `unauthenticated(accountCreated, email)`, since the event is handled
      asynchronously and Sign in reads the email from that state.
    - Back and "Sign in" are ignored while the request runs (`PopScope` covers system back).
    - The keyboard limit (PTS 1): at 360 × 640 × 1.3 with a 300 inset, the names and the email
      are too far above the button to share the screen with it, so the focused input wins
      (`revealAboveKeyboard`'s rule). The phone and the password do show with the button. At
      402 × 874 × 1.3 every field does; both are tested. Maro accepted this limit on
      2026-10-27 (PTS 1).
    - A router test checks `/sign-up?step=3` gives the page step 3, and `/sign-up` or another
      value none.
    - The router tests register a fake `SignUpCubit` and expect `SignUpPage` at `/sign-up`.
- [X] T045 [US1] Write `AccountCreatedPage` in
  `features/auth/presentation/pages/account_created_page.dart` (A.4):
  - `accountCreatedTitle(firstName)` and `accountCreatedSignedInAs(email)`, with the email
    isolated LTR;
  - "Start exploring" adds `AuthEvent.welcomeAcknowledged`;
  - no back control; `PopScope(canPop: false)`.
  - Route it at `/account-created`.
  - Add guard rule 2 to `auth_guard.dart`, with its test (`authenticated(isNewAccount: true)` →
    `/account-created?from=…`, everything else blocked). Check that `welcomeAcknowledged`
    re-runs the guard through `AuthRefresh` and lands on `/explore`, or on `from`.
  - Page test (PTS 1 and 3) in `test/features/auth/presentation/pages/`.
  - Done 2026-10-27:
    - The page reads the student from `AuthBloc` itself, so the route is `const
      AccountCreatedPage()`. The benefits card is `widgets/account_created_benefits.dart`:
      `AppCard(large)` with A.4's own rows (16 bold over 14), not `AppListRow` (15 over 13).
    - New token `AppSizes.successBubble` (72) and icon `AppIcons.listChecks` (U+E1CF, read from
      the bundled `lucide.ttf`); the check reuses `AppIconSizes.empty` (36). data-model §11.
    - Guard rule 2 already existed (T031). New router tests: a new account lands on Account
      created outside the shell, "Start exploring" opens Explore, and with `from=/saved` it
      opens Saved.
- [X] T046 [US1] End-to-end create test `test/features/auth/sign_up_flow_test.dart`. The fake
  adapter serves `create_success_200.json` then `login_success_200.json`:
  - Create account → Account created with the first name → Start exploring → `/explore`, and
    back can't return to the auth screens (FR-011).
  - `create_email_taken_400.json` → the message under the email field.
  - Create 200 then login 500 → Sign in with the email filled in and the account-created
    banner.
  - The request body the adapter received has `userType: 2` and `userName == email`.
  - Done 2026-10-27. The app boot is now shared with the sign-in flow test in
    `test/features/auth/auth_app_harness.dart`. The country list is the real asset, read
    through `rootBundle`. The login 500 is built inline (`FakeResponse(statusCode: 500)`), not
    saved as a fixture, since no such reply was captured. The test also checks the phone is
    sent as E.164 and the sign-in after it reuses the typed credentials.

**Checkpoint**: US1 and US2 both work; a new student can get from Create account to Explore.

Device check 2026-10-27, `ApplyUni_API_35` emulator, dev build against production, real account
creation approved by Maro (`student+004@example.com`, phone `01234567890`; the details are in
the gitignored `env/capture.json`):
- passed: Sign in → Create account; "next" walks first name → last name → email → phone (skipping
  the country code) → password, and "done" submits; +20 by default; create 200, then the
  automatic sign-in 200 → Account created ("You're in, Test", the email, the three benefits;
  matches A.4); system back stays on it; "Start exploring" → Explore; back there leaves the
  app; an edited field clears the error above the button;
- the device log has no email, password, phone digits, last name, token or user id;
- **found**: the server rejects a password with no non-alphanumeric character (400,
  `{"success":false,"message":"Passwords must have at least one non alphanumeric
  character.","data":null}`). The app only checks 6–100 characters, so it shows "Something went
  wrong on our side" (`errorServer`). Two submits with such a password created nothing
  (checked by signing in: "incorrect"). The account was then created with a password that has
  a symbol. **Resolved the same day** (follow-up below);
- expected for now: a relaunch opens Sign in, not Explore. Restoring the session is US3
  (phase 5);
- open: 360 × 640 on the device and iOS. The Terms and Privacy links and Maro's design review
  passed later the same day (below).

Follow-up 2026-10-27, the password rules (Maro: "Probe the rules, then match", and show the
rules as checkpoints while the password is entered):
- [X] Probe the server's rules, approved by Maro: one `Auth/create` per rule with a password
  missing only that rule (4 rejected, nothing created), then a 6-character password meeting
  all of them (accepted, creating `student+005@example.com`). Record in
  `api-samples-2026-10-27-password.json` (no passwords); fixtures
  `create_password_no_{symbol,digit,upper,lower}_400.json`, in the fixture README and the
  parsing list. Finding: ASP.NET Identity's defaults (research R10).
- [X] `NewPasswordInput` adds `weak` after `tooShort` and `tooLong`; `PasswordRule` with
  ASCII-only `isMetBy`, and `meets(rule)` (data-model §8). Tests for the four rejected
  passwords, the accepted 6-character one, and Arabic and accented characters.
- [X] `AuthRepositoryImpl.createAccount` maps a 400 whose message names the password to
  `ValidationFailure` on `Password`, so the cubit marks the password field
  (`errorFieldRejected`) and the server's text is never shown. Tested against the 4 fixtures.
- [X] `AppChecklist` in `core/widgets/` (A.14, drawn from the tokens; plan, Complexity
  Tracking), icons `AppIcons.circle` and `circleCheck`, a gallery specimen in Fields. Create
  account shows it under the password while the password is focused, filled in or in error,
  in place of A.3's helper line; a `weak` password shows `errorPasswordWeak`, focuses the
  field and sends nothing. Strings in both ARB files and `strings-for-review.md`.
- [X] Cubit and page tests updated to passwords that meet the rules; new tests for the
  checklist ticking, the weak error and the server's password reply.
- passed 2026-10-27, Maro on the `ApplyUni_API_35` emulator (dev profile build): the Terms and
  Privacy links, and his design review of phase 4 (A.14's checklist in EN and AR, the country
  sheet, the new icons and tokens, the gallery's sheet preview and checklist specimen).

---

## Phase 5: User Story 3 — Stay signed in (Priority: P1)

**Goal**: a saved, unexpired session opens the shell directly at launch. An expired one opens
Sign in with the expired message, and a damaged one counts as no session.

**Independent Test**: sign in, kill the app, relaunch → Explore, with Sign in never shown. With
a saved session whose `expiresAt` has passed (test only) → Sign in with the banner.

- [X] T047 [US3] Implement `restoreSession()` in `auth_repository_impl.dart` with the launch table
  from data-model §6:
  - token unreadable or missing → `GuestAtLaunch` if `guest_mode` is set, else
    `SignedOutAtLaunch(onboardingSeen: marker present || onboarding_seen)`;
  - token present and expired (by `expiresAt`, falling back to the token's `exp` through
    `jwt_claims`) → `clearSession()`, write the marker → `ExpiredAtLaunch`;
  - token present and valid → `SignedInAtLaunch(session)`. A missing expiry means valid
    (FR-021).
  - Any storage error → `clearSession()` → `SignedOutAtLaunch`. It never throws.
  - Tests in `auth_repository_impl_test.dart`: one per row, plus a corrupt `session_details`.
  - Done 2026-10-27. `AuthRepositoryImpl` takes the app's clock (`now`, the
    `DateTime Function()` DI already registers). An expiry equal to now counts as expired.
    The tests are in `auth_repository_restore_session_test.dart`, since the repository's test
    file was already over 400 lines. They cover each row, a failed clear and a failed marker
    write (logged by type only), and a corrupt `session_details` over the real local data
    source, with a valid and an expired token. Decisions, for Maro:
    - no token → the session keys are cleared on every such launch. The secure store reads an
      unreadable token as none, so this is how US3 #4's "it is cleared" holds;
    - an expired session with no user id writes no marker (nothing to compare with);
    - a failed clear or marker write on an expired launch starts signed out, so the expired
      message is lost. That is the task's "any storage error → SignedOutAtLaunch", as written.
- [X] T048 [US3] Restore the session before `runApp` in `lib/app/bootstrap.dart` (auth-routing
  "Bootstrap order"):
  - `launch = await RestoreSessionUseCase()()` runs after `localeCubit.init` and before
    `runApp`;
  - map it to `AuthBloc`'s initial state (data-model §7): `SignedInAtLaunch` →
    `authenticated(student)`, `ExpiredAtLaunch` → `unauthenticated(expired)`, `GuestAtLaunch`
    → `guest()` (US8 makes it reachable), `SignedOutAtLaunch` → `unauthenticated()`;
  - seed `OnboardingStatus` from `onboardingSeen`.
  - Add guard rule 8 for the launch case: `unauthenticated(expired)` + not public →
    `/sign-in?reason=expired`.
  - Test `test/app/app_boot_test.dart`: with a valid saved session, the **first** frame's route
    is `/explore` and no frame ever shows `SignInPage` (FR-017, SC-002). Also check the expired
    and corrupt cases.
  - Done 2026-10-27. The mapping is `SessionAtLaunch.from(launch)` in
    `lib/app/session_at_launch.dart` (tested in `test/app/session_at_launch_test.dart`).
    `OnboardingStatus` now comes from it, not from bootstrap reading `isOnboardingSeen()`. A
    signed-in, expired or guest launch counts as onboarding seen, since each needs Welcome
    behind it (data-model §7 names only the signed-out case). Rule 8 carries
    `from=<target>` as contracts/auth-routing.md has it; at launch the target is `/`. The
    task's text has no `from`, so the contract was followed. The boot test records every
    router location from the first frame and pumps 20 frames: with a saved session the first
    is `/explore` and none is Sign in. Expired → `/sign-in?reason=expired&from=%2F` with the
    banner; a damaged session (signed out) → Sign in with no banner.

**Checkpoint**: US3 works (quickstart §3 step 8, the relaunch part).

Device check 2026-10-27, `ApplyUni_API_35` emulator, dev profile build against production, a
fresh install (app data cleared), signed in with the test account from `env/capture.json`
(a sign-in, nothing created):
- passed: Sign in → Explore; a force-stop, then a cold launch → splash → Explore. A burst of
  16 screenshots across the launch shows no Sign in frame;
- the app data was cleared afterwards, so no session stays on the emulator;
- not checked on the device: an expired session (it needs a stored past expiry; covered by the
  repository and boot tests), iOS;
- found: a reinstall. Nothing cleared secure storage on the first launch after an install
  (`first_launch_done` was written but never read). On iOS the keychain outlives an
  uninstall, so a reinstalled app would have restored the old session. Resolved below.

Follow-up 2026-10-27 (Maro accepted T047 and T048's decisions and asked for the reinstall
wipe):
- [X] `restoreSession()` first checks `AuthLocalDataSource.isFirstLaunchDone()` (001's
  `first_launch_done`, set after the first frame). When it is unset, the secure store is wiped
  with `clearEverything()` (the session and the marker) before it is read. A failed wipe starts
  signed out, like any storage error. FR-018a in spec.md, data-model §6. Tests: the wipe runs
  before the read and nothing is restored, a later launch wipes nothing, a failed wipe.
  Not checked on an iOS device yet (no iOS run in 003 so far).

---

## Phase 6: User Story 4 — Protected areas (Priority: P1)

**Goal**: without a session, account-only screens open Sign in and are reopened after sign-in.
With a session, auth screens lead to the shell.

**Independent Test**: signed out, deep-link to an account-only test route → Sign in. Sign in →
that route. Signed in, deep-link to `/sign-in` → the shell.

- [X] T049 [US4] Finish the `from` handling in `auth_guard.dart` (auth-routing rules 3, 10 and
  11):
  - unauthenticated + account-only → `/sign-in?from=<target>`, **even before onboarding**
    (FR-027 wins over FR-031);
  - unauthenticated + guest-allowed → `/sign-in` with no `from`;
  - authenticated + an auth route → `from` when `isValidReturnPath(from, matcher)`, else
    `/explore` (FR-029). A path that matches no route, `/account-created`, an auth route or an
    external URL is never stored as `from` in the first place (rules 6, 8 and 11 check it too).
  - `from` survives Sign in ⇄ Create account `pushReplacement` and the Account created step
    (rule 2 keeps it).
  - Tests in `auth_guard_test.dart`. Add a dev-only, test-only account-only route through the
    test router; don't add a real route.
  - Done 2026-10-27. Rule 11 keeps the target, query included, when `isValidReturnPath`
    accepts it, so an unknown path or `/account-created` opens Sign in with no `from`. Notes:
    - the "even before onboarding" test passes because rule 9 doesn't exist yet. It stays as
      the check for T067: rule 9 must apply to guest-allowed routes only;
    - guests still get no return location: rule 6 is T062 (US8), so of "rules 6, 8 and 11",
      8 and 11 are done;
    - `from` across Sign in ⇄ Create account and back, then a sign-in, is checked over the
      real router in `app_router_test.dart`. That file's shared `location()` helper compares
      only the path, so this test reads the full URI. The older tests there never checked
      `from`;
    - `/dev` came out of the guard test's fake route table, so its prod row matches prod
      (where `/dev` has no route).
- [X] T050 [US4] Deep-link test `test/app/router/protected_routes_test.dart` with a test router:
  - `go('/some/account-only')` while signed out → Sign in → sign in → that path (SC-005);
  - a `from` for a path that doesn't exist → `/explore` (US4 #3);
  - `from=https://evil.example`, `from=/sign-up` and `from=/account-created` → dropped, with no
    redirect loop;
  - signed in → `go('/sign-in')` → `/explore`.
  - Done 2026-10-27, 11 tests over a router built in the test with the real `AuthGuard` and
    `AuthRefresh`. It also covers a deep link at launch (`initialLocation`, query kept), a
    protocol-relative `from=//evil.example/x`, and `from=/sign-in`.

**Checkpoint**: US4 works; SC-005 is covered.

Not checked on a device: the app has no deep-link entry yet (no Android intent filter for
VIEW links, no iOS URL scheme), so a link can't reach it from outside, and the app has no real
account-only route (the tabs are guest-allowed; T049 forbids adding one). The router tests are
the evidence until a later spec adds deep links.

---

## Phase 7: User Story 5 — Session ends while using the app (Priority: P2)

**Goal**: a 401 for the current token signs the student out once, clears their data, shows the
expired banner once, and after the same student signs in again, reopens the screen they were on.

**Independent Test**: signed in, Dev tools → "Simulate session expiry" → root Sign in with the
banner once. Sign in with the same account → Dev tools again. In tests: 5 parallel 401s → one
sign-out.

- [X] T051 [US5] Change `lib/core/network/interceptors/error_interceptor.dart` (network-changes
  §1):
  - inject `SecureStorageService`;
  - in `onError` (async), notify only when the mapped error is `UnauthorizedException`, the
    path is not public, **and** the request's `Authorization: Bearer X` equals
    `await readToken()`;
  - a storage error means no signal. The header is never logged and never kept in the exception.
  - Update its DI registration in `lib/app/di/injection.dart`.
  - Tests in `test/core/network/error_interceptor_test.dart` (create it), one per row of the
    network-changes table, including the three ✎ rows. Also "5 parallel 401s → 1 event on
    `SessionExpiredNotifier.stream`" (SC-003), and "a 401 is not resent": the adapter sees the
    request exactly once (FR-021). Fix any existing test that relied on the old
    behaviour (`dio_api_client_test.dart`, `injection_test.dart`).
  - Done 2026-10-27. Notes:
    - the header is read in any casing, and `Bearer ` is stripped before comparing;
    - `injection.dart` needed no change: the interceptor is built in `createApiDio`
      (`dio_factory.dart`), which already had the storage;
    - no existing test relied on the old behaviour.
    - The tests cover a stored token, the three ✎ rows (guest, an older token, after sign-out),
      a storage error, a public path, a login 400, 5 parallel 401s → 1 event, and a 401 sent
      once with the token not in the exception's text.
- [X] T052 [US5] Implement `expireSession()`, `sessionExpired` and `isReturningStudent(session)` in
  `auth_repository_impl.dart`:
  - `expireSession` writes the marker (`studentMarker(userId)`) **before** `clearSession()`;
  - `isReturningStudent` is true when there is no marker, or the marker matches the new
    session's id, and it deletes the marker afterwards;
  - `sessionExpired` exposes `SessionExpiredNotifier.stream`.
  - Tests in `auth_repository_impl_test.dart`.
  - Done 2026-10-27. The tests are in a new `auth_repository_expiry_test.dart`, because
    `auth_repository_impl_test.dart` is already over 300 lines. A session with no user id writes
    no marker. A failed marker write or delete is logged (its type only) and doesn't stop the
    clear or the sign-in.
- [X] T053 [US5] Add the expiry to `AuthBloc`:
  - subscribe to `WatchSessionExpiryUseCase` in the constructor and cancel it in `close`;
  - the internal `sessionExpired` event acts only when `authenticated` →
    `ExpireSessionUseCase` → `unauthenticated(expired)`;
  - on `signedIn`, set `returnAllowed` from `CheckReturningStudentUseCase` (FR-028).
  - Tests in `auth_bloc_test.dart`:
    - 5 expiry events → one transition and one `expireSession` call (SC-003);
    - expiry while `guest` or `unauthenticated` is ignored;
    - the same student → `returnAllowed: true`; a different one → `false`.
  - Done 2026-10-27. Notes:
    - the tests are in a new `auth_bloc_expiry_test.dart`, because `auth_bloc_test.dart` is over
      300 lines. A shared `test/features/auth/auth_bloc_setup.dart` (`testAuthBloc`) builds the
      bloc for the other tests, which now need the three use cases;
    - `signedIn`, `accountCreated` and `sessionExpired` run one at a time (a sequential
      transformer, `asyncExpand`, with no new package). Then two sign-ins at once can't both
      use the marker, and 5 expiries make one clear;
    - the bloc clears first, then emits `unauthenticated(expired)`, so the next screen never
      sees the old data (data-model §7);
    - **for Maro's review:** `accountCreated` checks the marker too. Without it, a new account
      made after an expiry would reopen the screen of the student who expired. Recorded in
      data-model §7;
    - if the check fails (a Left), the return is allowed, as when there is no marker.
- [X] T054 [US5] Add guard rule 8 for expiry during use: `unauthenticated(expired)` + any
  non-public target → `/sign-in?reason=expired&from=<target>`. When the refresh is triggered by
  the expiry, the target is the current location. Rule 3 drops `from` when `returnAllowed` is
  false. Tests in `auth_guard_test.dart` and a widget test in
  `test/app/router/session_expiry_test.dart`: on `/explore`, the expiry fires → Sign in shows the
  banner once. Sign in as the same student → `/explore`; as another student → `/explore` with no
  `from`. With a dev route the same checks apply, with that route as the target.
  - Done 2026-10-27. Notes:
    - rule 8 is checked before rule 1, so a dev route also ends on Sign in and is the target
      (contracts/auth-routing.md updated);
    - Dev tools is pushed, and a push doesn't change the router's location. So when the guard
      re-runs on the location already shown, it uses the screen on top
      (`routerDelegate.state`). Without this, the return went to Explore, not Dev tools;
    - the widget test runs the real `AppRouter` and covers:
      - the banner once, Sign in as the root, one clear;
      - a second expiry does nothing;
      - the same student → `/saved`; another student → `/explore`;
      - a later Sign in has no banner;
      - the dev flavor's Dev tools → Sign in → Dev tools.
- [X] T055 [P] [US5] Add a "Simulate session expiry" button to Dev tools **without `getIt` in a
  widget** (CLAUDE.md §4; analyze C2, contracts/auth-routing "Dev routes get their services from
  bootstrap"):
  - add `DevServices({required VoidCallback simulateSessionExpiry})` to
    `lib/app/router/dev_routes.dart`, which still imports nothing from `lib/app/dev/`;
  - change `createDevRoutes()` in `lib/app/dev/dev_routes_factory.dart` to
    `createDevRoutes(DevServices services)`, passing
    `onSimulateSessionExpiry: services.simulateSessionExpiry` to `DevToolsPage`;
  - `lib/main_dev.dart` passes the function (`dev: createDevRoutes`). `bootstrap`'s parameter
    becomes `DevRoutes Function(DevServices)? dev`, called after DI with
    `DevServices(simulateSessionExpiry: getIt<SessionExpiredNotifier>().notifyExpired)`.
    `main_prod.dart` still passes nothing;
  - the button label is English (dev-only).
  - Tests: `test/app/dev/` (the button calls the callback),
    `test/app/router/dev_routes_config_test.dart` (prod still has no dev routes), and the token
    scan still passes the dev-import boundary.
  - Done 2026-10-27. The row sits in a new "Session" section of Dev tools. Its subtitle reads
    "As a 401 on the current token; signed in only": it fires the same signal as a real 401,
    and the bloc ignores it unless signed in. The dev test harness, the routes factory test and
    the audit screens pass `DevServices`. `dev_routes_config_test.dart` (prod has no dev
    routes) and the token scan's dev-import check pass unchanged.

**Checkpoint**: US5 works; SC-003 is covered.

Device check, 2026-10-27, Android emulator (`ApplyUni_API_35`, a profile dev build against
production, signed in with the existing test account; no data created):

1. Dev tools → "Simulate session expiry" → Sign in as the root screen, with "Your session has
   expired. Please sign in again." shown once. Passed.
2. Signed in again with the same account → Dev tools opened again. Passed.

The app's data was then cleared, so no session stays on the emulator.

---

## Phase 8: User Story 6 — Sign out (Priority: P2)

**Goal**: the Profile tab, when signed in, shows A.11 with a "Sign out" row; confirming in A.12
always signs out on the device, offline included.

**Independent Test**: signed in → Profile → Sign out → Cancel changes nothing; confirm → root
Sign in, and back can't return. Relaunch → Sign in. Repeat in airplane mode within 1 s.

- [X] T056 [P] [US6] Write `AppConfirmSheet` in `lib/core/widgets/app_confirm_sheet.dart` and
  export `showAppConfirmSheet` (shared-components, A.12).
  - A modal bottom sheet with a 24 top radius, a grabber and a blush icon bubble, then the title,
    the body, a primary confirm and an outline cancel.
  - Returns `true`, `false`, or `null` when dismissed. Focus moves to the title; the barrier is
    labelled.
  - Test `test/core/widgets/app_confirm_sheet_test.dart` (CTS plus the three results).
  - Add a specimen to `sheets_section.dart`.
  - Done 2026-10-27. Notes:
    - the title is a header and the first thing read: the bubble and the grabber above it are
      decorative. The barrier is labelled `actionClose`;
    - the sheet scrolls at large text scales, and keeps at least 20 below the buttons;
    - **two token changes** (contracts/shared-components.md):
      - `AppColors.scrim` (Ink at 45 %) is the theme's sheet scrim. A.12 and A.13 both draw it;
        the country sheet had Flutter's default;
      - `AppIcons.logOut` now mirrors in Arabic, as A.11 and A.12 draw it. The tokens test now
        lists three directional icons;
    - the gallery shows a still of the sheet and a button that opens the real one;
    - **found on the device**: from a tab page, the nearest navigator is the tab's, so the
      sheet first opened above the tab bar, and the bar stayed uncovered and tappable. The sheet
      now opens on the root navigator (`useRootNavigator: true`), over the whole screen as A.12
      draws it. The flow test (T060) checks the navigator and that the sheet covers the bar; it
      fails without the fix.
- [X] T057 [US6] Implement `signOut()` in `auth_repository_impl.dart` (research R5, FR-024):
  read the token, then `clearEverything()` (`clearAll()`, which removes the marker too), then
  start `remote.logout(token)` without awaiting it, with `unawaited` and a `catchError` that logs
  the type only. Never throws, and returns before the request ends.
  Tests: storage is empty even when `logout` throws or hangs, and the 302 fixture is ignored.
  - Also check SC-004 with a fake that never answers: `signOut()` completes in under 1 s.
  - Done 2026-10-27. Tests in a new `auth_repository_sign_out_test.dart` (the impl test is over
    300 lines):
    - nothing is sent before the clear;
    - the 302 is logged by type and ignored;
    - offline still clears;
    - a logout that never answers still returns within 1 s;
    - a failed clear still sends the logout;
    - with no session, or an unreadable one, the device is cleared and nothing is sent.
- [X] T058 [US6] Add `signOutRequested` to `AuthBloc`: only from `authenticated` → `SignOutUseCase`
  → `unauthenticated(signedOut)`; ignored otherwise (the "two sign-outs" edge case).
  Tests in `auth_bloc_test.dart`: sign-out during an expiry gives one transition.
  - Done 2026-10-27. Notes:
    - sign-out and expiry are different event types, so their sequential transformers don't
      order them against each other. Both now end the session through one helper with a flag,
      so only the first one counts (data-model §7). Without the flag both race tests fail;
    - the tests are in a new `auth_bloc_sign_out_test.dart` (`auth_bloc_test.dart` gained only
      the event's toString case). They cover two taps, every non-signed-in state, both orders
      against an expiry, and a sign-in after a sign-out.
- [X] T059 [US6] Write `ProfileSignOutPage` in
  `features/auth/presentation/pages/profile_sign_out_page.dart` (A.11, research R16).
  - `AppScaffold` + `AppAppBar.large`, then an identity card (`AppCard` + `AppListRow`) with the
    student's name and email (email isolated LTR), from the bloc state.
  - A "Sign out" row in `raspberryDeep` → `showAppConfirmSheet(icon: log-out, …)` → `true` →
    `AuthEvent.signOutRequested`.
  - Move 002's `TestErrorButton` here from `tab_placeholder_page.dart`, with the same condition
    (prod flavor, debug builds only).
  - In `lib/app/router/app_router.dart`, the Profile tab's root builder shows this page when
    `authenticated`.
  - Tests: the page (PTS 1 and 3) in `test/features/auth/presentation/pages/`, and update
    `test/app/router/tab_placeholder_page_test.dart` for the moved button.
  - Done 2026-10-27. Notes:
    - the cards are one-row `AppListCard`s, not `AppCard`s, so the row's pressed overlay keeps
      the card's corners;
    - **`AppListRow` gained two options** (contracts/shared-components.md), with gallery
      specimens and tests in `app_list_row_accent_test.dart`:
      - `AppRowLeading.bubble(icon)`, the Blush avatar circle;
      - `accent: true`, for the Raspberry Deep Sign out row;
    - details that couldn't be read leave an empty student: then the card shows the email
      alone, or no card;
    - every tab's root is a new `TabRootPage` (`app/router/tab_root_page.dart`), which keeps
      `app_router.dart` at 300 lines. It ignores `unauthenticated`, so the Profile page stays
      under the transition to Sign in;
    - `pumpRouterApp` now always provides an `AuthBloc` (unauthenticated by default), as `App`
      does. The router tests that open Profile need one. `responsive_layout_test.dart` signs in
      for its Profile case, so it now checks A.11 at every layout.
- [X] T060 [US6] Sign-out flow test `test/features/auth/sign_out_flow_test.dart`:
  - signed in → Profile → Sign out → Cancel → still Profile;
  - confirm → `/sign-in` in root mode with no banner; system back exits rather than returning to
    the shell;
  - secure storage is empty, and the language and `onboarding_seen` are kept (FR-025);
  - with the adapter throwing `NetworkException`, the result is the same.
  - Done 2026-10-27. 3 tests over the real secure-storage service and an in-memory key store
    (`FlutterSecureStorage.setMockInitialValues`), so "empty" means the keys are gone. A
    relaunch after the sign-out gives `SignedOutAtLaunch`. `bootAuthApp` takes an initial
    state for a signed-in launch.

**Checkpoint**: US6 works; SC-004 is covered.

Device check, 2026-10-27, Android emulator (`ApplyUni_API_35`, a profile dev build against
production, signed in with the existing test account; no data created):

1. The session stayed across a reinstall. Profile shows A.11: the name, "Signed in as" with the
   email, and Sign out in Raspberry Deep. Passed.
2. Sign out → A.12 → Cancel → still on Profile, still signed in. Passed.
3. Sign out → A.12 → confirm → the root Sign in (language pill, no message). Back leaves the
   app, and a relaunch opens Sign in. Passed, after the `useRootNavigator` fix (T056): the first
   build showed the sheet above the tab bar instead of over it.
4. Arabic: A.11 and A.12 are mirrored, the email reads left to right, and the log-out glyph
   flips. Passed.
5. Airplane mode → Sign out → confirm: the root Sign in was on screen within 0.8 s, with only
   the usual offline banner and no error. Back leaves the app; a relaunch opens Sign in.
   Passed (SC-004).

Airplane mode was turned off and the app's data cleared, so no session stays on the emulator.

---

## Phase 9: User Story 8 — Browse as a guest (Priority: P2)

**Goal**: "Continue as guest" opens Explore without an account. Saved, Applications and Profile
show a sign-in prompt. Guest mode survives relaunches until the student signs in or creates an
account.

**Independent Test**: Sign in → "Continue as guest" → Explore. The other three tabs show the
prompt, and a relaunch → Explore as a guest. The prompt's "Sign in" → sign in → that tab, signed
in. A later sign-out → Sign in, not guest.

- [X] T061 [US8] Implement `continueAsGuest()` and `leaveGuestMode()` in
  `auth_preferences_repository_impl.dart` (`guest_mode` true / false), and add `guestRequested`
  to `AuthBloc`: only from `unauthenticated` → `ContinueAsGuestUseCase` → `guest()`. Tests in
  the repository and bloc test files. `SignInUseCase` and `CreateAccountUseCase` already call
  `leaveGuestMode` (T017). Check FR-039 in `auth_repository_impl_test.dart`: with `guest_mode`
  cleared by a sign-in and the session cleared by a sign-out, `restoreSession` gives
  `SignedOutAtLaunch`, not `GuestAtLaunch`. T066 checks the same thing end to end.
  - Done 2026-10-27. Notes:
    - both repository methods and `ContinueAsGuestUseCase` already existed (T017), with their
      tests;
    - `guestRequested` saves guest mode, then emits `guest()`. A sign-in that finishes meanwhile
      wins. Two taps give one save. Tests are in a new `auth_bloc_guest_test.dart`;
    - the FR-039 check is a new `auth_guest_mode_test.dart` (the impl test is over 300 lines),
      over the real repositories, preferences and secure-storage service: guest → relaunch as
      a guest → sign in → sign out → relaunch signed out. It fails if the sign-in doesn't leave
      guest mode (checked);
    - a "Continue as guest" racing a sign-in could leave `guest_mode` set, so both pages
      disable the link while their request runs (T065).
- [X] T062 [US8] Add guard rules 5 and 6 to `auth_guard.dart`:
  - `guest` + guest-allowed → none;
  - `guest` + account-only → `/sign-in?from=<target>` (US4 #5).
  - `guest` + a public auth route → none, so a guest can open Sign in.
  - Tests in `auth_guard_test.dart`.
  - Done 2026-10-27. Rule 6 shares Sign in's return location with rule 11. The doc comment
    lists rules 5 and 6. `AppRoutes.withFrom` replaces the guard's and the router's copies.
- [X] T063 [US8] Write `GuestTabPrompt` in `lib/app/router/guest_tab_prompt.dart` (FR-041,
  auth-routing).
  - `AppEmptyState` with the tab's `AppTab` icon, `guestPrompt{Saved|Applications|Profile}Body`,
    a primary `guestPromptSignIn` and a secondary `guestPromptCreateAccount`. Both `push`
    `/sign-in` or `/sign-up` with `from=<tab path>`.
  - In `app_router.dart`, the Saved, Applications and Profile tab roots show it for `guest` (and
    the Profile root shows `ProfileSignOutPage` for `authenticated`).
  - Test `test/app/router/guest_tab_prompt_test.dart`: the three bodies; the push carries `from`;
    back from Sign in returns to the tab as a guest (US8 #4).
  - Done 2026-10-27. Notes:
    - `TabRootPage` picks the prompt, not `app_router.dart` (as T059 did for Profile);
    - the prompt and the placeholder share a new `TabMessagePage`, with the tab's large nav bar,
      the offline banner and a centred message. The prompt uses `guestPromptTitle` as its title;
    - tests cover both languages, PTS 1 and 3 offline, both pushes and back, Explore staying the
      placeholder, and signed in.
- [X] T064 [US8] Write `requireAccount(BuildContext, {required String returnTo})` in
  `lib/app/router/require_account.dart` (FR-043, auth-routing): signed in → `true` with no
  navigation; otherwise push `/sign-in?from=returnTo` and return `false`. Doc comment for
  specs 005–010. Test `test/app/router/require_account_test.dart`.
  - Done 2026-10-27. Anyone not signed in is treated as a guest. After the sign-in,
    `AuthScreenExit` (T065) sends the pushed Sign in through rule 3, so the student lands on
    `returnTo`.
- [X] T065 [US8] Fill the "Continue as guest" slots on `sign_in_page.dart` and
  `sign_up_page.dart` (`authContinueAsGuest`, as in the design): add `AuthEvent.guestRequested`,
  and the guard sends the student to `/explore`, out of the auth back history (FR-030). Extend
  both page tests.
  - Done 2026-10-27. **Diverged from the plan** (contracts/auth-routing.md, "Leaving an auth
    screen", updated first). A probe showed that go_router re-runs the guard on the router's
    location, and a redirect to the location already shown leaves a pushed screen on top.
    Two flows needed more than the guard:
    - Continue as guest: rule 5 lets a guest stay on Sign in (a prompt opens it), so the guard
      can't leave it;
    - signing in on a Sign in pushed from a prompt: the guard sees the tab (rule 4).
    - So a new `AuthScreenExit` (`app/router/auth_screen_exit.dart`) wraps both pages:
      - becoming a guest → `go(/explore)`;
      - becoming signed in (not a new account) → `go` to the page's own location, so the guard
        applies rule 3;
      - a new account is left to rule 2.
    - Tests in `test/app/router/auth_screen_exit_test.dart`; 6 of them fail without the exit
      (checked). Someone already a guest who taps "Continue as guest" goes straight to
      Explore.
    - Pages:
      - Sign in: the link is a navy `AppButton.text` at the bottom (A.5). A new
        `AuthFillScroll` lets a `Spacer` push it down when the form fits, and the page scrolls
        when it doesn't;
      - Create account: "Not ready? Continue as guest" is a quiet `AuthSwitchLine` (the navy
        text button). The bottom links moved to a new `SignUpLinks`, which keeps the page at
        299 lines;
      - both disable the link while their request runs;
      - both get it as an `onContinueAsGuest` callback from the route.
    - The auth routes moved to a new `app/router/auth_routes.dart`, so `app_router.dart` is now
      121 lines.
    - Tests are in new `sign_in_page_guest_test.dart` and `sign_up_page_guest_test.dart` files.
      The page tests are over 500 lines; they only gained the new callback.
- [X] T066 [US8] Guest flow test `test/features/auth/guest_flow_test.dart`:
  - Continue as guest → `/explore`. Each of the three tabs shows the prompt. No sign-out is
    offered and nothing is in secure storage (FR-042).
  - A fresh app with `guest_mode` set → `/explore` on the first frame (SC-011).
  - The prompt's "Sign in" → sign in → back on that tab, signed in.
  - Sign out → relaunch → `/sign-in`.
  - A guest's 401 (`Universities`-style, no token) triggers no sign-out and no banner.
  - Done 2026-10-27. 5 tests over the real stack, with the real secure-storage service on an
    in-memory key store. Launches go through `RestoreSessionUseCase` and
    `SessionAtLaunch.from`, as bootstrap does. The guest relaunch is checked on its first
    frame (`bootAuthApp(settle: false)`): Explore, with no auth screen in the tree. One more
    case: a guest on a Sign in opened from a prompt taps "Continue as guest" → Explore. The 401 is the captured `www-authenticate:
    Bearer` reply, sent through the real `ErrorInterceptor` with no token; the expiry latch
    stays clear.

**Checkpoint**: US8 works; SC-011 is covered.

Device check, 2026-10-27, Android emulator (`ApplyUni_API_35`, a profile dev build against
production; signed in with the existing test account; no data created):

1. Sign in shows "Continue as guest" at the bottom, as in A.5 → Explore. Saved, Applications and
   Profile each show the guest prompt with their own line; Profile offers no sign-out. Passed.
2. A relaunch opens Explore as a guest. Passed.
3. Profile's prompt → Sign in (with a back control) → back → the prompt, still a guest. Passed.
4. Profile's prompt → Sign in → signed in → Profile shows A.11. Back goes to Explore (the
   shell's tab back), never to Sign in. Passed.
5. Sign out → relaunch → Sign in, not guest mode. Passed.
6. Create account shows "Not ready? Continue as guest" between the consent line and "Already
   have an account? Sign in", as in A.3 → Explore. Back leaves the app. Passed, after one fix:
   the first build had an extra 14 between the two lines (about 90 pt apart against the
   design's 65). It was removed, and the lines are now about 61 pt apart.
7. Arabic: Sign in, Create account and the Profile prompt are mirrored, with every string
   translated. Passed.

A fresh install opens Sign in rather than Welcome: rule 9 is T067 (phase 10). The app's data was
then cleared, so no session stays on the emulator.

Decisions accepted by Maro, 2026-10-27:
- `AuthScreenExit` handles the two exits the guard can't (contracts/auth-routing.md);
- an existing guest who taps "Continue as guest" goes to Explore (FR-030);
- choosing guest after an expiry keeps the expired-student marker, a one-way hash in secure
  storage, so the same student still returns to their screen;
- the guest prompts don't show the dev build's "Dev tools" entry: Explore and Sign in still do.

---

## Phase 10: User Story 7 — Welcome and how it works (Priority: P3)

**Goal**: the first launch opens Welcome (with its language pill), then How it works, then Create
account. After the student first reaches Sign in or Create account, Welcome no longer opens by
itself.

**Independent Test**: fresh install → Welcome (1 of 3) → How it works (2 / 3) → Create account
(3 / 3). Kill and relaunch → Sign in.

- [X] T067 [US7] Implement `markOnboardingSeen()` in `auth_preferences_repository_impl.dart`, and
  call `MarkOnboardingSeenUseCase` plus `OnboardingStatus.markSeen()` when `SignInPage` or
  `SignUpPage` is first shown (FR-033). Add guard rule 9: `unauthenticated`, onboarding not seen,
  and a guest-allowed target → `/welcome`. Tests in the repository, page and guard test files.
  - Done 2026-10-27.
    - The repository method and its tests were already in place from phase 2 (T021).
    - **Where the marking happens (as built).** A domain use case can't set
      `OnboardingStatus`, which lives in `app/router`, and the pages don't depend on the
      router. So the marking happens at the route:
      - `OnboardingStatus` takes an optional `save` callback. Bootstrap passes
        `MarkOnboardingSeenUseCase`. `markSeen()` sets the flag and calls `save` once, the
        first time, without awaiting it;
      - the new `app/router/ends_onboarding.dart` (`EndsOnboarding`) calls `markSeen()` in
        `initState`. `AuthRoutes` wraps Sign in and Create account in it;
      - the status reaches the routes through the new `AppRouter.create(onboarding:)`
        parameter, which `createSessionRouter` passes. Without it nothing is marked; this is
        for tests that build a router with no session.
    - Data-model §9 and contracts/auth-routing.md are updated to match. There are no page tests
      for this: the pages don't mark anything. The tests are in `onboarding_status_test.dart`
      (save once, never for a status already seen) and the flow test (T070).
    - Rule 9 is the `Unauthenticated` → guest-allowed branch: Welcome when not seen, else
      Sign in (rule 10). New guard rows:
      - `/`, `/explore` and `/profile` → `/welcome`;
      - the public routes stay;
      - an expiry still wins (rule 8);
      - an account-only link still opens Sign in with its return location (rule 11);
      - guests, signed-in students and new accounts are unaffected.
    - `protected_routes_test.dart` seeds "not seen". Its rule-10 case now seeds "seen".
    - The language pill's label and switch, which were copied in Sign in and Create account,
      moved into one helper, `features/auth/presentation/widgets/auth_language_switch.dart`
      (`AuthLanguageSwitch`), which Welcome also uses.
- [X] T068 [P] [US7] Write `WelcomePage` in `features/auth/presentation/pages/welcome_page.dart`
  (A.1), with page-private parts in `features/auth/presentation/widgets/`:
  - the design's layout and copy, with `AppLanguagePill` toggling `LocaleCubit`;
  - the step indicator `stepOfTotal(1, 3)` (002's key, reused by T005);
  - "Start exploring" pushes `/welcome/how-it-works`;
  - "I already have an account" pushes `/sign-in`.
  - Route it at `/welcome`.
  - Test (PTS 1 and 3, plus the language switch flipping the direction and persisting).
  - Done 2026-10-27.
    - **Layout:**
      - Welcome is a `scrollable: false` scaffold over `AuthFillScroll`;
      - the picture (`widgets/welcome_picture.dart`) is `Expanded`, so it takes the spare
        height on a tall phone and shrinks to the circle plus room for the chip on a short one,
        where the page scrolls;
      - the buttons are in the body, not in an `AppActionBar`: A.1 has no hairline above them.
    - **Parts:**
      - `widgets/onboarding_dots.dart` draws the dots, announced as "1 of 3";
      - the location chip uses the new `AppIcons.mapPin` (Lucide `map-pin`, U+E114), from the
        same font;
      - new `AppSizes` tokens: `welcomeLogoWidth/Height`, `welcomeMarkCircle`, `welcomeMark`,
        `welcomeChip`, `stepDot`, `stepDotCurrent` and `stepNumber`;
      - the picture's 24 radius is `AppRadii.sheet`.
    - **Mark asset.** The mark is the design export's `applyuni-mark.png`, bundled as
      `assets/images/brand/applyuni_mark.png`. It is 160 px only, drawn at 112 pt, so it is
      soft on 2x and 3x screens; a larger export is needed (open, for Maro).
    - **The circle's shadow.** A.1's circle has a shadow (`0 12 32`, navy 10 %). Maro approved
      it as a third elevation token, `AppShadows.welcomeMark` (plan, Complexity Tracking).
    - Digits stay Western in Arabic (002's decision, strings-for-review.md).
    - **Tests:** `welcome_page_test.dart`, 15 tests, covering:
      - the content;
      - fitting at the design size with no scrolling;
      - PTS 1 and 3, with the reading order;
      - start/end placement in both directions;
      - the callbacks;
      - the pill asking for the other language;
      - with a real `LocaleCubit`: switching to Arabic flips the direction and saves the choice.
- [X] T069 [P] [US7] Write `HowItWorksPage` in
  `features/auth/presentation/pages/how_it_works_page.dart` (A.2):
  - `AppStepHeader(onBack: pop, step: 2, total: 3)` and the design's steps;
  - "Continue" pushes `/sign-up?step=3`.
  - Route it at `/welcome/how-it-works`.
  - Test (PTS 1 and 3).
  - Done 2026-10-27.
    - **Layout.** The header is `AuthTopBar.back(step: 2, total: 3)`, which wraps
      `AppStepHeader`. Then:
      - `AuthTitle`;
      - the steps card (`widgets/how_it_works_steps.dart`), in `AppCard.large` like Account
        created's card. The first number is Raspberry, the others Ghost, and each row reads as
        one item;
      - the note as `AppBanner.tint`;
      - "Continue" at the bottom after a `Spacer`, as on Sign in. The content above it insets
        24, while "Continue" keeps the 20 screen margin, as A.2 draws it. This was fixed after
        the device check.
    - **Back.** Opened from a link with nothing below it, back goes to Welcome.
    - **Tests:** `how_it_works_page_test.dart`, 10 tests, covering:
      - the content and the step order;
      - fitting at the design size;
      - PTS 1 and 3;
      - the callbacks.
- [X] T070 [US7] Onboarding flow test `test/features/auth/onboarding_flow_test.dart`:
  - fresh prefs → `/welcome` → `/welcome/how-it-works` → `/sign-up?step=3` showing "3 / 3";
    back goes one step at a time;
  - relaunch → `/sign-in` as root;
  - quitting on How it works and relaunching → Welcome again (plan assumption);
  - a deep link to an account-only route on a first launch → Sign in, not Welcome (rule 11).
  - Done 2026-10-27.
    - **Setup.** 6 tests over the real stack:
      - fresh preferences;
      - the real secure-storage service;
      - launches through `RestoreSessionUseCase` and `SessionAtLaunch.from`;
      - a relaunch closes the previous run first;
      - `bootAuthApp` gained `onboardingSeen` and wires `save` as bootstrap does.
    - **Extra cases:**
      - "I already have an account" → Sign in with a back control and no pill → back →
        Welcome;
      - a link straight to How it works → back → Welcome;
      - signing in from Welcome, then signing out in the same run → Sign in, not Welcome;
        this is the in-memory status.
    - The deep link is `/applications/42`, which has no route yet, so Sign in opens with no
      return location. `protected_routes_test.dart` covers the return location.
    - **Checked.** With `EndsOnboarding`'s mark removed, 4 of the first 5 tests fail; the
      quit-on-How-it-works case doesn't depend on it. The How it works link case came after
      that check.
  - `AuthStubPage` lost its last two routes, so it was deleted.

**Checkpoint**: all eight stories work.

Device check, 2026-10-27, Android emulator (`ApplyUni_API_35`, a profile dev build; no network
needed, no data created):

1. A fresh install (`pm clear`) opens Welcome, as in A.1:
   - the logo and "العربية" pill;
   - the picture with the location chip;
   - the pitch, the dots ("1 of 3") and both buttons.

   Passed.
2. "Start exploring" → How it works (2 / 3), as in A.2. "Continue" → Create account showing
   "3 of 3". Back → How it works → back → Welcome. Passed, after one fix: "Continue" was inset 24
   instead of the design's 20, and is now at 20.
3. Kill and relaunch → Sign in as the root, with the pill and no back control. Passed.
4. A fresh install, then the pill → Arabic at once, mirrored:
   - the pill shows "English" at the start;
   - the logo is at the end;
   - the chip is at the bottom right;
   - the current dot is at the right.

   How it works is mirrored too, and its line fills from the right. Passed.
5. Quitting on How it works, then relaunching → Welcome again, still in Arabic. Passed.
6. "I already have an account" → Sign in with a back control → back → Welcome. Passed.

The app's data was then cleared and the emulator closed.

Decisions accepted by Maro, 2026-10-27:
- the onboarding flag is set at the route (`EndsOnboarding`), with `OnboardingStatus` storing it;
- the language pill's label and switch live in one helper (`AuthLanguageSwitch`);
- `AuthStubPage` is deleted, along with the `stub()` routes;
- `AppIcons.mapPin` and the new `AppSizes` tokens are added;
- A.1's circle shadow is added as `AppShadows.welcomeMark`. The circle was flat during the
  device check.

Open: Maro will supply a larger mark, 336 px or more, or a vector. Until then the 160 px
export is used, which looks soft on 2x and 3x screens.

---

## Phase 11: Polish & cross-cutting concerns

- [X] T071 [P] Audit test `test/audit/auth_screens_audit_test.dart`. It runs every auth page and
  both sheets in `en` and `ar` at 360 × 640 and 440 × 956, text scale 1.0 and 1.3, with the
  keyboard open and closed. Check:
  - no overflow;
  - tap targets and semantics labels;
  - contrast through 002's audit helpers.
  Extend 002's audit lists rather than duplicating them.
  - Done. The 17 auth screens and sheets are an `AuditScreen` list in
    `test/audit/auth_audit_screens.dart`, opened through the real routes. 002's
    `small_screen_sweep_test.dart` (1.3, keyboard closed, bold too) and
    `tap_target_guideline_test.dart` (design size) now list them, with the count test at
    17 + 4 + 1 + 1 + 17. `auth_screens_audit_test.dart` adds the other cases: 1.0 with the
    keyboard closed and open, 1.3 with it open, and tap targets at 360 × 640 × 1.3, scrolled
    through. `contrast_test.dart` has an auth group of six pairs.
  - The audit found two real problems, both fixed:
    - the country sheet's search field (A.13, `core/widgets/src/country_search_field.dart`) had
      a semantics node only as tall as its text line, 46.6 at 360 × 640 × 1.3. It now has the
      field frame's structure: the whole box is the node and the hit area, and a tap in its
      padding focuses the input. A sheet test checks both, and fails on the old field;
    - How it works' step 1 was white on Raspberry, 4.12:1, under AA's 4.5 for 15 px bold text.
      It is now on Raspberry Deep (5.88:1), as 002 does for white text. This departs from A.2;
      Maro accepted it on 2026-10-27.
  - At 360 × 640 × 1.3 the auth audit runs only the labelled-target guideline and the strict
    size scan (`auditTapTargets(sizeGuideline: false)`). A text field's semantics node sits in
    the field's own horizontal scroll view, so when the page scrolls a field half out of sight,
    flutter_test's size guideline measures the visible strip (for example 28.2 tall) as the
    target. The strict scan measures every field whole at another offset, and 002's audit runs
    the size guideline at the design size, where it passes. Maro accepted this and the search
    field change to 002's code on 2026-10-27.
- [X] T072 [P] Log check `test/features/auth/no_pii_in_logs_test.dart`. Run the sign-in,
  create-account, sign-out and expiry flows with an `AppLogger` that records every line. Assert
  that no recorded line contains the test email, the names, `+20…`, the password or the token
  (SC-008, FR-037).
  - Done. Five flows over the real stack, with request logging on (debug, `ENABLE_LOGGING`) and
    the app's own `AppLogger` writing to a recorder: sign in, a wrong password, create account,
    sign out, and an expiry (a 401 to a request that sent the stored token) followed by signing
    back in. The student's values are distinctive, so a match can only be a leak; the check is
    case-insensitive and also looks for the phone without its country code and for each part of
    the token. Each flow also checks that its requests were logged, so the test can't pass on
    an empty log. `AuthApiHarness` and `registerAuthApp` take an optional logger for this.
  - Mutation check: logging the raw request body made the four flows that send the password
    fail.
- [X] T073 Run `dart run tool/check_coverage.dart`. Domain + data ≥ 80 % and blocs ≥ 80 %; add
  tests where short.
  - Done: domain + data 98.8 % (968/979), blocs 100 % (246/246). No tests needed.
- [X] T074 Update the docs:
  - `README.md`: the auth flow, guest mode, and `tool/generate_countries.dart`;
  - `docs/design/auth/README.md`: note which screen file implements each frame;
  - `CLAUDE.md` §15: row 003 → 🟡, with what it waits on (device checks, Maro's design review of
    A.10–A.13, the `Universities` guest blocker), plus a changelog line;
  - sync `.specify/memory/constitution.md`.
  Don't change CLAUDE.md's rules.
  - Done. README: a "Sign-in, sign-up and guest mode" section, a "Country list" section for the
    tool, and the folder notes (`app/di/`, `core/utils/`, `assets/data/`, `features/auth`; the
    `registerXDependencies` section now says `app/di/<feature>_dependencies.dart`, as v1.11
    does). The design README maps A.1–A.5 and A.10–A.14 to their files. CLAUDE.md §15: 003 is
    🟡, waiting on T076, T077 and the `Universities` blocker, with a status-only changelog line
    (no rule change, so the version stays v1.12). The constitution needed no change: it tracks
    no status ("status is tracked only in CLAUDE.md §15"), and its rules match v1.12.
- [X] T075 Run quickstart §1 and §2 in full and fix what fails.
  - Done, 2026-10-27. §1: `pub get`, `build_runner` (0 outputs written), `gen-l10n` (no change),
    `analyze` (no issues), the token check (0 violations) and `generate_countries.dart --check`
    (OK) all pass. §2: `flutter test --coverage`: 3113 pass, 8 skipped (the goldens, Linux only),
    and the coverage gate passes.
- [ ] T076 Device checks (quickstart §3 and §4) on the `ApplyUni_API_35` emulator and an iOS
  simulator, in EN and AR, then close the emulator. Sign in with the test accounts:
  `student@example.com` (from `env/capture.json`) or `student+003@example.com` (same password).
  - §14 requires US1 #1, creating an account, on a device, and that creates data on production.
    **Before it, ask Maro to approve one more account** (e.g. `student+004@example.com` on one
    platform, `+005` on the other). Without his approval, record US1 #1 as "not checked on
    device" here and in the PR; don't skip it silently.
  - Measure and record:
    - SC-002: a cold start with a saved session, from tap to the shell, on the emulator's
      release (or profile) build. Pass: under 3 s;
    - SC-001: first launch to the shell through Create account, by stopwatch. Pass: under
      2 minutes (only if an account may be created, see above);
    - SC-011: taps from first launch to Explore as a guest. Pass: 3 or fewer (Welcome → "I
      already have an account" → "Continue as guest").
  - Record the results in this task, with screenshots for the PR.
  - Partly done, 2026-10-27, Android emulator `ApplyUni_API_35` (dev flavor, profile build), EN
    and AR. Signed in with the existing test account; no data created.
    - SC-011: 2 taps (Welcome → "I already have an account" → "Continue as guest"). **Passed.**
    - SC-002: cold starts with a saved session of 1.39, 1.38 and 1.29 s (`am start -W`,
      TotalTime); the shell was on screen 0.4 s after the first frame, with no Sign in flash.
      **Passed.**
    - How it works' step 1 on Raspberry Deep, EN and AR. The country sheet: a tap 9 px above
      the search box's bottom edge focuses it and opens the keyboard; its accessibility node is
      the whole box (140 px, about 53 dp); "egy" finds Egypt.
    - Expiry from Dev tools → root Sign in with the expired banner → the same account → back on
      Dev tools (FR-028). Sign out from Profile → sheet → confirm → root Sign in, no banner;
      back leaves the app.
    - Seen on the way, dev flavor only: after that return to Dev tools, back closes the app,
      because Dev tools is then the only screen. Maro chose to leave it (2026-10-27): a known
      limitation of the dev tools, never in prod.
    - The app's data was cleared and the emulator closed.
    - Screenshots stay out of the repo (Maro, 2026-10-27); they go into the PR description.
  - Covered by the earlier phases' device checks (Android emulator), not repeated:
    - US1 #1, creating an account: phase 4, with `student+004@example.com`, approved by Maro.
      That check wasn't timed, so SC-001 has no measurement;
    - step 3, the guest prompts, their Sign in and the guest relaunch: phase 9;
    - step 4, five wrong passwords → the countdown, which survives a relaunch: phase 3;
    - step 7, Terms and Privacy: Maro, phase 4;
    - step 9, sign-out offline within 1 s (0.8 s): phase 8;
    - Sign in at 360 × 640 × 1.3 with the keyboard: phase 3;
    - the device log with no personal data: phases 3 and 4 (debug builds). A profile build
      doesn't attach the logging interceptor, so this run couldn't check it. T072 checks the
      log of every flow automatically.
  - Checked by Maro, 2026-10-28, on the same emulator and build (phase 11's changes, app data
    cleared first). **All passed:**
    - step 5, airplane mode on Create account;
    - step 6, searching "مصر" and "20" in the country sheet;
    - §4, 360 × 640 × 1.3 with the keyboard open on the auth screens (SC-007).
    - Afterwards the screen size, text scale and airplane mode were reset, the app's data
      cleared and the emulator closed.
  - Open:
    - SC-001, first launch to the shell through Create account under 2 minutes: not timed.
      Timing it would create another account on production; Maro declined that and marked
      SC-001 complete on 2026-10-27, on phase 4's device check of the same flow;
    - **iOS: not checked.** No iOS simulator runs on Windows; it needs a Mac.

- [ ] T077 Maro's design review (SC-010): every auth screen against `docs/design/auth/`, EN and
  AR, including the Claude Code frames A.10–A.13 and the strings in
  `specs/003-auth-session/strings-for-review.md` (T005). Fix what he flags. Only he checks this
  task.
  - 2026-10-28: Maro looked at A.10–A.13 on the emulator along with T076's checks and reported
    "All passed". The task stays open until he ticks it.
- [X] T078 Open the PR into `dev` once 002 has merged (stacked branch). The description has the
  spec link, the changes, EN and AR screenshots and test notes, a link to
  `strings-for-review.md`, and the known limitations:
  logout can't revoke tokens (research R5), and guests can't load Explore until the backend makes
  `Universities` public. **No Claude signature line** (Maro's rule). Only when Maro asks.
  - Done: PR #4 (https://github.com/MarioOsama/ApplyUni/pull/4), merged into `dev` on
    2026-10-28. Ticked on 2026-11-05 from the 004 branch.

---

## Dependencies & execution order

### Phases

- **Setup (1)**: T001 first (the packages). T002–T004 in parallel after it. T005 can start
  anytime.
- **Foundational (2)**: needs Setup.
  - T006–T009 and T012 in parallel.
  - T010 → T011.
  - T013 → T019 and T021.
  - T014 and T015 → T016 → T017.
  - T018–T020 in parallel → T021, T022 → T023, T024 → T025.
  - T026–T029 → T030 → T031.
- **US2 (3)**: needs Foundational. T032–T034 and T036 in parallel → T035 → T037 → T038.
- **US1 (4)**: needs US2's `SignInPage` (T037) for its fallback. T039–T042 in parallel → T043 →
  T044 → T045 → T046.
- **US3 (5)**: needs Foundational. T047 → T048. It can run alongside US1.
- **US4 (6)**: needs US2 (and US1, for `from` through Account created).
- **US5 (7)**: needs US2 and US3. T051 and T052 → T053 → T054. T055 can run anytime in it.
- **US6 (8)**: needs US2. T056 in parallel → T057 → T058 → T059 → T060.
- **US8 (9)**: needs US2, US1 (the slots) and US6 (the Profile builder). T061 → T062 → T063 →
  T064, T065 → T066.
- **US7 (10)**: needs US1 and US2. T067 → T068 and T069 in parallel → T070.
- **Polish (11)**: needs all stories.

### Story dependencies, in short

- **US2** stands alone after Foundational (MVP).
- **US1** needs US2.
- **US3** stands alone after Foundational.
- **US4**, **US6** and **US7** need US2 (and US1 where noted).
- **US5** needs US2 and US3.
- **US8** needs US1, US2 and US6.

---

## Parallel examples

```text
# Phase 1, after T001:
T002 countries tool + asset  |  T003 CLDR licence  |  T004 Android <queries>  |  T005 strings

# Phase 2:
T006 secure storage | T007 prefs | T008 post(headers:) | T009 redactor tests | T012 fixtures README
T014 entities | T015 outcomes | T018 request DTOs | T019 response DTOs | T020 JWT + marker
T027 routes | T028 route access   (T026 AuthBloc alongside)

# US2:
T032 email/password inputs | T033 language pill | T034 step header | T036 forgot placeholder

# US1:
T039 country helpers | T040 app links | T041 country sheet | T042 inputs

# US3 alongside US1:
T047 restoreSession → T048 bootstrap

# US7:
T068 Welcome | T069 How it works
```

---

## Implementation strategy

### MVP: a returning student signs in and stays signed in

1. Phases 1 and 2.
2. Phase 3, US2 (Sign in).
3. Phase 5, US3 (stay signed in).
4. **Stop and validate**: quickstart §3 step 8 with the test account, and T038 green.

### Incremental delivery

1. MVP (above).
2. US1 (Create account), then US4 (protected areas).
3. US5 (expiry) and US6 (sign out): the session is now safe end to end.
4. US8 (guest), then US7 (Welcome).
5. Polish, device checks, Maro's review, PR.

---

## Notes

- **Commits** happen only when Maro asks (his standing rule). Suggested points, in Conventional
  Commits, each building and passing tests:
  - `chore(deps):` after T001;
  - `feat(core):` after T006–T011;
  - `feat(auth):` after each story checkpoint;
  - phase 11 (Maro, 2026-10-27): `fix(auth):` for the search field and step 1's colour,
    `test(auth):` for T071–T072, `docs(auth):` for T074's READMEs and CLAUDE.md, and
    `docs(003):` for the specs.
- **No server requests** during implementation. Every reply the app reads is captured
  (contracts/auth-api.md). Creating accounts on production needs Maro's approval each time; the
  device checks use the two existing test accounts.
- **If reality diverges from the plan** (a captured shape doesn't fit, or an API behaves
  differently on the device), update plan.md, data-model.md or the contracts first, then the
  code (CLAUDE.md §2.7).
- **Adding any package** beyond the five in T001 needs Maro's approval first.
- **Coverage**: `lib/core/theme/` and `lib/core/widgets/` are excluded from the gate. The auth
  blocs and cubits count in the blocs group; `features/auth/{domain,data}` and
  `lib/core/utils/` count in domain + data.
