# Settings screens — Apply Uni mobile (spec 009)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px); full-length frames are taller. Source: `Settings screens.dc.html`.

Built by Claude for spec 009 from the existing exports and the design tokens (2026-12-08). They are not Claude Design exports: review them, or redraw them in Claude Design. Arabic frames use Western digits.

| # | Screen | EN | AR | Endpoint |
|---|---|---|---|---|
| ST.1 | Settings · Apple-only account, notifications off | en/ST1-settings-apple-only.png | ar/ST1-settings-apple-only.png | — |
| ST.2 | Settings · guest | en/ST2-settings-guest.png | ar/ST2-settings-guest.png | — |
| ST.3 | Language (sheet) | en/ST3-language-sheet.png | ar/ST3-language-sheet.png | — |
| ST.4 | Connected accounts | en/ST4-connected-accounts.png | ar/ST4-connected-accounts.png | — |
| ST.5 | Connect Apple · enter password (sheet) | en/ST5-connect-apple-password.png | ar/ST5-connect-apple-password.png | Auth/social-link |
| ST.6 | Connected accounts · Apple connected | en/ST6-connect-apple-done.png | ar/ST6-connect-apple-done.png | Auth/social-link |
| ST.7 | Connected accounts · already used elsewhere | en/ST7-connect-failed.png | ar/ST7-connect-failed.png | Auth/social-link |
| ST.8 | Connected accounts · offline | en/ST8-connected-offline.png | ar/ST8-connected-offline.png | — |
| ST.9 | WhatsApp us (sheet) | en/ST9-whatsapp-sheet.png | ar/ST9-whatsapp-sheet.png | — |
| ST.10 | Call us (sheet) | en/ST10-call-sheet.png | ar/ST10-call-sheet.png | — |

ST.9 and ST.10: Drawn by Claude for spec 009 (2026-12-08) from the design tokens; for Maro’s review.

## Rows (signed in)

| Section | Rows | Opens |
|---|---|---|
| Account | My documents · Connected accounts · Change password (only if the account has a password) | `../documents/` · ST.4 · A.15 |
| Preferences | Language · Notifications (On/Off) | ST.3 sheet · the phone’s app settings |
| Reach us | Contact us · WhatsApp · Call us · Email us | `../contact/` · WhatsApp · phone dialler · mail app |
| Legal | Privacy policy · Terms of use | in-app browser |
| About | Rate ApplyUni · Version | store page · nothing |
| — | Sign out · Delete account | A.12 sheet · `../account-deletion/` |

- Rows with the external-link icon leave the app. If the app can’t be opened (no WhatsApp, no mail account) show the toast in CT.8.
- Notifications shows the system permission status. Off turns raspberry with a hint (ST.1); tapping opens the phone’s settings for the app. There is no in-app switch.
- Rate ApplyUni is hidden while the store ids are empty. Version is `version (build)`.
- Guest (ST.2): the sign-in card replaces the profile card; Account, Notifications, Sign out and Delete account are hidden. Language, Reach us, Legal and About stay.
- Connected accounts (ST.4): every method that opens the account, with Connected for linked ones and Connect for the rest. There is no disconnect. Connect runs the Apple/Google sign-in, then asks for the ApplyUni password once in a sheet (ST.5); success shows ST.6 with a toast. A provider account already linked to another ApplyUni account is refused (ST.7). Offline disables Connect (ST.8).
- Apple rows and the Connect button use Apple’s black style and logo. On Android the Apple row is hidden.

- WhatsApp and Call us (ST.9, ST.10) open a bottom sheet over Settings (the same pattern as ST.3), listing the contact points published on applyuni.com/contact grouped by country: the country name as a small label, then one row per number with the glyph, the number and the external-link icon. Country and number only, no staff names. Numbers stay left-to-right in Arabic. A second number in the same country is its own row. Call us starts with the main office line. The sheet scrolls when it is taller than the screen (ST.10 shows the cut-off last row); the X closes it. Picking a row opens a WhatsApp chat (`wa.me`) or the dialler; if it can’t open, show the toast in CT.8. The same two sheets open from CT.1–CT.9’s “Or reach us directly”.

## Open questions

- An account without a password (Apple or Google only) has nothing to enter in ST.5. Should linking a second provider be allowed for it, and how is it verified?
