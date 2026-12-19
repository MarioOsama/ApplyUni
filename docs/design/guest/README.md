# Guest mode screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Guest Screens.dc.html`.
Built for spec 005 (guest mode; spec 003 built the guest session).

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| G.1 | Welcome · "Continue as guest" link (not used, see notes) | en/G1-welcome-guest.png | ar/G1-welcome-guest.png | A.1 + new link |
| G.2 | Sign in · "Continue as guest" | en/G2-sign-in-guest.png | ar/G2-sign-in-guest.png | A.5, unchanged |
| G.3 | "Sign in to apply" sheet (guest taps Apply) | en/G3-login-to-apply.png | ar/G3-login-to-apply.png | new, over 3.6 / 7.2, A.12's sheet |
| G.4 | Saved tab · guest | en/G4-saved-guest.png | ar/G4-saved-guest.png | new, from 6.1 / S.5 |
| G.5 | Applications tab · guest | en/G5-applications-guest.png | ar/G5-applications-guest.png | new, from 5.1 / S.4 |
| G.6 | Notifications · guest | en/G6-notifications-guest.png | ar/G6-notifications-guest.png | new, from 5.4 |
| G.7 | Profile tab · guest (sign in, register, language) | en/G7-profile-guest.png | ar/G7-profile-guest.png | new, from 6.2 / A.11 |
| G.8 | Language picker sheet (opened by G.7's Language row) | en/G8-language-sheet.png | ar/G8-language-sheet.png | new, A.12's sheet |

G.2 is the existing Claude Design frame (A.5 already had "Continue as guest"). G.1 and G.3–G.7
were built by Claude on 2026-11-05 from the 1a screens, A.12's bottom sheet and the design tokens.
They are not Claude Design exports: review them, or redraw them in Claude Design.

Notes
- Wording: the frames say "Log in", but the app says **"Sign in"** everywhere, to match the Sign in
  screen and specs 003–004 ("Sign in to apply", "Sign in or create an account"; Maro,
  2026-11-07). Read every "Log in" in G.3–G.8 as "Sign in".
- G.8 was added by Claude on 2026-11-07. Tapping a language applies it at once and closes the sheet;
  there is no Save. The same sheet serves signed-in students.
- G.1: A.1's "Start exploring" is unchanged; the guest link sits under "I already have an account".
  **Dropped** (Maro, 2026-11-05): guests enter only from Sign in (G.2) and Create account.
- G.3 actions: Sign in · Create an account · Stay as a guest. After signing in or signing up the
  student returns to the application form (AP.7) with the universities they picked (spec 006;
  until then it was P.6). The sheet opens at Continue on the selection sheet
  ([`../apply/`](../apply/README.md) AP.6), and names the programme. Closing the app in between
  forgets the selection. A guest's heart on P.1 opens F.9 in
  [`../favourites/`](../favourites/README.md) instead, and returns to P.1 with the programme saved.
- G.4–G.7 keep the tab visible and active, with Sign in (primary) and Create an account (outline).
  G.7 also keeps the language setting, which guests can change. G.6 opens from the bell on Explore
  (U.1); a signed-in student gets N.2 there instead
  ([`../notifications/`](../notifications/README.md)).
- A guest never sees the session-expired message (A.10).
- AR: the layout mirrors; programme names stay LTR (`<bdi dir="ltr">`); the gradient runs 225°.

## Implemented by (spec 005)

The files that build each frame, EN and AR alike. Dev tools → "Catalogue screens" (dev flavor)
opens each state on its own, with no server.

| # | Files |
|---|---|
| G.1 | — |
| G.2 | `lib/features/auth/ (spec 003)` |
| G.3 | `lib/core/widgets/app_account_prompt_sheet.dart`, `lib/features/catalogue/presentation/pages/programme_details_page.dart` |
| G.4, G.5 | `lib/app/router/guest_tab_prompt.dart` |
| G.6 | `lib/app/router/notifications_guest_page.dart` (`NotificationsGuestPage`, spec 008 T028; opened from the bell on Explore) |
| G.7 | `lib/app/router/guest_profile_page.dart`, `lib/app/router/guest_account_card.dart` |
| G.8 | `lib/core/widgets/app_picker_sheet.dart`, `lib/app/router/guest_profile_page.dart` |

G.1 was dropped (see the notes above); G.2 is spec 003's Sign in screen.
