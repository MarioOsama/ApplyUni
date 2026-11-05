# Contract: password-recovery API

The four endpoints this spec uses. They are already declared in `ApiEndpoints`, and three are
already public. Every reply below was captured on 2026-10-28 (research R1); none is provisional.

## 1. Requests

| Endpoint | Public | Body (Swagger, no extra keys allowed) | Timeout |
|---|---|---|---|
| `POST /api/Auth/forgot-password` | yes | `{ "email" }` | receive **90 s** (research R4) |
| `POST /api/Auth/verify-otp` | yes | `{ "email", "otp" }` | default (30 s) |
| `POST /api/Auth/reset-password` | yes | `{ "email", "otp", "newPassword", "confirmPassword" }` | default |
| `POST /api/Auth/change-password` | no (Bearer) | `{ "currentPassword", "newPassword", "confirmPassword" }` | default |

- `email`: trimmed and lower-cased.
- `otp`: 6 Western digits.
- Passwords: sent exactly as typed. `confirmPassword` equals `newPassword` (the device checked
  the match).

After a reset, the app signs in with 003's `POST /api/Auth/login` (`login_success_200.json`).

## 2. Replies → outcomes

| Reply | Endpoint(s) | Outcome / failure |
|---|---|---|
| 200 wrapper `data: true` | all four | `CodeSent` / `CodeAccepted` / reset then sign-in / `PasswordChanged` |
| no reply within 90 s (receive timeout) | forgot-password | `CodeSentUnconfirmed`; a connect or send timeout is `Failure.timeout` |
| 400 wrapper "Please wait N seconds before requesting a new code." | forgot-password | `ResendTooSoon(N)` |
| 400 wrapper "Invalid or expired code" | verify-otp, reset-password | `CodeInvalid` |
| 400 wrapper "Code has expired. Please request a new code." | verify-otp, reset-password | `CodeExpired` |
| 400 wrapper "Too many attempts. Please request a new code." | verify-otp (captured); reset-password (not captured: the same message is matched, and anything unrecognised falls back to `CodeInvalid`) | `CodeAttemptsExceeded` |
| 400 wrapper "Passwords must … \| …" | reset-password, change-password | `Failure.validation({NewPassword: [message]})` |
| 400 wrapper "Incorrect password." | change-password | `WrongCurrentPassword` |
| 400 problem details (`errors`) | all four | `Failure.validation` (only if the device's checks drift from the server's) |
| 401, no body | change-password | `Failure.unauthorized`; 001's interceptor signals the expiry (FR-026) |
| 429 (not captured; mirrors 003's sign-in) | all four | `Failure.server(statusCode: 429)`; the bloc and the cubit show "Too many attempts. Please try again later." (FR-034) |
| offline / timeout / 5xx / unreadable | all | core `Failure`s (generic messages) |

Messages are matched lower-case and by substring (research R2). The server's text is never shown.

## 3. Fixtures (`test/fixtures/api/auth/`)

Same shape as 003's fixtures: `{ status, headers, body }`. They come from
`specs/004-password-recovery/api-samples-2026-10-28.json`.

| File | Source step | Case |
|---|---|---|
| `forgot_success_200.json` | `forgot_success_first` | code sent |
| `forgot_unknown_email_200.json` | `forgot_unknown_email` | the same reply for an email with no account |
| `forgot_too_soon_400.json` | `forgot_repeat_immediate` | "Please wait 60 seconds…" |
| `forgot_validation_400.json` | `forgot_validation` | problem details, `Email` |
| `verify_success_200.json` | `verify_success` | "Code verified" |
| `verify_invalid_code_400.json` | `verify_wrong_code` | "Invalid or expired code" |
| `verify_expired_code_400.json` | `verify_after_reset` | "Code has expired…" |
| `verify_too_many_attempts_400.json` | `verify_wrong_4_of_5` | "Too many attempts…" |
| `verify_validation_400.json` | `verify_validation` | problem details, `Email`, `Otp` |
| `reset_success_200.json` | `reset_success` | "Password has been reset successfully" |
| `reset_invalid_code_400.json` | `reset_unknown_email` | "Invalid or expired code" |
| `reset_expired_code_400.json` | `reset_second_success` | "Code has expired…" (code killed by the lockout) |
| `reset_weak_password_400.json` | `reset_weak_password` | joined Identity rule messages |
| `reset_validation_400.json` | `reset_validation` | problem details, 4 keys |
| `change_success_200.json` | `change_success` | "Password changed successfully" |
| `change_wrong_current_400.json` | `change_wrong_current` | "Incorrect password." |
| `change_weak_password_400.json` | `change_weak_password` | joined Identity rule messages |
| `change_confirm_mismatch_400.json` | `change_confirm_mismatch` | problem details, `ConfirmPassword` |
| `change_validation_400.json` | `change_validation` | problem details, 3 keys |
| `change_no_token_401.json` | `change_no_token` | 401, no body |

Masking matches 003's: emails `student@example.com`, ids
`00000000-0000-0000-0000-000000000001`, names `Test`/`Student`, phone `01000000000`, trace ids
`00-<32 hex>-<16 hex>-00`. No code, password or token is in any file.

## 4. Capture procedure (for re-captures)

- Run a script that reads `env/capture.json` (gitignored; the `RecoveryEmail` and
  `RecoveryPassword` keys hold the recovery account) and prints masked output only.
- Before any request that sends an email or changes a password, describe it to Maro and wait for
  his OK. He reads codes from the test inbox.
- A password change writes the new password straight into `env/capture.json`.
- `forgot-password` can take close to a minute: use a 90 s timeout, and never retry a timed-out
  request without asking, because its email may already have gone out.
