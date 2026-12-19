# Data Model: Password Recovery & Change Password

**Spec**: [spec.md](spec.md) · **Research**: [research.md](research.md)

Everything below extends `features/auth` and 003's data model. Names are the planned Dart names.
Nothing new is stored except the change-password attempt count (§5).

## 1. Domain entities and outcomes (`domain/entities/`)

All are pure Dart and `Equatable`, with no Flutter, dio or JSON imports.

### Params (`password_recovery_params.dart`)

| Type | Fields | Notes |
|---|---|---|
| `RequestCodeParams` | `email` | already trimmed and lower-cased by `EmailInput.normalized` |
| `VerifyCodeParams` | `email`, `code` | `code`: 6 Western digits |
| `ResetPasswordParams` | `email`, `code`, `newPassword` | the confirmation is sent as `newPassword` again (it matched on the device) |
| `ChangePasswordParams` | `currentPassword`, `newPassword` | same for the confirmation |

`toString()` names the type only: these hold an email, a code and passwords (FR-032).

### Outcomes (sealed; transport errors stay `Failure`s, research R2)

```text
RequestCodeOutcome
├── CodeSent                    # 200
├── CodeSentUnconfirmed         # no reply within 90 s (research R4): treated as sent;
│                               #   a connect or send timeout stays Failure.timeout
└── ResendTooSoon(seconds)      # 400 "Please wait N seconds…": the code screen opens with N

VerifyCodeOutcome
├── CodeAccepted                # 200 "Code verified"
├── CodeInvalid                 # 400 "Invalid or expired code"
├── CodeExpired                 # 400 "Code has expired…"
└── CodeAttemptsExceeded        # 400 "Too many attempts…"

ResetPasswordOutcome
├── PasswordResetAndSignedIn(session)        # reset 200, then sign-in 200 (session saved)
├── PasswordResetButSignInFailed(email)      # reset 200, sign-in failed (FR-019)
├── ResetCodeRejected(VerifyCodeOutcome)     # CodeInvalid | CodeExpired | CodeAttemptsExceeded
└── (left) Failure.validation{NewPassword}   # the server refused the password (FR-015)

ChangePasswordOutcome
├── PasswordChanged
└── WrongCurrentPassword                     # 400 "Incorrect password."
    (left) Failure.validation{NewPassword|ConfirmPassword}  # FR-025
```

### `ChangePasswordAttempts` (`change_password_attempts.dart`)

Same shape and API as 003's `SignInAttempts`: `failures` 0–4, `waitUntil`, `maxFailures = 5`,
`wait = 30 s`, `remaining(now)` and `isWaiting(now)`. It is a separate type so the two counts
can't mix (FR-024a).

## 2. Repository contracts (`domain/repositories/`)

`AuthRepository` gains four methods. None throws.

```text
Future<Either<Failure, RequestCodeOutcome>>   requestResetCode(RequestCodeParams)
Future<Either<Failure, VerifyCodeOutcome>>    verifyResetCode(VerifyCodeParams)
Future<Either<Failure, ResetPasswordOutcome>> resetPassword(ResetPasswordParams)   # reset, then sign in and save
Future<Either<Failure, ChangePasswordOutcome>> changePassword(ChangePasswordParams)
```

`AuthPreferencesRepository` gains:

```text
Future<ChangePasswordAttempts> readChangeAttempts()          # an ended wait is cleared on the way
Future<ChangePasswordAttempts> recordChangeFailure(DateTime now)
Future<void> clearChangeAttempts()
```

## 3. Use cases (`domain/usecases/`, one public `call()` each)

| Use case | Calls | Bookkeeping |
|---|---|---|
| `RequestResetCodeUseCase` | `requestResetCode` | — |
| `VerifyResetCodeUseCase` | `verifyResetCode` | — |
| `ResetPasswordUseCase` | `resetPassword` | on **any** successful reset (`PasswordResetAndSignedIn` **or** `PasswordResetButSignInFailed`): `leaveGuestMode()` and `clearAttempts()`. The usual way in is five failed sign-ins, so a running 30 s wait must not survive a reset that worked (FR-017, FR-019) |
| `ChangePasswordUseCase` (needs `now`) | `changePassword` | `WrongCurrentPassword` → `recordChangeFailure(now)`; `PasswordChanged` → `clearChangeAttempts()` |
| `GetChangePasswordAttemptsUseCase` | `readChangeAttempts` | — |

The existing `SignOutUseCase` and `ExpireSessionUseCase` also call `clearChangeAttempts()`
(research R9).

## 4. Data layer

### Request models (`data/models/`, `json_serializable`, `fromParams`)

| Model | JSON keys (Swagger, `additionalProperties: false`) |
|---|---|
| `ForgotPasswordRequestModel` | `email` |
| `VerifyOtpRequestModel` | `email`, `otp` |
| `ResetPasswordRequestModel` | `email`, `otp`, `newPassword`, `confirmPassword` |
| `ChangePasswordRequestModel` | `currentPassword`, `newPassword`, `confirmPassword` |

The confirmations are filled from the new password: the device has already checked that they
match.

### Response models

Every success reply is the wrapper with `data: true` (R1). 001's parser unwraps it, and the data
source reads `data` with `AcknowledgedModel.fromData(Object?)`, which accepts only `true`. Any
other value is a `ParseException`, so a changed reply can't pass silently. There is one model for
all four, because the success replies share the shape; its parsing test runs on each success
fixture.

Business errors arrive as 001's `ServerException(400, message)`. The repository maps the message
(research R2), and no DTO is involved.

### `AuthRemoteDataSource` (new methods)

```text
Future<void> forgotPassword(ForgotPasswordRequestModel)   # post(..., receiveTimeout: 90 s)
Future<void> verifyOtp(VerifyOtpRequestModel)
Future<void> resetPassword(ResetPasswordRequestModel)
Future<void> changePassword(ChangePasswordRequestModel)   # carries the session (not public)
```

### `AuthRepositoryImpl` mapping

- `requestResetCode`: a reply `TimeoutException` (receive) → `Right(CodeSentUnconfirmed)`; a
  connect or send timeout → `Failure.timeout`; a 400 "wait … seconds"
  → `ResendTooSoon`. Others go through `mapExceptionToFailure`.
- `verifyResetCode` / `resetPassword`: code messages → outcomes (R2).
  - A password-rule 400 → `Failure.validation({'NewPassword': [message]})`.
  - After a reset 200, the repository runs the existing `_signInAndSave`. If that throws, the
    result is `PasswordResetButSignInFailed(email)`, never a failure: the password did change.
- `changePassword`: "incorrect password" → `WrongCurrentPassword`; a password-rule 400 → a
  validation failure on `NewPassword`; problem details pass through as `Failure.validation`.

A 401 here is the session ending (`Failure.unauthorized`). 001's interceptor has already signalled
it (FR-026).

## 5. Storage

| Store | Key | Value | Cleared by |
|---|---|---|---|
| Preferences | `change_password_failures` | int 0–4 | success, sign-out, session expiry |
| Preferences | `change_password_wait_until` | int, epoch ms (as 003's `sign_in_wait_until`) | the same, or when it passes |

Nothing else is stored: the email, code, passwords and the reset's session-to-be live only in the
`PasswordRecoveryBloc` state (FR-029). The session itself is saved by 003's code path, as on Sign
in.

## 6. `AuthBloc` additions (003's global bloc)

| Addition | Meaning |
|---|---|
| `UnauthReason.passwordReset` | the password was reset but signing in failed; carries `prefillEmail` |
| `AuthEvent.passwordResetButSignInFailed(email)` | **signed in** (own-account path, FR-027): runs 003's sign-out unchanged, through `_endSession` with `SignOutUseCase` (the device is cleared first, the change-password count included; the logout request goes out after, unawaited), then emits `Unauthenticated(passwordReset, prefillEmail)`. **Guest or signed out** (public path): no session to end; emits the same state (the use case has already left guest mode) |

Sign in maps `passwordReset` to a new `SignInBanner.passwordUpdated` with the email filled in,
next to `accountCreated`. The existing `AuthEvent.signedIn(session)` is reused from A.9's
Continue (public path).

When Sign in is open below the flow (signed out, Sign in → "Forgot password?"), going to
`/sign-in` keeps that page, since go_router keys a page by its path. `SignInNoticeRefresh`
(`lib/app/router/`) makes Sign in's form again when a notice (`passwordReset` or
`accountCreated`) arrives while it is open, and the route reads the notice when the form cubit
is made, not when the route is built (found by T035; Maro, 2026-10-29).

The own-account reset sends no `AuthBloc` event on success. The repository's sign-in has already
saved the new session, and the student is the same. `AuthBloc` ignores `signedIn` while signed
in, so sending it would do nothing, and changing that would alter 003's contract.

## 7. `PasswordRecoveryBloc` (`presentation/bloc/`, Bloc: event-driven, multi-step)

One instance per run of the flow, provided by the flow's `ShellRoute` (contracts/recovery-routing.md).

**State** (a single freezed class; `toString` without personal data):

| Field | Type | Notes |
|---|---|---|
| `mode` | `RecoveryMode.public \| ownAccount` | `ownAccount`: email fixed, no "Sign in" link, different ending |
| `step` | `RecoveryStep.email \| code \| newPassword \| done` | |
| `email` | `EmailInput` | prefilled from Sign in or from the signed-in student |
| `requestedEmail` | `String?` | the email the live code was sent to; set when a code is sent |
| `code` | `OtpInput` | the boxes' value |
| `acceptedCode` | `String?` | set by `CodeAccepted`; required by the new-password step |
| `newPassword` | `NewPasswordInput` | with 003's checklist |
| `confirmation` | `ConfirmedPasswordInput` | |
| `status` | `FormzSubmissionStatus` | |
| `error` | `RecoveryError?` | `offline`, `timeout`, `server`, `unknown`, `codeInvalid`, `codeExpired`, `codeAttemptsExceeded`, `passwordRejected`, `tooManyAttempts` (a `Failure.server(statusCode: 429)`, FR-034) |
| `notice` | `RecoveryNotice?` | `newCodeSent` (after a resend) |
| `resendAt` | `DateTime?` | when resend opens |
| `resendRemaining` | `Duration?` | the time left until `resendAt`, read from the clock on each tick; null when no countdown runs (added at implement, T021) |
| `session` | `Session?` | from `PasswordResetAndSignedIn`; handed to `AuthBloc` by Continue |
| `exit` | `RecoveryExit?` | a one-off way out the page acts on: `signInFailed` (reset, but the sign-in failed) or `continued` (Continue on A.9). The page reads the email or the session before it adds `FlowExited`, which resets the state (added at implement, T032; the sign-up precedent) |
| `touched` | `Set<RecoveryField>` | field messages show after leaving a field (as 003) |
| `emailFixed` | `bool` | own-account mode with the account's email: A.6 can't change it. An account without an email (`Student.empty`) types one, and its reset ends on `exit: signInFailed` instead of keeping the session (Maro, 2026-10-29, at implement, T042) |

**Events**: `EmailChanged`, `FieldLeft(field)` (feeds `touched`), `EmailSubmitted`,
`CodeChanged` (fires `CodeSubmitted` on the 6th digit), `CodeSubmitted`, `ResendRequested`,
`NewPasswordChanged`, `ConfirmationChanged`, `NewPasswordSubmitted`, `BackRequested` (the "back"
rows below), `ContinueRequested`, `FlowExited`, plus `Ticked`, which only the bloc adds.
`FieldLeft`, `BackRequested` and the public `Ticked` were settled at implement (T021).

Getters: `newPasswordError` and `confirmationError` (shown once touched), and `passwordsMatch`
(a non-empty confirmation equal to the new password), which draws A.8's "Passwords match" line.

**Transitions**

| From | Event | Result |
|---|---|---|
| email | `EmailSubmitted`, invalid | touched; nothing sent |
| email | `EmailSubmitted`, same email as `requestedEmail` and `resendAt` in the future | → code, nothing sent (FR-010) |
| email | `EmailSubmitted`, offline | `error: offline`; nothing sent |
| email | `CodeSent` / `CodeSentUnconfirmed` | → code; `requestedEmail` set; `resendAt = now + 60 s`; code cleared |
| email | `ResendTooSoon(n)` | → code; `resendAt = now + n s` |
| code | 6th digit | `CodeSubmitted` → in progress (boxes locked) |
| code | `CodeAccepted` | → newPassword; `acceptedCode` set |
| code | `CodeChanged` | the code set; `error` and `notice` cleared; ignored while a request runs |
| code | `CodeSubmitted`, offline | `error: offline`; nothing sent; code kept |
| code | `CodeInvalid` / `CodeExpired` / `CodeAttemptsExceeded` | the matching error; code cleared |
| code | a `Failure` (timeout, server, a 429 → `tooManyAttempts`, unknown) | the matching error; code kept, so the page's Retry sends `CodeSubmitted` again (Maro, at implement) |
| code | `ResendRequested` while `resendAt` in the future, or in progress | ignored |
| code | `ResendRequested` | a code request to `requestedEmail` (not the field); `notice: newCodeSent`; code cleared |
| code | back | → email, `email`, `requestedEmail` and `resendAt` kept; code, `error` and `notice` cleared (FR-010) |
| newPassword | `NewPasswordSubmitted`, invalid | touched; nothing sent |
| newPassword | `PasswordResetAndSignedIn(session)` | → done (public), with `session`; own-account: the page goes to Profile with the snackbar (no `AuthBloc` event, §6) |
| newPassword | `ResetCodeRejected(x)` | → code with x's error; code, passwords and `acceptedCode` cleared, `resendAt` kept (FR-014) |
| newPassword | `Failure.validation` on `NewPassword` only | `error: passwordRejected`, shown under the field (FR-015); any other validation failure → `server` |
| newPassword | `PasswordResetButSignInFailed(email)` | `exit: signInFailed`; the page adds `FlowExited`, sends `AuthEvent.passwordResetButSignInFailed(email)`, waits for `AuthBloc` to reach `Unauthenticated(passwordReset)` and goes to Sign in itself, keeping `from` (recovery-routing §3) |
| newPassword | back (ignored while a request runs) | → code; code, passwords and `acceptedCode` cleared, `resendAt` kept (FR-016) |
| done | `ContinueRequested` (once, with a session) | `exit: continued`; the page adds `FlowExited` and sends `AuthEvent.signedIn(session)` |
| any | `FlowExited` / `close()` | email, code, passwords and session cleared; ticker cancelled |

Every request is guarded by an in-flight flag set before the first `await`, so ten rapid taps
send one request (SC-003). While a request runs, the pages ignore back.

## 8. `ChangePasswordCubit` (`presentation/bloc/`, Cubit, single freezed state)

| Field | Type |
|---|---|
| `current` | `RequiredPasswordInput` |
| `newPassword` | `ChangedPasswordInput` (rules + `sameAsCurrent`) |
| `confirmation` | `ConfirmedPasswordInput` |
| `status` | `FormzSubmissionStatus` |
| `error` | `ChangePasswordError?`: `offline`, `timeout`, `server`, `unknown`, `wrongCurrent`, `passwordRejected`, `tooManyAttempts` (a `Failure.server(statusCode: 429)` from the server, FR-034; the app's own 30 s wait is `waitRemaining`) |
| `waitRemaining` | `Duration?` (FR-024a) |
| `touched` | `Set<ChangePasswordField>` |

- `init()` picks up a running wait.
- `submit()` validates, checks connectivity, then calls the use case. It sends nothing while a
  request runs (an in-flight flag set before the first await), during the wait, or after
  success.
- Editing a field clears a past `error`, except during the wait, when the countdown explains the
  disabled button.
- `WrongCurrentPassword` clears `current` (and its `touched`, so "Enter your password" doesn't
  cover the error) and re-reads the wait. The new password and the confirmation stay.
- `Failure.validation` with only a `NewPassword` field → `passwordRejected`; any other
  validation failure → `server` (as A.8, implement T038).
- `Failure.unauthorized` → `status: failure` with no `error`: spec 003's expiry flow is already
  leaving the screen.
- The countdown reads the clock on every tick of the injected `Ticker`; at zero it clears
  `waitRemaining`, `error` and `status`.
- `PasswordChanged` → `status: success`; the page calls `TextInput.finishAutofillContext()`,
  the route pops with `true`, and Profile shows the snackbar. Opened from a link with nothing
  below, the route shows the snackbar itself and goes to `/profile` (implement, T040).
- `toString` shows only `status`, `error` and `waitRemaining` (FR-032).

## 9. Form inputs (`presentation/bloc/`)

| Input | Rule | Errors |
|---|---|---|
| `OtpInput` | Arabic-Indic digits folded; then exactly 6 of `0`–`9` | `empty`, `incomplete` |
| `ConfirmedPasswordInput(password)` | equals `password` | `empty`, `mismatch` |
| `ChangedPasswordInput(current)` | `NewPasswordInput`'s rules, and ≠ `current` | `tooShort`, `weak`, `tooLong`, `sameAsCurrent` |

Reused unchanged: `EmailInput`, `NewPasswordInput`, `RequiredPasswordInput`, `PasswordRule`.

## 10. Core additions

| Item | Path | Shape |
|---|---|---|
| `Ticker` | `core/utils/ticker.dart` | `Stream<void> every(Duration)`; `PeriodicTicker` implementation |
| `westernDigits` | `core/utils/digits.dart` | folds Arabic-Indic and Persian digits; extracted from `CountryCatalog._digitValue`, which then uses it |
| `ApiClient.post(receiveTimeout:)` | `core/network/` | optional `Duration?`, passed to dio's `Options` |
| `AppOtpField` | `core/widgets/app_otp_field.dart` | contracts/shared-components.md |
| `AppSnackbar` | `core/widgets/app_snackbar.dart` | contracts/shared-components.md |
