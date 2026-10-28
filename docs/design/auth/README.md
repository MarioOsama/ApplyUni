# Auth screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Auth Screens.dc.html`.

| # | Screen | EN | AR | Endpoint |
|---|---|---|---|---|
| A.1 | Welcome | en/A1-welcome.png | ar/A1-welcome.png | — |
| A.2 | How it works | en/A2-how-it-works.png | ar/A2-how-it-works.png | — |
| A.3 | Create account | en/A3-create-account.png | ar/A3-create-account.png | Auth/create |
| A.4 | Account created (success) | en/A4-account-created.png | ar/A4-account-created.png | — |
| A.5 | Sign in | en/A5-sign-in.png | ar/A5-sign-in.png | Auth/login |
| A.6 | Reset — email | en/A6-reset-email.png | ar/A6-reset-email.png | Auth/forgot-password |
| A.7 | Reset — verify code | en/A7-reset-code.png | ar/A7-reset-code.png | Auth/verify-otp |
| A.8 | Reset — new password | en/A8-new-password.png | ar/A8-new-password.png | Auth/reset-password → Auth/login |
| A.9 | Password updated (success) | en/A9-password-updated.png | ar/A9-password-updated.png | — |
| A.10 | Sign in · session expired | en/A10-session-expired.png | ar/A10-session-expired.png | Auth/login |
| A.11 | Profile · temporary sign-out | en/A11-profile-sign-out.png | ar/A11-profile-sign-out.png | — |
| A.12 | Sign-out confirmation (sheet) | en/A12-sign-out-confirm.png | ar/A12-sign-out-confirm.png | Auth/logout |
| A.13 | Country-code picker (sheet) | en/A13-country-code.png | ar/A13-country-code.png | — |

A.10–A.13 are in `Auth Additions.dc.html`. Claude Code built them for spec 003 from the design
tokens and the existing auth, shell and component exports (2026-10-26). They are not Claude
Design exports: review them, or redraw them in Claude Design.

## Where each frame is built (spec 003)

Paths are under `lib/`. A.6–A.9 are spec 004's; until then "Forgot password?" opens a placeholder,
`features/auth/presentation/pages/forgot_password_placeholder_page.dart`.

| # | Screen file | Main parts |
|---|---|---|
| A.1 | `features/auth/presentation/pages/welcome_page.dart` | `widgets/welcome_picture.dart`, `widgets/onboarding_dots.dart`, `widgets/auth_language_switch.dart` |
| A.2 | `features/auth/presentation/pages/how_it_works_page.dart` | `widgets/how_it_works_steps.dart`, `widgets/auth_top_bar.dart` |
| A.3 | `features/auth/presentation/pages/sign_up_page.dart` | `widgets/sign_up_form_fields.dart`, `widgets/consent_line.dart`, `widgets/sign_up_submit.dart`, `widgets/sign_up_links.dart` |
| A.4 | `features/auth/presentation/pages/account_created_page.dart` | `widgets/account_created_benefits.dart` |
| A.5 | `features/auth/presentation/pages/sign_in_page.dart` | `widgets/sign_in_submit.dart`, `widgets/auth_or_divider.dart`, `widgets/auth_switch_line.dart` |
| A.10 | `features/auth/presentation/pages/sign_in_page.dart` (`reason=expired`) | `widgets/sign_in_banner_view.dart` |
| A.11 | `features/auth/presentation/pages/profile_sign_out_page.dart` | the Profile tab root until spec 010 |
| A.12 | `core/widgets/app_confirm_sheet.dart` | opened from the Profile page |
| A.13 | `core/widgets/app_country_code_sheet.dart` | opened by `features/auth/presentation/widgets/pick_country_code.dart` |
| A.14 | `core/widgets/app_checklist.dart` | under A.3's password field. No frame: drawn from the tokens and passed by Maro on the emulator (2026-10-27) |

The guest prompts on Saved, Applications and Profile (`app/router/guest_tab_prompt.dart`) reuse
002's shell components; they have no frame of their own here.

Notes
- Sign-up has no email verification step in the API; the code screen is used for password reset only.
- A.6/A.7 copy is identical whether or not the email has an account.
- AR: OTP digits stay LTR; emails wrapped in `<bdi dir="ltr">`; back chevron points right.
- Open: code length/expiry, minimum password length (shown as 6).
- A.3's phone code defaults to +20 (Egypt) in the app (spec 003); the mockup shows +971.
- A.10: when Sign in is the first screen, the back control is replaced by Welcome's language pill
  (spec 003). Both fields start empty because expiry clears the student's data.
