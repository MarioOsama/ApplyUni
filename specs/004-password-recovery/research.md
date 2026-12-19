# Research: Password Recovery & Change Password

**Spec**: [spec.md](spec.md) · **Plan**: [plan.md](plan.md) · **Date**: 2026-10-28

Each item is a decision with its rationale and the alternatives considered. R1 records what the
server actually does; every later item builds on it.

## R1. What the server answers (captures, 2026-10-28)

Captured with two test accounts from `env/capture.json`:

- spec 003's account: sign-in and one wrong current password only; its password never changed;
- the recovery account Maro created for this spec (`RecoveryEmail`), whose inbox he read.

Every request that created an account, sent an email or changed a password was described to Maro
first and approved by him, with one exception. `change_same_as_current`, a change to the password
the account already had, wasn't on the approved list. The script sent it by mistake; it returned
200 and changed nothing. The masked log is `api-samples-2026-10-28.json`. The fixtures it
produced are listed in contracts/recovery-api.md §3.

Three more requests aren't in the log. A script error sent create and two code requests with
an empty email before the recovery keys were read. The server rejected all three as validation
errors (`Email` required), so they created nothing and sent nothing.

| Step | Request | Status | Reply |
|---|---|---|---|
| Request a code | registered email | 200 | wrapper, `data: true`, "If an account exists for this email, a verification code has been sent." |
| Request a code | email with no account | 200 | the same reply, word for word |
| Request a code | same email again at once | 400 | wrapper, "Please wait 60 seconds before requesting a new code." |
| Request a code | `{}` | 400 | problem details, `Email` |
| Check a code | wrong code | 400 | wrapper, "Invalid or expired code" |
| Check a code | email with no account | 400 | the same "Invalid or expired code" |
| Check a code | right code | 200 | wrapper, `data: true`, "Code verified" |
| Check a code | the same right code again | 200 | "Code verified": checking does **not** use the code up |
| Check a code | a code already used by a reset | 400 | "Code has expired. Please request a new code." |
| Check a code | an older code after a newer one was sent | 400 | "Invalid or expired code": a new code replaces the old |
| Check a code | the next check after five or six wrong ones | 400 | "Too many attempts. Please request a new code." |
| Check a code | the right code after that | 400 | "Code has expired. Please request a new code.": the lockout kills the code |
| Check a code | `{}` | 400 | problem details, `Email`, `Otp` |
| Reset | the code just checked, valid password | 200 | wrapper, `data: true`, "Password has been reset successfully" |
| Reset | password breaking the rules | 400 | wrapper, the Identity messages joined with ` \| ` |
| Reset | code killed by the lockout | 400 | "Code has expired. Please request a new code." |
| Reset | email with no account | 400 | "Invalid or expired code" |
| Reset | `{}` | 400 | problem details, `Email`, `Otp`, `NewPassword`, `ConfirmPassword` |
| Sign in after reset | new password / old password | 200 / 400 | the old password is refused ("Invalid Email or Password") |
| Change | wrong current password | 400 | wrapper, "Incorrect password." (not a 401) |
| Change | password breaking the rules | 400 | the joined Identity messages, as for reset |
| Change | confirmation that doesn't match | 400 | problem details, `ConfirmPassword`: "The new password and confirmation password do not match." |
| Change | new password equal to the current one | 200 | accepted: the server doesn't check it |
| Change | valid | 200 | wrapper, `data: true`, "Password changed successfully" |
| Change | the same token after a successful change | 400 | "Incorrect password.": the token still works, so a change doesn't end the session |
| Change | no token | 401 | no body |
| Change | `{}` with a token | 400 | problem details, `CurrentPassword`, `NewPassword`, `ConfirmPassword` |

Server behaviour this establishes:

- **Code**: 6 digits (all three emailed codes). Maro read in the email that it **expires in 10
  minutes**. A code dies when it is used by a reset, when a newer code is sent, or after the
  attempt limit.
- **Resend limit**: 60 seconds per email, enforced by the server. It matches FR-009.
- **Wrong-code limit**: the server stops after about five wrong checks: the 6th check of a code
  answers "Too many attempts", and the code is dead from then on. The first run's 1st wrong check
  timed out with no reply, so the exact count is five or six. The app doesn't depend on the
  number (FR-034).
- **Unknown email**: the request-code reply is the same 200 for any email, so FR-003 needs no app
  trick.
- **Reset**: needs the code again; checking a code beforehand doesn't spend it, so the planned
  flow (check at step 2, send again at step 3) works.
- **Change password** keeps the session: the old token kept working after a change. Whether a
  *reset* ends other sessions wasn't captured: the second reset failed because the lockout had
  already killed its code. The app signs in again after a reset anyway (FR-018, FR-027), so
  nothing depends on it.
- **Speed**: the server sends the email **before** it answers. One code request took **52 s**,
  and another got no reply within 30 s even though its email arrived at 13:34. The other calls
  took 1–12 s. See R4.
- **Not captured**: a code past its 10 minutes. The server's only expiry text seen is "Code has
  expired. Please request a new code." (for a used or locked code). A timed-out code is expected
  to read the same, and anything else falls back to the wrong-code message (FR-008). This is not
  a release blocker: the fallback is the spec's own rule.

**Decision**: build every DTO and outcome from these replies. None is PROVISIONAL.

## R2. Recognising outcomes

**Decision**: follow spec 003 (R2 there). Business outcomes are success-side sealed results;
transport errors stay core `Failure`s. Every business error here is a 400 wrapper, so it is told
apart by its message, matched loosely (lower-cased substrings) to survive small wording changes:

| Endpoint | Match (lower-case) | Outcome |
|---|---|---|
| request code | `wait` and `seconds` | `ResendTooSoon(seconds)`; the number is read from the text, 60 if absent |
| check code, reset | `too many` | `CodeAttemptsExceeded` |
| check code, reset | `expired` but not `invalid` | `CodeExpired` |
| check code, reset | anything else, e.g. "Invalid or expired code" | `CodeInvalid` |
| reset, change | `password` (the Identity rule texts) | `Failure.validation` on `NewPassword` (as 003 does for `Password`) |
| change | `incorrect password` | `WrongCurrentPassword` |
| change | problem details on `ConfirmPassword` | `Failure.validation` (the app checks the match first, so this only shows if the rules drift) |
| all four | HTTP 429 (never captured; 003 maps a 429 on sign-in the same way) | stays `Failure.server(statusCode: 429)`; the bloc and the cubit show "Too many attempts. Please try again later." (FR-034's "any other limit") |

"Invalid or expired code" contains "expired", so the expired rule also requires "invalid" to be
absent.

**Alternatives considered**:

- A sealed `PasswordRecoveryFailure` on the left side (Maro's brief left this open). Rejected: it
  would add a second failure hierarchy beside core's `Failure`, and 003's
  `SignInOutcome`/`CreateAccountOutcome` already set the pattern the pages handle.
- `ValidationFailure` field errors for every case. Rejected: the code errors aren't field
  errors, and the server sends them as wrappers, not problem details.

## R3. After a reset: sign in, then show A.9

**Decision** (FR-018, confirmed by Maro again on 2026-10-28 at plan time over his brief's "go to
Sign in"): the reset use case calls the reset endpoint, then signs in with the new password
through 003's `AuthRepository.signIn`, which saves the session. On **any** successful reset, the
use case leaves guest mode and clears the sign-in attempt count, as `SignInUseCase` does, even when
the sign-in after it fails. Students usually arrive here after five failed sign-ins, and the
30 s wait must not greet them on Sign in (FR-017, FR-019).

`AuthBloc` is **not** told yet. If it were, guard rule 3 (signed in on a public route → Explore)
would leave the flow before A.9 shows. The flow's state keeps the session. A.9's "Continue" (and
system back on A.9) sends `AuthEvent.signedIn(session)`, and rule 3 then opens the `from` location
or Explore. If the app is killed on A.9, the saved session is restored at the next launch, which
is what A.9 promises.

If the sign-in after the reset fails, the use case returns `PasswordResetButSignInFailed(email)`,
and `AuthBloc` gets the new `AuthEvent.passwordResetButSignInFailed(email)`. It moves to
`Unauthenticated(reason: passwordReset, prefillEmail: email)` and ends guest mode. Sign in then
shows the new "password updated" banner with the email filled in (FR-019), as 003 does for
`accountCreated`.

**Alternatives considered**:

- A flag on `Authenticated`, like `isNewAccount`. Rejected: it means a guard rule and a state
  field for one screen, where holding the session for one tap does the same job.
- Sign in from the page after the reset. Rejected: the bookkeeping would live in the UI.

## R4. The slow code request (Maro, 2026-10-28)

**Decision** (Maro chose this option): the request-code call gets a **90 s receive timeout**. Every
other call keeps CLAUDE.md §5's 30 s.

- `ApiClient.post` gains an optional `receiveTimeout` (contracts/network-changes.md).
- If 90 s is still reached, the repository returns `CodeSentUnconfirmed`. Only the **reply**
  wait counts: a connect or send timeout may never have reached the server, so it stays a
  timeout failure (Maro, 2026-10-28, at implement). The flow moves to the
  code screen as if the code were sent: the copy is neutral, the countdown starts, and resend
  recovers if nothing arrives.
- Offline and other errors stay errors.
- While a code request runs, a line under the button says "Sending can take up to a minute".
  It shows from the **first frame** of loading, for every email. A line that appeared only after
  10 s would leak which emails have accounts, because the server is slow only when it really
  sends an email (FR-003, SC-002).

This is an exception to §5's 30 s limit, recorded in Complexity Tracking.

The slowness also leaks which emails have accounts to anyone timing the endpoint: a registered
email waits for the mail server, an unknown one (most likely) doesn't. The app can't hide that
from a direct caller. Maro raises both with the backend team: sending the email in the
background would let the call return at once and close the leak.

**Alternatives considered**: 90 s with an error on timeout (a student would retry, hit the 60 s
limit, and be stuck behind an error for a code that was sent); 30 s and continue on timeout (no
§5 exception, but most sends would end on a timeout).

## R5. Change password keeps the session

**Decision**: the captured token still worked after a change (R1), so success needs no session
work. The cubit reports success, the page pops to Profile, and Profile shows the snackbar.

Maro's brief asked for a `LoggedOut` "password changed" reason **only if** the change ended the
token. It doesn't, so that branch isn't built. If a later server change makes the old token fail,
the next request gets a 401 and 003's session-expired flow runs (FR-026).

A wrong current password is a 400, not a 401 (R1), so 001's error interceptor never reads it as
an expired session (FR-031). A test pins this with the fixture.

## R6. The countdown and the `Ticker`

**Decision**: a `Ticker` in `core/utils/ticker.dart` (Maro's brief): `Stream<void> every(Duration
interval)`, with a periodic-timer implementation and a fake that tests drive by hand.

The bloc stores **when** resend opens (`resendAt`, from the injected clock `DateTime Function()
now`, as 003's `SignInCubit` does). On each tick it computes what is left from the clock rather
than counting down, so a tick skipped while the app was in the background can't stretch the wait
(spec edge case "brought back").

The same ticker and clock drive change password's 30 s wait (FR-024a).

**Alternatives considered**: `Timer.periodic` inside the bloc, as 003 did. Rejected because the
brief asks for an injectable ticker so tests don't wait in real time. 003's cubit is left as it is.

## R7. Routing the flow

**Decision** (contracts/recovery-routing.md):

- **Public flow**: four routes on the root navigator, under one `ShellRoute` whose builder
  provides a single `PasswordRecoveryBloc`:
  - `/forgot-password` (A.6)
  - `/forgot-password/code` (A.7)
  - `/forgot-password/new-password` (A.8)
  - `/forgot-password/done` (A.9)

  All four join `AppRoutes.authPaths`, which makes them public. Otherwise `accessOf` would class
  the sub-paths as account-only, and guests and signed-out students would be sent to Sign in.
- **`from`**: Sign in passes its `from` query on to `/forgot-password`, and every step keeps it,
  so A.9's Continue honours the remembered screen.
- **Own-account flow** (FR-027): signed-in students can't use the public routes, because guard
  rule 3 sends a signed-in student on an auth path to Explore. So Change password and its reset
  run on account-only routes, with the same pages in `ownAccount` mode:
  - `/profile/change-password` (A.15)
  - `/profile/change-password/reset`, `…/reset/code`, `…/reset/new-password`, under their own
    `ShellRoute`

  The guard isn't changed.
- **Deep-link guard**: go_router's redirects can't see a bloc created inside a `ShellRoute`
  builder. So each step page checks the bloc on build: with no email (code step) or no accepted
  code (new-password and done steps), it replaces the location with the email step. A cold link
  to a later step gets a fresh bloc with neither, and lands on step 1 (FR-028).
- **No personal data in locations**: the email, code and passwords never go in a path, query or
  `extra`. Only `from` (a path) travels.

**Alternatives considered**:

- One page with internal steps. Rejected: system back and the step routes in A.6–A.8 map
  naturally to routes.
- A guard exception for signed-in students on `/forgot-password`. Rejected: it changes 003's
  guard contract for one path.

## R8. Shared inputs and the code field

**Decision**:

- **Code field**: `AppOtpField` in `core/widgets/` (Maro's brief: no pin-code package). One real
  `TextField` (digits only, `maxLength` 6, `AutofillHints.oneTimeCode`, so iOS gets its
  one-time-code content type and Android its autofill hint) sits under six painted boxes built
  from `FieldFrame`'s tokens.
  - One field makes paste, autofill, delete and screen readers simple: the semantics read "Code,
    digit 3 of 6".
  - Arabic-Indic digits are folded to Western ones, and anything that isn't a digit is dropped,
    so a pasted "481-516" fills all six. The folding is moved out of 003's private
    `CountryCatalog._digitValue` into `core/utils/digits.dart`, so there is one copy.
  - The boxes stay left-to-right in Arabic (`Directionality.ltr`).
- **Inputs** (`features/auth/presentation/bloc/`):
  - `OtpInput`: exactly 6 Western digits after folding.
  - `ConfirmedPasswordInput`: the value and the password it must match.
  - `ChangedPasswordInput`: 003's `NewPasswordInput` rules plus a `sameAsCurrent` error.
  - Existing inputs are reused: `EmailInput`, `NewPasswordInput`, `RequiredPasswordInput` (for the
    current password, which is only required, per the spec's assumption).
- **Snackbar**: `AppSnackbar` in `core/widgets/`, the component CLAUDE.md §8 lists as not yet
  designed. It is shown through the root `ScaffoldMessenger`, so it survives the pop back to
  Profile. Its frame is drawn from the tokens and needs Maro's approval (Complexity Tracking).

**Alternatives considered**: six separate `TextField`s (paste and autofill would need custom
plumbing, and screen readers would see six fields); the `pinput` package (ruled out by the brief).

## R9. Change-password attempts (FR-024a)

**Decision**: `ChangePasswordAttempts` has the same shape as 003's `SignInAttempts` (5 failures,
then a 30 s wait). It is stored in preferences under its own keys, with no personal data.
`ChangePasswordUseCase` records a failure on `WrongCurrentPassword` and clears the count on
success.

Unlike the sign-in count, it is cleared on sign-out and on session expiry: `SignOutUseCase` and
`ExpireSessionUseCase` call `clearChangeAttempts()`. That way a new student on the phone never
inherits a wait.

## R10. Logs and crash reports

**Decision**: no Redactor change is needed. Its key rules already cover every new field:
`email`, `otp`, and anything containing `password` (`newPassword`, `currentPassword`,
`confirmPassword`), plus the exact key `code`. Its text rules mask emails.

Tests add the new request bodies and the R1 replies to the Redactor and Sentry scrubber tests.
Bloc and cubit states override `toString` without the email, code or passwords, as `AuthState`
does. Repositories log exception types only.

## R11. Countdown text and digits

**Decision**:

- The resend line is "Resend in {time}", where `{time}` is m:ss. The design draws it that way,
  and FR-009 says so; Maro's brief suggested "{seconds}s", but the spec and design win (CLAUDE.md
  §2).
- `{time}` uses **Western digits in both languages** ("0:42"), wrapped in a left-to-right
  isolate. That is 002's decision, which every number in the app follows, including Sign in's
  countdown (Maro, 2026-10-28, at implement). The AR A.7 frame draws "٠:٤٢"; the app departs
  from it, as 003 did for its Arabic digits.
- The code boxes and every email stay left-to-right in Western digits, as the frames show.
- Change password's wait reuses 003's "Try again in {seconds} s" pattern with an ICU plural.

## R12. Messages for the code and the server errors

| Case | Message (EN draft; Maro reviews the copy) | Where |
|---|---|---|
| Wrong code | "That code didn't work. Check it, or request a new one." (the design's) | banner on A.7 |
| Expired code | "This code has expired. Request a new one." | banner on A.7 |
| Too many wrong codes | "Too many wrong codes. Try again later." (Maro, 2026-10-29, T050) | banner on A.7 (FR-034, amended at analyze) |
| Resend too soon | none: the code screen opens with the countdown the server gives | — (FR-034) |
| Any other limit (a 429) | "Too many attempts. Please try again later." (reuses 003's `signInTooManyAttempts`, same text) | the step's banner, or Change password's banner (FR-034) |
| Wrong current password | "Your current password is incorrect." | under the current-password field |
| Server rejects the new password | 003's rule message under the field | under the new-password field |
| Reset done but sign-in failed | "Password updated. Sign in with your new password." | banner on Sign in (FR-019) |
