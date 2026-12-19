# Contract: routes for password recovery and change password

Extends 003's `contracts/auth-routing.md`. The guard's rules are unchanged; this spec only adds
routes and puts the public ones in the public table (research R7).

## 1. Routes

| Name | Path | Access | Navigator | Page |
|---|---|---|---|---|
| `forgotPassword` | `/forgot-password` | public | root, in a `ShellRoute` | `ForgotPasswordEmailPage` (A.6) |
| `forgotPasswordCode` | `/forgot-password/code` | public | same shell | `VerifyOtpPage` (A.7) |
| `forgotPasswordNew` | `/forgot-password/new-password` | public | same shell | `ResetPasswordPage` (A.8) |
| `forgotPasswordDone` | `/forgot-password/done` | public | same shell | `PasswordResetSuccessPage` (A.9) |
| `changePassword` | `/profile/change-password` | account-only | root (covers the tab bar) | `ChangePasswordPage` (A.15) |
| `changePasswordReset` | `/profile/change-password/reset` | account-only | root, in a second `ShellRoute` | `ForgotPasswordEmailPage` in `ownAccount` mode |
| `changePasswordResetCode` | `/profile/change-password/reset/code` | account-only | same shell | `VerifyOtpPage` in `ownAccount` mode |
| `changePasswordResetNew` | `/profile/change-password/reset/new-password` | account-only | same shell | `ResetPasswordPage` in `ownAccount` mode |

- The four `/forgot-password…` paths join `AppRoutes.authPaths`. That makes them public: open to
  signed-out students and guests. It also keeps them out of `from` targets (`isValidReturnPath`
  rejects auth paths).
- The `/profile/change-password…` paths are in no table, so they are account-only by default.
  The guard sends a guest or signed-out request to Sign in, with `from` (FR-020).
- `isValidReturnPath` also rejects `/profile/change-password/reset` and everything under it.
  If the sign-in after an own-account reset fails (FR-027), `AuthBloc` becomes unauthenticated
  while the student is on `…/reset/new-password`. Rule 11 then opens Sign in, and without this
  rule it would carry that path as `from`. Signing in would land on a fresh bloc and drop the
  student on reset step 1. With the rule, Sign in opens with no `from`, and the student lands on
  Explore. Pinned by a guard test.
- `ForgotPasswordPlaceholderPage`, its route builder and its ARB keys are removed (FR-001).

## 2. The flow bloc and the deep-link guard

- Each `ShellRoute`'s builder creates one `PasswordRecoveryBloc` (`sl<PasswordRecoveryBloc>()`),
  the route's only `getIt` call, and a `ConnectivityCubit`. Every step page reads the same bloc.
  The bloc closes when the shell leaves the stack, which clears its state.
- The public shell starts the bloc with `RecoveryMode.public` and the email Sign in had.
  `SignInPage` hands it over through an `onForgotPassword(String email)` callback. A location
  can't carry it (no query, no `extra`), so the callback puts it in a `RecoveryEmailHandoff`
  (`app/router/recovery_email_handoff.dart`), a one-slot holder that `AuthRoutes` creates once per
  router, and then pushes `/forgot-password`. The shell builder calls `take()`, which returns the
  email and empties the slot, so a later visit or a cold link starts empty. The holder lives in
  memory only, and a test checks that `extra` is `null` on every recovery navigation.
- The own-account shell starts it with `RecoveryMode.ownAccount` and `AuthBloc.state.student.email`.
  Its routes live in `app/router/account_routes.dart`, next to Change password (implement, T042).
  When the stored account email is empty (`Student.empty`), A.6 lets the student type one, and
  that reset ends like A.8's sign-in failure below: signed out, Sign in with the typed email and
  the note (Maro, 2026-10-29; FR-027).
- Step pages check the bloc when they build. They `go` to the first step of their shell, in a
  post-frame callback (go_router throws on navigation during build), when:
  - the code page has no `requestedEmail`;
  - the new-password page has no `acceptedCode`;
  - the done page has no `session`.

  This also covers a cold deep link, which gets a fresh, empty bloc (FR-028).
- Leaving the shell (back from step 1, "Remembered it? Sign in", Continue) adds `FlowExited`
  first.

## 3. Navigation verbs

| From | Action | Verb |
|---|---|---|
| Sign in | "Forgot password?" | `push(withFrom('/forgot-password', from))` |
| A.6 | Send code → success | `push('…/code')` (keeps `from`) |
| A.6 public | back / "Remembered it? Sign in" | `pop()`; if nothing is below, `go('/sign-in')` |
| A.6 own-account | back | `FlowExited`, then `pop()` back to Change password, or `go('/profile/change-password')` when nothing is below; no Sign in link |
| A.7 | code accepted | `push('…/new-password')` |
| A.7 / A.8 | back | `pop()` (blocked while a request runs). The back control only pops; the page's `PopScope` pop callback adds `BackRequested`, and only while the bloc is still on the page's step, so one way back sends one event (implement, T033) |
| A.8 public | reset and sign-in done | `go('/forgot-password/done?from=…')`, so back can't return to the steps |
| A.8 own-account | reset and sign-in done | no `AuthBloc` event: the repository already saved the new session for the same student, and `AuthBloc` ignores `signedIn` while signed in. `FlowExited`; `go('/profile')`; snackbar "Password updated" |
| A.8 public | reset done, sign-in failed | `FlowExited`; `AuthEvent.passwordResetButSignInFailed(email)`; once `AuthBloc` is `Unauthenticated(passwordReset)`, the page calls `go(withFrom('/sign-in', from))` itself, because guard rule 7 leaves an unauthenticated student on a public route. `from` is kept so the remembered screen survives a later sign-in. When Sign in is below the flow, that `go` keeps its page (go_router keys pages by path); `SignInNoticeRefresh` makes its form again with the note and the email (implement, T035; Maro, 2026-10-29) |
| A.8 own-account | reset done, sign-in failed | `FlowExited`; `AuthEvent.passwordResetButSignInFailed(email)`, which signs the student out; guard rule 11 (account-only path) opens Sign in, with no `from` into the reset flow (§1). The page's `onSignIn` also calls `go('/sign-in')`, with no `from`, so the result is the same whichever runs first (implement, T042) |
| A.9 | Continue or system back | `FlowExited`; `AuthEvent.signedIn(session)`; guard rule 3 opens `from` or Explore. A.9's route is a direct child of the shell, not of `/forgot-password`, so A.8's `go` leaves A.9 alone in the stack and the bloc lives on |
| Profile (A.11) | "Change password" row | `push('/profile/change-password')` |
| A.15 | success | `pop(true)` from the route; Profile shows the snackbar. With nothing below (a cold link), the route shows the snackbar and `go('/profile')` (implement, T040) |
| A.15 | back | `pop()`; with nothing below, `go('/profile')` |
| A.15 | "Forgot your current password?" | `push('/profile/change-password/reset')` |

## 4. What travels in locations

Only `from`, which is a path. The email, code, passwords and session never go in a path, a query
or `extra` (the brief, FR-029). The go_router logs and Sentry breadcrumbs therefore carry nothing
personal.
