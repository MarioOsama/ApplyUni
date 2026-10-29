# Implementation Plan: Password Recovery & Change Password

**Branch**: `004-password-recovery` | **Date**: 2026-10-28 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/004-password-recovery/spec.md`

## Summary

A student who forgot their password resets it with an emailed 6-digit code in three steps:

- A.6: enter the email;
- A.7: enter the code;
- A.8: choose a new password.

They are then signed in and see "Password updated" (A.9). A signed-in student changes their
password from Profile (A.15) and stays signed in. "Forgot your current password?" there runs the
same reset for their own account.

Approach:
- **Same feature.** `features/auth` grows four data-source methods, four use cases plus an
  attempts reader, and sealed outcomes recognised from the server's messages, following 003's
  pattern (research R2).
- **One bloc per run.** A `PasswordRecoveryBloc`, provided by a `ShellRoute`, carries the email
  and the accepted code across the step routes in memory only. A `ChangePasswordCubit` runs A.15.
- **Routes.** The public recovery routes join 003's public table. The own-account path runs on
  account-only routes under `/profile/change-password`, so 003's guard is unchanged (R7).
- **After a reset**, the use case signs in through 003's code. `AuthBloc` hears about the session
  only on A.9's Continue, so the guard doesn't skip A.9 (R3).
- **New pieces.** Two shared components (`AppOtpField`, `AppSnackbar`), an injectable `Ticker`,
  and `ApiClient.post(receiveTimeout:)`. The code request gets 90 s because the server sends the
  email before it replies, which took up to 52 s (R4).

**Captured on 2026-10-28** with the recovery account Maro created (research R1, 41 requests; every
email and every password change approved by him, except one same-password change that wasn't on
the list and changed nothing):

- the whole flow;
- the 60 s resend limit and the wrong-code lockout;
- the neutral reply for unknown emails;
- the wrong-current-password reply (a 400, not a 401);
- change password keeping the session.

20 fixtures. **No DTO is PROVISIONAL.**

**Baseline note**: 004 is stacked on `003-auth-session`, which isn't merged into `dev` yet (Maro,
2026-10-28). It is rebased onto `dev` once 003 merges, and the PR targets `dev`.

## Technical Context

**Language/Version**: Dart 3.9.2, Flutter 3.35.5 (FVM `.fvmrc`)

**Primary Dependencies**: no package changes (Maro's brief). It uses what 001–003 added:
`flutter_bloc`, `equatable`, `freezed`, `json_serializable`, `formz`, `fpdart`, `dio`,
`go_router`, `get_it`, `shared_preferences`, `flutter_secure_storage`, `intl`, gen-l10n.

**Storage**: two new preference keys for the change-password attempt count (data-model §5).
Nothing from the reset flow is stored; the session is saved by 003's code path.

**Testing**: `flutter_test`, `bloc_test`, `mocktail`, fixture tests, a `FakeTicker` with a fake
clock, and page tests in EN/AR at 360 × 640 × 1.3 with the keyboard open.

**Target Platform**: Android 7.0+, iOS 15+, phones, portrait.

**Project Type**: mobile app (Flutter, feature-first Clean Architecture).

**Performance Goals**:
- Ten taps send one request (SC-003).
- A pasted code fills all six boxes in one frame (SC-004).
- The code request may take up to 90 s. A "can take up to a minute" line shows from the first
  frame of loading, for every email, so its timing can't reveal registered emails (R4).

**Constraints**:
- The email, code and passwords live in memory only (FR-029).
- Nothing personal in locations, logs or Sentry (FR-032).
- The server is production: every email or password change needs Maro's OK.

**Scale/Scope**:
- 5 screens (A.6, A.7, A.8, A.9, A.15), with the reset screens reused in own-account mode.
- 1 Profile row, 2 shared components, 4 endpoints, about 45 new ARB keys.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.* Checked against
`.specify/memory/constitution.md` 1.13.0 (CLAUDE.md v1.13, amended during this plan on
2026-10-28 to allow per-endpoint receive timeouts).

**Scope & workflow**

| Item | Pre | Post | Note |
|---|---|---|---|
| Next spec in the roadmap | ✅ | ✅ | 004 follows 003 |
| `spec.md` approved; no packages, classes or paths | ✅ | ✅ | Specified and clarified with Maro on 2026-10-28; no `[NEEDS CLARIFICATION]` |
| Unknowns not guessed | ✅ | ✅ | Every reply the app reads was captured (R1). Not captured: a code past its 10 minutes. It falls back to FR-008's wrong-code message, which is the spec's own rule |
| Endpoints | ✅ | ✅ | Only `Auth/forgot-password`, `verify-otp`, `reset-password`, `change-password` (roadmap row 004), plus 003's `Auth/login` after a reset |
| Requests that create or change data | ✅ | ✅ | One account created for `RecoveryEmail`. Two resets were attempted (one succeeded), and one change succeeded, each approved by Maro on 2026-10-28. **One request was not on the approved list**: `change_same_as_current`, a change to the password the account already had. It returned 200 and left the password as it was; Maro was told. The final password is in `env/capture.json`; spec 003's account is unchanged |
| `userType: 2` / no agent features | ✅ | ✅ | The recovery account was created with `userType: 2` |
| Store/platform configuration | ✅ | ✅ | None. One-time-code autofill needs no entitlement |

**Stack & dependencies**

| Item | Pre | Post | Note |
|---|---|---|---|
| No package changes | ✅ | ✅ | No pin-code or timer package: `AppOtpField` and `Ticker` are hand-written (R6, R8) |

**Architecture & state**

| Item | Pre | Post | Note |
|---|---|---|---|
| Folder structure | ✅ | ✅ | Everything goes in existing folders: `features/auth/{data,domain,presentation}`, `core/widgets/`, `core/utils/`, `core/network/`, `app/router/`, `app/di/auth_dependencies.dart` |
| Domain pure; DTOs not leaked; `Either` | ✅ | ✅ | data-model §1–4 |
| Exactly two global blocs | ✅ | ✅ | `PasswordRecoveryBloc` is scoped to the flow's `ShellRoute`, and `ChangePasswordCubit` to its route. `AuthBloc` gains one event and one reason |
| Blocs depend on use cases | ✅ | ✅ | Connectivity is read through 003's `GetConnectivityStatusUseCase` |
| Bloc for multi-step, Cubit for a form; freezed states; formz | ✅ | ✅ | §4 lists "multi-step apply flow" as a Bloc case; this flow is the same shape |
| No cross-feature imports | ✅ | ✅ | Everything stays inside auth; Profile's row is in auth's temporary page |
| DI | ✅ | ✅ | `registerAuthDependencies`: lazy singletons for use cases and `Ticker`; factories for the bloc and cubit |
| Widgets don't call `getIt` | ✅ | ✅ | Only the route builders do |

**API contract & networking**

| Item | Pre | Post | Note |
|---|---|---|---|
| DTOs from captured fixtures with parsing tests | ✅ | ✅ | 20 fixtures, none PROVISIONAL |
| Envelope in one place | ✅ | ✅ | 001's parser, unchanged |
| No refresh; 401 → sign out once | ✅ | ✅ | A wrong current password is a 400; a test pins it (FR-031) |
| Timeouts: connect 15 s, receive 30 s, per-endpoint exceptions (v1.13) | ✅ | ✅ | Forgot-password receives for 90 s, because the server sends the email first (52 s seen). Approved by Maro on 2026-10-28 and recorded in Complexity Tracking, as v1.13 §5 requires |
| Public endpoints carry no token | ✅ | ✅ | `ApiEndpoints.publicEndpoints` already lists the three |

**Security & privacy**

| Item | Pre | Post | Note |
|---|---|---|---|
| Nothing personal stored outside secure storage | ✅ | ✅ | The prefs hold a count and a time only |
| Logout clears per-user data | ✅ | ✅ | The change-password count is cleared on sign-out and expiry (R9) |
| No PII in logs or Sentry | ✅ | ✅ | The Redactor already covers the keys (R10); tests added. States' `toString` hides values |
| Secrets | ✅ | ✅ | `env/capture.json` is gitignored. The capture log and fixtures are masked: no code, password or token |

**UI & localization**

| Item | Pre | Post | Note |
|---|---|---|---|
| Designs linked; undesigned parts raised | ⚠️ | ⚠️ | A.6–A.9 and A.15 come from Claude Design. Five parts have no frame (spec Design Sources); Claude Code draws them from the tokens for Maro to approve (§8 v1.12, Complexity Tracking) |
| Loading / error / offline for each submit | ✅ | ✅ | FR-033 |
| Tokens and components only | ✅ | ✅ | Two new shared components; token scan in CI |
| ARB, RTL, `intl` | ✅ | ✅ | The countdown uses Western digits in both languages, as the rest of the app does; the countdown, the code and emails are LTR isolates (R11) |
| 48 × 48, semantics, text scale 1.3 | ✅ | ✅ | `AppOtpField` boxes are at least 48; one semantics node |

**Testing & delivery**

| Item | Pre | Post | Note |
|---|---|---|---|
| Tests per layer; coverage ≥ 80 % | ✅ | ✅ | quickstart §2 |
| Branch, commits, PR into `dev` | ✅ | ✅ | Stacked on 003 |
| Roadmap status | ✅ | ✅ | §15 row 004 → 🟡 at the PR and ✅ only once the Definition of done is met (device checks included, §14). The brief asked for ✅; §14 sets when |

**Result: PASS, pre and post design.** Two approved items are in Complexity Tracking: the 90 s
receive timeout (allowed by v1.13 §5 with Maro's approval) and the token-drawn frames (v1.12 §8).
No unjustified violation.

## Project Structure

### Documentation (this feature)

```text
specs/004-password-recovery/
├── spec.md
├── plan.md                         # this file
├── research.md                     # R1–R12
├── data-model.md                   # entities, outcomes, storage, blocs, inputs
├── quickstart.md                   # validation guide
├── api-samples-2026-10-28.json     # masked capture log (41 requests)
├── backend-note.md                 # for Maro to send: slow send, timing leak, reset and old tokens
├── contracts/
│   ├── recovery-api.md             # requests, reply → outcome table, fixtures, capture procedure
│   ├── recovery-routing.md         # routes, shell + bloc, deep-link guard, nav verbs
│   ├── network-changes.md          # post(receiveTimeout:), Ticker, prefs, pinned interceptor tests
│   └── shared-components.md        # AppOtpField, AppSnackbar
├── checklists/requirements.md
└── tasks.md                        # /speckit-tasks (not created here)
```

### Source Code (repository root)

```text
lib/
├── app/
│   ├── di/auth_dependencies.dart           # + use cases, Ticker, PasswordRecoveryBloc, ChangePasswordCubit
│   └── router/
│       ├── app_routes.dart                 # + recovery and change-password names/paths; authPaths
│       ├── auth_routes.dart                # placeholder route removed; Sign in hands its email over
│       ├── recovery_routes.dart            # new: the public recovery ShellRoute (4 steps)
│       ├── account_routes.dart             # new: /profile/change-password (+ own-account reset shell)
│       └── recovery_email_handoff.dart     # new: hands Sign in's email to the flow in memory
├── core/
│   ├── network/api_client.dart, dio_api_client.dart   # post(receiveTimeout:)
│   ├── storage/preferences_service.dart    # change-password attempt keys
│   ├── utils/ticker.dart, digits.dart      # new; country_catalog.dart uses digits.dart
│   └── widgets/app_otp_field.dart, app_snackbar.dart, widgets.dart
├── features/auth/
│   ├── data/
│   │   ├── datasources/auth_remote_data_source.dart          # + 4 methods
│   │   ├── models/forgot_password_request_model.dart, verify_otp_request_model.dart,
│   │   │          reset_password_request_model.dart, change_password_request_model.dart,
│   │   │          acknowledged_model.dart (+ .g.dart)
│   │   └── repositories/auth_repository_impl.dart, auth_preferences_repository_impl.dart,
│   │                    recovery_reply_mapping.dart (new: research R2's message matching),
│   │                    auth_repository_recovery.dart (new part file: the four methods)
│   ├── domain/
│   │   ├── entities/password_recovery_params.dart, request_code_outcome.dart,
│   │   │            verify_code_outcome.dart, reset_password_outcome.dart,
│   │   │            change_password_outcome.dart, change_password_attempts.dart
│   │   ├── repositories/auth_repository.dart, auth_preferences_repository.dart
│   │   └── usecases/request_reset_code_usecase.dart, verify_reset_code_usecase.dart,
│   │                reset_password_usecase.dart, change_password_usecase.dart,
│   │                get_change_password_attempts_usecase.dart
│   │                (+ sign_out / expire_session use cases clear the change count)
│   └── presentation/
│       ├── bloc/password_recovery_bloc.dart, _event.dart, _state.dart,
│       │        change_password_cubit.dart, change_password_state.dart,
│       │        otp_input.dart, confirmed_password_input.dart, changed_password_input.dart,
│       │        auth_bloc.dart / auth_event.dart / auth_state.dart (passwordReset),
│       │        sign_in_state.dart (SignInBanner.passwordUpdated)
│       ├── pages/forgot_password_email_page.dart, verify_otp_page.dart,
│       │         reset_password_page.dart, password_reset_success_page.dart,
│       │         change_password_page.dart, profile_sign_out_page.dart (+ row, snackbar)
│       │         (forgot_password_placeholder_page.dart removed)
│       └── widgets/resend_line.dart, recovery_step_guard.dart, recovery_submit.dart,
│                   recovery_error_message.dart, code_step_messages.dart, …   # page-private parts
└── l10n/app_en.arb, app_ar.arb             # recovery + change strings; placeholder keys removed

test/
├── fixtures/api/auth/                      # 20 new files (recovery-api §3) + README section
├── core/network/, core/utils/, core/widgets/, core/logging/
├── features/auth/{data,domain,presentation}/
└── app/router/                             # public / account-only tables, deep-link guard
```

**Structure decision**: everything extends `features/auth`, as Maro's brief asks. To keep files
under ~300 lines (CLAUDE.md §11; `auth_repository_impl.dart` already has 287 and
`auth_routes.dart` 228):
- the public flow's routes go in a new `app/router/recovery_routes.dart`, and Change password's
  in a new `app/router/account_routes.dart`;
- research R2's message matching goes in `data/repositories/recovery_reply_mapping.dart`, so the
  repository only calls it;
- the four recovery and change-password methods go in a part file,
  `data/repositories/auth_repository_recovery.dart`, as a private extension that the
  repository's overrides call (added at implement, T016).

## Implementation phases (input for `/speckit-tasks`)

1. **Captures**: done during this plan (R1). The task left is to commit the 20 fixtures and the
   README section, already written, with their parsing tests. No request to the server.
2. **Core**:
   - `post(receiveTimeout:)`, `Ticker`, `digits.dart` (and the catalog using it), prefs keys;
   - pinned interceptor and Redactor tests;
   - `AppOtpField` and `AppSnackbar` with gallery sections and widget tests.
3. **Domain**: params, outcomes, `ChangePasswordAttempts`, contract methods, use cases, with
   tests.
4. **Data**: request models, `AcknowledgedModel`, data source methods, repository mapping, prefs,
   with tests.
5. **Reset flow (US1–US3, P1)**:
   - inputs, `PasswordRecoveryBloc`;
   - the four pages and their routes, the deep-link guard, Sign in's link with the email and
     `from`;
   - `AuthBloc`'s `passwordReset` and Sign in's banner;
   - removal of the placeholder.
6. **Change password (US4, P2)**:
   - `ChangePasswordCubit`, A.15, the Profile row, the snackbar, the 30 s wait;
   - the own-account reset routes.
7. **Checks**:
   - quickstart §2 and §3 (each email or password change approved by Maro);
   - Maro's review of the token-drawn frames;
   - README/docs;
   - CLAUDE.md §15 row 004 → 🟡 at the PR and ✅ once the Definition of done is met.

Before the device checks, nothing waits on Maro except approving the five token-drawn frames.

## Open questions for Maro

| Question | Default if not answered |
|---|---|
| The code request takes up to a minute because the server sends the email first. That also tells anyone timing it which emails have accounts. Raise both with the backend team, so the email goes out in the background? **Answered 2026-10-28**: Maro sends them `backend-note.md` | The app waits up to 90 s, shows the hint for every email, and continues on a timeout (R4). Not a blocker for the app; the timing leak is the server's. Open until the backend answers |
| ~~Amend CLAUDE.md §5 for per-endpoint receive timeouts?~~ **Answered 2026-10-28**: yes, CLAUDE.md v1.13 (Maro). §5 now allows a longer receive timeout for a named endpoint when its plan records why and Maro approves | Resolved |
| ~~When is the undesigned copy reviewed (research R12)?~~ **Answered 2026-10-28**: with the frames (Maro). EN and AR go into the ARB files during implement, and Maro reviews the wording on the emulator together with the five token-drawn frames, before the device checks | Resolved |
| ~~Rename the change-password export from A10 to A15?~~ **Answered 2026-10-28**: yes (Maro). Renamed in `docs/design/auth/forget-pass/{en,ar}/`, README and spec updated | Resolved |
| Does a *reset* end the sessions on other phones? Not captured (R1); asked in `backend-note.md`. The app doesn't depend on it | Unknown, not a blocker |


## Complexity Tracking

| Exception | Why needed | Approved |
|---|---|---|
| Forgot-password uses a **90 s receive timeout** instead of CLAUDE.md §5's default 30 s (an approved per-endpoint exception, v1.13) | The server sends the email before replying: 52 s seen, and one request got no reply within 30 s although its email arrived (R1, R4). At 30 s most sends would end in an error for a code that was sent | Maro, 2026-10-28 (plan): "90 s limit + continue" |
| Five parts without a Claude Design frame, drawn by Claude Code from the design tokens:<br>- the "Password updated" snackbar (`AppSnackbar`);<br>- the Change password row on A.11;<br>- the code-check loading state on A.7;<br>- the "Resend code" link and the "can take up to a minute" line;<br>- Sign in's "password updated" banner | The flows need them, and the designs don't draw them (spec Design Sources) | Under CLAUDE.md v1.12 §8, each needs Maro's approval of the token-drawn frame. Planned for review on the emulator in EN and AR, before the device checks; a Claude Design frame would replace any of them |

No other violations.

## PROVISIONAL items and replies not captured

**No PROVISIONAL DTO or fixture.** Every DTO is built from a captured reply, and the release has
no provisional-DTO blocker.

Two replies the repository recognises were never captured. Neither needs a DTO, since both are
400 wrappers matched by their text:

| Reply | Why not captured | Fallback |
|---|---|---|
| reset-password after too many wrong codes | the lockout was reached on verify-otp, which killed the code; reset then answered "Code has expired" | matched by the same "too many" text as verify-otp; anything unrecognised reads as `CodeInvalid`, the wrong-code message (FR-008) |
| a code past its 10 minutes | it needs a 10-minute wait; the brief allowed skipping long waits | expected to read "Code has expired…" (the expiry text seen for used and locked codes) → `CodeExpired`; otherwise `CodeInvalid` (FR-008) |

Open questions are listed above, under "Open questions for Maro".

