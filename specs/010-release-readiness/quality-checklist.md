# Quality checklist: the release candidate on real phones (spec 010, T057)

Written for spec 010 US4 (FR-045a, FR-046 to FR-051, SC-006). It is run three times, from the same
lines:

- **Abeer's Android tester**, on their own phone, with the build from Google Play's internal
  testing track (T059).
- **Abeer's iOS tester**, on their own iPhone, with the TestFlight build (T060).
- **Claude's emulator sweep** (T058): a 360 x 640 and a large Android emulator, EN and AR, text
  scale 1.3, offline and slow network. Lines it covers say **(emulator: yes)**. The sweep runs the
  reading lines on the prod build and the writing lines on the dev server; it never writes to prod.

Every line gets a result on both platforms (SC-006). A fail becomes an audit item, is fixed and
re-run on a new candidate, or Maro accepts it as a known limitation (FR-051).

## 1. Before you start

**What you need**

- The candidate build. Android: the internal-track build (you are added as a tester). iPhone: the
  TestFlight build. Write down the build number: Profile, About, Version, for example "2.0.0 (7)".
- For the lines marked `dev`: a **dev build** ("ApplyUni Dev" icon, installs beside the real app).
  Maro tells you how you get it. If no dev build exists on your platform, record those lines
  `blocked: no dev build`. Do not run them on prod instead.
- The accounts and files Maro sends you privately (never in this folder):
  - **Demo account** (`main`): flagged test account on prod with a specimen passport, one specimen
    attachment, one application, two saved programmes. For reading lines only.
  - **Throwaway students on dev**: Maro gives you one at a time and tells you when it is used up.
  - **A test Google account** (Android and iPhone) and, on the iPhone, **a test Apple ID** with
    Hide My Email. Never use your own Google or Apple account.
  - **Specimen files**: a drawn "SPECIMEN" passport image (JPG), a PNG, a 2-page PDF, a `.txt`, a
    PDF of about 15.5 MB, a large photo (12 MP or more), on the iPhone a HEIC photo, and 11 small
    distinct images or PDFs. Never use a real passport, ID or certificate, and never photograph
    one: for the camera lines, photograph a printed specimen page or a blank sheet.
- Who runs the prod writing lines: **only the person Maro names** in the run sheet, once, within
  the budget he approved (about 3 uploads, 1 delete, 1 application send, 1 account created and
  deleted, plus one contact message, one mark-read and one save and remove). If a prod writing line
  fails, **do not repeat it on prod**: record it and tell Maro.

**Server rule (FR-045a, FR-049).** Each line has a Server column:

| Value | Meaning |
|---|---|
| `prod` | The store build against prod. Reading, or signing in with the demo account. Writes nothing else. |
| `prod-W` | A writing flow, run **once** on prod by the named person, on the journey account (below) or the demo account. |
| `dev` | The dev build against the dev server, with a dev throwaway. All repeats and edge cases: limits, refused files, lost replies, wrong passwords, offline sends. |
| `none` | No server needed (the phone itself, offline, settings). |

**The prod journey account.** One account created in the app on prod (AUTH-02), used for every
`prod-W` line (uploads, delete, application send, contact message, save and remove) and deleted at
the end (DELETE-01). The iPhone's journey account is created with Apple instead (SOC-08) and deleted
with Apple (DELETE-04). Maro approves each account before it is created and tells the backend to
flag it.

**Suggested order** (so each prod write happens once, in a sensible place): INSTALL, GUEST, AUTH-01,
AUTH-02 (journey account), then APPS-02, DOCS-01, DOCS-03, DOCS-05, DOCS-11, SAVED-01, APPLY-01,
CONTACT-01, NOTIF lines, the rest of the prod lines with the demo account, DELETE-01 last on prod.
Then switch to the dev build for every `dev` line.

**Language.** Run every line in English first. Arabic is covered by the L10N lines (one per screen
group) and by lines that say "also AR". Where a line works differently in Arabic, the line says so.

**Platform column**: `A` Android only, `I` iPhone only, `A+I` both. `iPad` is the iOS app on an iPad
(Q-DEVICE-03 only; the iOS app also runs on iPad, research R28).

## 2. How to record a result

Do **not** edit this file. Add rows to `specs/010-release-readiness/quality-results.md`: **one row
per line per platform**, with these columns:

| line | platform | result | device | OS | build | server | language | tester | date | note |
|---|---|---|---|---|---|---|---|---|---|---|
| Q-AUTH-04 | Android | pass | model name | Android 15 | 1.0.0 (7) | prod | EN | name or role | 2026-12-20 | |

- `result`: `pass`, `fail` (say what you saw), `blocked` (say what stopped you), `n/a` (say why the
  line does not apply to this phone).
- `server`: `prod` or `dev`, as the line says.
- `tester`: the name or role Maro uses in the run sheet; nothing else about you.
- `note`: what you saw when it is not a plain pass; timings when the line asks for them.

**Personal data in notes and screenshots.** Never write or attach a real email, phone number, full
name, passport number, document text, password, code, token or push address. Screens that show
personal data (Profile, Complete account, Create account, Contact us, the apply form and its
Review, Connected accounts, the delete confirmation, notifications that greet you by name) are
**described in words**: "name shown, matches the account", "email shown on two lines, nothing
cut". Take screenshots only of screens with no personal data, and only if a fail needs one. Specimen
documents are fine to describe. Do not attach logs or screen recordings to the results.

## 3. The lines

Short steps, expected result, platform, server, source. Source codes: `NNN §x.y` is that spec's
quickstart section and step, `NNN QS n` its numbered device scenario, `Tnnn` its task, `A-nnn` the
release audit item, `FR`/`SC` this spec's.

### INSTALL: install, launch, icon

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-INSTALL-01 | 1. Fresh install from the store channel. 2. Open it once. | White launch screen with the logo, then Welcome with **no flash** of another colour or screen. No permission question appears. Android 12+ shows the feather on white. | A+I | none | 010 quickstart §3; 001 SC-008; 008 QS 1 | (emulator: yes) |
| Q-INSTALL-02 | 1. Switch the phone to Arabic. 2. Reinstall (or clear the app's data on Android). 3. Open it. | Same launch with no flash, then Welcome in Arabic, right to left. The Welcome logo is sharp (check on a 3x screen if you have one). | A+I | none | 010 quickstart §3 | (emulator: yes) |
| Q-INSTALL-03 | 1. Look at the launcher icon. 2. Android 13+: turn on **Themed icons** in the wallpaper settings. 3. Check the app name in English and Arabic. | Navy icon with the white feather, name "ApplyUni" (store build, not "Dev"). Themed icon shows a single-colour feather in the theme colour, not a blank or a square. | A | none | 010 FR-014 area, quickstart §3; A-037 | (emulator: yes) |
| Q-INSTALL-04 | 1. Look at the home-screen icon in light mode. 2. Switch the phone to Dark, then to Tinted icons. 3. Check the name in English and Arabic. | Navy feather icon in light mode; a clear dark variant and a clear tinted variant (no black square, no cut edges). Name "ApplyUni". | I | none | 010 quickstart §3 | — |
| Q-INSTALL-05 | 1. On the phone that has the store build, install the **dev build** too. 2. Look at both icons and open each. | "ApplyUni" and "ApplyUni Dev" sit side by side and both open. | A+I | none | 001 T075, §2; A-027 | (emulator: yes) |
| Q-INSTALL-06 | 1. Install the **earlier build** Maro gives you. 2. Sign in with the demo account, switch the language to Arabic, kill the app. 3. Install the candidate **over it** (same store channel, do not uninstall). 4. Open it. | Opens straight to the app, still signed in, still in Arabic, no onboarding again, saved programmes still listed, no crash. | A+I | prod | 010 FR-047; 003 SC-002 | (emulator: yes) |
| Q-INSTALL-07 | 1. Sign in with the demo account. 2. Delete the app. 3. Install it again from the store channel. 4. Open it. | Welcome (onboarding page 1), **not signed in**; no old session is found. On the iPhone this proves the keychain does not keep the old session. | A+I | prod | 003 T076; A-029; 001 §3 | (emulator: yes) |
| Q-INSTALL-08 | 1. Signed in, kill the app. 2. Time from tapping the icon to the Explore tab. 3. Repeat once. | Explore (or the screen you were on) shows within about 3 seconds, with **no flash of Sign in**. Note the phone and the network. | A+I | prod | 003 §3.8, SC-002; 001 §1 | (emulator: yes) |
| Q-INSTALL-09 | 1. Rotate the phone on Welcome, Explore and a form. 2. Put the phone in Dark mode (system setting) and reopen the app. | Stays in portrait. Stays light (no dark mode in V1). | A+I | none | 002 R18, §3.8; 001 §10 | (emulator: yes) |

### GUEST: browsing without an account

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-GUEST-01 | 1. Fresh install. 2. Welcome, then "Continue as guest" (count the taps). 3. Kill and reopen. | Explore with real universities, levels and fields; 3 taps or fewer from first launch to Explore. After reopening it is still Explore as a guest. | A+I | prod | 003 §3.3, SC-011; 005 §3.1 | (emulator: yes) |
| Q-GUEST-02 | 1. As a guest open Saved, Applications and Profile. 2. Tap the bell on Explore. 3. On Profile, look at every section. | Saved, Applications and the bell show a sign-in or create-account prompt with the right tab highlighted; no badge on the bell. Guest Profile has the sign-in card, Language, Reach us, Legal and About (Version), and **no** profile card, Account, Notifications, Sign out or Delete account. | A+I | prod | 005 §3.8; 008 QS 1; 009 Phase 9 | (emulator: yes) |
| Q-GUEST-03 | 1. As a guest tap Sign in from the Applications prompt. 2. Sign in with the demo account. 3. Repeat from Profile, then press Back on the sign-in screen. | After signing in you land on the tab you came from. Back on Sign in returns to the guest screen. | A+I | prod | 003 §3.3; 005 §3.8 | (emulator: yes) |
| Q-GUEST-04 | 1. As a guest open a programme and tap Apply. 2. Tap "Stay as a guest". 3. Tap Apply again, then Sign in, back out. | A sheet names the programme and university; "Stay as a guest" closes it; Sign in then Back returns to the programme as a guest. | A+I | prod | 005 §3.6 | (emulator: yes) |

### AUTH: create account, sign in, sign out

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-AUTH-01 | 1. Fresh install, read Welcome (1 of 3), How it works (2), Create account (3). 2. Kill and reopen. | Language pill only on Welcome. After reopening: Sign in as the root screen, with the pill and no Back. | A+I | none | 003 §3.1-2 | (emulator: yes) |
| Q-AUTH-02 | 1. Start a stopwatch at first launch. 2. Create the **journey account** with a made-up name, a fresh email Maro supplies and a made-up phone. 3. Stop at the Explore tab. | Success screen, "Start exploring", Explore. Total under 2 minutes. Describe the form, do not copy the values. | A+I | prod-W | 003 T076, SC-001, US1 #1; A-029, A-038 | (emulator: no) |
| Q-AUTH-03 | 1. On Create account type bad values: short password, bad email, wrong phone length, a pasted +20 number, Arabic digits. 2. Pick another country code (search "egy", "20"). 3. Open Terms and Privacy. 4. Turn on airplane mode and submit. | Field messages show the rules; the country sheet searches and re-validates the number; Terms and Privacy open in the in-app browser and closing it keeps your values; offline shows the offline message, keeps the values and sends nothing. | A+I | dev | 003 §3.5-7; FR-045a | (emulator: yes) |
| Q-AUTH-04 | 1. Sign in with the demo account. 2. Kill and reopen. | The shell opens on Explore. After reopening, no Sign in flash. | A+I | prod | 003 §3.8, SC-002 | (emulator: yes) |
| Q-AUTH-05 | 1. Enter a wrong password 5 times. 2. Kill and reopen within 30 s. | The button is disabled with a countdown; after reopening it is **still waiting**. | A+I | dev | 003 §3.4, SC-012 | (emulator: yes) |
| Q-AUTH-06 | 1. Profile, Sign out, confirm in the sheet. 2. Press Back. | Sign in as the root screen; Back does not return to the app. | A+I | prod | 003 §3.9, FR-024 | (emulator: yes) |
| Q-AUTH-07 | 1. On the dev build open Dev tools (see Maro's note for how) and use "Simulate session expiry". 2. Sign in again with the same account. | Sign in with the "session expired" message, shown once. After signing in you return to the screen you were on. | A+I | dev | 003 §3.10; 008 QS 16 | (emulator: yes) |

### REC: forgot and change password

Maro reads the emailed codes from the test inbox and gives you each code; never write a code in a
note.

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-REC-01 | 1. Sign in screen, "Forgot password?" with the dev throwaway's email. 2. Send code. 3. Enter the code. 4. Set a new password. 5. Continue. 6. Sign out, then sign in with the **old** password, then the new one. | While sending, "can take up to a minute" shows at once; the code screen counts down from 1:00; the new-password screen opens; the shell opens. Old password refused, new one works. Time Forgot password to the shell, without the email wait: under 3 minutes. | A+I | dev | 004 §3.1, SC-001, SC-005 | (emulator: no) |
| Q-REC-02 | 1. Type wrong codes until it locks. 2. Wait for the countdown, resend, use the new code. | Wrong code shows a banner and clears the boxes; after 5 or 6, "Too many wrong codes"; the new code works after the wait. | A+I | dev | 004 §3.2 | (emulator: no) |
| Q-REC-03 | 1. Forgot password with an email that has no account. | The same code screen and wording as a real email (nothing reveals whether the account exists). | A+I | dev | 004 §3.3, SC-002 | (emulator: yes) |
| Q-REC-04 | 1. Turn on airplane mode at each step of Forgot password. | The offline message shows, values are kept, nothing is sent. | A+I | none | 004 §3.4 | (emulator: yes) |
| Q-REC-05 | 1. Profile, Change password, a wrong current password. 2. A real change. 3. Kill and reopen. Time step 2 from tapping "Change password" to the snackbar. | Wrong current: message on the field, still signed in. Real change: back on Profile with "Password updated"; still signed in after reopening. Under 1 minute. | A+I | dev | 004 §3.5, SC-006 | (emulator: yes) |
| Q-REC-06 | 1. Change password, "Forgot current password". 2. Finish the reset. | The email is locked and there is no Sign in link; you end on Profile with the snackbar, signed in with the new password. | A+I | dev | 004 §3.6 | (emulator: no) |
| Q-REC-07 | 1. Also AR. On the code screen paste "481-516", then clear and paste "٤٨١٥١٦". 2. Look at the email, the code boxes and the countdown in Arabic. | Both pastes fill the boxes. In Arabic the boxes, the email and the countdown stay left to right, and the countdown uses Western digits ("0:42"). | A+I | dev | 004 §3.7 | (emulator: yes) |
| Q-REC-08 | 1. Ask for a code, switch to Mail or Messages and come back. 2. Set the new password and watch for the save-password prompt. 3. Turn on VoiceOver and go through Forgot password. | The code is offered by the keyboard (autofill); the save-password prompt appears; VoiceOver announces fields, errors and the countdown. | I | dev | 004 T051; A-030 | — |

### SOC: Google and Apple sign-in, linking

Use only the test Google account and test Apple ID from Maro. Describe name and email screens.

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-SOC-01 | 1. Welcome, "Continue with Google". Close the chooser. 2. Again, choose the test Google account. 3. If a Complete account screen appears, fill a made-up phone and continue. | Closing the chooser does nothing. Choosing the account signs in (or opens Complete account with the names filled in and the Google email locked, then Explore). **No error about biometrics or a missing permission.** If the chooser opens but sign-in ends in a general error, fail the line and say so (it points to the signing key). On the iPhone the return from Google to the app works. | A+I | prod-W if Maro says the Google test account is new on prod, otherwise prod. If no prod Google test account exists: dev | 009 QS1, QS2; 010 FR-014, A-084, A-035; 010 prod capture plan B20 | (emulator: yes) |
| Q-SOC-02 | 1. Sign out. 2. Continue with Google again with the same account. | Straight to Explore, no Complete account. The Google chip shows on Profile. | A+I | same as SOC-01 | 009 QS3 | (emulator: yes) |
| Q-SOC-03 | 1. Continue with Google with an account whose email already has a password account on dev. 2. Enter a wrong password, then the right one. | "You already have an account" with the email locked; a wrong password shows "That password isn't right" and the wait rules of sign-in; the right one signs in and Profile shows both methods. | A+I | dev | 009 QS4 | (emulator: yes) |
| Q-SOC-04 | 1. Continue with Google, then on Complete account enter a phone that is already used by another dev account. | Field message "…already used…" with "Link it instead"; that opens the link screen (A.23) and linking works with that account's email and password. | A+I | dev | 009 QS5 | (emulator: yes) |
| Q-SOC-05 | 1. As a guest pick two universities for a programme and Continue. 2. Sign in with Google. | You return to the apply form with both universities and your details filled; nothing is sent. | A+I | dev | 009 QS6; 006 §3 | (emulator: yes) |
| Q-SOC-06 | 1. With a dev password throwaway: Profile, Connected accounts, Connect Google, pick the Google account, enter the password. 2. Repeat with a Google account that already belongs to another dev account. | First: sheet closes by itself, "Google is now connected", both methods Connected. Second: a red bar "…already used by another ApplyUni account…" and Google keeps Connect; the sheet closes. | A+I | dev | 009 QS8; A-067 | (emulator: yes) |
| Q-SOC-07 | 1. Sign in with a Google-only dev account. 2. Profile, then Connected accounts. | Google chip on Profile; **no** Change password and **no** Connect row; the note says the account has no password. | A+I | dev | 009 QS2, QS15 | (emulator: yes) |
| Q-SOC-08 | 1. Welcome, "Continue with Apple" with the test Apple ID, Hide My Email on. 2. Fill Complete account (made-up phone). 3. Sign out and sign in with Apple again. | First time: Complete account, then Explore. Second time: straight in, even though Apple sends no name. Profile shows the Apple chip. This is the iPhone's **journey account**. | I | prod-W | 009 QS16, T090; A-035, A-143 | — |
| Q-SOC-09 | 1. Look at every screen with a "Continue with Google" button (Welcome, Sign in, Create account, delete confirmation). 2. Look at Connected accounts. | iPhone: "Continue with Apple" sits beside every Google button, and Connected accounts has an Apple row. Android: no Apple button and no Apple row anywhere. | A+I | prod | 009 FR-036; 010 A-035, A-143 | (emulator: yes) |
| Q-SOC-10 | 1. Airplane mode on Welcome, on the link-account screen and on the delete confirmation. | Offline banner, the buttons do nothing or are disabled, nothing is sent; back online they work. | A+I | none | 009 QS7 | (emulator: yes) |

### EXPLORE: discovering universities and programmes

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-EXPLORE-01 | 1. Open Explore (guest or signed in). 2. Check the first screen and the Welcome figures from onboarding. | Placeholders at once, then universities, levels and the first 6 fields with "See all N" and no programme count; real data; Welcome's university and programme figures are close to what "See all" shows. Universities appear within about 3 seconds; note the network. | A+I | prod | 005 §3.1, SC-001; 010 R24, T030 | (emulator: yes) |
| Q-EXPLORE-02 | 1. Pick a level, then a field. 2. Expand a university, open a programme, come back. 3. Pick a level that has no programmes. 4. "See all" fields. | Cards show 2 programmes with "+ n more"; the expansion and scroll are kept on return; an empty level shows the empty state with "Show all…"; "See all" opens the field list with a level selector and counts in Western digits (also AR). Tap counts: a university in 5 taps or fewer, a programme in 4 or fewer. | A+I | prod | 005 §3.2, SC-003, SC-004 | (emulator: yes) |
| Q-EXPLORE-03 | 1. Tap Explore's search. 2. Type the start of a university's name, then a name that does not exist. 3. In the English app type "جامعة". 4. Open a result, come back. | Keyboard opens; matches first, then "Other universities"; no match shows the empty state with "Clear search"; Arabic text matches Arabic names; text, results and scroll are kept on return. | A+I | prod | 005 §3.3, SC-002 | (emulator: yes) |
| Q-EXPLORE-04 | 1. Open a university. 2. Change the level in its selector. 3. "See every programme" and scroll to the end. | Header shows at once and programmes load in place; a level with none shows the "none at this level" line; the programme list loads more pages with no button; an empty level shows the empty state. | A+I | prod | 005 §3.4 | (emulator: yes) |
| Q-EXPLORE-05 | 1. Open a programme with a fee, one with a scholarship line and one without an image. 2. Scroll to the bottom. | Fee card shows the fee as the server sends it (typos and formats as sent are fine); the programme image or its placeholder; the Apply bar stays fixed and never covers the last item. | A+I | prod | 005 §3.5 | (emulator: yes) |
| Q-EXPLORE-06 | 1. On Explore tap the language pill to switch EN and AR with a level chosen. | The app flips at once and the chosen level is kept. | A+I | none | 005 §3.9 | (emulator: yes) |

### SAVED: saved programmes and compare

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-SAVED-01 | 1. Signed in as the journey account, tap the heart on a programme. 2. Open Saved. 3. Remove it, then tap Undo in the snackbar (be quick). | "Saved to your programmes"; it appears on Saved; remove shows "Removed from Saved" and Undo restores it. | A+I | prod-W | 006 QS 6, T084 | (emulator: no) |
| Q-SAVED-02 | 1. Save two programmes. 2. Sign in on a second phone or clear the app data and sign in again. | The same list appears (it is stored on the account). | A+I | dev | 006 QS 6 | (emulator: yes) |
| Q-SAVED-03 | 1. As a guest tap the heart. 2. Sign in from the sheet. | A "sign in to save" sheet; after signing in you return to the same programme with it saved. | A+I | dev | 006 QS 6 | (emulator: yes) |
| Q-SAVED-04 | 1. As a guest add 3 programmes to compare from their pages, then a 4th. 2. View. 3. Remove two. 4. Kill and reopen. | Messages "Added to compare, n of 3" then "You can compare 3 at a time. Remove one first."; the comparison shows only the differences, scrolls sideways on a small phone; one left shows the "add another" state; after reopening the comparison is empty (session only). | A+I | prod | 006 QS 7 | (emulator: yes) |

### APPLY: multi-select apply

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-APPLY-01 | 1. Journey account with both documents uploaded (DOCS-03, DOCS-05). 2. Open a programme that several universities offer, Apply. 3. Pick 2 universities, Review, Continue. 4. Check the pre-filled form and the Country field. 5. Review, Send. 6. "Go to Applications". | "Your pick" on the first; the bar shows "2 of 5"; the form is pre-filled (describe it); Country shows a name; "Sent to 2 universities"; the bar is gone; the new card is first on Applications. **Sent once only.** | A+I | prod-W | 006 QS 1, T084; 007 QS 1 | (emulator: no) |
| Q-APPLY-02 | 1. Pick 5 universities. 2. Open a different programme and Apply. 3. Switch. | The fifth shows "That's 5, the most for one application. Remove one to pick another."; others are greyed; switching lists what is kept and removed and shows a notice with the count. | A+I | dev | 006 QS 2 | (emulator: yes) |
| Q-APPLY-03 | 1. As a guest build a selection and Continue. 2. Sign in (and once, Create account). | The same selection arrives in the form after signing in or creating an account. | A+I | dev | 006 QS 3 | (emulator: yes) |
| Q-APPLY-04 | 1. On Review turn on airplane mode and Send. 2. Back online, tap Try again. | Offline banner "…your application is kept", the form and selection are intact; after reconnecting it sends and shows the sent screen. | A+I | dev | 006 QS 4; FR-045a | (emulator: yes) |
| Q-APPLY-05 | 1. Send for a programme and universities you already applied to. 2. Open Review again. | Review marks each already-sent university "Already applied" with a notice and lets you send anyway; the second send is accepted. | A+I | dev | 006 QS 5 | (emulator: yes) |
| Q-APPLY-06 | 1. On the form, change the phone's country with Country untouched, then pick a country and change the phone's country again. 2. Open the Country field (EN and AR). 3. Type a +381 (Serbia) phone, made-up digits. 4. Airplane mode, open the field. 5. Send. | The field follows the phone until you pick one, then stays; the sheet lists country names in the shown language with search and no dialling codes; +381 starts with the field empty and Review says "Choose your country" until one is picked; offline shows the offline state with Try again while Review and Send still work; the send is accepted. | A+I | dev | 006 T113, QS 9; A-032, A-041 | (emulator: yes) |
| Q-APPLY-07 | 1. With a dev account that has no documents, build a selection and reach Review. 2. "Go to My documents", upload both, go back. | Review shows a notice naming both documents and Send is disabled; after uploading, the notice is gone and Send works. Offline Review shows no notice. | A+I | dev | 007 QS 6 | (emulator: yes) |
| Q-APPLY-08 | 1. In Arabic go through the apply steps at the phone's normal size. 2. In English on the smallest phone (see DEVICE-01) open the apply form. | The step indicator reads in the right order for Arabic (it was once drawn "2 / 1"); on the small phone the English form has no overflow and the buttons are reachable with the keyboard open. | A+I | dev | A-041; 006 T113 | (emulator: yes) |
| Q-APPLY-09 | 1. Signed in with a selection and a saved programme, sign out. | No selection bar on Explore; Saved shows the guest prompt; the comparison list is still there. | A+I | prod | 006 QS 8 | (emulator: yes) |

### APPS: my applications

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-APPS-01 | 1. Demo account, Applications tab. 2. Pull to refresh. 3. Open the card, then a university inside it. | Newest first with "field, level" filled in; refresh works; the details show what was sent (describe); the university opens its page. | A+I | prod | 007 QS 1; A-032 | (emulator: yes) |
| Q-APPS-02 | 1. Signed in with the journey account before it has sent anything, open Applications. 2. Tap the button. | The empty state with a button to Explore. | A+I | prod | 007 QS 1 | (emulator: yes) |

### DOCS: my documents

Specimen files only. A photo can be a camera shot of a printed specimen page. File names shown in the
app are the specimen names; do not copy any other name.

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-DOCS-01 | 1. Demo account, Profile, My documents. 2. Compare with the journey account at the start. | Profile's row reads "Passport, 1 attachment"; the list shows "Passport 1 of 1" and "Attachments 1 file" with one row each. The journey account first shows the empty state and "Nothing uploaded yet". Counters use Western digits in Arabic. | A+I | prod | 007 QS 3 | (emulator: yes) |
| Q-DOCS-02 | 1. Start an upload with the **camera**. 2. Refuse the permission. 3. Try again, and use "Open Settings", "Choose a file instead" and "Not now". | A clear sheet explains why the camera is needed (Arabic reason in Arabic) and offers the three choices; "Open Settings" opens the app's page in the phone's settings; "Choose a file instead" opens the file picker. Nothing is sent. | A+I | none | 007 QS 5; 010 FR-047; A-033 | (emulator: yes) |
| Q-DOCS-03 | 1. Allow the camera. 2. Take a photo of a printed specimen page as the **Passport**. | The permission question appears only now (not at launch); the photo uploads with progress, the file is under 5 MB and readable, named `passport-<date>.jpg`, and the list shows "Passport 1 of 1". | A+I | prod-W | 007 QS 4; 010 FR-047 | (emulator: no) |
| Q-DOCS-04 | 1. Add an **Attachment** from the photo library. 2. iPhone: first refuse photos, then choose "Select Photos…" (limited access) and pick one, then allow all. | Android: no permission prompt (system picker). iPhone: the question comes only at this moment with an Arabic and English reason; refused shows the Settings link; limited access still lets you pick from the allowed photos; the file is named `attachment-<date>.jpg`. | A+I | dev | 007 QS 4, QS 5; 010 FR-047; A-033 | (emulator: yes) |
| Q-DOCS-05 | 1. Add an **Attachment** from Files: the 2-page specimen PDF. | Uploads with progress and keeps its own name; the list says "Attachments 1 file" and Profile "Passport, 1 attachment". | A+I | prod-W | 007 QS 4 | (emulator: no) |
| Q-DOCS-06 | 1. Pick the `.txt`. 2. Pick the 15.5 MB PDF. | The `.txt`: "unsupported file" with the types that work; the big PDF: "too big" with its name and size. Nothing is sent. | A+I | dev | 007 QS 4; CLAUDE.md §5 | (emulator: yes) |
| Q-DOCS-07 | 1. Upload the 12 MP photo as an Attachment. 2. iPhone: upload the HEIC photo. | The photo is reduced to under 5 MB and is still readable when previewed; the HEIC becomes a JPG with a sensible name. | A+I | dev | 007 QS 4; CLAUDE.md §5 | (emulator: yes) |
| Q-DOCS-08 | 1. With a passport present, add a second Passport. 2. Confirm Replace. | A replace sheet; after the upload the old passport is gone and it still reads "1 of 1"; while uploading, Passport shows "Uploading…" and is disabled while Attachment stays available. | A+I | dev | 007 QS 4 | (emulator: yes) |
| Q-DOCS-09 | 1. Add attachments until there are 10 (use the 11 small files). 2. Open the add menu. 3. Delete one. | At 10 the Attachment option is disabled with "You can keep up to 10 attachments. Delete one to add another."; Passport stays available; after the delete the option is back. Three at once show three rows each with its own progress and cancel. | A+I | dev | 007 QS 4 | (emulator: yes) |
| Q-DOCS-10 | 1. Start a large upload, switch tabs and come back. 2. Background the app for 10 seconds. 3. Cancel one upload. 4. Start another and close the app completely. | The upload keeps going across tab changes and 10 seconds in the background; Cancel stops it; after closing the app the upload is gone and must be started again (a known limitation, A-140). | A+I | dev | 007 QS 4; A-140 | (emulator: yes) |
| Q-DOCS-11 | 1. Journey account: add a **second Attachment** (specimen PNG) and delete it: tap the trash, read the confirmation, confirm. | The confirmation names the file; after confirming it leaves the list, the counter drops and it does not come back after pull to refresh. | A+I | prod-W | 007 QS 8 | (emulator: no) |
| Q-DOCS-12 | 1. Cancel the delete confirmation. 2. Delete with airplane mode on. 3. Delete a file already deleted from a second session. 4. Delete the passport. | Cancel sends nothing; offline blocks with a note; already gone just leaves the list with **no error**; deleting the passport removes its group, Profile reads "Passport missing" and Review shows the notice. | A+I | dev | 007 QS 8 | (emulator: yes) |
| Q-DOCS-13 | 1. Demo account: open the passport, pinch to zoom. 2. Open the PDF attachment. 3. Offline, open a file. | Image zooms and the footer offers Replace; the PDF shows a page pill ("1 / 2") and **no Replace**; offline shows the offline state. If a file was removed elsewhere, the preview closes to the list and the row is gone. | A+I | prod | 007 QS 7 | (emulator: yes) |
| Q-DOCS-14 | 1. With the preview open try to screenshot. 2. Open the phone's recent apps or app switcher. 3. iPhone: start a screen recording and look at the preview. 4. Close the preview and take a screenshot of the list. | Android: the screenshot is blocked or black and the recents thumbnail is blank; closing the preview lifts the protection. iPhone: the recording shows the document hidden and the app switcher shows a cover instead of the document. | A+I | prod | 007 QS 7, T096; A-033 | (emulator: yes) |
| Q-DOCS-15 | 1. On the dev build start an upload, then use Dev tools "Simulate session expiry". 2. Sign in again. | Sign in with the session-expired message; after signing in there is no upload row and the earlier file is kept. | A+I | dev | 007 QS 10 | (emulator: yes) |

### NOTIF: notifications

Pushes: on the **dev build** Claude (or Maro) sends a test push to the phone's address (Dev tools,
"Copy push address", handed over privately, never put in the results). On the **store build** Maro
says how a push is triggered (the backend, or Firebase's console on the prod project) and when. The
tester says "ready" and waits. The Android tester's phone should be Android 13 or newer for the
permission lines.

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-NOTIF-01 | 1. Fresh install, open the app, go through onboarding, continue as guest. 2. Tap the bell. | No notification question appears at any point; the guest bell opens the sign-in prompt with no badge. | A+I | prod | 008 QS 1 | (emulator: yes) |
| Q-NOTIF-02 | 1. Fresh install, sign in with the demo account. 2. On Explore read the "turn on notifications" sheet, tap "Not now". 3. Open the bell. 4. Sign out and in again. | The sheet comes after sign-in, "Not now" asks no system question; the list shows a gentle "turn on" row; the sheet does not come back after the next sign-in. | A+I | prod | 008 QS 2 | (emulator: yes) |
| Q-NOTIF-03 | 1. Tap "Turn on notifications" and allow. 2. Repeat on a fresh install: refuse, ask again, refuse. 3. Tap "Turn on" the next time. | Allowing removes the "turn on" row. After refusing, Android asks twice then opens the app's notification settings; the iPhone asks once, then opens the app's settings. | A+I | prod | 008 QS 3; A-034 | (emulator: yes) |
| Q-NOTIF-04 | **Only if the phone runs Android 12 or older.** 1. With notifications on in system settings sign in. 2. Turn them off and sign in again. | On: no sheet and no row. Off: the sheet shows and "Turn on" opens the system settings. Otherwise record `n/a: Android 13 or newer`. | A | prod | 008 QS 4; A-040 | — |
| Q-NOTIF-05 | 1. As a guest build an application selection and Continue. 2. Sign in from the form. 3. Finish or leave the form and go to Explore. | No notification sheet over the form or the sent screen; it appears on the next Explore. | A+I | prod | 008 QS 5; A-039 | (emulator: yes) |
| Q-NOTIF-06 | 1. Bell. 2. Pull to refresh. 3. Look at the groups, the times and a long text. | A loading list, then unread under "New" and read under "Earlier", newest first, with times like "Now", "3m", "10 Dec"; Arabic and English texts both wrap; the welcome notification (if the account has one) names you (describe, do not copy). | A+I | prod | 008 QS 6 | (emulator: yes) |
| Q-NOTIF-07 | 1. Tap an unread notification once (prod, once). 2. Leave and reopen the list. 3. Kill the app and reopen. | It looks read and the badge drops by one at once; after reopening it is still read. If the server forgets it, write exactly what you saw. If there is no unread notification, record `n/a` and say so. | A+I | prod-W | 008 QS 7; A-005 | (emulator: no) |
| Q-NOTIF-08 | 1. Open the list, airplane mode, pull to refresh. 2. With a loaded list go offline and tap an unread row. 3. Come back online and tap Try again. | List error state with Try again; the unread row rolls back and shows "You're offline…" with Retry; Try again loads. | A+I | dev | 008 QS 8 | (emulator: yes) |
| Q-NOTIF-09 | 1. Look at the bell badge on Explore against the unread count. 2. Mark one read. | The badge equals the unread count and drops by one; "9+" appears from ten unread (record `n/a` if you never reach ten). | A+I | dev | 008 QS 9 | (emulator: yes) |
| Q-NOTIF-10 | 1. App open on Explore: Claude sends a push. 2. App open on the notifications list: another push. | Explore: a banner "New notification: {title}" for about 4 seconds and the badge goes up; list: no banner, the list reloads and the row appears. | A+I | dev (store build: prod push if Maro can send one) | 008 QS 10; A-034 | (emulator: yes) |
| Q-NOTIF-11 | 1. Put the app in the background (not closed). 2. Push arrives. 3. Tap it. | It shows in the notification tray with title and text; tapping opens the list with that row outlined and marked read. | A+I | dev (store build: prod push if possible) | 008 QS 10, QS 11; A-034 | (emulator: yes) |
| Q-NOTIF-12 | 1. Swipe the app away (closed, not force-stopped). 2. Push arrives. 3. Tap it, then press Back. | Shows in the tray; tapping starts the app on the list; Back goes to Explore. | A+I | dev (store build: prod push if possible) | 008 QS 10; A-034 | (emulator: yes) |
| Q-NOTIF-13 | 1. Settings, Apps, ApplyUni, **Force stop**. 2. Send a push. 3. Open the app once. 4. Send another push after closing it normally. | After the force stop **no push arrives** (an Android rule); after opening the app once, later pushes arrive. Record what you saw. | A | dev | 010 A-157; 008 QS 10 | (emulator: yes) |
| Q-NOTIF-14 | 1. Three pushes in the tray: open the list from the bell. 2. A push with an unknown id: tap it. 3. An application-status push (Claude sends the shape): tap it, once for an application of the signed-in account, once for another account's. | Opening the list empties the tray, rows stay unread. Unknown id: the list, nothing outlined, nothing marked read. Status push: the application's details for your own; "We can't find this application" with "Go to Applications" for another account's. Record exactly what happened (this reply is provisional, A-007, A-008). | A+I | dev | 008 QS 11, QS 12; 009 Phase 14; A-007, A-008 | (emulator: yes) |
| Q-NOTIF-15 | 1. Sign out. 2. Look at the tray. 3. Send a push to the **old** address with the app closed, then open. | Sign-out clears the tray; the old address shows nothing. | A+I | dev | 008 QS 13 | (emulator: yes) |
| Q-NOTIF-16 | 1. Student A is signed in, their session expires (Dev tools), student B signs in. 2. Push to A's old address, then to B's. | A's old address shows nothing; B's push arrives. | A+I | dev | 008 QS 15 | (emulator: yes) |
| Q-NOTIF-17 | 1. Turn on airplane mode, sign out. 2. Back online, open the app. 3. Push to the old address. | Sign-out works offline; after reconnecting nothing shows for the old address (an accepted gap, A-142: if something shows, record it). | A+I | dev | 008 QS 14; A-142 | (emulator: yes) |
| Q-NOTIF-18 | 1. Sign in while the push service is unreachable (block `fcm.googleapis.com` on the network or use an image where it is blocked). | Sign-in completes with at most about 3 seconds extra and no error. If the network cannot be blocked, record `n/a` (the limit is unit-tested). | A+I | dev | 008 QS 17; A-039 | (emulator: yes) |

### PROFILE: profile and settings

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-PROFILE-01 | 1. Signed in, open Profile. 2. Open Account, Notifications and Connected accounts rows. | Describe: the profile card shows name and email on at most two lines, nothing cut; the rows open the right screens; no profile editing (known limitation, A-138). | A+I | prod | 009 QS15; A-138 | (emulator: yes) |
| Q-PROFILE-02 | 1. Notifications row: note On or Off. 2. Tap it, change the permission in the phone's settings, come back. | The row shows the real state and its hint; the button opens the system settings for the app; it updates when you return. | A+I | none | 009 QS10 | (emulator: yes) |
| Q-PROFILE-03 | 1. Connected accounts for a **password** account. | Email and password Connected with the email (described), Google with "Connect", an Apple row on the iPhone only, and the explanatory note. | A+I | prod | 009 QS8, ST.4 | (emulator: yes) |
| Q-PROFILE-04 | 1. Reach us: tap WhatsApp, Call, Email. Do **not** send a message or place a call. | WhatsApp: a sheet of numbers grouped by country, opens WhatsApp (or "Couldn't open WhatsApp. Is it installed?"); Call: a sheet with "Main office" first, opens the dialer; Email opens the mail app. Back returns to the app each time. | A+I | none | 009 QS11 | (emulator: yes) |
| Q-PROFILE-05 | 1. Privacy policy. 2. Terms of use. 3. Check the link under each reads "Opens in a browser". | Each opens the right Abeer page in the browser (English or Arabic matches the app language where the site has it); Back returns to the app. | A+I | none | 009 QS11; 010 SC-008 | (emulator: yes) |
| Q-PROFILE-06 | 1. About: read Version. 2. Android: tap **Rate ApplyUni**. | Version shows the number and the build you wrote down. Rate opens Google Play's page for ApplyUni (the internal-track page for testers). | A | none | 009 FR-049; 010 A-061 | (emulator: no) |
| Q-PROFILE-07 | 1. About on the iPhone: look for Rate ApplyUni. | If an App Store id is configured the row opens the App Store review page; if not, there is **no Rate row** (not a broken one). Record which. | I | none | 010 A-061, A-106 | — |

### CONTACT: contact us

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-CONTACT-01 | 1. Journey account: Profile, Contact us. 2. Check the pre-filled name and phone. 3. Send one short message "Test message from the release check, please ignore." | Name and phone are filled in (described); Send is disabled until all fields are filled; "Message sent" with the first name; Done returns to Profile. **Once only.** | A+I | prod-W | 009 QS12 | (emulator: no) |
| Q-CONTACT-02 | 1. As a guest open Contact us, fill the form and Send. 2. Sign in from the card. | The message is **not** stored: "For now, a message can only be sent from an account. Your text is kept here." with Sign in and Create account; after signing in the name, phone and text are still there. | A+I | dev | 009 QS12; A-148 | (emulator: yes) |
| Q-CONTACT-03 | 1. Signed in, airplane mode, open Contact us. | Offline banner, name and phone prefilled, Send disabled; the direct contacts are still tappable. | A+I | none | 009 Phase 10 | (emulator: yes) |

### DELETE: account deletion

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-DELETE-01 | 1. Journey account (password), Profile, Delete account. 2. Read what goes, Continue, confirm. 3. Enter the password. 4. Try to sign in again with it. | The screens list what is deleted; after the password you land on Welcome with the toast "Your account has been deleted."; signing in again fails. No sign-out request is sent. **Once on prod; last prod line for this account.** | A | prod-W | 009 QS13; 010 FR-045a | (emulator: no) |
| Q-DELETE-02 | 1. Dev throwaway: Delete account, "Keep my account". 2. Delete with a wrong password. 3. Delete with airplane mode on. 4. Delete properly. | Keep goes back with nothing changed; wrong password shows "That password isn't right. Try again." and nothing is deleted; offline blocks with the offline message and nothing is sent; the real deletion works. | A+I | dev | 009 QS13, QS7 | (emulator: yes) |
| Q-DELETE-03 | 1. Google-only dev account: Delete account, "Continue with Google". 2. First pick a **different** Google account. 3. Then the right one. 4. Sign in with Google again. | The wrong Google account: "That isn't the Google account you use here. Nothing was deleted."; the right one deletes it with the toast; signing in with Google again opens Complete account (a new sign-up). | A+I | dev | 009 QS14, close-out | (emulator: yes) |
| Q-DELETE-04 | 1. The iPhone's Apple journey account (SOC-08): Delete account, "Continue with Apple", confirm. 2. Open the phone's Settings, Apple ID, Sign in with Apple, and look for ApplyUni. 3. Try Apple sign-in on the app again. | The account is deleted with the toast; ApplyUni is **no longer listed** in the Apple ID's apps; signing in with Apple again starts a new sign-up. | I | prod-W | 009 QS16, T090; A-035 | — |

### NET: network conditions

Android: use the phone's quick settings for airplane mode; slow network on a real phone by a weak
signal or a throttled hotspot (the emulator sweep throttles it directly). iPhone: Settings, Developer,
Network Link Conditioner ("Very Bad Network"), if Developer mode is on; otherwise a throttled hotspot.

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-NET-01 | 1. On Explore turn on airplane mode, wait, turn it off. Time both changes. | The offline banner appears within 2 seconds and disappears within 2 seconds of the network returning. | A+I | prod | 001 §6, US4 | (emulator: yes) |
| Q-NET-02 | 1. Turn on airplane mode on Explore (loaded and from a cold start), a field result, a university, a programme list, a programme, Saved (try the heart) and Applications. | Each shows its offline state with Try again; loaded content stays under the banner; the heart changes nothing and says offline; no mention of "saved" in the offline wording; no spinner that never ends. | A+I | prod | 005 §3.10; 006 QS 6; FR-047 | (emulator: yes) |
| Q-NET-03 | 1. On each offline screen turn the network back on and tap Try again. 2. Repeat with a screen that has loaded content. | Try again loads; the banner clears; nothing needed a restart. | A+I | prod | FR-047; 005 §3.10 | (emulator: yes) |
| Q-NET-04 | 1. On slow network open Explore, a field result, a university and a programme. 2. Tap one button repeatedly on a form. | Loading placeholders show at once, no frozen screen; a request that takes too long ends with the localized "taking too long" message and Try again; ten taps on a button send one request. | A+I | prod | FR-047; 003 §2 (10 taps, 1 request) | (emulator: yes) |
| Q-NET-05 | 1. On slow network sign in with a dev throwaway, and create an account. | A waiting state with the "can take up to a minute" style message; it waits up to about a minute before saying it is taking too long (accepted limitation A-147); no double account. | A+I | dev | A-147; 009 phase 12 | (emulator: yes) |
| Q-NET-06 | 1. On slow network upload a specimen. 2. Turn airplane mode on mid-upload. 3. Turn it off and tap Retry. | Progress shows; the failed row shows the network reason with Retry and a dismiss; after Retry **one** file results. | A+I | dev | 007 QS 4 | (emulator: yes) |
| Q-NET-07 | 1. Airplane mode: tap Sign out; try Sign in; try Create account; try Send on the apply Review. | Sign-out leaves you on Sign in within about 1 second; the others show the offline message, keep your values and send nothing. | A+I | dev | 003 §3.5, §3.9, SC-004 | (emulator: yes) |
| Q-NET-08 | 1. Start an upload and cut the connection right after it ends; reconnect and tap Retry. | The list reloads and **one row** results (nothing sent twice). If you cannot time it, record `n/a` and say so. | A+I | dev | 007 QS 4; FR-045a (lost replies) | (emulator: yes) |

### A11Y: text size and screen readers

Set the phone's text size to the **largest normal setting (about 1.3)** for A11Y-01 to 05 and to the
**largest accessibility setting** for A11Y-06. Android: Settings, Display, Font size, drag to the end.
iPhone: Settings, Accessibility, Display and Text Size, Larger Text.

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-A11Y-01 | 1. Text 1.3: Welcome, How it works, Create account, Sign in, Forgot password and the code screen, with the keyboard open. 2. Also AR. | Nothing overlaps or is cut off; fields and the main button are reachable with the keyboard open; Welcome may scroll. | A+I | none | 003 SC-007; 004 §3.7; 001 SC-009 | (emulator: yes) |
| Q-A11Y-02 | 1. Text 1.3: Explore, a field result, a university, a programme list, a programme, search. 2. Also AR. | Long names wrap; fees, durations and programme names stay left to right in Arabic; the Apply bar never covers the last item. | A+I | prod | 005 §3.11, SC-006 | (emulator: yes) |
| Q-A11Y-03 | 1. Text 1.3: the apply steps, Saved and Compare. 2. Also AR. | No overflow; Compare scrolls sideways with no word split mid-word. | A+I | dev | 006 QS 7, T084 | (emulator: yes) |
| Q-A11Y-04 | 1. Text 1.3: Applications, My documents and its menus, the upload and delete sheets. 2. Also AR. | No overflow; the add menu, its disabled option with note and the confirmation fit; the tab bar may shorten "Applications" (known). | A+I | dev | 007 §AR, 1.3 | (emulator: yes) |
| Q-A11Y-05 | 1. Text 1.3: Notifications and the banner, Profile, Settings, Connected accounts, Contact us, Delete account. 2. Also AR. | No overflow with a long name or email (describe); the push banner is fully readable. | A+I | dev | 008 QS 18; 009 QS15 | (emulator: yes) |
| Q-A11Y-06 | 1. Largest accessibility text: Welcome, Sign in, Explore, Profile, the apply form. | Everything is still reachable by scrolling and no button is hidden; slight ugliness is fine, lost content or controls is a fail. | A+I | none | FR-047 | (emulator: yes) |
| Q-A11Y-07 | 1. TalkBack on, English then Arabic: Welcome, Sign in, Explore, a programme, the heart, the compare button, My documents with a trash icon, the bell, the banner. 2. A loading screen. | Icon-only controls read their own labels (Back, bell, heart, close, trash, password eye); loading placeholders say "Loading"; the push banner reads "New notification: {title}"; the Legal rows read "Opens in a browser"; the selected tab is announced; the order of reading makes sense in RTL. | A | prod | 002 T103, §4.4; A-037; 008 QS 10 | (emulator: yes) |
| Q-A11Y-08 | 1. VoiceOver on, English then Arabic: the same screens as A11Y-07, plus Forgot password. | Same expectations on the iPhone; the code boxes read as a code field; the countdown and errors are announced. | I | prod | 002 T103; 004 T051; A-028, A-030 | — |

### DEVICE: phone and iPad sizes

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-DEVICE-01 | 1. On the **smallest** phone you can use (about 360 x 640 on Android; an SE-size iPhone, otherwise record `n/a: no small iPhone`) walk through Welcome, Sign in, Explore, a programme, the apply form, Compare, My documents, Notifications and Profile, in English and Arabic. | Every screen fits; nothing cut; buttons reachable with the keyboard open; Compare scrolls sideways. | A+I | prod | FR-047; 002 §3.7; 001 §9 | (emulator: yes) |
| Q-DEVICE-02 | 1. On a **large** phone (about 430 wide or larger) walk through the same screens. | Layout uses the width sensibly, nothing stretched or off-centre, the tab bar and bars sit at the edge. | A+I | prod | FR-047; 002 §3.7 | (emulator: yes) |
| Q-DEVICE-03 | 1. On an **iPad** (any size; otherwise the iPad simulator, and say so) install the TestFlight build. 2. Walk through Welcome, Sign in, Explore, a programme, the apply form, Compare, My documents, Notifications and Profile, in English and Arabic. 3. Turn the iPad sideways, and if the window shows a resize handle in its bottom-right corner (iPadOS 26), drag it smaller and larger. 4. Open a dialog (sign out) and a sheet (a picker). | The app opens full screen in portrait. Whatever the window's size or direction, its content sits in a centred column about the width of a large phone, with the background colour on both sides; nothing stretched, cut or overlapping; dialogs, sheets and the keyboard stay in the column; Arabic is right to left and still centred. | iPad | prod | R28; CLAUDE.md §8 | (simulator: yes) |

### L10N: English and Arabic, right to left

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-L10N-01 | 1. Phone in English, then French, fresh install: open. 2. Phone in Arabic, fresh install: open. | English and left to right for English and French; Arabic with the whole layout right to left only when the phone is Arabic. | A+I | none | 001 §3, SC-003 | (emulator: yes) |
| Q-L10N-02 | 1. Switch the language on Welcome's pill, then in Profile (Settings, Language). 2. Kill and reopen. | The whole app flips at once (tab order mirrors, Back chevrons point the other way); the choice is kept after reopening; picking the same language just closes the sheet. | A+I | none | 009 QS9; 002 §3.6 | (emulator: yes) |
| Q-L10N-03 | 1. In Arabic on the real phone: primary buttons, the action bar and tab labels; a name, an email, a phone number and a fee inside Arabic text. | The labels are in true **bold** (not regular); isolated names and numbers show no boxes or odd gaps; left-to-right values (emails, codes, phones, fees, durations) stay left to right. | A+I | none | 002 T103, FR-043; A-028, A-037 | (emulator: yes) |
| Q-L10N-04 | 1. Arabic: onboarding, Sign in, Create account, Forgot password, Google/Apple buttons. | Mirrored layout, Arabic text only (no leftover English), numerals Western in counts. | A+I | none | 003 §3 (AR); 004 §3.7 | (emulator: yes) |
| Q-L10N-05 | 1. Arabic: Explore, fields, a university, a programme, search (Arabic and English names). | Mirrored, text in Arabic or as the catalogue sends it; fees, durations and programme names stay left to right; counts in Western digits. | A+I | prod | 005 §3.11 | (emulator: yes) |
| Q-L10N-06 | 1. Arabic: the apply steps, Saved, Compare. | Compare columns run right to left with labels at the start; the apply step indicator is in the right order; the fee line wraps sensibly. | A+I | dev | 006 QS 7, T084; A-041 | (emulator: yes) |
| Q-L10N-07 | 1. Arabic: Applications, My documents, the camera and photo permission texts, the delete confirmation. | Mirrored; the permission reasons are in Arabic; file names stay left to right. | A+I | dev | 007 §AR; A-033 | (emulator: yes) |
| Q-L10N-08 | 1. Arabic: the notifications list, the push banner, a push in Arabic, the permission sheet. | Mirrored; Arabic push text readable, not cut; times in Western digits. | A+I | dev | 008 QS 6, QS 18 | (emulator: yes) |
| Q-L10N-09 | 1. Arabic: Profile, Settings, Connected accounts, Contact us, Delete account, the Google and Apple sheets. | Mirrored; every string in Arabic; no overflow with a long name or email (describe). | A+I | dev | 009 QS15 | (emulator: yes) |
| Q-L10N-10 | 1. iPhone Settings, ApplyUni, look for the app's language. 2. Check the camera and photo permission texts when they appear. | Arabic and English are both listed for the app; the permission reasons appear in the phone's language. | I | none | 007 QS 5; A-033 | — |

### PERF: speed

| ID | Steps | Expected | Plat | Server | Source | Emu |
|---|---|---|---|---|---|---|
| Q-PERF-01 | 1. Cold start with a saved session to Explore. 2. Open Explore, then the "Engineering" field with no level. 3. Scroll a long programme list. | Shell within about 3 seconds; Explore placeholders within 0.5 s and content within about 3 s on a good network; Engineering about 3 to 3.5 seconds; scrolling stays smooth with no long freeze. Note the phone and the network. | A+I | prod | 001 SC-008; 003 SC-002; 005 SC-001 | (emulator: yes) |

## 4. Line counts

| Area | Lines | Android (A or A+I) | iPhone (I or A+I) |
|---|---|---|---|
| INSTALL | 9 | 8 | 8 |
| GUEST | 4 | 4 | 4 |
| AUTH | 7 | 7 | 7 |
| REC | 8 | 7 | 8 |
| SOC | 10 | 9 | 10 |
| EXPLORE | 6 | 6 | 6 |
| SAVED | 4 | 4 | 4 |
| APPLY | 9 | 9 | 9 |
| APPS | 2 | 2 | 2 |
| DOCS | 15 | 15 | 15 |
| NOTIF | 18 | 18 | 16 |
| PROFILE | 7 | 6 | 6 |
| CONTACT | 3 | 3 | 3 |
| DELETE | 4 | 3 | 3 |
| NET | 8 | 8 | 8 |
| A11Y | 8 | 7 | 7 |
| DEVICE | 3 | 2 | 3 |
| L10N | 10 | 9 | 10 |
| PERF | 1 | 1 | 1 |
| **Total** | **136** | **127** | **129** |

Specific to one platform: INSTALL-03 (A), INSTALL-04 (I), REC-08 (I), SOC-08 (I), NOTIF-04 and
NOTIF-13 (A), PROFILE-06 (A), PROFILE-07 (I), DELETE-01 (A, password) and DELETE-04 (I, Apple),
A11Y-07 (A) and A11Y-08 (I), L10N-10 (I), DEVICE-03 (iPad; counted with iPhone).
