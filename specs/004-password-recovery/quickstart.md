# Quickstart: validating spec 004

How to prove the feature works. The contracts and data model hold the details; this file only
lists the runs and what each must show.

## 1. Prerequisites

- Flutter 3.35.5 (`.fvmrc`), on branch `004-password-recovery` (stacked on `003-auth-session`).
- `env/dev.json` for runs.
- `env/capture.json` with `RecoveryEmail` / `RecoveryPassword` for the device checks. Maro reads
  the codes from the test inbox; nothing is printed.
- An Android emulator (`ApplyUni_API_35`) and, for iOS, a macOS machine with a simulator.

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
```

## 2. Automated checks

```bash
fvm flutter analyze                 # zero issues
fvm flutter test --coverage         # all green
fvm dart run tool/check_coverage.dart   # domain + data ≥ 80 %, blocs ≥ 80 %
fvm dart run tool/check_design_tokens.dart
```

They must cover:

| Area | What the tests show |
|---|---|
| Fixtures | every file in contracts/recovery-api.md §3 parses, or maps to its outcome |
| Repository | each reply in recovery-api §2 → its outcome or failure; a forgot-password timeout → `CodeSentUnconfirmed`; reset 200 then a failed sign-in → `PasswordResetButSignInFailed` |
| Use cases | reset bookkeeping (guest mode off, attempts cleared); change attempts counted and cleared; sign-out and expiry clear the change count |
| `PasswordRecoveryBloc` | happy path; wrong, expired and locked code; resend countdown with `FakeTicker` + fake clock; same-email resubmit inside the countdown sends nothing; back keeps the email; `FlowExited` clears everything; ten taps send one request |
| `ChangePasswordCubit` | validation incl. `sameAsCurrent`; wrong current clears the field; the 5th failure starts the 30 s wait, which survives a new cubit |
| Inputs | `OtpInput` (folding, length), `ConfirmedPasswordInput`, `ChangedPasswordInput` |
| Interceptor | a wrong current password (400) never signals expiry; a 401 does |
| Redactor | the new bodies and replies log nothing personal |
| Pages | each page at 360 × 640 × 1.3, EN and AR, keyboard open: validation, loading, error, offline; paste "481-516" and "٤٨١٥١٦" into `AppOtpField`; the deep-link guard sends `/forgot-password/code` to step 1 |
| Routing | `/forgot-password…` are public for signed-out and guest; `/profile/change-password…` send a guest to Sign in with `from`; `isValidReturnPath` rejects `/profile/change-password/reset…`, so a failed sign-in after an own-account reset opens Sign in with no `from` |

## 3. Device checks (EN and AR, Android, then iOS)

```bash
fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```

Each check below that sends an email or changes a password needs Maro's OK first.
`RecoveryPassword` is updated after each change.

1. **Reset (US1–US3)**: Sign in → "Forgot password?" → the email is filled in from Sign in → Send
   code.
   - While sending, the "can take up to a minute" line shows at once, for any email. The code
     screen says "If … has an account…" and counts down from 1:00.
   - Paste the emailed code: the boxes fill and the new-password screen opens.
   - Set a new password: A.9 shows "Signed in as …".
   - Continue: the shell opens on Explore (or on the screen Sign in remembered).
   - Time it by stopwatch from "Forgot password?" to the shell, leaving out the wait for the
     email. Pass: under 3 minutes (SC-001).
   - SC-005: sign out, then sign in with the **old** password: it is refused. Then with the new
     one: it works. These are sign-ins only (no email, no change), and the refused one counts
     as one of Sign in's 5 failures.
2. **Wrong and locked codes**: type a wrong code: the banner shows and the boxes clear. After 5
   or 6 wrong codes: "Too many wrong codes". Wait for the countdown, resend, and the new code
   works.
3. **Unknown email**: the same code screen and copy as step 1 (SC-002).
4. **Offline**: airplane mode at each step: the offline message shows, values are kept, nothing
   is sent.
5. **Change password (US4)**: Profile → Change password → wrong current password: the field
   message shows and the student stays signed in. Then a real change: Profile with the
   "Password updated" snackbar. Kill and reopen the app: still signed in. Time the real change
   by stopwatch from tapping "Change password" to the snackbar. Pass: under 1 minute (SC-006).
6. **Forgot current password (FR-027)**: from A.15, the email is locked and there is no Sign in
   link. Finish the reset: Profile with the snackbar, signed in with the new password.
7. **Layout**: each screen at text scale 1.3 on a 360 × 640 emulator with the keyboard open, in
   EN and AR. The code boxes, the emails and the countdown stay left to right, and the
   countdown uses Western digits in AR too ("0:42").
8. **Logs**: run the flows with logging on; search the output for the email, the code and the
   passwords. None may appear (SC-008).

Final state to report: what `RecoveryPassword` holds, and that it signs in.
