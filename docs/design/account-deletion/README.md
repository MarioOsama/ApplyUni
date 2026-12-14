# Account deletion screens — Apply Uni mobile (spec 009)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px); full-length frames are taller. Source: `Account deletion screens.dc.html`.

Built by Claude for spec 009 from the existing exports and the design tokens (2026-12-08). They are not Claude Design exports: review them, or redraw them in Claude Design. Arabic frames use Western digits.

| # | Screen | EN | AR | Endpoint |
|---|---|---|---|---|
| AD.1 | Delete account · what gets deleted | en/AD1-what-gets-deleted.png | ar/AD1-what-gets-deleted.png | — |
| AD.2 | Delete account · confirm (sheet) | en/AD2-confirm.png | ar/AD2-confirm.png | — |
| AD.3 | Confirm it’s you · password | en/AD3-password.png | ar/AD3-password.png | Auth/remove-account (with the password) |
| AD.4 | Confirm it’s you · wrong password | en/AD4-wrong-password.png | ar/AD4-wrong-password.png | — |
| AD.5 | Confirm it’s you · Apple (Google is the same) | en/AD5-reauth-apple.png | ar/AD5-reauth-apple.png | Auth/remove-account (with the fresh provider token) |
| AD.5b | One more step: continue with Apple (password account linked to Apple) | en/AD5b-continue-with-apple.png | ar/AD5b-continue-with-apple.png | Auth/remove-account (with the fresh Apple token) |
| AD.6 | Deleting | en/AD6-deleting.png | ar/AD6-deleting.png | Auth/remove-account |
| AD.7 | Deletion failed · nothing changed | en/AD7-failed.png | ar/AD7-failed.png | Auth/remove-account |
| AD.8 | Deleted · back on Welcome | en/AD8-deleted-welcome.png | ar/AD8-deleted-welcome.png | — |
| AD.9 | Delete account · offline | en/AD9-offline.png | ar/AD9-offline.png | — |

## Flow

Settings → Delete account → AD.1 what gets deleted → Continue → AD.2 confirmation sheet → re-verify (AD.3 password, or AD.5 Apple/Google; a password account that this phone knows is linked to Apple also gets AD.5b after the right password) → AD.6 deleting → Welcome with a toast (AD.8).

- Re-verify with the password when the account has one; otherwise with the provider the account uses. Apple accounts see Continue with Apple (AD.5); Google accounts see Continue with Google in the same place.
- Re-verification is not a separate step on the server: the password, or the fresh Apple/Google token, is sent WITH the delete request (`Auth/remove-account`). AD.3 and AD.5 only collect it; nothing is checked or deleted until AD.6 sends the request.
- A cancelled Apple/Google sheet does nothing: stay on AD.5.
- AD.5b: Drawn by Claude for spec 009 (2026-12-08) from the design tokens; for Maro’s review. Shown only for a password account that this phone knows is linked to Apple, after the right password was entered. It asks the student to continue with Apple once more (black button, Apple’s style) so the app can withdraw Apple’s authorization; completing it sends the delete request with the password and the fresh Apple token. Cancel (or closing Apple’s sheet) deletes nothing and stays on AD.5b. When the phone doesn’t know about an Apple link, AD.5b is skipped and the backend is asked to withdraw it.
- Wrong password (AD.4) keeps the student on the screen.
- A failure changes nothing: the student stays signed in, and a banner says so (AD.7). Offline disables Continue (AD.9).
- After deletion, clear the session and local data and land on Welcome (A.1) with the toast.

## Open questions

- The list in AD.1 is a placeholder (profile and contact details, applications and their history, saved programmes, uploaded documents, notifications). The backend must confirm what Auth/remove-account deletes, and what happens to applications already sent to universities.
