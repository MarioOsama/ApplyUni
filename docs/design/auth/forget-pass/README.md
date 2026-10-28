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
- Open questions: OTP length and expiry, minimum password length (shown as 6).
- A15 was exported as A10-change-password.png; renamed on 2026-10-28 (Maro) because A.10 is spec 003's "Sign in · session expired" and A.14 its password checklist.
