---

description: "Task list for spec 004: password recovery & change password"
---

# Tasks: Password Recovery & Change Password

**Input**: Design documents from `specs/004-password-recovery/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md),
[data-model.md](data-model.md), [contracts/recovery-api.md](contracts/recovery-api.md),
[contracts/recovery-routing.md](contracts/recovery-routing.md),
[contracts/network-changes.md](contracts/network-changes.md),
[contracts/shared-components.md](contracts/shared-components.md), [quickstart.md](quickstart.md),
[api-samples-2026-10-28.json](api-samples-2026-10-28.json)

**Tests**: requested (Maro's plan brief, CLAUDE.md §10). Each task names its source file **and**
its test file; the test is part of the task.

**Organization**: grouped by user story, in the spec's order. US1–US3 (all P1) are the three
steps of one flow and are built **in sequence**: each step's page hands over to the next, and the
spec says the first two deliver nothing without the third. `PasswordRecoveryBloc` grows one step
per story, with one test file per step. US4 (P2) splits in two: Change password itself needs only
Foundational, and its own-account reset (FR-027) reuses the US1–US3 pages.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel with the other [P] tasks of its phase (different files, no
  dependency on an unfinished task).
- **[Story]**: the user story the task belongs to (US1–US4, as numbered in spec.md).
- Paths are relative to the repo root. `features/auth/` means `lib/features/auth/`.

## Rules every task must meet (definition of a finished task)

A task is checked off only when all of these hold. They are not repeated in each task.

1. `flutter analyze --fatal-infos --fatal-warnings` is clean (`very_good_analysis`, doc comments
   on public members). Comments explain *why* (CLAUDE.md §11).
2. `dart format --output=none --set-exit-if-changed lib test tool` passes.
3. `dart run tool/check_design_tokens.dart` reports `0 violations`.
4. `flutter test --exclude-tags golden` is green on the whole suite.
5. One public widget per file, about 300 lines at most (split a bloc's handlers into `part`
   files or private helpers if it grows past that). Domain files import no Flutter, `dio`,
   `json_*` or `data/`. Repositories never throw.
6. RTL-safe layout. User-facing text only from `context.l10n`. Emails go through 002's `bidi`
   helpers (`isolate()` / `ltr()`). The code boxes are always left to right.
7. **Nothing personal is logged or put in a location.** Log outcome and state **types** only,
   never an email, code, password or token (FR-032). The email, code and passwords never go in a
   path, a query or `extra`; only `from` travels (recovery-routing §4). States and params
   override `toString` without them.
8. Generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`) are
   regenerated and left in the working tree.
9. **No request to the real server** from tests or tools. Every reply is captured
   (contracts/recovery-api.md §3); tests use `test/helpers/fake_http_client_adapter.dart` and the
   fixtures. The only real requests are the device checks (T051), each approved by Maro first.
10. Nothing is committed unless Maro asks (see Notes).

## Page test standard (PTS)

Every page test in `test/features/auth/presentation/pages/` covers, as in spec 003:

1. `en` (LTR) and `ar` (RTL), each at 360 × 640 with text scale 1.3: `tester.takeException()` is
   `null`, both with the keyboard closed and with `MediaQuery.viewInsets.bottom` set to 300. With
   the inset, the focused field (or the code boxes) and the main button are on screen (FR-035,
   SC-009).
2. Each submit state: loading (the button's `isLoading`, a second tap sends nothing, back is
   ignored), error (values kept), and offline (banner shown, nothing sent) (FR-033).
3. Semantics: every control has a label, tap targets are ≥ `AppSizes.minTapTarget`, and the
   reading order is sensible in both directions (FR-037).
4. Keyboard actions: "next" moves to the next field; "done" on the last field submits.

Component tests in `test/core/widgets/` use 002's `test/helpers/component_harness.dart` and its
component test standard (002 tasks.md, "CTS").

---

## Phase 1: Setup (strings, fixtures)

**Purpose**: every 004 string, and the 20 captured fixtures checked in with a test that keeps
them masked. Nothing in the app uses them yet. No package changes (plan, Technical Context).

- [X] T001 Add every 004 string to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, with a
  `@key` description each (002's style), then run `flutter gen-l10n`.
  - **Copy comes from the designs**: `docs/design/auth/Auth Screens.dc.html` and the PNGs in
    `docs/design/auth/forget-pass/{en,ar}/` (A.6–A.9, A.15). When the export has no text for a
    key (errors, semantics, the five undesigned parts), write it in the export's tone, starting
    from research R12's drafts, and list those keys in
    `specs/004-password-recovery/strings-for-review.md` (key, EN, AR, where it shows). Maro
    reviews them with the frames in T050.
  - Keys, by group (names follow 003's prefixes; rename to fit the design and record renames in
    `strings-for-review.md`):
    - A.6: `resetEmailTitle`, `resetEmailBody` (the "6-digit code" line), `resetSendCode`,
      `resetSendingHint` ("Sending can take up to a minute", research R4), `resetRememberedIt`,
      `resetSignInLink`;
    - A.7: `resetCodeTitle`, `resetCodeSentTo` (`{email}`: "If {email} has an account, we've
      sent it a code."), `resetCodeSpamHint`, `resetResendIn` (`{time}` String, m:ss),
      `resetResendCode`, `resetNewCodeSent`, `resetCodeChecking`, `resetCodeWrong` ("That code
      didn't work. Check it, or request a new one."), `resetCodeExpired`, `resetCodeTooMany`
      ("Too many wrong codes. Try again later.", FR-034; copy by Maro at T050),
      `otpFieldLabel` ("Code"), `otpDigitOf` (`{position}`, `{total}`: "digit 2 of 6"),
      `resetResendUnavailable` (semantics while the countdown runs);
    - A.8: `resetNewPasswordTitle`, `resetNewPasswordBody`, `newPasswordLabel`,
      `confirmPasswordLabel`, `passwordsMatch`, `errorPasswordsDontMatch`, `errorConfirmEmpty`,
      `resetSaveAndSignIn`;
    - A.9: `passwordUpdatedTitle`, `passwordUpdatedBody` ("You're signed in with your new
      password"), `passwordUpdatedSignedInAs` (`{email}`), `passwordUpdatedContinue`;
    - Sign in: `signInPasswordUpdatedBanner` ("Password updated. Sign in with your new
      password.", FR-019);
    - A.15 and Profile: `profileChangePassword`, `changePasswordTitle`,
      `changePasswordStaySignedIn` ("You'll stay signed in on this device."),
      `currentPasswordLabel`, `changePasswordForgotCurrent`, `changePasswordButton` ("Update
      password"), `errorCurrentPasswordWrong`, `errorPasswordSameAsCurrent`,
      `changePasswordWaitCountdown` (`{seconds}` int, ICU plural, as `signInWaitCountdown`),
      `passwordUpdatedSnackbar`.
  - Reuse what exists: `signInTooManyAttempts` ("Too many attempts. Please try again later.",
    FR-034's "any other limit"; no duplicate key), `stepCounter` ("2 / 3"), `errorEmail*`,
    `errorPassword*`,
    `passwordRule*`, `authShowPassword` / `authHidePassword`, `errorNetwork`, `errorTimeout`,
    `errorServer`, `errorUnknown`.
  - Don't remove `forgotPasswordTitle` / `forgotPasswordPlaceholderBody` yet: the placeholder page
    still uses them until T023. If A.6's title is the same text, T023 keeps `forgotPasswordTitle`
    and drops `resetEmailTitle`.
  - `test/l10n/arb_parity_test.dart` (003) must pass: same keys and placeholders in EN and AR.
  - Done 2026-10-28: 42 keys added to both files, with the copy taken from the A.6–A.9 exports
    in `Auth Screens.dc.html` and from the A.15 PNGs. Changes from the list above:
    - `forgotPasswordTitle` is reused for A.6, since the text matches in EN and AR, so there is
      no `resetEmailTitle`;
    - there is no `resetNewPasswordBody`: A.8's only line under its title is "At least 6
      characters.", which the checklist replaces;
    - two keys were added: `confirmNewPasswordLabel` (A.15 says "Confirm new password", while
      A.8 says "Confirm password") and `resetResendAvailable` (the screen-reader announcement
      when resend opens).
    `strings-for-review.md` lists the new copy, where the app departs from the exports
    (Western digits in Arabic, the dropped "At least 6 characters" line, the back label), the
    reused keys. It had one open question for T027, Western or Eastern Arabic digits in the
    countdown; Maro chose Western, as in the rest of the app (2026-10-28). The ARB parity test
    passes.
- [X] T002 [P] Check in the 20 captured fixtures (contracts/recovery-api.md §3; the files and the
  README's spec 004 section are already written in `test/fixtures/api/auth/`).
  - Add loaders for them to `test/features/auth/auth_fixtures.dart`, next to 003's.
  - Add `test/features/auth/data/recovery_fixtures_test.dart`. Each of the 20 files parses as
    `{status, headers, body}` with the status its name says. Across each file, no email other
    than `student@example.com`, no JWT (`eyJ`) and no `Bearer` value. In the **body strings**
    only, no word-bounded 6-digit number (`\b\d{6}\b`), after allowing the masked id
    `00000000-0000-0000-0000-000000000001` and the masked trace ids (contracts/recovery-api.md §3,
    masking). Never put the real captured codes in the test.
  - Done 2026-10-28. `recoveryFixtureNames` (20 names) is in `auth_fixtures.dart`. The test
    also checks that this list matches the `forgot_`, `verify_`, `reset_` and `change_` files on
    disk, so a new capture can't go unchecked, and it has one guard test for the 6-digit pattern
    itself. 42 tests pass.
  - Mutation check: putting a 6-digit code and a real email into
    `verify_invalid_code_400.json` made the test fail. The file was then restored from git.

**Checkpoint**: `flutter gen-l10n` and `flutter analyze` are clean; the fixture test passes.

---

## Phase 2: Foundational (core changes, domain, data, routes)

**Purpose**: everything every story needs: the core utilities, the timeout parameter, the prefs
keys, the outcomes, the use cases, the data layer, the route names and DI.

**⚠️ CRITICAL**: no user story work can start until this phase is complete.

### Core changes (contracts/network-changes.md)

- [X] T003 [P] `lib/core/utils/digits.dart`: `String westernDigits(String text)` folds
  Arabic-Indic (U+0660–0669) and Persian (U+06F0–06F9) digits to `0`–`9` and passes everything
  else through, plus `int? digitValue(int rune)`. Move the logic out of `CountryCatalog._digitValue`
  (`lib/core/utils/country_catalog.dart`), which then calls `digitValue`, so there is one copy
  (research R8). Tests: `test/core/utils/digits_test.dart` (each range, mixed text, non-digits
  kept); `test/core/utils/country_catalog_test.dart` stays green unchanged.
- [X] T004 [P] `lib/core/utils/ticker.dart`: `abstract interface class Ticker { Stream<void>
  every(Duration interval); }` and `PeriodicTicker` (`Stream.periodic`), with doc comments
  (research R6). Add `test/helpers/fake_ticker.dart`: a `FakeTicker` whose `tick()` emits on
  demand to every listener, and which records cancellation. Tests:
  `test/core/utils/ticker_test.dart` (`PeriodicTicker` under `fakeAsync`; cancel stops it) and a
  small test of `FakeTicker` itself.
  - Done 2026-10-28, with one change: `PeriodicTicker` is tested in real time with a 20 ms
    interval, and each check relies only on a lower bound, so a slow machine can't make it flaky.
    `fake_async` isn't a direct dev dependency (adding one needs Maro's OK), and `testWidgets`'
    fake clock left a periodic timer pending and hung on cancel.
- [X] T005 [P] Add the optional `Duration? receiveTimeout` parameter to `ApiClient.post` only
  (`lib/core/network/api_client.dart`). `lib/core/network/dio_api_client.dart` passes it through
  `Options(receiveTimeout: …)`, as `upload` sets its send timeout; `null` keeps the 30 s from
  `dio_factory.dart` (network-changes §1). The mocktail mocks need no change; update any
  hand-written fake. Tests in `test/core/network/dio_api_client_test.dart`: the value reaches the
  request options; the default is untouched; a timeout still throws `TimeoutException`.
- [X] T006 [P] Extend `PreferencesService` (`lib/core/storage/preferences_service.dart` and
  `preferences_service_impl.dart`), network-changes §5: `change_password_failures` (int, default
  0; `readChangePasswordFailures` / `writeChangePasswordFailures`) and
  `change_password_wait_until` (int epoch ms, nullable; writing `null` removes it;
  `readChangePasswordWaitUntil` / `writeChangePasswordWaitUntil`). Same types and error handling
  as 003's sign-in keys. Tests in `test/core/storage/preferences_service_impl_test.dart`.
- [X] T007 [P] Pin the error interceptor with the fixtures (network-changes §2), in
  `test/core/network/error_interceptor_test.dart`:
  - `change_wrong_current_400.json` on `Auth/change-password` with a stored token →
    `ServerException(400)` and **no** expiry signal (FR-031);
  - `change_no_token_401.json` with a stored token sent → exactly one expiry signal (FR-026);
  - a 400 and a 401 on `Auth/forgot-password`, `Auth/verify-otp` and `Auth/reset-password` →
    never a signal (public endpoints).
  No interceptor change is expected. If a test fails, stop and update the plan first.
  - Done 2026-10-28: no interceptor change was needed; the tests pass as the contract says.
- [X] T008 [P] Redactor tests (network-changes §3, research R10) in
  `test/core/logging/redactor_test.dart` and `test/core/logging/sentry_scrubber_test.dart`:
  the four request bodies with sample values (`email`, `otp`, `newPassword`, `currentPassword`,
  `confirmPassword`) and the R1 reply bodies keep no email, code or password. No Redactor change
  is expected.
  - Done 2026-10-28: no Redactor change was needed. The tests also cover a reply that would
    echo the email.

### Domain (`features/auth/domain/`, data-model §1–3)

- [X] T009 [P] Entities in `features/auth/domain/entities/`:
  - `password_recovery_params.dart`: `RequestCodeParams(email)`, `VerifyCodeParams(email, code)`,
    `ResetPasswordParams(email, code, newPassword)`, `ChangePasswordParams(currentPassword,
    newPassword)`. `Equatable`; `toString()` names the type only (FR-032);
  - `request_code_outcome.dart`: sealed `RequestCodeOutcome` → `CodeSent`,
    `CodeSentUnconfirmed`, `ResendTooSoon(int seconds)`;
  - `verify_code_outcome.dart`: sealed `VerifyCodeOutcome` → `CodeAccepted`, `CodeInvalid`,
    `CodeExpired`, `CodeAttemptsExceeded`;
  - `reset_password_outcome.dart`: sealed `ResetPasswordOutcome` →
    `PasswordResetAndSignedIn(Session)`, `PasswordResetButSignInFailed(String email)`,
    `ResetCodeRejected(VerifyCodeOutcome reason)` (only the three rejections; assert it);
  - `change_password_outcome.dart`: sealed `ChangePasswordOutcome` → `PasswordChanged`,
    `WrongCurrentPassword`.
  Tests: extend `test/features/auth/domain/entities/outcomes_test.dart` (equality; no email,
  code or password in any `toString()`).
- [X] T010 [P] `features/auth/domain/entities/change_password_attempts.dart`: the same shape and
  API as `SignInAttempts` (`failures` 0–4, `waitUntil`, `maxFailures = 5`, `wait = 30 s`,
  `remaining(now)`, `isWaiting(now)`), as a separate type so the two counts can't mix (FR-024a).
  Test: `test/features/auth/domain/entities/change_password_attempts_test.dart`, mirroring
  `sign_in_attempts_test.dart`.
- [X] T011 Contracts (depends on T009, T010):
  - `features/auth/domain/repositories/auth_repository.dart` gains `requestResetCode`,
    `verifyResetCode`, `resetPassword` (resets, then signs in and saves the session) and
    `changePassword`, each `Future<Either<Failure, …Outcome>>` (data-model §2);
  - `features/auth/domain/repositories/auth_preferences_repository.dart` gains
    `readChangeAttempts()` (clears an ended wait on the way), `recordChangeFailure(DateTime now)`
    and `clearChangeAttempts()`.
  Doc comments state that none throws.
- [X] T012 [P] Reset use cases in `features/auth/domain/usecases/`, each with one public `call()`
  and a test in `test/features/auth/domain/usecases/`:
  - `request_reset_code_usecase.dart` and `verify_reset_code_usecase.dart`: pass through;
  - `reset_password_usecase.dart`: on **any** successful reset (`PasswordResetAndSignedIn` **or**
    `PasswordResetButSignInFailed`) it calls `leaveGuestMode()` and `clearAttempts()` (003's
    sign-in count and its 30 s wait), as `SignInUseCase` does (FR-017, research R3). On
    `ResetCodeRejected` or a `Failure` it touches neither. Tests cover all four paths.
- [X] T013 [P] Change use cases in `features/auth/domain/usecases/`, with tests:
  - `change_password_usecase.dart` (takes the clock, `DateTime Function() now`):
    `WrongCurrentPassword` → `recordChangeFailure(now())`; `PasswordChanged` →
    `clearChangeAttempts()`; offline, timeout and server failures record nothing (FR-024a);
  - `get_change_password_attempts_usecase.dart`;
  - `sign_out_usecase.dart` and `expire_session_usecase.dart` also call `clearChangeAttempts()`
    (research R9). Update `sign_out_usecase_test.dart` and `expire_session_usecase_test.dart`.
  - Done 2026-10-28: both now take `AuthPreferencesRepository` as a second argument, so
    `auth_dependencies.dart` and the shared test setup (`test/features/auth/auth_bloc_setup.dart`,
    `quietAuthPreferences()` stubs `clearChangeAttempts`) were updated. Sign-out clears the count
    **before** `AuthRepository.signOut()`, with the rest of the device and ahead of the logout
    request (data-model §6); expiry clears it after `expireSession()`.

### Data (`features/auth/data/`, data-model §4, recovery-api §2)

- [X] T014 [P] Models in `features/auth/data/models/` (`json_serializable`, `fromParams`):
  - `forgot_password_request_model.dart` `{email}`, `verify_otp_request_model.dart`
    `{email, otp}`, `reset_password_request_model.dart`
    `{email, otp, newPassword, confirmPassword}`, `change_password_request_model.dart`
    `{currentPassword, newPassword, confirmPassword}`. No other keys (Swagger,
    `additionalProperties: false`). `confirmPassword` is filled from `newPassword`. Passwords
    are never trimmed;
  - `acknowledged_model.dart`: `AcknowledgedModel.fromData(Object? data)` accepts **only**
    `true`; any other value throws `ParseException`.
  Run `build_runner`. Tests: extend `test/features/auth/data/models/request_models_test.dart`
  (exact JSON keys) and `response_models_test.dart` (`AcknowledgedModel` on the `data` of every
  `*_success_200.json`; `false`, `null`, `{}` and a string are rejected).
- [X] T015 `features/auth/data/datasources/auth_remote_data_source.dart` gains
  `forgotPassword`, `verifyOtp`, `resetPassword` and `changePassword`, each `Future<void>`
  through 001's parser and `AcknowledgedModel` (depends on T005, T014).
  - `forgotPassword` passes `receiveTimeout: const Duration(seconds: 90)`, the only call that
    does (research R4, CLAUDE.md v1.13 §5). Name the constant and point its comment at the plan's
    Complexity Tracking.
  - `changePassword` is not public (it carries the session); the other three are already in
    `ApiEndpoints.publicEndpoints`.
  Tests in `test/features/auth/data/datasources/auth_remote_data_source_test.dart`: the body and
  path of each, the 90 s option on forgot-password only, each success fixture, and a 400 fixture
  surfacing as `ServerException(400, message)`.
- [X] T016 `features/auth/data/repositories/auth_repository_impl.dart`: `requestResetCode`,
  `verifyResetCode` and `resetPassword` (depends on T011, T015). The file already has 287
  lines, so research R2's matching goes in a new
  `features/auth/data/repositories/recovery_reply_mapping.dart` (plain functions over a
  `ServerException`, tested in `test/features/auth/data/repositories/recovery_reply_mapping_test.dart`),
  and the repository only calls it. Messages are matched lower-cased, by substring (research R2):
  - request code: `TimeoutException` → `Right(CodeSentUnconfirmed)`; a 400 containing `wait`
    and `seconds` → `ResendTooSoon(n)`, n read from the text, 60 if absent;
  - check and reset: `too many` → `CodeAttemptsExceeded`; `expired` without `invalid` →
    `CodeExpired`; any other code message (e.g. "Invalid or expired code") → `CodeInvalid`;
  - reset: a 400 whose message mentions `password` → `Left(Failure.validation({'NewPassword':
    [message]}))`; problem details pass through as `Failure.validation`;
  - reset 200 → the existing `_signInAndSave` with the new password → `PasswordResetAndSignedIn`;
    if that throws, `PasswordResetButSignInFailed(email)`, never a `Failure` (the password did
    change);
  - everything else through `mapExceptionToFailure`, so a 429 stays `Failure.server(statusCode:
    429)` for the bloc to show (FR-034); log exception types only.
  Tests in a new `test/features/auth/data/repositories/auth_repository_recovery_test.dart`, with
  every forgot/verify/reset fixture through the fake adapter: each reply in recovery-api §2 →
  its outcome; a timeout → `CodeSentUnconfirmed`; reset 200 then login 200 saves the session
  (restored at next launch); reset 200 then a failed login → `PasswordResetButSignInFailed`;
  offline / 5xx → failures.
  - Done 2026-10-28, with three changes:
    - The four repository methods live in a new part file,
      `features/auth/data/repositories/auth_repository_recovery.dart`, as a private extension
      that `AuthRepositoryImpl`'s overrides call, so `auth_repository_impl.dart` stays near 300
      lines (plan, Structure decision).
    - Only a **reply** timeout means `CodeSentUnconfirmed`. A connect or send timeout may never
      have reached the server, so it stays `Failure.timeout` (Maro, 2026-10-28; research R4).
    - Reset's "Too many attempts" is tested with `verify_too_many_attempts_400`, since no reset
      capture of it exists (recovery-api §2).
- [X] T017 Same file: `changePassword` (depends on T016, same file). `incorrect password` →
  `WrongCurrentPassword`; a password-rule 400 → `Failure.validation({'NewPassword': […]})`;
  problem details (`ConfirmPassword`, …) → `Failure.validation`; a 401 → `Failure.unauthorized`
  (001's interceptor has already signalled the expiry, FR-026). Tests in a new
  `test/features/auth/data/repositories/auth_repository_change_test.dart` with every `change_*`
  fixture.
- [X] T018 [P] `features/auth/data/repositories/auth_preferences_repository_impl.dart`:
  `readChangeAttempts`, `recordChangeFailure` (the 5th failure sets `waitUntil = now + 30 s` and
  resets `failures` to 0, as the sign-in count does) and `clearChangeAttempts`, on T006's keys.
  Tests in `test/features/auth/data/repositories/auth_preferences_repository_impl_test.dart`.
  - Done 2026-10-28: `AuthLocalDataSource` also gained the four pass-throughs to T006's keys
    (`read`/`writeChangePasswordFailures`, `read`/`writeChangePasswordWaitUntil`, as `DateTime`),
    tested in `auth_local_data_source_test.dart`.

### Routes and DI

- [X] T019 Route names and the public table (recovery-routing §1), in
  `lib/app/router/app_routes.dart` and `lib/app/router/route_access.dart`:
  - names and paths: `forgotPasswordCode` `/forgot-password/code`, `forgotPasswordNew`
    `/forgot-password/new-password`, `forgotPasswordDone` `/forgot-password/done`,
    `changePassword` `/profile/change-password`, `changePasswordReset` `…/reset`,
    `changePasswordResetCode` `…/reset/code`, `changePasswordResetNew` `…/reset/new-password`;
  - the four `/forgot-password…` paths join `AppRoutes.authPaths` (public, and never a `from`
    target); the `/profile/change-password…` paths are in no table (account-only);
  - `isValidReturnPath` rejects `/profile/change-password/reset` and everything under it;
  - `lib/app/router/recovery_email_handoff.dart`: `RecoveryEmailHandoff` with `put(String)` and
    `String? take()` (returns and empties), in memory only (recovery-routing §2).
  Tests: `test/app/router/app_routes_test.dart`, `route_access_test.dart` (each new path's
  access) and a new `recovery_email_handoff_test.dart`.
  - Done 2026-10-28. The three new public paths have no page until T029, T033 and T034, which
    broke 003's router test "every auth route has a page here". Maro chose to narrow that test:
    `test/app/router/app_router_test.dart` lists them in `pendingRecoverySteps`, and each of
    those tasks moves its path back into the test's `pages` map.
- [X] T020 DI in `lib/app/di/auth_dependencies.dart`: lazy singletons for the five new use cases
  and `Ticker` (`PeriodicTicker`). The bloc and the cubit are registered by their stories (T021,
  T038). Test: `test/app/di/injection_test.dart` resolves them.
  - Done 2026-10-28: the `Ticker` is registered only when none is, as the clock is, so a test
    can register a `FakeTicker` first.

**Checkpoint**: the whole data path works from the fixtures; nothing is on screen yet.

---

## Phase 3: User Story 1 — Request a reset code (Priority: P1) 🎯 MVP part 1 of 3

**Goal**: "Forgot password?" on Sign in opens A.6, which sends a code for the trimmed,
lower-cased email and hands over to the code step. The spec 003 placeholder is gone.

**Independent Test**: page and route tests: from Sign in with an email typed, "Forgot password?"
opens A.6 with that email; "Send code" sends one request and asks for the code step, with the
same result for `forgot_success_200.json` and `forgot_unknown_email_200.json` (SC-002). On a
device it needs US2 for the code screen.

- [X] T021 [US1] `PasswordRecoveryBloc` in `features/auth/presentation/bloc/`
  (`password_recovery_bloc.dart`, `password_recovery_event.dart`, `password_recovery_state.dart`,
  freezed), data-model §7:
  - the full state shape now (`mode`, `step`, `email`, `requestedEmail`, `code`, `acceptedCode`,
    `newPassword`, `confirmation`, `status`, `error`, `notice`, `resendAt`, `session`, `touched`),
    and every event declared. `toString` holds no email, code, password or session;
  - dependencies: the reset use cases, `GetConnectivityStatusUseCase`, `Ticker`, and the clock
    `DateTime Function() now`;
  - handlers for this story: `EmailChanged`; `EmailSubmitted` (invalid → touched, nothing sent;
    offline → `error: offline`, nothing sent; **same email as `requestedEmail` while `resendAt`
    is in the future → step `code`, nothing sent** (FR-010); otherwise request: `CodeSent` /
    `CodeSentUnconfirmed` → step `code`, `requestedEmail` set, `resendAt = now + 60 s`, code
    cleared; `ResendTooSoon(n)` → step `code`, `resendAt = now + n s`, **no message** (FR-034);
    `Failure.server(statusCode: 429)` → `error: tooManyAttempts`; other failures → `error`);
    `FlowExited` and `close()` clear the email, code, passwords and session and cancel the ticker;
  - an in-flight flag set before the first `await`, so ten rapid submits send one request
    (SC-003). The email is sent as `EmailInput.normalized`;
  - register as a factory in `lib/app/di/auth_dependencies.dart`.
  Tests: `test/features/auth/presentation/bloc/password_recovery_bloc_email_test.dart`
  (`bloc_test`, `FakeTicker`, a fake clock): each transition above, ten submits → one call,
  `FlowExited` clears everything, and `toString` holds no personal data.
  - Done 2026-10-28, with these changes:
    - The state's `code` and `confirmation` need T024 and T030, which Maro had pulled forward
      into this phase (2026-10-28).
    - Only `RequestResetCodeUseCase` is a dependency for now. T026 and T032 add the verify and
      reset use cases with their handlers, since an unused field fails the analyzer.
    - The state also holds `resendRemaining`, the time left as of the last tick. A page can't
      read the clock, and a tick must change the state to rebuild it.
    - Two events were added to data-model §7's list:
      - `FieldLeft(field)` feeds `touched`, as Sign in's `fieldLeft`;
      - `BackRequested` is the "back" rows of the transition table. T026 and T032 handle it.
    - `Ticked` is public, documented as internal, like 003's `AuthEvent.sessionExpired`: the
      bloc and its events are separate libraries.
    - The countdown starts here: `Ticker.every(1 s)` → `Ticked` → `resendRemaining`, read from
      the clock, stopping at 0. T026 adds its own tests on the code step.
    - `EmailChanged` during a request is kept, so the field and the state can't disagree. The
      request keeps the email it sent.
    - `close()` can't emit, so it only cancels the ticker; the state goes with the bloc.
    - It is registered with `registerFactoryParam` (mode, starting email), as `AuthBloc` is.
    - Test helpers: `MockRequestResetCodeUseCase` and `MockPasswordRecoveryBloc` in
      `test/helpers/mocks.dart`, and `test/features/auth/recovery_test_setup.dart`
      (`FakeRecovery`, `registerFakeRecovery`).
- [X] T022 [US1] `ForgotPasswordEmailPage` (A.6) in
  `features/auth/presentation/pages/forgot_password_email_page.dart`, public mode. Page-private
  parts go in `features/auth/presentation/widgets/`.
  - `AppStepHeader` 1 / 3, title and body from the design, `AppTextField` for the email
    (email keyboard, autofill email, done → submit; at most 254 characters, FR-002),
    `AppButton` "Send code", and "Remembered it? Sign in".
  - While a request runs, `resetSendingHint` shows under the button **from the first frame of
    loading, for every email** (research R4: a delayed hint would leak which emails are
    registered).
  - Callbacks, as `SignInPage` does: `onCodeRequested`, `onBack`, `onSignIn`. `PopScope`
    ignores back while a request runs.
  - Offline: `OfflineBanner`, nothing sent; timeout, server and unknown errors in an
    `AppBanner`, values kept.
  Tests: `test/features/auth/presentation/pages/forgot_password_email_page_test.dart`, the full
  PTS, plus: the prefilled email; the hint visible on the first loading frame; a registered and
  an unknown email give the same widgets and text (SC-002).
  - Done 2026-10-28, with these changes:
    - The error shows in `AppBanner.error` without a title, above the button, announced as
      it appears. Phase 3 first used Sign in's error line; in phase 4 Maro chose the banner for
      A.6 and A.7 alike and made the banner's title optional (2026-10-28). The banner, the
      button and the sending hint are `widgets/recovery_submit.dart`.
    - The message for each error is `widgets/recovery_error_message.dart`, for every step.
    - Offline shows the `OfflineBanner` and the `errorNetwork` line, as on Sign in.
    - The 254-character limit is `EmailInput`'s `tooLong` rule, as on Sign in, because
      `AppTextField` has no `maxLength`.
    - The page keeps the bloc from `initState`, since the focus listener also runs while the
      page is torn down, and it sends nothing to a closed bloc.
    - The SC-002 test runs both captured replies through the real API stack and repository.
- [X] T023 [US1] Routes and Sign in (recovery-routing §1–3):
  - `lib/app/router/recovery_routes.dart` (new; `auth_routes.dart` already has 228 lines): the
    public `ShellRoute` whose builder creates one `PasswordRecoveryBloc` (the route's only
    `getIt` call) and a `ConnectivityCubit`, started with `RecoveryMode.public` and
    `RecoveryEmailHandoff.take()`. Add the `/forgot-password` route (the other three come in
    T029, T033, T034). `from` is kept on every step. `auth_routes.dart` drops the placeholder
    route, creates the handoff once per router, and includes these routes;
  - `SignInPage.onForgotPassword` becomes `ValueChanged<String>` with the typed email; the route
    puts it in the handoff and pushes `withFrom('/forgot-password', from)`. Update
    `sign_in_page_test.dart` and `sign_in_page_guest_test.dart`;
  - leaving the shell (back from step 1, "Remembered it? Sign in") adds `FlowExited` first. Back
    pops, or `go('/sign-in')` when nothing is below;
  - **remove** `forgot_password_placeholder_page.dart`, its test, its mapping in
    `test/app/router/app_router_test.dart`, and `forgotPasswordPlaceholderBody` (and
    `forgotPasswordTitle` unless A.6 reuses it, T001) from both ARB files (FR-001).
  Tests: `test/app/router/recovery_routes_test.dart`: signed out and guest reach
  `/forgot-password` (public); a signed-in student is sent away by rule 3; the email typed on
  Sign in arrives prefilled and a second visit starts empty; **`extra` is `null` on every
  recovery navigation** and no location holds the email.
  - **Bloc survival, tested first** (the whole design rests on it): with throwaway stand-in pages
    for the later steps, the test goes Sign in → push `/forgot-password` → push `…/code` → push
    `…/new-password` → `go('/forgot-password/done?from=…')`, and asserts that each step reads
    **the same `PasswordRecoveryBloc` instance** with its state intact. T029, T033 and T034 swap
    the stand-ins for the real pages and keep the test. If it fails, stop and change the routing
    contract first (for example, a flow-scoped bloc owned by `AuthRoutes`, like the handoff, and
    closed on `FlowExited`). A.8 → A.9 stays a `go`: a pushed A.9 would leave Continue facing the
    pushed-screen problem 003 solved with `AuthScreenExit`.
  - Done 2026-10-28. The bloc-survival test passed first, so the routing contract stands. Notes:
    - `RecoveryRoutes.publicFlow(handoff:, steps:)` takes the later steps' routes, relative to
      `/forgot-password`. The app passes none until T029, T033 and T034 add them; the test
      passes stand-ins.
    - Sign in passes its `from` on to `/forgot-password` (recovery-routing §3). Leaving from a
      link goes to Sign in with that `from`.
    - Until T029, "Send code" pushes `/forgot-password/code`, which has no page yet.
    - The tests read the location from `router.state`: go_router keeps a pushed route out of
      the configuration's own `uri`.
    - `app_router_test.dart` maps `/forgot-password` to `ForgotPasswordEmailPage` and
      registers a fake recovery bloc. `strings-for-review.md` records the removed key.
    - The audits that opened the placeholder (`test/audit/auth_audit_screens.dart`: the
      small-screen sweep, the tap-target audit and 003's auth screens audit) now open A.6 as
      "A.6 Reset email" and register the fake recovery bloc.

**Checkpoint**: A.6 works end to end in tests; the placeholder is gone.

---

## Phase 4: User Story 2 — Enter the code (Priority: P1) 🎯 MVP part 2 of 3

**Goal**: A.7: six boxes with paste and one-time-code autofill, an automatic check on the 6th
digit, wrong/expired/too-many messages, a 60 s resend countdown in m:ss, and back to fix the
email. A cold link to the code step lands on step 1.

**Independent Test**: with US1, page and bloc tests drive the code step from each verify fixture;
on a device, a pasted code opens the next step (needs US3's page for that last hop).

- [X] T024 [P] [US2] `features/auth/presentation/bloc/otp_input.dart`: `OtpInput` folds
  Arabic-Indic and Persian digits with `westernDigits`, then requires **exactly 6 of `0`–`9`**;
  errors `empty`, `incomplete`. Test: `test/features/auth/presentation/bloc/otp_input_test.dart`.
  - Done 2026-10-28 in phase 3, since T021's state needs it (Maro). `normalized` gives the
    folded code, as `EmailInput.normalized` does.
- [X] T025 [P] [US2] `AppOtpField` in `lib/core/widgets/app_otp_field.dart`, exported from
  `widgets.dart` (contracts/shared-components.md):
  - one invisible but focusable `TextField` (`keyboardType: number`,
    `autofillHints: [AutofillHints.oneTimeCode]`, `textInputAction: done`) under a `Row` of
    `length` boxes painted from `FieldFrame`'s tokens; the caret's box has the focused border,
    and `hasError` gives every box the error border;
  - a formatter keeps digits only, folds them with `westernDigits`, and cuts to `length`:
    "481 516", "481-516" and "٤٨١٥١٦" fill all six; a paste replaces what was typed, and
    one without exactly six digits fills nothing (spec US2 scenario 3, Maro at implement);
  - `onCompleted` fires once when the value reaches `length`; `enabled: false` locks it;
  - always left to right (`Directionality.ltr`), Western digits; box width
    `(width − gaps) / length` clamped to the token range, each box at least 48 × 48;
  - one semantics node: label "Code", value "digit {n} of 6" plus the digits so far; the painted
    boxes are excluded.
  - Add a section to the dev gallery (`lib/app/dev/gallery/sections/fields_section.dart`: empty,
    partly filled, error, disabled); update `gallery_sections_test.dart` if it counts entries.
  Tests: `test/core/widgets/app_otp_field_test.dart` (CTS): typing, delete, each paste above,
  autofill text arriving at once, `onCompleted` once, LTR inside an RTL app, no overflow at
  360 × 640 × 1.3, ≥ 48 boxes, the single semantics node.
  - Done 2026-10-28, with these changes:
    - Paste: the spec's rule, not "keeps the first six" (Maro). `OtpInputFormatter`
      (`core/widgets/src/otp_input_formatter.dart`) treats several characters arriving at once
      as a paste; it replaces the code only with exactly six digits. Failing that, it keeps
      the whole new text when that holds exactly six digits, so an autofill after a few typed
      digits works (Maro, 2026-10-29, after review).
    - The text field lies on top of the boxes, transparent, so a tap or long press (Paste) on
      any box reaches it. It is one line that never scrolls, so a drag over the boxes scrolls
      the page (a multi-line field swallowed it; the gallery scroll test caught that).
    - Layout: no `LayoutBuilder`, because the auth screens size their form with
      `IntrinsicHeight`. The boxes are `max(48, otpBoxWidth)` wide and the gaps are flexible up
      to s8, so they narrow on a 360-wide phone. Tested inside `IntrinsicHeight`.
    - New tokens, from the A.7 frame: `AppSizes.otpBoxWidth` 48, `otpBoxHeight` 60,
      `otpCaretHeight` 26, `AppStrokes.caret` 2, and the text role `otpDigit` (26 / 800).
    - Borders follow `FieldFrame`'s tokens, as the contract says: resting hairline 1, focused
      1.5, error 2. The frame draws 1.5 resting and 2 focused.
    - Semantics: one text-field node, label "Code", the digits as its value and
      "digit {n} of 6" as its hint, keeping the field's own actions.
    - Gallery: four specimens in the fields section (live, partly filled, error, disabled).
- [X] T026 [US2] Code-step handlers in `PasswordRecoveryBloc` (depends on T021, T024),
  data-model §7:
  - `CodeChanged` adds `CodeSubmitted` on the 6th digit; `CodeSubmitted` checks connectivity,
    then `in progress` (the page locks the boxes); `CodeAccepted` → step `newPassword`,
    `acceptedCode` set; `CodeInvalid` / `CodeExpired` / `CodeAttemptsExceeded` → the matching
    `error`, code cleared (`codeAttemptsExceeded` shows "Too many wrong codes. Try again
    later." and resend is the way forward, FR-034). Offline keeps the code and sets
    `error: offline` ("Try again" checks the same code); `Failure.server(statusCode: 429)` keeps
    the code and sets `error: tooManyAttempts`;
  - `ResendRequested`: ignored while `resendAt` is in the future or a request runs; otherwise the
    same request as T021, then `notice: newCodeSent`, code cleared, `resendAt = now + 60 s`.
    `ResendTooSoon(n)` only moves `resendAt` to `now + n s`, with no message (FR-034);
  - `_Ticked` every second from `Ticker.every(1 s)` recomputes what's left **from the clock**
    (`resendAt − now`), so time in the background counts (spec edge case);
  - back to the email step keeps `email` and `resendAt` (FR-010). This is `BackRequested`
    (T021): step back to `email`, so A.6's "Send code" opens the code step again. A.6 navigates
    only on a move from `email` to `code`; without this, a second "Send code" does nothing.
  Tests: `test/features/auth/presentation/bloc/password_recovery_bloc_code_test.dart`: each
  outcome; resend blocked during the countdown and while a request runs; the countdown with
  `FakeTicker` and a jumped clock; ten resend taps → one request; resubmitting the same email
  inside the countdown sends nothing, a different email sends and restarts it.
  - Done 2026-10-28, with these changes:
    - The handlers are in `bloc/password_recovery_code_step.dart`, a part file, so the bloc's
      file stays under 300 lines. The bloc now takes `VerifyResetCodeUseCase`.
    - Typing clears the last error and notice. The edit is ignored while a check runs.
    - Resend sends the email the live code went to (`requestedEmail`), not A.6's field.
    - A failure that decided nothing about the code (offline, timeout, server, a 429) keeps it
      for Retry; a refusal clears it.
    - `BackRequested` acts only on the code step and only when no request runs. It keeps the
      email, `requestedEmail` and the countdown, and clears the code and the code step's
      messages, so A.6 shows none of them. The new-password step's back stays for T032.
- [X] T027 [P] [US2] `features/auth/presentation/widgets/resend_line.dart`: "Resend in {time}"
  with m:ss in **Western digits in both languages**, as every number in the app (002's
  decision; Maro, 2026-10-28), in an LTR isolate (research R11), not tappable while counting, then "Resend code" as an `AppTextLink`;
  disabled while a request runs. Semantics say it's unavailable during the countdown, and the
  change to available is announced (FR-037). Test:
  `test/features/auth/presentation/widgets/resend_line_test.dart` (EN and AR both `0:42`, states,
  semantics).
  - Done 2026-10-28. Seconds round up, so a code just sent reads 1:00, never 0:59. While
    counting, screen readers hear `resetResendUnavailable` with the countdown as its value;
    the link is one merged node, a live region with `resetResendAvailable` as its hint. While
    a request runs the link is faded and ignores taps (`AppTextLink` has no disabled state).
- [X] T028 [P] [US2] `features/auth/presentation/widgets/recovery_step_guard.dart`: wraps a step
  page. When the bloc lacks what the step needs (code step: no `requestedEmail`; new-password
  step: no `acceptedCode`; done step: no `session`), it calls `go` to its shell's first step **in
  a post-frame callback** (go_router throws during build) and shows nothing meanwhile (FR-028).
  Test: `test/features/auth/presentation/widgets/recovery_step_guard_test.dart`.
  - Done 2026-10-28. The route passes `onMissing` (the `go`), as the pages get their
    navigation. The guard checks **once**, when the step opens: later the flow itself clears
    what a step needed (a refused code on A.8, `FlowExited` on A.9) and moves the student, and
    checking again would send them to step 1 instead.
- [X] T029 [US2] `VerifyOtpPage` (A.7) in `features/auth/presentation/pages/verify_otp_page.dart`
  and its route `/forgot-password/code` in the public shell, `lib/app/router/recovery_routes.dart`
  (depends on T025–T028). Move `/forgot-password/code` from `pendingRecoverySteps` into `pages`
  in `test/app/router/app_router_test.dart` (T019's note). Build the step into
  `RecoveryRoutes.publicFlow` and swap its stand-in in `recovery_routes_test.dart` for the page
  (T023's note):
  - `AppStepHeader` 2 / 3, `resetCodeSentTo` with the email isolated LTR, `AppOtpField`
    (autofocus, locked while checking, `resetCodeChecking` loading state), the spam hint,
    `ResendLine`, the error `AppBanner` (`resetCodeWrong` / `resetCodeExpired` /
    `resetCodeTooMany` / `signInTooManyAttempts` / network messages), and a short
    `resetNewCodeSent` confirmation after a resend;
  - after an error the boxes clear and focus returns to the first box;
  - on `CodeAccepted`, `push('…/new-password')`; back pops to A.6 (blocked while checking).
    **Every** way of leaving A.7 back to A.6 sends `BackRequested`: the back control, system back
    and the swipe (through `PopScope`'s pop callback). Test each one, then "Send code" again;
  - wrapped in `RecoveryStepGuard`.
  Tests: `test/features/auth/presentation/pages/verify_otp_page_test.dart`, the full PTS, plus:
  paste "481-516" and "٤٨١٥١٦" fill the boxes and check once; each error message; the countdown
  text; back keeps the email on A.6; a cold `/forgot-password/code` lands on A.6. Extend
  `recovery_routes_test.dart` for the new route.
  - Done 2026-10-28, with these changes:
    - The error banner is `AppBanner.error` without a title (Maro: the banner's title is now
      optional, and A.6 uses it too). After offline, a timeout, a server error or a 429 the
      code stays and a "Retry" link (`actionRetry`) checks it again (Maro). The banner, Retry
      and the new-code note are `widgets/code_step_messages.dart`.
    - The new-code confirmation is a tint banner until `AppSnackbar` (T037).
    - "Checking the code…" replaces the spam hint while a check runs, with a spinner.
    - The email in the line under the title is bold, as A.7 draws it: `AuthTitle` takes an
      optional `emphasis`.
    - Focus goes back to the boxes when any request ends, since locking them takes it away.
    - Back sends `BackRequested` from the back control and from `PopScope`'s pop callback,
      which also covers system back and the swipe; the bloc ignores the second one. The route
      test checks the back control, system back and a navigator pop, then "Send code" again.
    - PTS 4 has no "next" or submit key here: the sixth digit checks the code.
    - `app_router_test.dart` maps the code path to where a cold link lands (A.6);
      `recovery_routes_test.dart` opens it through the flow.
    - Until T033, a right code pushes `/forgot-password/new-password`, which has no page yet.
    - Confirmed by Maro on 2026-10-29: every box red after a refused code; `FieldFrame`'s
      strokes (1 / 1.5 / 2) over the frame's; the new tokens; the tint banner for a new code
      until T037; "Checking the code…" with a spinner; the bold email; typing clears the error
      and the notice; Retry only with a kept code; the guard checks once; the new-password
      step's back waits for T032.
    - The checkpoint's fixture test: `verify_otp_page_test.dart` runs each of the five
      `verify_*` fixtures through the real API stack and repository, and checks the banner,
      the boxes and Retry for each.

**Checkpoint**: A.6 → A.7 works in tests, with every verify fixture.

---

## Phase 5: User Story 3 — Choose a new password and get back in (Priority: P1) 🎯 MVP part 3 of 3

**Goal**: A.8 resets the password and signs in; A.9 shows "Password updated" and Continue enters
the app. If the sign-in after the reset fails, Sign in opens with the email and a banner
(FR-019).

**Independent Test**: `password_recovery_flow_test.dart` (T035) runs Sign in → A.6 → A.7 → A.8 →
A.9 → Explore on the fixtures. Together with US1 and US2 this is the MVP.

- [X] T030 [P] [US3] `features/auth/presentation/bloc/confirmed_password_input.dart`:
  `ConfirmedPasswordInput(password)` equals `password`; errors `empty`, `mismatch`. Test:
  `test/features/auth/presentation/bloc/confirmed_password_input_test.dart`.
  - Done 2026-10-28 in phase 3, since T021's state needs it (Maro).
    - `against(password)` re-checks the confirmation when the new password changes.
    - Equality includes the password, since `FormzInput` compares only the value.
- [X] T031 [P] [US3] `AuthBloc` and Sign in (data-model §6, research R3):
  - `features/auth/presentation/bloc/auth_state.dart`: `UnauthReason.passwordReset`;
  - `auth_event.dart` / `auth_bloc.dart`: `AuthEvent.passwordResetButSignInFailed(String email)`
    (data-model §6; Maro, 2026-10-28, analyze):
    - **signed in** (own-account path, FR-027): 003's sign-out unchanged, through
      `_endSession` with `SignOutUseCase` (the device is cleared first, the change-password count
      included, and the logout request goes out after, unawaited), then
      `Unauthenticated(reason: passwordReset, prefillEmail: email)` instead of `signedOut`;
    - **guest or signed out** (public path): no session to end; it emits the same state (the
      reset use case has already left guest mode);
    - a second event while the first is ending the session is ignored, as `_endSession` does;
  - `sign_in_state.dart`: `SignInBanner.passwordUpdated`, next to `accountCreated`;
    `lib/app/router/auth_routes.dart`'s Sign in builder (where `accountCreated` is mapped today)
    maps `UnauthReason.passwordReset` to it with the email prefilled, then sends
    `signInNoticeShown`; `features/auth/presentation/widgets/sign_in_banner_view.dart` shows
    `signInPasswordUpdatedBanner`.
  Tests: a new `test/features/auth/presentation/bloc/auth_bloc_password_reset_test.dart`; extend
  `sign_in_cubit_test.dart` and `sign_in_page_test.dart` for the banner.
  - Done 2026-10-29, with these changes:
    - The banner is `AppBanner.tint` with the `badgeCheck` icon, as the account-created one.
      `signInNoticeShown` clears `passwordReset` too; `app_router_test.dart`'s banner-once loop
      covers it.
    - Found by T035: when Sign in is below the flow (signed out, Sign in → "Forgot password?"),
      `go('/sign-in')` kept that page, because go_router keys a page by its path, so its form
      never got the note, the email or the cleared wait. `lib/app/router/sign_in_notice_refresh.dart`
      makes Sign in's form again when a notice (`passwordReset` or `accountCreated`) arrives
      while it is open, and the route now reads the notice when the form cubit is made (Maro,
      2026-10-29). Test: `test/app/router/sign_in_notice_refresh_test.dart`; turning the
      refresh off fails T035's signed-out case.
- [X] T032 [US3] New-password and done handlers in `PasswordRecoveryBloc` (depends on T026,
  T030), data-model §7:
  - `NewPasswordChanged` / `ConfirmationChanged` (`NewPasswordInput`: spec 003's rules, **6–100
    characters, an English capital letter, an English small letter, a number and a symbol**,
    never trimmed); `NewPasswordSubmitted`: invalid → touched, nothing sent; offline → error;
    `Failure.server(statusCode: 429)` → `error: tooManyAttempts`, values kept;
  - `PasswordResetAndSignedIn(session)` → step `done` with `session` (public mode);
    `ResetCodeRejected(x)` → step `code` with x's error, passwords and `acceptedCode` cleared
    (FR-014); `Failure.validation{NewPassword}` → `error: passwordRejected` (FR-015);
    `PasswordResetButSignInFailed` → a one-off effect the page turns into
    `AuthEvent.passwordResetButSignInFailed(email)`;
  - back to the code step clears the code and `acceptedCode`, keeps `resendAt` (FR-016);
  - `ContinueRequested` → a one-off effect the page turns into `AuthEvent.signedIn(session)`.
  `AuthBloc` is **not** told before Continue, or guard rule 3 would skip A.9 (research R3).
  Tests: `test/features/auth/presentation/bloc/password_recovery_bloc_reset_test.dart`.
  - Done 2026-10-29, with these changes:
    - The one-off effects are `RecoveryExit { signInFailed, continued }` in the state, as sign-up
      does. The pages read the email or the session before adding `FlowExited`, which resets
      the state.
    - The handlers are in `password_recovery_reset_step.dart` (a `part`), to keep the bloc file
      short.
    - A refused code clears the code, both passwords and `acceptedCode`, and keeps `resendAt`;
      back from A.8 does the same. A validation failure on anything but `NewPassword` →
      `server`. Continue counts once, and only on `done` with a session.
    - `passwordsMatch` draws the "Passwords match" line.
- [X] T033 [US3] `ResetPasswordPage` (A.8) in
  `features/auth/presentation/pages/reset_password_page.dart` and its route
  `/forgot-password/new-password` (move it from `pendingRecoverySteps` into `pages` in
  `test/app/router/app_router_test.dart`, T019's note; build it into `RecoveryRoutes` and swap
  its stand-in in `recovery_routes_test.dart`, T023's note):
  - `AppStepHeader` 3 / 3, `AppPasswordField` for the new password (show/hide, autofill
    `newPassword`, next) with 003's `AppChecklist` under it, the confirmation (autofill
    `newPassword`, done → submit) with "Passwords match" and a tick once it matches, and
    `AppButton` "Save and sign in". Both fields sit in an `AutofillGroup`, and a successful reset
    calls `TextInput.finishAutofillContext()`, so the system offers to save the new password
    (spec edge case "Autofill");
  - on `done`, `go('/forgot-password/done?from=…')`, so back can't return to the steps; on a
    rejected code, back to A.7 with its message;
  - on the sign-in failure, the page adds `FlowExited`, sends
    `AuthEvent.passwordResetButSignInFailed(email)`, and then calls `go('/sign-in')` **itself**.
    The guard won't do it: rule 7 leaves an unauthenticated student on a public route, and a
    guest is allowed there too (recovery-routing §3);
  - wrapped in `RecoveryStepGuard`.
  Tests: `test/features/auth/presentation/pages/reset_password_page_test.dart`, the full PTS,
  plus: the checklist ticks; mismatch and rejected-password messages (the server's text never
  shown); an expired code returns to A.7 with empty boxes and cleared passwords; a cold link
  lands on A.6.
  - Done 2026-10-29, with these changes:
    - Maro: the confirmation keeps its eye, and "Passwords match" is one met `AppChecklist` item
      under it (`AppPasswordField` unchanged). No subtitle: `AuthTitle.subtitle` is optional.
    - The two fields and their checklist are `widgets/new_password_fields.dart`, for A.15 to
      reuse.
    - The back control only pops; the pop callback tells the bloc, and only while it is on the
      new-password step, so one way back sends one `BackRequested`. A.7's pop callback got the
      same check.
    - On the sign-in failure the page waits for `AuthBloc` to reach
      `Unauthenticated(passwordReset)` before going to Sign in, as sign-up does, and goes to
      `withFrom('/sign-in', from)`, not `go('/sign-in')`, so the remembered screen survives.
    - PTS 1 (Maro, 2026-10-29): at 360 × 640 × 1.3 with the keyboard up, the checklist and the
      confirmation leave the button too far below the new password, so the field wins
      (`revealAboveKeyboard`), as on A.2. "Next" reaches the confirmation, which shares the
      screen with the button.
    - The page test also runs the reset fixtures through the real API stack and repository:
      success + login → A.9; success + wrong password → Sign in; invalid and expired code →
      A.7; weak password → under the field; validation → the banner.
- [X] T034 [US3] `PasswordResetSuccessPage` (A.9) in
  `features/auth/presentation/pages/password_reset_success_page.dart` and its route
  `/forgot-password/done` (move it from `pendingRecoverySteps` into `pages` in
  `test/app/router/app_router_test.dart`, which then has none left; build it into
  `RecoveryRoutes`, and drop `steps:` and the last stand-in from `recovery_routes_test.dart`):
  the title, "You're signed in with your new password", "Signed in as
  {email}" (isolated LTR), and Continue. Continue **and system back** take the session from the
  state, add `FlowExited`, then send `AuthEvent.signedIn(session)`; guard rule 3 opens `from`
  or Explore and the reset screens leave the history (FR-018). Wrapped in `RecoveryStepGuard`. Tests:
  `test/features/auth/presentation/pages/password_reset_success_page_test.dart` (PTS items 1 and
  3; Continue and back both sign in; a cold link lands on A.6).
  - Done 2026-10-29, with these changes:
    - New icon `AppIcons.keyRound` (Lucide `key-round`, `0xe4a7`), in the tokens test.
    - The 72 bubble is `widgets/success_bubble.dart`, shared with Account created (A.4).
    - A.9's route is a direct child of the recovery `ShellRoute`, so A.8's `go` leaves A.9 alone
      in the stack and the bloc lives on.
    - The email is read once, when the page opens: Continue drops the state while the guard is
      still leaving.
    - `recovery_routes_test.dart` has no stand-ins left: it goes A.6 → A.9 on the real pages.
- [X] T035 [US3] Flow test `test/features/auth/password_recovery_flow_test.dart` on
  `AuthApiHarness` with the fixtures, through the real routes:
  - signed out: Sign in (email typed) → "Forgot password?" → A.6 prefilled → A.7 (paste) → A.8 →
    A.9 → Continue → Explore; with `from`, the remembered screen instead;
  - as a guest: the same, ending signed in with guest mode off;
  - after five failed sign-ins: the reset clears the sign-in wait (FR-017);
  - reset 200 then login fails, signed out and as a guest → the **Sign in page is on screen**,
    with the email filled in and `signInPasswordUpdatedBanner` shown (assert the widgets, not
    only the `AuthBloc` state);
  - SC-007: after leaving the flow at each step, `PreferencesService` and secure storage hold no
    email or code (only the session after a success).
  - Done 2026-10-29. Nine tests on the real prefs and the real secure-storage service over an
    in-memory store: signed out → Explore; a signed-out Sign in that remembers Saved → Saved;
    a guest from the Saved prompt → Saved; five wrong passwords, then a reset; reset but the
    sign-in failed, signed out and as a guest, each after five wrong passwords; leaving at
    A.6, A.7 and A.8. It found the Sign in bug fixed under T031.

**Checkpoint**: the MVP: a student who forgot their password gets back in. Stop and validate with
quickstart §2's reset rows before US4.

- Done 2026-10-29. Quickstart §2 is green: tests, coverage (domain + data 98.8 %, blocs
  100 %) and tokens. With Maro's OK, quickstart §3 step 1 ran on `ApplyUni_API_35` (dev
  profile build, EN) against the dev server: Sign in → "Forgot password?" → A.6 filled in →
  Send code ("can take up to a minute" at once; the reply took under 17 s) → A.7 → the emailed
  code → A.8 (checklist, "Passwords match", the button above the keyboard) → A.9 "Signed in
  as …" → Continue → Explore. About 2 minutes without the wait for the email (SC-001). SC-005:
  after signing out, the old password was refused and the new one signed in. No email, code
  or password in logcat. `env/capture.json`'s `RecoveryPassword` holds the new password. Not
  seen: the countdown starting at 1:00 (the first screenshot read 0:46), and the system's offer
  to save the password (no password manager set up on the emulator).

---

## Phase 6: User Story 4 — Change password while signed in (Priority: P2)

**Goal**: Profile → Change password (A.15): current, new and confirmation; a wrong current
password is a field message (never a sign-out), with a 30 s wait after 5 in a row; success
returns to Profile with a "Password updated" snackbar, still signed in. "Forgot your current
password?" runs the reset for the student's own email (FR-027).

**Independent Test**: T043's flow test: change with `change_success_200.json` → Profile with the
snackbar, still signed in; `change_wrong_current_400.json` five times → the wait, which survives
a restart.

### Change password (needs only Foundational)

- [X] T036 [P] [US4] `features/auth/presentation/bloc/changed_password_input.dart`:
  `ChangedPasswordInput(current)` with `NewPasswordInput`'s rules **and** ≠ `current`; errors
  `tooShort`, `weak`, `tooLong`, `sameAsCurrent` (FR-022). Test:
  `test/features/auth/presentation/bloc/changed_password_input_test.dart`.
  - Done 2026-10-29. `against(current)` re-checks the same value when the current password
    changes; `meets(rule)` drives the checklist. Ten tests. `NewPasswordFields.password` is now a
    `String`, so A.8 and A.15 share it.
- [X] T037 [P] [US4] `AppSnackbar` in `lib/core/widgets/app_snackbar.dart`, exported from
  `widgets.dart` (contracts/shared-components.md): `showAppSnackbar(context, message:, tone:,
  icon:)` through the **root** `ScaffoldMessenger` (it survives the pop to Profile), floating
  above the tab bar, 4 s, the Success token with its contrast pair, 002's card radius (no shadow:
  002 FR-007; Maro, 2026-10-29), directional margins, wrapping at 1.3, and read out by screen
  readers (FR-023). Token-drawn:
  Maro approves the frame in T050. Add it to the gallery
  (`lib/app/dev/gallery/sections/banners_section.dart`). Test:
  `test/core/widgets/app_snackbar_test.dart` (CTS, announce, shown after a pop).
  - Done 2026-10-29, with these changes (the frame is still for Maro, T050):
    - **No shadow** (`elevation: 0`): 002 has no card shadow token and forbids new shadows
      (002 FR-007). Maro confirmed it, 2026-10-29.
    - 4 s is the snack bar's default; a token for it was a redundant argument to the lint.
    - Announced on iOS only: on Android the snack bar's own live region reads it, so it isn't
      read twice. FR-023 now says "read out by screen readers" (Maro, 2026-10-29).
    - A public `appSnackBar(...)` builds it without showing it, for the gallery (two specimens,
      drawn at rest and ignoring touches so the gallery still scrolls).
    - Nine tests: look, custom icon, layouts (long text at 1.3), semantics, announce per
      platform, gone after 4 s, a second replaces the first, survives a pop.
- [X] T038 [US4] `ChangePasswordCubit` and `ChangePasswordState` (freezed) in
  `features/auth/presentation/bloc/` (data-model §8), registered as a factory:
  - `init()` reads the attempts and starts the countdown if a wait is running (`Ticker` and the
    clock);
  - `submit()`: validate (current required only; new password `ChangedPasswordInput`;
    confirmation `ConfirmedPasswordInput`) → touched, nothing sent; offline → error, nothing
    sent; otherwise one request (in-flight flag);
  - `WrongCurrentPassword` → `error: wrongCurrent`, `current` cleared, the wait re-read: the
    **5th** consecutive one disables submit for **30 s** with a countdown;
    `Failure.validation{NewPassword}` → `passwordRejected`; `Failure.server(statusCode: 429)` →
    `tooManyAttempts` ("Too many attempts. Please try again later.", FR-034), not counted as a
    wrong password; `Failure.unauthorized` → no special handling (003's expiry flow runs);
    `PasswordChanged` → `status: success`.
  Tests: `test/features/auth/presentation/bloc/change_password_cubit_test.dart`: each path; the
  wait survives a new cubit (same prefs); ten submits → one request; `toString` holds no
  password.
  - Done 2026-10-29, with these changes:
    - A wrong current password also drops `current` from `touched`, so "Enter your password"
      doesn't replace the error.
    - A validation failure on any field but `NewPassword` → `server` (as A.8).
    - `Failure.unauthorized` → `status: failure` with no error.
    - The countdown reads the injected clock on every tick; at zero it clears the error.
    - 31 tests; the cubit is at 100 %.
- [X] T039 [US4] `ChangePasswordPage` (A.15) in
  `features/auth/presentation/pages/change_password_page.dart`: back app bar, "You'll stay
  signed in on this device.", three `AppPasswordField`s (current: autofill `password`; new:
  `newPassword` with `AppChecklist`; confirmation with "Passwords match"), "Forgot your current
  password?" (`onForgotCurrent`), and "Update password" (loading; disabled with
  `changePasswordWaitCountdown` during the wait, announced). The three fields sit in an
  `AutofillGroup`; on success the page calls `TextInput.finishAutofillContext()` (the system
  offers to save the new password), then pops with `true`.
  Tests: `test/features/auth/presentation/pages/change_password_page_test.dart`, the full PTS,
  plus: `sameAsCurrent` blocks sending; a wrong current clears only that field; the countdown;
  the server's text never shown.
  - Done 2026-10-29, with these changes:
    - The header shows "Profile" at its end: `AppStepHeader`/`AuthTopBar.back` gained an
      optional `endLabel` (Maro chose it at implement; shown in the gallery's Nav bars).
    - The page calls `onDone`; the **route** pops with `true` (T040).
    - Errors other than a wrong current password and a refused new one are in a banner above the
      button (`widgets/change_password_submit.dart`); the button is a live region during the wait.
    - PTS 1 (confirmation and button visible together with the keyboard up) passed without the
      field-wins rule.
    - 38 tests, with the captured fixtures through the real API stack (200, wrong current 400,
      401).
- [X] T040 [US4] `lib/app/router/account_routes.dart` (new, keeps `auth_routes.dart` under ~300
  lines): `/profile/change-password` on the root navigator (covers the tab bar), building the
  cubit and a `ConnectivityCubit`; registered in `lib/app/router/app_router.dart`. Tests:
  `test/app/router/account_routes_test.dart`: a signed-in student opens it; a guest is sent to
  Sign in with `from` (003's account-only rule, FR-020); a signed-out student gets Sign in with
  the screen remembered.
  - Done 2026-10-29. With nothing below (a cold link), success shows the snackbar and goes to
    `/profile`, and back goes to `/profile`. Seven tests, own-account ones included (T042).
- [X] T041 [US4] The Profile row: `features/auth/presentation/pages/profile_sign_out_page.dart`
  gains an `AppListRow` "Change password" above sign-out (token-drawn, T050) with an
  `onChangePassword` callback; `lib/app/router/tab_root_page.dart` pushes
  `/profile/change-password` and, when it returns `true`, calls `showAppSnackbar` with
  `passwordUpdatedSnackbar`. Tests: extend `profile_sign_out_page_test.dart`; re-run
  `guest_tab_prompt_test.dart`, `guest_flow_test.dart` and `sign_out_flow_test.dart` (a guest
  never sees the row).
  - Done 2026-10-29. The row has `AppIcons.lock` and a chevron (token-drawn, T050). The three
    flow tests pass unchanged.

### Own-account reset (FR-027; needs US1–US3's pages)

- [X] T042 [US4] Own-account mode (recovery-routing §1–3):
  - `account_routes.dart`: a second `ShellRoute` with `/profile/change-password/reset`,
    `…/reset/code` and `…/reset/new-password`, reusing `ForgotPasswordEmailPage`,
    `VerifyOtpPage` and `ResetPasswordPage`; its bloc starts with `RecoveryMode.ownAccount` and
    `AuthBloc.state.student.email`;
  - A.6 in own-account mode: the email is shown but not editable, no "Remembered it? Sign in",
    and back pops to Change password;
  - A.8 success: the repository's `_signInAndSave` has already stored the new session, and the
    student is the same one, so **no `AuthBloc` event is sent**. `AuthBloc` ignores `signedIn`
    while signed in (`auth_bloc.dart`, `_onSignedIn`), and changing that would touch 003's
    contract. The page adds `FlowExited`, calls `go('/profile')`, and shows the snackbar; no A.9;
  - A.8 sign-in failure: the page adds `FlowExited`, then
    `AuthEvent.passwordResetButSignInFailed(email)` signs out (no expired message). Here the
    guard does open Sign in, since rule 11 covers the account-only reset paths. It opens with the
    email and the banner, **with no `from`** (`isValidReturnPath` rejects the reset paths, T019);
  - A.15's "Forgot your current password?" pushes `/profile/change-password/reset`.
  Tests: extend the three page tests with an own-account group; a guard test in
  `test/app/router/auth_guard_test.dart` that an unauthenticated state on
  `…/reset/new-password` opens Sign in without `from`.
  - Done 2026-10-29, with these changes:
    - `ForgotPasswordEmailPage.onSignIn` is optional; null hides the Sign in line.
    - A.6's back adds `FlowExited`, then pops (or goes to Change password from a cold link).
    - A.8's sign-in failure also calls `go('/sign-in')` (no `from`), so the result doesn't depend
      on whether the guard or the page runs first.
    - A cold link to a later step lands on A.6 (FR-028).
    - The guard test covers all four change-password paths.
    - A student whose stored email is empty (`Student.empty`) types one on A.6; after that reset
      the session isn't kept: signed out, then Sign in with that email and the note (Maro,
      2026-10-29; FR-027 amended). The state's `emailFixed` decides it. Tests: the bloc's email
      and reset tests, the A.6 page test and the flow test (T043).
- [X] T043 [US4] Flow test `test/features/auth/change_password_flow_test.dart` on
  `AuthApiHarness`:
  - Profile → Change password → success → Profile with the snackbar, still signed in, and the
    next request still carries the token (research R5);
  - a wrong current password five times → the 30 s wait; a restarted app (new cubit, same prefs)
    still waits; sign-out clears it (FR-024a);
  - `change_no_token_401.json` → 003's session-expired flow (FR-026);
  - own-account reset: success → Profile with the snackbar, still `Authenticated`, and the next
    request carries the **new** token from the reset's sign-in; sign-in failure → the Sign in page
    on screen with the email and the banner, no `from`, secure storage empty, the change count
    cleared, and the logout request sent with the old token after the device was cleared (U1).
  - Done 2026-10-29. Six tests on the real secure-storage service and prefs (the sixth: an
    account without an email, T042), with the
    harness's token read from that storage. The 401 case checks the expired banner and that no
    token is left (003 keeps its expired marker, so storage isn't empty there).

**Checkpoint**: all four stories work in tests.

---

## Phase 7: Polish & cross-cutting concerns

- [X] T044 [P] Audit: add A.6, A.7, A.8, A.9 and A.15 (and A.6–A.8 in own-account mode) to
  `test/audit/auth_audit_screens.dart`, opened through the real routes. `RecoveryStepGuard` sends
  a direct link to A.7–A.9 back to step 1, so each audit entry for a later step **drives the flow
  to it** on `AuthApiHarness` with the fixtures (A.6 → A.7 → A.8 → A.9), as T035 does. Update
  the hard-coded screen counts (`test/audit/tap_target_guideline_test.dart` expects `authScreens` to have 17
  and the total `17 + 4 + 1 + 1 + 17`), and add the new colour pairs (snackbar, resend link) to
  `contrast_test.dart`. Fix what the audit finds; record any accepted exception here with
  Maro's OK.
  - Done 2026-10-29, with these changes:
    - Eight entries, so `authScreens` has 25: A.7, A.8 and A.9; A.15, and A.15 with every
      field message; A.6, A.7 and A.8 for the student's own account, pushed over Change
      password. The counts in `auth_screens_audit_test.dart` and
      `tap_target_guideline_test.dart` follow.
    - **The flow is driven on the audit's mocked use cases** (`registerFakeRecovery`, which
      already served A.6, plus `registerFakeChangePassword`), not on `AuthApiHarness`. Their
      defaults send a code, accept it and reset the password, which is all an entry needs to
      reach its step; the real API stack is covered by T035 and T043. Maro confirmed it,
      2026-10-29.
    - `contrast_test.dart`: a spec 004 group with the snackbar (white on Success), the resend
      link (Raspberry Deep on White), the countdown, minute line and header end label
      (textSecondary on White), and a code digit on White and on the error fill. All pass AA.
    - The audit found nothing to fix, and there is no exception: 1053 audit tests pass.
- [X] T045 [P] Extend `test/features/auth/no_pii_in_logs_test.dart` with the reset flow
  (including a wrong code and a resend) and the change flow (including a wrong current password),
  with request logging on. No recorded line may contain the email, the code, any password or the
  token (SC-008, FR-032). Mutation check: logging a raw request body must make it fail.
  - Done 2026-10-29. Two flows on the real stack, with the clock and `FakeTicker` the test's:
    Sign in → A.6 → a wrong code → the resend (two code requests) → the right code → A.8 → A.9
    → Explore; and Profile → Change password → a wrong current password → success. The check
    now also looks for both codes and the new password. Extended in place (475 lines; longer
    test files are common here; Maro confirmed it, 2026-10-29).
    - Mutation check: logging the raw request body made both new flows fail, and 003's four;
      reverted. No `Redactor` change was needed.
- [X] T046 Run `dart run tool/check_coverage.dart`: domain + data ≥ 80 % and blocs ≥ 80 %
  (`lib/core/utils/` counts in domain + data). Add tests where short.
  - Done 2026-10-29: domain + data 98.9 % (1203/1216), blocs 100 % (444/444). No tests needed.
- [X] T047 Docs:
  - `README.md`: password recovery and change password in the auth section, and the 90 s
    forgot-password timeout;
  - `docs/design/auth/forget-pass/README.md`: which file implements each frame (A.6–A.9, A.15)
    and the five token-drawn parts;
  - `test/fixtures/api/auth/README.md`: check the spec 004 section against the final fixture
    tests.
  - Done 2026-10-29. Also `docs/design/auth/README.md`, whose line about the Forgot password
    placeholder was stale; it now points to `forget-pass/README.md`. Every spec 004 fixture is
    parsed by the data source test and mapped by a repository test, and the README says so.
- [X] T048 Run quickstart §1 and §2 in full and fix what fails.
  - Done 2026-10-29 on Flutter 3.35.5. §1: `pub get`, `build_runner` and `gen-l10n` leave no
    change. §2: format and analyze clean, design tokens 0 violations, `flutter test --coverage`
    4011 passed and 8 skipped (the goldens, which run on Linux only), coverage as T046. Nothing
    failed. Each row of §2's "must cover" table has its tests (checked by name: the paste of
    "481-516" and "٤٨١٥١٦", `CodeSentUnconfirmed`, the same email inside the countdown, ten taps
    → one request in each bloc and the cubit, a change 400 that never signals expiry,
    `isValidReturnPath`, the change count cleared by sign-out and expiry). Every string added by
    spec 004 is either design copy or in `strings-for-review.md`.
- [X] T049 [P] A dev-only "Recovery screens" entry in Dev tools, so T050 can show every state
  without a real email. 003's "Simulate session expiry" is the precedent; the dev flavor has no
  fixture mode, so this is the only way to reach A.7–A.9 and Sign in's banner without sending.
  - `lib/app/dev/recovery_preview_page.dart`, added to `lib/app/dev/dev_tools_page.dart`. Only
    `main_dev.dart` reaches it (CLAUDE.md §4 v1.8); prod never compiles it.
  - It opens the real pages in EN and AR:
    - A.7 idle, checking, wrong code, expired, too many, and resend available;
    - A.8;
    - A.9;
    - A.6 in own-account mode;
    - Sign in with `SignInBanner.passwordUpdated`;
    - a button that shows the "Password updated" snackbar.
  - Each page runs over a `PasswordRecoveryBloc` built from use cases on an in-memory stub
    `AuthRepository` in `lib/app/dev/` that returns fixed outcomes. The masked email is
    `student@example.com`.
  - It sends **no request**, saves nothing, and never tells the real `AuthBloc`: the preview
    page owns Continue and every navigation callback.
  - Test: `test/app/dev/recovery_preview_page_test.dart`. Each entry opens, and the stub
    repository is the only one used.
  - Approach accepted by Maro, 2026-10-28 (at `/speckit-tasks`).
  - Done 2026-10-29, with these changes:
    - Files: `recovery_preview_page.dart`, and `lib/app/dev/recovery/` for the entries, the host,
      the kit and the stubs (one file each, all under 300 lines). Route `/dev/recovery`; a
      "Recovery screens" row in Dev tools. The token scan keeps prod from importing it.
    - Each entry has its own `AuthBloc`, `SignInCubit`, `ConnectivityCubit` and
      `PasswordRecoveryBloc`, built from the real use cases over the stub `AuthRepository`,
      preferences and connectivity. Nothing comes from get_it. Steps forward swap the page in
      place; back, A.9's Continue and Sign in's links leave the entry.
    - **"Checking" ends after 10 s** with a refused code. A.7 ignores back while a check runs,
      so a check that never ended would trap the reviewer. Maro confirmed it, 2026-10-29.
    - The app language switch is on the page, for AR. A row shows the snackbar.
    - Test: 23 tests. Every entry opens in its state in EN and AR and leaves again; the auth
      stack isn't in get_it; the app's `AuthBloc` is unchanged after A.9's Continue.
- [X] T050 **Maro's review** (SC-010; only he checks this task), on the `ApplyUni_API_35`
  emulator in EN and AR, before the device checks:
  - the five token-drawn parts (plan Complexity Tracking, CLAUDE.md v1.12 §8): the "Password
    updated" snackbar, the Change password row, A.7's checking state, the resend link and the
    "can take up to a minute" line, and Sign in's "password updated" banner;
  - the copy in `specs/004-password-recovery/strings-for-review.md` (T001);
  - every 004 screen against `docs/design/auth/forget-pass/`.
  No real email is needed. Open A.6 and A.15 from Sign in and Profile, without sending anything,
  and the rest through T049's "Recovery screens". Fix what he flags.
  - How the review runs was accepted by Maro on 2026-10-28 (at `/speckit-tasks`).
  - Done 2026-10-29: Maro approved the screens, the five token-drawn parts and the copy on the
    emulator, with one change in `strings-for-review.md`: `resetCodeTooMany` now says "Too many
    wrong codes. Try again later." / "محاولات خاطئة كثيرة. أعد المحاولة لاحقًا." (his Arabic, with
    the app's spelling of المحاولة and لاحقًا, which he confirmed). Resend stays the way forward
    (FR-034's wording amended, its rule unchanged).
- [ ] T051 Device checks (quickstart §3) on `ApplyUni_API_35`, EN and AR, with the recovery
  account in `env/capture.json` (`RecoveryEmail` / `RecoveryPassword`; never printed, logged or
  committed).
  - **Before each request that sends an email or changes a password, tell Maro exactly what it
    will do and wait for his OK.** List them first: each "Send code", each resend, each reset,
    each change. Send nothing that isn't on the approved list. Maro reads the codes from the test
    inbox.
  - After every password change, write the new password into `env/capture.json` at once, or
    change it back. Report the final state and check that it signs in.
  - Steps 1–8 of quickstart §3, including step 8's log search. Record the results here, with:
    - SC-005: after the reset, sign out; the **old** password is refused and the new one works
      (sign-ins only: no email, no change; Maro, 2026-10-28, analyze);
    - SC-001: the reset by stopwatch, without the email's wait. Pass: under 3 minutes;
    - SC-006: the real change by stopwatch. Pass: under 1 minute.
  - iOS: no simulator on Windows. Record it as not checked, as 003 did.
  - Afterwards, reset the screen size, text scale and airplane mode, clear the app's data, and
    close the emulator.
  - **Android done 2026-10-29; left open for iOS and SC-006's stopwatch.** Every request below
    was announced to Maro and run only after his OK. The run was dev profile, then debug for
    step 8, on `ApplyUni_API_35`. Values were typed from `env/capture.json` by script and never
    printed. Codes Maro pasted went into a scratch file that was deleted after typing.
    - Step 1 (EN): Phase 5's run stands for SC-001 (reset under 3 minutes) and SC-005 (old
      password refused, new one works), as Maro agreed for T051. In AR it ran inside step 2.
    - Step 2 (AR): code request #1 opened A.7, counting down from 0:58. Wrong codes 1–5 showed
      "الرمز غير صحيح…". The 6th showed T050's new copy, "محاولات خاطئة كثيرة. أعد المحاولة
      لاحقًا.", with resend available (R1: five or six). Resend (email 2): "تم طلب رمز جديد…"
      and the countdown restarted. The new code was accepted. Reset (change 1): A.9 "تم تحديث
      كلمة المرور", then Continue to Explore. A fresh sign-in with the new password works.
    - Step 3 (AR): `t051-no-account@example.com` opened the same A.7 with the same "إذا كان لدى
      … حساب" copy and the countdown (SC-002).
    - Step 4 (AR, airplane mode): on A.7 the code was kept, with the offline banner, message and
      "إعادة المحاولة". On A.6 the email was kept with the offline message. A first tap during the
      countdown reopened A.7 with no request, as FR-010 says. On A.15 all three fields and the
      checklist were kept with the offline message. Nothing was sent. A.8 offline was not
      checked on the device: it needs a real code. Widget tests cover it.
    - Step 5 (EN): a wrong current password showed "Your current password is incorrect." The
      field was cleared, the student stayed signed in, and nothing changed. The real change
      (change 2) showed Profile's "Password updated" snackbar and kept the session. After a
      kill and reopen the app was still signed in. Signing in with the new password works.
      **SC-006 was not timed by stopwatch.** The run was scripted, and the reply came in 3 s or
      less. Maro will time a real change himself later (his choice, 2026-10-29).
    - Step 6 (EN, FR-027): from A.15, A.6 showed the email locked, with no Sign in link. Code
      request #3 (email 3) was sent, the code accepted, and the reset done (change 3). The app
      returned to Profile with the snackbar, signed in. A fresh sign-in with the new password
      works.
    - Step 7 (360 × 640 dp, text scale 1.3, keyboard open, EN and AR): A.7 (idle and too many
      attempts), A.8, A.9, A.6 own-account and Sign in's banner were checked through Recovery
      screens. A.15 was checked on the real page. Nothing overflows. The focused field and the
      main button stay visible (A.8 by scrolling). Code boxes, emails and the countdown stay
      left to right, with Western digits in AR.
    - Step 8 (SC-008): the profile build's logcat (91,201 lines, every flow above) had 0 hits for
      the email, the current password and both pasted codes. That build attaches no request
      logger, so Maro chose a debug re-run that sends no email and changes nothing: one
      wrong-current change, a sign-in, and a code request plus a wrong code for the
      `example.com` address. Its logcat logged `forgot-password`, `verify-otp`,
      `change-password` and `login`, with 8 `[REDACTED]`. It had 0 hits for the email (whole,
      lower case, local part), the password, the throwaway passwords, the three codes and the
      `example.com` address. Both dumps were deleted after the count. The app's only other lines
      were "Starting the dev flavor" and "The logout request failed: UnknownException", which is
      003's known 302 (003 research R5) and carries no personal data.
    - Final state: `env/capture.json` `RecoveryPassword` holds the password set by change 3,
      checked by a fresh sign-in. No other recovery values are left in the file. The screen
      size, density, text scale and airplane mode are reset, the app's data cleared, and the
      emulator closed.
    - iOS: no simulator on Windows. Not checked, as in 003.
- [X] T052 `CLAUDE.md` §15: row 004 → 🟡 at the PR, with what it waits on (T050, T051, iOS),
  and a status-only changelog line (the version stays v1.13). → ✅ only once the Definition of
  done (§14) is met. `.specify/memory/constitution.md` tracks no status; confirm it needs no
  change.
  - Done 2026-11-05, as Maro chose: row 004 → 🟡, waiting on T051's iOS run and his SC-006
    stopwatch (T050 is done). He also had the two blocker lines updated: `Universities` answers
    without a session on the new dev server but still `401` on prod, and the dev server has
    `POST Auth/remove-account`. Changelog line added, still v1.13. `constitution.md` says status
    lives only in `CLAUDE.md` §15, so it needs no change.
- [X] T053 Open the PR into `dev` **only when Maro asks**. 004 is stacked on `003-auth-session`;
  rebase onto `dev` once 003 merges. The description has:
  - the spec link, the changes, EN and AR screenshots, and test notes;
  - links to `strings-for-review.md` and `backend-note.md`;
  - the disclosures from research R1: the unapproved same-password change, and the three
    empty-email requests;
  - known limitations: the code request can take up to a minute, and its timing reveals which
    emails have accounts (server-side; raised in `backend-note.md`); a code past its 10 minutes
    and reset's too-many reply weren't captured (plan, "replies not captured");
  - no PROVISIONAL DTO, so no release blocker from this spec.
  **No Claude signature line** (Maro's rule).
  - Done 2026-11-05, at Maro's request: PR #5 (https://github.com/MarioOsama/ApplyUni/pull/5)
    into `dev`, rebased onto `dev` after 003 merged. Screenshots are on `pr-assets` under
    `004-password-recovery/`. The branch also carries the Linux workstation setup, http for the
    dev server (Env), and 003's T078 tick, each in its own commit and listed in the PR.

---

## Dependencies & execution order

### Phases

- **Setup (1)**: T001 and T002 in parallel.
- **Foundational (2)**: needs Setup.
  - T003–T008 in parallel.
  - T009 and T010 in parallel → T011 → T012 and T013 in parallel.
  - T014 (after T005) → T015 → T016 → T017. T018 after T006 and T011.
  - T019 anytime in the phase. T020 after T012, T013 and T004.
- **US1 (3)**: needs Foundational. T021 → T022 → T023.
- **US2 (4)**: needs US1. T024, T025, T027 and T028 in parallel → T026 (needs T024) → T029.
- **US3 (5)**: needs US2. T030 and T031 in parallel → T032 → T033 → T034 → T035.
- **US4 (6)**:
  - T036–T041 need only Foundational: T036 and T037 in parallel → T038 → T039 → T040 → T041.
    They can run alongside US1–US3.
  - T042 and T043 need US3 (the reset pages) and T041.
- **Polish (7)**: needs all stories. T044, T045 and T049 in parallel → T046 → T047 → T048 →
  T050 → T051 → T052 → T053.

### Story dependencies, in short

- **US1 → US2 → US3**: one flow, built in order. Together they are the MVP.
- **US4**: Change password stands alone after Foundational. Its own-account reset needs US3.

---

## Parallel examples

```text
# Phase 1:
T001 strings  |  T002 fixtures

# Phase 2:
T003 digits | T004 Ticker | T005 post(receiveTimeout:) | T006 prefs | T007 interceptor tests | T008 redactor tests
T009 params + outcomes | T010 ChangePasswordAttempts
T012 reset use cases | T013 change use cases
T018 prefs repository   (alongside T014 → T015 → T016 → T017)

# US2:
T024 OtpInput | T025 AppOtpField | T027 ResendLine | T028 RecoveryStepGuard

# US3:
T030 ConfirmedPasswordInput | T031 AuthBloc + Sign in banner

# US4, alongside US1–US3:
T036 ChangedPasswordInput | T037 AppSnackbar

# Polish:
T044 audit | T045 log check | T049 dev "Recovery screens"
```

---

## Implementation strategy

### MVP: a student who forgot their password gets back in

1. Phases 1 and 2.
2. US1 → US2 → US3 (phases 3–5).
3. **Stop and validate**: T035 green, and quickstart §2's reset rows.

### Incremental delivery

1. MVP (above).
2. US4: Change password (T036–T041), then the own-account reset (T042–T043).
3. Polish, Maro's review (T050), device checks (T051), roadmap and PR.

---

## Notes

- **Commits** happen only when Maro asks (his standing rule). Suggested points, in Conventional
  Commits, each building and passing tests:
  - `docs(004):` for the spec documents, `test(auth):` for T002's fixtures;
  - `feat(core):` after T003–T008;
  - `feat(auth):` after phase 2 and after each story checkpoint;
  - `test(auth):` for T044–T045, `docs(auth):` for T047 and CLAUDE.md.
- **No server requests** during implementation. Every reply the app reads is captured
  (contracts/recovery-api.md). The device checks (T051) send real emails and change a real
  password: each request needs Maro's OK first.
- **If reality diverges from the plan** (a captured shape doesn't fit, or the server behaves
  differently on the device), update plan.md, data-model.md or the contracts first, then the
  code (CLAUDE.md §2.7).
- **No package changes** in this spec. Adding any package needs Maro's approval first.
- **Coverage**: `lib/core/theme/` and `lib/core/widgets/` are excluded from the gate. The auth
  blocs and cubits count in the blocs group; `features/auth/{domain,data}` and
  `lib/core/utils/` count in domain + data.
