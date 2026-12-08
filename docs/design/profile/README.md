# Profile screens — Apply Uni mobile (spec 009)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px); full-length frames are taller. Source: `Profile screens.dc.html`.

Built by Claude for spec 009 from the existing exports and the design tokens (2026-12-08). They are not Claude Design exports: review them, or redraw them in Claude Design. Arabic frames use Western digits.

| # | Screen | EN | AR | Endpoint |
|---|---|---|---|---|
| PR.1 | Profile tab (signed in) | en/PR1-profile-tab.png | ar/PR1-profile-tab.png | — |
| PR.2 | Profile tab · full length | en/PR2-profile-tab-full.png | ar/PR2-profile-tab-full.png | — |
| PR.3 | Profile details (view only) | en/PR3-profile-details.png | ar/PR3-profile-details.png | — |
| PR.4 | Profile details · Apple only, hidden email | en/PR4-profile-details-apple.png | ar/PR4-profile-details-apple.png | — |
| PR.5 | Profile · loading | en/PR5-profile-loading.png | ar/PR5-profile-loading.png | — |
| PR.6 | Profile · error | en/PR6-profile-error.png | ar/PR6-profile-error.png | — |
| PR.7 | Profile · offline | en/PR7-profile-offline.png | ar/PR7-profile-offline.png | — |

## Behaviour

- The Profile tab is one screen: a view-only profile card, then the settings sections (see `../settings/`), Sign out and Delete account. PR.1 is the first screen of it; PR.2 is the whole scroll.
- The card shows name, email and the sign-in methods as chips (Password, Google, Apple). It opens Profile details (PR.3).
- Profile details is view only: name, email, phone, sign-in methods. Nothing is editable; the note and button send the student to Contact us (`../contact/`).
- Apple accounts can carry a private-relay email (PR.4). Show it as is; long values wrap.
- Initials: Latin names use two letters (LA). Arabic names use the first letter of each part (ل س).
- Loading (PR.5), error with Try again (PR.6), offline with the saved details and a banner (PR.7).
