# Auth screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Auth Screens.dc.html`.

| # | Screen | EN | AR | Endpoint |
|---|---|---|---|---|
| A.1 | Welcome (with Apple/Google, spec 009) | en/A1-welcome.png | ar/A1-welcome.png | — |
| A.2 | How it works | en/A2-how-it-works.png | ar/A2-how-it-works.png | — |
| A.3 | Create account (full length, with Apple/Google) | en/A3-create-account.png | ar/A3-create-account.png | Auth/create |
| A.4 | Account created (success) | en/A4-account-created.png | ar/A4-account-created.png | — |
| A.5 | Sign in (with Apple/Google) | en/A5-sign-in.png | ar/A5-sign-in.png | Auth/login |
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

Paths are under `lib/`. A.6–A.9 and A.15 are spec 004's: see
[`forget-pass/README.md`](forget-pass/README.md).

| # | Screen file | Main parts |
|---|---|---|
| A.1 | `features/auth/presentation/pages/welcome_page.dart` | `widgets/welcome_picture.dart`, `widgets/onboarding_dots.dart`, `widgets/auth_language_switch.dart` |
| A.2 | `features/auth/presentation/pages/how_it_works_page.dart` | `widgets/how_it_works_steps.dart`, `widgets/auth_top_bar.dart` |
| A.3 | `features/auth/presentation/pages/sign_up_page.dart` | `widgets/sign_up_form_fields.dart`, `widgets/consent_line.dart`, `widgets/sign_up_submit.dart`, `widgets/sign_up_links.dart` |
| A.4 | `features/auth/presentation/pages/account_created_page.dart` | `widgets/account_created_benefits.dart` |
| A.5 | `features/auth/presentation/pages/sign_in_page.dart` | `widgets/sign_in_submit.dart`, `widgets/auth_or_divider.dart`, `widgets/auth_switch_line.dart` |
| A.10 | `features/auth/presentation/pages/sign_in_page.dart` (`reason=expired`) | `widgets/sign_in_banner_view.dart` |
| A.11 | `features/auth/presentation/pages/profile_sign_out_page.dart` | the Profile tab root until spec 011 |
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

## Google and Apple sign-in (spec 009)

A.1, A.3 and A.5 in `Auth Screens.dc.html` now carry Continue with Apple and Continue with Google (Sign up with … on A.3), and their PNGs were re-exported. A.3 is now drawn full length (804 × 2004 px EN): with the buttons, the form scrolls. A.16–A.22 are in `Auth Social.dc.html`. Built by Claude for spec 009 (2026-12-08); review them, or redraw them in Claude Design.

| # | Screen | EN | AR | Endpoint |
|---|---|---|---|---|
| A.16 | Sign in · signing in with Apple | en/A16-signing-in-apple.png | ar/A16-signing-in-apple.png | Auth/social-login |
| A.17 | Complete your account (Google) | en/A17-complete-account.png | ar/A17-complete-account.png | Auth/create (+idToken) |
| A.18 | Complete your account (Apple · hidden email, no name) | en/A18-complete-account-apple.png | ar/A18-complete-account-apple.png | Auth/create (+idToken) |
| A.19 | Link account · enter password | en/A19-link-account.png | ar/A19-link-account.png | Auth/social-link |
| A.20 | Link account · wrong password | en/A20-link-wrong-password.png | ar/A20-link-wrong-password.png | Auth/social-link |
| A.21 | Sign in · social sign-in refused | en/A21-social-failed.png | ar/A21-social-failed.png | Auth/social-login |
| A.22 | Sign in · offline | en/A22-sign-in-offline.png | ar/A22-sign-in-offline.png | — |
| A.23 | Link your existing account (email + password) | en/A23-link-existing-account.png | ar/A23-link-existing-account.png | Auth/social-link |

A.23: Drawn by Claude for spec 009 (2026-12-08) from the design tokens; for Maro’s review. Reached from “Already have an ApplyUni account? Link it instead” on A.17 (and from the phone-already-used message under the phone field). Like A.19 but the email is editable and starts empty, so a student whose provider email differs from their account’s (for example Apple’s hidden relay address) can type the right one. Link and sign in stays disabled until both fields are filled; Forgot password? opens spec 004’s recovery; wrong credentials behave as in A.20; Cancel or back returns signed out of the provider with nothing linked.

### Button rules

- **Apple** follows Apple’s Human Interface Guidelines for Sign in with Apple: black style, white Apple logo on the leading side, an approved title (“Continue with Apple” on A.1/A.5, “Sign up with Apple” on A.3; Arabic “المتابعة باستخدام Apple” / “التسجيل باستخدام Apple”), system font, 52 pt tall (minimum 44). It sits above Google and is the same size, never smaller or less prominent. Use the native `SignInWithAppleButton` style (black) where possible rather than redrawing it.
- **Google** follows Google’s branding: white fill, #747775 outline, the full-colour G logo, “Continue with Google” / “Sign up with Google”, #1F1F1F text.
- Apple is shown on iPhone only. On Android hide the Apple button and keep Google alone in the same place.

### Behaviour

- Tapping a button opens the native sheet; the tapped button shows a spinner and the others are disabled (A.16). Cancelling the sheet does nothing: no message.
- A first social sign-in opens Complete your account (A.17): name prefilled and editable, email from the provider shown locked, phone required (country code inside the field, default +20). Apple may send no name and a private-relay email (A.18).
- If the provider email matches an existing password account, ask for that account’s password once (A.19) to link it; a wrong password shows A.20. Later sign-ins with that provider go straight in.
- A refused sign-in shows the banner on A.21; offline disables every sign-in button (A.22).
