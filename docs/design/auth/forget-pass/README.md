# Forgot / change password — exports

Direction 1a · 804 × 1748 px (2× iPhone 16 Pro). Source: `../Auth Screens.dc.html`. Each screen is in `en/` and `ar/`.

| File | Screen | Endpoint |
|---|---|---|
| A6-reset-email.png | Forgot password: enter email | `POST /api/Auth/forgot-password` (email) |
| A7-reset-code.png | OTP entry (6 digits, resend timer, wrong-code copy) | `POST /api/Auth/verify-otp` (email, otp) |
| A8-new-password.png | New password + confirm | `POST /api/Auth/reset-password` |
| A9-password-updated.png | Success, signed in | — |
| A15-change-password.png | Change password (Profile › Account): current, new, confirm | `POST /api/Auth/change-password` (auth token) |

Notes
- "Forgot your current password?" on A15 goes to A6.
- A15 has no separate success screen. On success, return to Profile and show a "Password updated" toast.
- ~~Open questions: OTP length and expiry, minimum password length (shown as 6).~~ Answered by
  spec 004's captures (research R1): the code has 6 digits, and the email says it expires in 10
  minutes; the new password follows spec 003's rules (6 characters at least, as shown).
- A15 was exported as A10-change-password.png; renamed on 2026-10-28 (Maro) because A.10 is spec 003's "Sign in · session expired" and A.14 its password checklist.

## Where each frame is built (spec 004)

Paths are under `lib/`.

| # | Screen file | Main parts |
|---|---|---|
| A.6 | `features/auth/presentation/pages/forgot_password_email_page.dart` | `widgets/recovery_submit.dart`, `widgets/auth_switch_line.dart`; for the student's own account, the email is shown but not editable |
| A.7 | `features/auth/presentation/pages/verify_otp_page.dart` | `core/widgets/app_otp_field.dart`, `widgets/resend_line.dart`, `widgets/code_step_messages.dart` |
| A.8 | `features/auth/presentation/pages/reset_password_page.dart` | `widgets/new_password_fields.dart` (with 003's `AppChecklist`) |
| A.9 | `features/auth/presentation/pages/password_reset_success_page.dart` | `widgets/success_bubble.dart` (shared with A.4) |
| A.15 | `features/auth/presentation/pages/change_password_page.dart` | `widgets/new_password_fields.dart`, `widgets/change_password_submit.dart`; "Profile" at the header's end (`AppStepHeader.endLabel`) |

The steps share one `PasswordRecoveryBloc`; the routes are in `app/router/recovery_routes.dart`
(from Sign in) and `app/router/account_routes.dart` (A.15, and the reset for the student's own
account). `widgets/recovery_step_guard.dart` sends a direct link to A.7–A.9 back to A.6.

### Drawn from the design tokens

Five parts have no frame here. Claude Code drew them from the design tokens (CLAUDE.md v1.12 §8),
and Maro reviews them on the emulator (spec 004, T050):

| Part | Where |
|---|---|
| The "Password updated" snackbar | `core/widgets/app_snackbar.dart`, shown by Profile after A.15 and after the own-account reset |
| The "Change password" row on Profile (A.11) | `features/auth/presentation/pages/profile_sign_out_page.dart` |
| A.7's code-check loading state | `features/auth/presentation/pages/verify_otp_page.dart` ("Checking the code…" under the boxes) |
| The "Resend code" link and the "can take up to a minute" line | `widgets/resend_line.dart`, `widgets/recovery_submit.dart` |
| Sign in's "password updated" banner | `features/auth/presentation/widgets/sign_in_banner_view.dart` |

Every state of A.6–A.9, and the banner, can be opened without an email from the dev flavor's
Dev tools → Recovery screens.
