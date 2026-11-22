# Feature Specification: Multi-Select Apply, Favourite Programmes & Compare

**Feature Branch**: `006-apply-saved-compare`

**Created**: 2026-11-10

**Status**: Draft

**Input**: User description: "Multi-select apply, favourite programmes, and compare programmes for
the Apply Uni student app. Use the designs in docs/design/apply/, docs/design/favourites/ and
docs/design/compare/, plus the university discovery screens, guest mode and selection hook from
spec 005." (Full description: why, seven user stories, field rules, edge cases, the real-API-data
rule, acceptance criteria and out-of-scope list, captured in the requirements below as changed by
the clarifications.)

## Clarifications

### Session 2026-11-10 (Maro, during specify)

- Q: The brief folds Apply (roadmap 007) into this spec and renumbers the later specs. Which
  roadmap? → A: **CLAUDE.md v1.15**: 006 Multi-select apply, favourite programmes & compare ·
  007 My applications & status, and my documents · 008 Notifications · 009 Profile, settings,
  contact us & account deletion · 010 Release readiness. The account-deletion blocker moves to
  009/010.
- Q: Programme records belong to one university each. When does another university "offer the
  chosen programme"? → A: **Same level and same name**, the name compared with case and spacing
  ignored. A university whose programme has a different name (AP.3's "Diploma in Accountancy"
  for "Diploma in Accounting") does **not** offer it, and isn't listed. Measured on the
  2026-11-07 catalogue crawl (2,565 programmes): 1,732 name + level groups; 50.7% of programmes
  are offered by 2 or more universities, 9.7% by 5 or more; the largest groups are "Bachelor of
  Mechanical Engineering with Honours" (15 universities), "Foundation in Arts" and "Diploma in
  Accounting" (13 each). *Amended 2026-11-21: the same department is part of the rule (Session
  2026-11-21).*
- Q: The duplicate-application warning needs the student's past applications, which the roadmap
  gave to My applications. → A: **This spec reads the student's past applications** (read only)
  to warn about applying twice. CLAUDE.md v1.15 lists it for 006.

### Session 2026-11-10 (Maro, clarify)

- Q: Should 006 build an on/off switch that hides hearts and the Saved list when the server's
  favourites endpoint is off (favourites README)? → A: **No switch.** Hearts and Saved always
  show. If prod doesn't answer the favourites endpoint by release, that is a release blocker in
  CLAUDE.md §15, like 005's catalogue. The README's "hidden with it off" note doesn't apply.
- Q: How does removing a programme from the Saved list (F.1) behave, given the row disappears? →
  A: **The row goes at once and a "Removed from Saved" message shows with Undo** (F.7 / F.8's
  style); Undo saves it again. No confirmation.
- Q: When one university lists the same programme (same name, same level) more than once (77
  cases in the 2026-11-07 crawl), which record stands for that university in the selection? →
  A: **The first record in catalogue order that has a fee**, or the first one if none has. One
  row per university; the other copies are ignored, including for the university the student
  started from. The comparison and Saved keep the exact record the student added.

### Session 2026-11-10 (Maro, plan)

- Q: The dev server keeps **one application per student**: a second send replaces the first (same
  record, its universities overwritten, fields left out kept). How does 006 build applying? → A:
  **The backend changes to one record per send**, and the student's applications come back as a
  list. 006 builds against that list as PROVISIONAL; it can't ship to the stores until the
  backend ships it and the replies are captured again (CLAUDE.md §15 blocker). The duplicate
  warning (US5) stays. *Done on dev 2026-11-21: one application per send, and the list is real
  (Session 2026-11-21).*
- Q: Any application that carries a country code fails on the server. What does the form send?
  → A: **The country code goes inside the phone number** (the full international number, as
  registration sends it); the separate country code is left out until the backend says what it
  means. *Superseded 2026-11-22: the separate country is now sent, from its own field (Session
  2026-11-22). The phone still carries its code.*

### Session 2026-11-21 (Maro, after the backend's new application contract)

- Q: The backend now creates one application per send, lists them in `Application/mine`, and takes
  a department plus one programme record per university. Do we update 006 now, and what happens
  to the PROVISIONAL list? → A: **Yes, update 006 to the new contract now.** The list of past
  applications is real (captured on dev, 2026-11-21) and stops being PROVISIONAL (research R16).
- Q: The application names one department. Which one? And the server refuses a send whose
  universities' programmes sit in different departments ("program does not belong to department
  N"), although 458 of the 493 shared programmes sit in different departments at different
  universities. What does AP.3 list? → A: **The application's department is the subject
  programme's** (the one the student started from), and **AP.3 lists only universities whose
  record of the programme is in that department ("same department only")**. FR-002's key becomes
  same name, same level, same department. A university that files the programme elsewhere can be
  applied to in a separate application started from its own programme. **PROVISIONAL**: the
  backend team is asked to check each university against its own programme's department, or to
  drop the department; the rule is lifted if they do. *Made final for V1 on 2026-11-22 (Session
  2026-11-22).*
- Q: The country code still fails on the server (every value tried answers "Unknown country
  code"), and `Dropdowns/Countries` is empty. → A: **The country code stays unsent** (the key is
  left out; the number still carries its code) until the backend gives a valid list; a separate
  country field waits for it. *Superseded 2026-11-22: the server accepts the code now and its list
  of countries is filled; the form gets the country field (Session 2026-11-22).*
- Q: How are the changes checked? → A: **The device check's scenarios 1, 4 and 5 are rerun**
  (English and Arabic) after the change, with a new throwaway account and about 3 real sends.

### Session 2026-11-22 (Maro, after the country-code recheck)

- Q: The department rule (the form offers only universities whose record of the programme is in
  the same department) was PROVISIONAL and a release blocker. Keep it? → A: **Yes, it is the final
  V1 rule** (Maro: "Keep it as the final rule"). It is no longer PROVISIONAL and no longer blocks
  release. A later spec may lift it if the backend starts checking each university against its own
  programme's department; the question to the backend stays, as a nice-to-have.
- Q: The server now accepts a country code and its list of countries is filled (checked on the dev
  server, 2026-11-22). How does the app send it? → A: **The application form gets a required
  "Country" field**, shown after the phone, which **starts on the phone's country** and which the
  student can change. It lists the **server's countries**, shown with **the app's own names** in the
  chosen language (English or Arabic), and **always sends the chosen country's code**. The phone
  keeps its own country picker and still carries its full international number. This supersedes
  the earlier answers about leaving the country code out (Sessions 2026-11-10 and 2026-11-21).
- Q: The field has no frame. → A: **Drawn from the design tokens**, reusing the phone's country
  sheet (search and rows) with names only, no dialling codes; Maro reviews it with the other
  token-drawn parts (CLAUDE.md §8, v1.12).

### Resolved from the brief and the designs (2026-11-10)

- **Maximums**: 5 universities per application; 3 programmes in a comparison (and at least 2 to
  compare). Both come from the brief and the frames.
- **Favourites are programmes only** (favourites README: the Programmes / Universities switch is
  removed). University hearts (U.7's hero) stay hidden.
- **Favourites are stored on the student's account**, so they follow the student to another phone.
  Guests have none: tapping a heart asks them to sign in first (F.9), and the Saved tab keeps
  showing them G.4 (spec 005).
- **The comparison and the selection live on the phone, in memory**: both survive signing in,
  creating an account and a session expiring; neither survives closing the app.
- **Guests can compare and build a selection.** They are asked to sign in at the selection's
  Continue (AP.6), not before.
- **The form's phone country code** is A.13's country-code picker, starting on +20 (Egypt), as on
  Create account (spec 003); Maro, 2026-11-10 (apply README). The separate Country field is
  Session 2026-11-22's.
- **Hearts appear where the frames draw them**: P.1's bottom bar and the Saved list. Programme
  rows elsewhere (U.2, U.7, P.2) get none; there is no frame for one.
- **Share** on P.1's hero stays hidden (sharing is out of scope, as in spec 005).
- **"Open Saved"** on 005's offline states (U.9, U.13, U.16, P.9) stays hidden: saved programmes
  live on the server and aren't available offline.
- **Wording**: "Sign in" everywhere (not "Log in"); Western digits in both languages; fees,
  programme names, durations and intakes print as the catalogue sends them (spec 005).

## Design Sources

The exports below are the source of truth for every screen in this spec. Where this spec and an
export disagree on a visual value, the export wins, except where CLAUDE.md, accessibility rules or
a decision above override it.

| Screen | Exports (EN and AR, 402 × 874) |
| --- | --- |
| Notes | `docs/design/apply/README.md`, `docs/design/favourites/README.md`, `docs/design/compare/README.md`, `docs/design/programs/README.md` |
| Source files | `Apply Screens.dc.html`, `Favourites Screens.dc.html`, `Compare Screens.dc.html` |
| AP.1 Programme details with Apply | `docs/design/apply/en/AP1-programme-selection.png`, `ar/…` |
| AP.2 Change programme (sheet) | `docs/design/apply/en/AP2-change-programme.png`, `ar/…` |
| AP.3 Pick universities | `docs/design/apply/en/AP3-pick-universities.png`, `ar/…` |
| AP.4 Pick universities · limit reached | `docs/design/apply/en/AP4-pick-universities-limit.png`, `ar/…` |
| AP.5 Selection bar (on university details) | `docs/design/apply/en/AP5-selection-bar.png`, `ar/…` |
| AP.6 Your application (selection sheet) | `docs/design/apply/en/AP6-basket-sheet.png`, `ar/…` |
| AP.7 / AP.8 Apply form · validation | `docs/design/apply/en/AP7-apply-form.png`, `AP8-apply-form-validation.png`, `ar/…` |
| AP.9 Review | `docs/design/apply/en/AP9-review.png`, `ar/…` |
| AP.10 / AP.11 / AP.12 Review · sending / failed / offline | `docs/design/apply/en/AP10-review-sending.png`, `AP11-review-send-failed.png`, `AP12-review-offline.png`, `ar/…` |
| AP.13 Sent (success) | `docs/design/apply/en/AP13-success.png`, `ar/…` |
| F.1 Saved programmes | `docs/design/favourites/en/F1-saved-list.png`, `ar/…` |
| F.2 Saved · pick to compare | `docs/design/favourites/en/F2-select-to-compare.png`, `ar/…` |
| F.3 / F.4 / F.5 / F.6 Saved · empty / loading / error / offline | `docs/design/favourites/en/F3-saved-empty.png`, `F4-saved-loading.png`, `F5-saved-error.png`, `F6-saved-offline.png`, `ar/…` |
| F.7 / F.8 Programme saved / save failed (on P.1) | `docs/design/favourites/en/F7-saved-toast.png`, `F8-save-failed.png`, `ar/…` |
| F.9 Guest · sign in to save (sheet) | `docs/design/favourites/en/F9-guest-sign-in-to-save.png`, `ar/…` |
| C.1 / C.3 Compare 3 / 2 programmes | `docs/design/compare/en/C1-compare-3.png`, `C3-compare-2.png`, `ar/…` |
| C.2 Compare · only differences | `docs/design/compare/en/C2-compare-differences.png`, `ar/…` |
| C.4 / C.5 Added to compare / compare full (on P.1) | `docs/design/compare/en/C4-added-to-compare.png`, `C5-compare-full.png`, `ar/…` |
| C.6 Compare · fewer than 2 | `docs/design/compare/en/C6-compare-needs-more.png`, `ar/…` |
| G.3 / G.4 Sign-in sheet / Saved · guest | `docs/design/guest/` (spec 005, reused) |
| Already applied (warning on Review) | No export: drawn from the design tokens and AP.9 / AP.11, for Maro's approval (CLAUDE.md §8) |
| Country field on the form (AP.7 / AP.8) and its sheet | No export: drawn from the design tokens, reusing A.13's country sheet with names only, for Maro's approval (CLAUDE.md §8; Maro, 2026-11-22) |
| A programme left the catalogue (notice) | No export: reuses the F.7 / C.4 message style |
| Removed from Saved · Undo (message on F.1) | No export: reuses the F.7 / F.8 message style (Clarifications, 2026-11-10) |

Every apply, favourites and compare frame except C.1 EN was drawn by Claude on 2026-11-10 from UI
v2 · 1a and the design tokens. They are not Claude Design exports, and Maro reviews them before
release (see Dependencies). The frames' values are illustrative. In particular, AP.3 / AP.4 list
City University with "Diploma in Accountancy" for "Diploma in Accounting"; under the matching rule
above that university isn't listed. The READMEs' spec numbers (Applications "spec 008",
notifications "spec 010", documents "spec 009") predate CLAUDE.md v1.15: read them as 007, 008
and 007.

## User Scenarios & Testing *(mandatory)*

The apply flow has one subject: **one programme** (by name, level and department), sent to **up to 5
universities** that offer it, in one application. The **selection** is that programme plus the
chosen universities. **Saved** is the student's list of favourite programmes, kept on their
account. The **comparison** is up to 3 programmes side by side, kept on the phone for the session.

### User Story 1 - Choose a programme and pick the universities to apply to (Priority: P1)

On a programme's details (P.1 / AP.1), the student taps "Apply for this programme". That programme
becomes the subject of their selection, with this university already picked, and the "Pick
universities" screen (AP.3) opens. It lists every university that offers the same programme (same
level, same name, same department), the starting one first and tagged "Your pick", each with its
location and fee. The student ticks up to 5 in total; at 5 the others are disabled with a note
(AP.4). "Done · {n} of 5 selected" closes the screen.

**Why this priority**: Applying to several universities for one programme is the reason for this
spec; nothing else in the apply flow works without a selection.

**Independent Test**: Open "Diploma in Accounting" at APU, tap Apply: AP.3 lists the universities
whose Diploma programme has that exact name, APU ticked with "Your pick". Tick four more: the rest
disable with AP.4's note. Untick one: they enable again. Tap Done.

**Acceptance Scenarios**:

1. **Given** no selection, **When** the student taps "Apply for this programme" on P.1, **Then** the
   selection holds that programme and that university, and AP.3 opens with it ticked and tagged
   "Your pick".
2. **Given** AP.3, **Then** it lists only universities offering a programme of the same level and
   in the same department with the same name (case and spacing ignored), says how many offer it,
   and shows the first 5 with "Show {n} more" for the rest.
3. **Given** 5 universities ticked, **Then** AP.4's note shows and every unticked row is disabled;
   **When** one is unticked, **Then** the note goes and the rows enable.
4. **Given** a programme only one university offers, **Then** AP.3 shows that university alone and
   says no other university offers it.
5. **Given** a selection for programme X, **When** the student taps Apply on programme X's P.1 at a
   university not yet selected, **Then** that university is added (if fewer than 5) and AP.3 opens;
   at 5 it opens with AP.4's note and nothing is added.
6. **Given** AP.3, **When** the student unticks every university and taps Done, **Then** the
   selection is cleared and the selection bar disappears.

---

### User Story 2 - Keep the selection in view and review it (Priority: P1)

While a selection exists, a bar (AP.5) shows the programme and "{n} of 5 universities" with a
Review button on Explore, the universities list, university details and programme screens. Review
opens "Your application" (AP.6): the programme (with Change), the universities with a remove
button each, "Add universities" (back to AP.3), and "Continue · {n} universities". University
details (U.7) of a selected university also shows an "In your application" card with Remove.

**Why this priority**: Students move between screens while choosing; without a visible count and
a way to review, they lose track of what they will send.

**Independent Test**: Build a selection of 3, go back to Explore: the bar shows "3 of 5". Open a
selected university: the "In your application" card shows. Tap Review: AP.6 lists the 3. Remove
one: "2 of 5" everywhere.

**Acceptance Scenarios**:

1. **Given** a selection, **When** the student is on Explore, the universities list, university
   details, a university's programmes or programme details, **Then** the bar shows with the
   programme's name and the count; above the tab bar on tab screens, at the bottom elsewhere.
2. **Given** AP.6, **When** the student removes a university, **Then** the count updates on the
   sheet, the bar and U.7's card; removing the last one clears the selection and closes the sheet.
3. **Given** U.7 of a selected university, **When** the student taps the card's Remove, **Then**
   that university leaves the selection and the card goes.
4. **Given** AP.6, **When** the student taps "Add universities", **Then** AP.3 opens for the same
   programme with the current picks ticked.
5. **Given** no selection, **Then** no bar and no "In your application" card show anywhere.

---

### User Story 3 - Change the programme (Priority: P2)

With a selection for one programme, the student taps Apply on a different programme. A sheet
(AP.2) asks "Switch to {new programme}?", says how many selected universities don't offer it, and
lists each selected university as "Kept" or "Removed". "Switch programme" changes the subject and
keeps only the universities that offer the new one (plus the university the student started
from); "Keep {old programme}" closes the sheet and changes nothing. AP.6's "Change" lets the
student go and find another programme.

**Why this priority**: Students change their mind; silently dropping or keeping incompatible
universities would send the wrong application.

**Independent Test**: Select Diploma in Accounting at APU, MAHSA and MSU. Open Diploma in Business
Admin at APU, tap Apply: AP.2 lists APU "Kept", the others "Removed". Switch: the bar shows the new
programme with 1 university, and a short notice says 2 were removed.

**Acceptance Scenarios**:

1. **Given** a selection for programme X, **When** the student taps Apply on programme Y (a
   different name or level), **Then** AP.2 opens naming both programmes and marking each selected
   university Kept or Removed.
2. **Given** AP.2, **When** the student taps "Switch programme", **Then** the subject becomes Y,
   universities that don't offer Y are removed, the university Y was opened at is added when there is room, AP.3 opens
   for Y, and a notice says how many were removed.
3. **Given** AP.2, **When** the student taps "Keep {X}" or dismisses the sheet, **Then** nothing
   changes.
4. **Given** AP.6, **When** the student taps Change, **Then** the sheet closes and Explore opens so
   they can find another programme; the selection stays until they switch.

---

### User Story 4 - Fill in the form, review and send (Priority: P1)

From AP.6 the student taps Continue. A signed-in student gets the form (AP.7, step 1/2): the
programme card ("Sending to {n} universities"), full name, phone (code picker + number) and
country, filled from their account (the country starts on the phone's), with the note that changes
apply to this application only. Review (AP.9, step
2/2) shows the programme, the universities and the details, each with Edit, and "Send to {n}
universities". While sending (AP.10) everything is disabled and the button shows progress. On
success the Sent screen (AP.13) lists the universities and offers "Go to Applications" and "Keep
exploring"; the selection is cleared. A failure (AP.11) or no connection (AP.12) keeps everything
and offers Try again.

**Why this priority**: Sending the application is the outcome that matters to students and to
Abeer.

**Independent Test**: Signed in, with a selection of 3, tap Continue: the form shows the account's
name and phone. Clear the name: Review shows AP.8's error. Fix it, Review, Send: AP.10 then AP.13;
the bar is gone. Repeat with the connection off: AP.12, and the selection and form are intact.

**Acceptance Scenarios**:

1. **Given** a signed-in student on AP.6, **When** they tap Continue, **Then** AP.7 opens with the
   full name and phone from their account, the phone's country code from their account's phone (or
   +20 when it can't be told), and the Country field on the phone's country.
2. **Given** AP.7, **When** the student taps Review with an invalid field, **Then** the field shows
   its error (AP.8) and Review doesn't open.
3. **Given** AP.9, **When** the student taps an Edit, **Then** the programme Edit opens AP.6, the
   universities Edit opens AP.3, and the details Edit returns to AP.7 with the values kept.
4. **Given** AP.9, **When** the student taps Send, **Then** one application goes out with the
   programme, every selected university and the details; the button shows progress, and Send,
   Edit, back and close can't be used until it finishes.
5. **Given** the server accepts it, **Then** AP.13 opens naming the programme and the universities,
   the selection is cleared, and back can't return to the form.
6. **Given** AP.13, **When** the student taps "Go to Applications", **Then** the Applications tab
   opens (its placeholder until spec 007); **When** they tap "Keep exploring" or close, **Then**
   Explore opens.
7. **Given** sending fails (server error, timeout), **Then** AP.11's message shows, the form values
   and the selection are kept, and "Try again" sends again.
8. **Given** no connection when the student taps Send, **Then** AP.12's message shows, nothing is
   sent, and everything is kept.
9. **Given** AP.7 and no country picked, **When** the student changes the phone's country, **Then**
   the Country field moves with it; **When** they have picked a country themselves, **Then** it
   stays where they put it when the phone's country changes later.
10. **Given** AP.7, **When** the student opens the Country field, **Then** a sheet lists the
   server's countries by name in the active language, with search; picking one closes the sheet and
   shows the name. If the list can't be loaded the sheet shows an error with Try again (or the
   offline state with no connection).
11. **Given** a send the server answers with "unknown country", **Then** the app returns to AP.7
   with the Country field marked "Choose your country again", and everything else kept.

---

### User Story 5 - Warn before applying twice (Priority: P2)

Before Review, the app checks the student's past applications. If they already applied for this
programme to any selected university, Review marks those universities "Already applied" with a
notice, and the student can remove them or send anyway.

**Why this priority**: Duplicate applications waste the counsellors' time and confuse students.

**Independent Test**: Send Diploma in Accounting to APU. Build the same selection again with APU
and MAHSA, reach Review: APU is marked "Already applied" with the notice; MAHSA isn't.

**Acceptance Scenarios**:

1. **Given** a past application for programme X at university U, **When** the student reaches
   Review with X and U selected, **Then** U is marked "Already applied" and the notice names it.
2. **Given** the notice, **When** the student removes U, **Then** the mark and notice go; **When**
   they send anyway, **Then** the application is sent as it is.
3. **Given** past applications can't be loaded (error, slow reply), **Then** Review shows without
   the warning and sending isn't blocked.
4. **Given** sending failed because the reply was lost (timeout, connection dropped after
   sending), **When** the student taps Try again, **Then** the app first checks past applications
   and, if the application already arrived for every selected university, shows AP.13 instead of
   sending it again.

---

### User Story 6 - A guest builds a selection, then signs in to apply (Priority: P2)

A guest can choose a programme, pick universities and review them. At AP.6's Continue, the "Sign
in to apply" sheet (G.3) shows. After signing in, or creating an account and continuing, the
student lands on the form (AP.7) with the same programme and universities.

**Why this priority**: Guests are the students most likely to be exploring; losing their picks at
sign-in would make them start over.

**Independent Test**: As a guest, select Diploma in Accounting at 3 universities, tap Review then
Continue: G.3 shows. Sign in: AP.7 opens with the 3 universities, filled from the account. Repeat
with Create account: the same after Account created.

**Acceptance Scenarios**:

1. **Given** a guest with a selection, **When** they tap Continue on AP.6, **Then** G.3 shows with
   "Sign in", "Create an account" and "Stay as a guest".
2. **Given** G.3, **When** the guest signs in, **Then** AP.7 opens with the selection unchanged and
   the form filled from the new account.
3. **Given** G.3, **When** the guest creates an account and continues from Account created,
   **Then** AP.7 opens with the selection unchanged.
4. **Given** G.3, **When** the guest taps "Stay as a guest" or goes back from Sign in, **Then** they
   return where they were, still a guest, with the selection kept.
5. **Given** a student's session expires while on the form or Review, **When** they sign in again,
   **Then** the selection is kept and they return to the form.

---

### User Story 7 - Save programmes and use the Saved list (Priority: P2)

On P.1 a heart sits beside Apply. A signed-in student taps it: it fills at once and "Saved" shows
(F.7); tapping again removes it. If the server refuses, the heart goes back and F.8's message
shows with Retry. The Saved tab (F.1) lists their saved programmes (name, university, fee), with a
heart on each to remove it, a row tap to open the programme, Compare, and the note that saved
programmes live in their account. A guest tapping the heart gets the "Sign in to save" sheet
(F.9); after signing in or creating an account the programme is saved and F.7's message shows.

**Why this priority**: A shortlist helps students decide, and keeping it on the account means it
survives a new phone.

**Independent Test**: Signed in, save 3 programmes: Saved lists them. Sign in on another phone (or
after reinstalling): the same 3. Remove one from the list: it goes, and its P.1 heart is empty. As a
guest, tap a heart, sign in: that programme is saved.

**Acceptance Scenarios**:

1. **Given** a signed-in student on P.1, **When** they tap the empty heart, **Then** it fills at
   once, F.7's message shows, and the programme is saved to their account.
2. **Given** a saved programme, **When** they tap the filled heart (P.1 or Saved), **Then** it
   empties at once and the programme is removed from their account and the list. On Saved the row
   goes at once and "Removed from Saved" shows with Undo; **When** they tap Undo, **Then** the
   programme is saved again and its row returns to its place.
3. **Given** the server refuses a save or a removal, **Then** the heart returns to its previous
   state and F.8's message shows with Retry.
4. **Given** no connection, **When** the student taps a heart, **Then** the offline message shows and
   nothing changes.
5. **Given** the Saved tab, **Then** it shows F.4 while loading, F.1 with the count, F.3 when empty,
   F.5 on error and F.6 offline, the last two with Try again.
6. **Given** a row in F.1, **When** the student taps it, **Then** that programme's P.1 opens, where
   Apply and Compare are.
7. **Given** a guest on P.1, **When** they tap the heart, **Then** F.9 shows; **When** they sign in
   or create an account from it, **Then** they return to that P.1, the programme is saved, and F.7's
   message shows.
8. **Given** a guest, **When** they open the Saved tab, **Then** G.4 shows (spec 005).
9. **Given** a student saved programmes on one phone, **When** they sign in on another, **Then** the
   Saved list shows the same programmes.

---

### User Story 8 - Compare programmes side by side (Priority: P2)

On P.1 a compare button in the hero adds the programme to the comparison ("Added to compare · {n}
of 3", with View: C.4); tapping it again removes it. At 3, C.5's message says to remove one first.
From Saved, Compare opens F.2, where the student picks 2 or 3 and opens the comparison. The
comparison (C.1 / C.3) shows one column per programme (university logo and short name, with a
remove button) and rows for programme, fee per year, duration, level, study mode, intakes and,
when any has one, scholarship. Values that are the same for all are grey; "Only show differences"
(C.2) hides those rows. Each column opens its programme. With fewer than 2, C.6 asks for another.
Guests can compare.

**Why this priority**: Comparing fees, durations and intakes is how students choose; it needs the
programme details that spec 005 already shows.

**Independent Test**: As a guest, add 3 programmes from their P.1s, tap View: C.1 with 3 columns.
Turn on "Only show differences": rows with the same values hide. Remove one: C.3. Remove another:
C.6. Signed in, open Saved → Compare, pick 2: C.3 with those 2.

**Acceptance Scenarios**:

1. **Given** P.1 of a programme not in the comparison with fewer than 3, **When** the student taps
   the compare button, **Then** it shows as filled and C.4's message shows the count with View.
2. **Given** 3 in the comparison, **When** the student taps compare on a fourth, **Then** C.5's
   message shows and nothing is added.
3. **Given** a programme in the comparison, **When** the student taps its filled compare button,
   **Then** it leaves the comparison.
4. **Given** F.1, **When** the student taps Compare, **Then** F.2 opens; the button stays disabled
   until 2 are picked, and a fourth can't be picked; **When** they tap "Compare {n} programmes",
   **Then** the comparison opens with exactly those.
5. **Given** the comparison, **Then** a row is hidden when every value in it is missing; a missing
   value in a shown row reads "Not listed"; values the same for all columns are grey.
6. **Given** "Only show differences" on, **Then** rows whose values are the same for all are hidden;
   off, they show again.
7. **Given** a column, **When** the student taps its remove button, **Then** it leaves the
   comparison; below 2, C.6 shows with "Explore programmes" and "Open Saved" (signed in only).
8. **Given** Arabic, **Then** columns read right to left and the labels stay at the start; on a phone
   narrower than the design, the table scrolls sideways with the labels fixed.
9. **Given** no connection, **Then** the comparison still opens with the programmes already loaded.

---

### Edge Cases

- **No connection**: sending, saving and removing a favourite show the offline message and change
  nothing. Picking universities works with universities already loaded; if AP.3's list can't load
  offline, it shows the offline state with Try again. The comparison and the selection keep
  working with data already loaded.
- **Duplicate taps** on Apply, Continue, Send, a heart or a compare button act once.
- **A university or programme leaves the catalogue** (not found when next loaded): it is removed
  from the selection, the comparison and the Saved view, with a short notice naming it (on Review, when a
  send's check removes several universities at once, the notice counts them instead of naming them; Maro,
  2026-11-12: name one, count many). A saved
  programme the catalogue no longer has is shown with what the account holds, or dropped with the
  notice if nothing can be shown; it never crashes.
- **The selected programme leaves the catalogue**: the selection is cleared with a notice.
- **A university that offers the programme but isn't in the universities list** (spec 005's
  university 37): it can be picked; its row shows the name with the neutral logo and no location.
- **A university offers the same programme under another department** (same name and level,
  filed under a different department there; common in the catalogue): it isn't listed in AP.3,
  because the server accepts one department per application. The student can apply to it in a
  separate application started from its own programme (Maro, 2026-11-21).
- **One university lists the same programme twice or more** (same name, level and department,
  e.g. three "Foundation in Design" records, one with no fee): it shows once in AP.3 with the
  first record that has a fee (FR-003a).
- **Programme names that differ only in case or spacing** ("Diploma in accounting " and "Diploma
  in Accounting") count as the same programme.
- **More than 5 universities offer the programme**: all are listed (with "Show {n} more"); only 5
  can be picked.
- **Signing out** clears the selection and the Saved view. The comparison is kept (it holds only
  public catalogue data).
- **Switching account** (sign out, sign in as someone else): the form is filled from the new
  account; Saved shows the new account's programmes.
- **A different account signs in after a session expired**: the selection is kept (it holds only
  catalogue data), but the form's typed name and phone are dropped and it is refilled from the new
  account, so one student's details never reach another's application.
- **Closing the app** loses the selection and the comparison; Saved is reloaded from the account.
- **The form's values** are kept while the student moves between the form, Review and the
  selection sheet, and when sending fails; they are dropped when the selection is cleared.
- **A saved programme removed on another phone** disappears from this phone's list on the next
  load or refresh (pull to refresh on F.1).
- **Long programme and university names** wrap (two lines on the bar, then ellipsis); many selected
  universities scroll in AP.6 and Review; EN/AR, text scale 1.3 and 360 × 640 phones show no
  overflow.
- **Personal data** (name, phone, the application) never appears in logs or crash reports.
- **The server rejects the details** (e.g. a phone format it doesn't accept): the field is marked
  with a localized message on the form, never the server's own text.
- **The phone's country isn't in the server's list** (for example Serbia, which the server doesn't
  list): the Country field starts empty, and Review shows "Choose your country" until the student
  picks one. The phone is unaffected.
- **The list of countries can't be loaded, there is no connection, or the list is empty (or holds no
  country the app can name)**: the field still shows the phone's (or the picked) country's name, the
  sheet shows the error with Try again or the offline state (an empty or unnamed list shows the whole
  catalogue of the app's countries), and Review and Send are not held back: the phone's or picked
  country is sent as it is.
- **A form started before the Country field existed, or with no country picked**: the field
  follows the phone's country.
- **The server doesn't accept the country** (it answers "unknown country" although the list was
  loaded): the app returns to the form with the field marked "Choose your country again"; the
  other values and the selection are kept. The server's own text is never shown.
- **The country is personal data**: it never appears in logs or crash reports (FR-033), like the
  name and phone.

## Requirements *(mandatory)*

### Functional Requirements

**Programme and university selection**

- **FR-001**: P.1's "Apply for this programme" MUST start or extend a selection as User Stories 1
  and 3 describe, for guests and signed-in students alike. It replaces spec 005's Apply
  placeholder (P.6), which is removed.
- **FR-002**: Two programmes MUST count as the same when their level is the same, they sit in the
  same department and their names are equal once case is ignored, leading and trailing spaces are
  removed and inner spaces are collapsed. The department is part of the rule because the server
  accepts one department per application: it checks every university's programme against that one
  department. "Same department only" is the final rule for V1 (Maro, 2026-11-21 and 2026-11-22); a
  later spec may lift it if the backend starts checking each university against its own
  programme's department.
- **FR-003**: AP.3 MUST list every university offering the selection's programme, the university
  the student started from first ("Your pick"), then the catalogue's university order, each with
  its location and that university's fee for the programme.
- **FR-003a**: When a university has more than one record of the programme (FR-002's rule), the
  selection MUST use one row for it: the first record in catalogue order that has a fee, or the
  first record if none has. That record's fee is shown and that record is what the application
  names for the university.
- **FR-004**: The selection MUST hold one programme and 1 to 5 universities. A sixth MUST NOT be
  addable from any screen; AP.4's note MUST explain why.
- **FR-005**: Universities that don't offer the selection's programme MUST NOT be selectable.
- **FR-006**: While a selection exists, the selection bar (AP.5) MUST show on Explore, the
  universities list, university details, a university's programmes and programme details, with the
  programme name, "{n} of 5 universities" and Review. U.7 of a selected university MUST show the
  "In your application" card with Remove.
- **FR-007**: AP.6 MUST show the programme with Change, each university with a remove button,
  "Add universities" (when fewer than 5) and "Continue · {n} universities".
- **FR-008**: Choosing a different programme while a selection exists MUST ask first (AP.2),
  naming the universities kept and removed. Switching MUST remove every university that doesn't
  offer the new programme and say how many were removed.
- **FR-009**: The selection MUST live on the phone for the life of the app: it MUST survive
  navigation, signing in, creating an account and a session expiring, and MUST be cleared by a
  successful send, by signing out, or by removing its last university.

**Form, review and sending**

- **FR-010**: Continue on AP.6 MUST open the form for a signed-in student and the "Sign in to apply"
  sheet (G.3) for a guest. After signing in or creating an account from G.3, the student MUST land
  on the form with the selection unchanged. This replaces spec 005's FR-026/FR-027 trigger (Apply on
  P.1) and its SC-005 target (the placeholder).
- **FR-011**: The form MUST start with the account's full name (first and last name) and phone
  (code and number); edits MUST apply to this application only and MUST NOT change the account.
- **FR-012**: The app MUST validate on the device before Review:
  - full name: required after trimming, at most 101 characters, any script;
  - phone number: required; digits only once spaces, dashes and brackets are removed; a valid
    length for the chosen country, and at most 15 digits including the country code (spec 003's
    rule);
  - phone's country code: optional for the student to change; the phone's picker always holds a
    code (starting on +20) and never shows an error of its own; the application carries it as part
    of the full international phone number;
  - country (FR-012a);
  - the selection: a programme and at least one university.
- **FR-012a**: The form MUST have a required "Country" field, shown after the phone. It starts on
  the phone's country and follows the phone's country until the student picks one; after that it
  keeps the student's pick. It MUST show its name at once, without waiting for the server. Its
  sheet MUST list the server's countries, with the app's names in the active language (English or
  Arabic), sorted in that language, with search, and without dialling codes. A server country the
  app has no name for MUST NOT be listed, and a country the server doesn't list MUST NOT be
  offered. Opening the sheet while the list loads MUST show a loading state; a failed load MUST
  show an error with Try again; no connection MUST show the offline state. On Review the country
  MUST be required: when the list is loaded, a country that isn't in it (for example a phone from
  a country the server doesn't list) leaves the field empty with a "Choose your country" message;
  when the list could not be loaded, is offline or comes back empty, the phone's or picked country is
  accepted, and the list never holds the send back. Every application MUST carry the chosen country's code.
- **FR-013**: Review MUST show the programme (name, field, level), the universities (logo, name,
  fee) and the details (full name, phone and country), each section with Edit, the note on what happens next, and "Send to {n}
  universities".
- **FR-014**: Send MUST submit one application containing the programme, every selected university
  and the details, sent once: while sending, Send, Edit, back and close MUST be disabled and the
  button MUST show progress.
- **FR-015**: On success the app MUST show AP.13 (programme and universities), clear the selection
  and the form, and replace the form and Review in the back history. "Go to Applications" MUST open
  the Applications tab; "Keep exploring" and close MUST open Explore.
- **FR-016**: On failure the app MUST keep the selection and the form, show AP.11 (error) or AP.12
  (no connection) and offer Try again. Validation errors the server returns MUST mark the matching
  field with a localized message; when the server doesn't accept the country, the app MUST return
  to the form with the Country field marked "Choose your country again".
- **FR-017**: Before Review, the app MUST load the student's past applications and mark each
  selected university already applied to for the same programme (FR-002's rule) "Already applied",
  with a notice and the option to remove it. Failing to load them MUST NOT block Review or Send.
- **FR-018**: After a send whose reply was lost, Try again MUST first check past applications and
  show AP.13 without sending when the application already arrived for every selected university.

**Saved (favourite programmes)**

- **FR-019**: P.1 MUST show a heart beside Apply. For a signed-in student, tapping it MUST save or
  remove the programme on their account, updating the heart at once and rolling it back with F.8's
  message and Retry if the server refuses.
- **FR-020**: For a guest, the heart MUST show F.9 (on G.3's sheet). After signing in or creating
  an account from it, the student MUST return to that P.1 with the programme saved and F.7's
  message shown.
- **FR-021**: The Saved tab MUST show, for a signed-in student, their saved programmes from their
  account (F.1: logo, programme name, university, fee, heart; the count; Compare; the account note),
  with loading (F.4), empty (F.3), error (F.5) and offline (F.6) states, pull to refresh, and G.4
  for guests.
- **FR-021a**: Removing from the Saved list MUST remove the row at once and show "Removed from
  Saved" with Undo; Undo MUST save the programme again. Removal MUST NOT ask for confirmation. If
  the removal fails, the row MUST return with F.8's message.
- **FR-022**: A heart MUST reflect the account's saved state wherever it shows, including after a
  change made on the other screen (P.1 ↔ Saved).
- **FR-023**: With no connection, a heart tap MUST show the offline message and change nothing.
- **FR-024**: Saved MUST hold programmes only; university hearts stay hidden.
- **FR-024a**: Hearts and the Saved list MUST always show in both flavors; there is no switch that
  hides them.

**Compare**

- **FR-025**: P.1's hero MUST show a compare button that adds or removes the programme (C.4, filled
  when in the comparison), with C.5's message at 3. It MUST work for guests.
- **FR-026**: F.2 MUST let the student pick 2 or 3 saved programmes and open the comparison with
  exactly those, replacing what it held.
- **FR-027**: The comparison MUST show one column per programme (logo, university short name,
  remove) and the rows programme, fee per year, duration, level, study mode, intakes, and
  scholarship when any programme has one. Values print as spec 005 prints them on P.1. A row MUST
  hide when every value is missing; a missing value MUST read "Not listed"; values equal across all
  columns MUST be grey; "Only show differences" MUST hide those rows.
- **FR-028**: Each column MUST open its programme's P.1. The comparison MUST have no Apply action.
- **FR-029**: With fewer than 2 programmes, the comparison MUST show C.6 (with "Open Saved" only for
  signed-in students).
- **FR-030**: The comparison MUST live on the phone for the life of the app and survive signing in
  and out.

**Shared**

- **FR-031**: Every new screen MUST match its frame in English and Arabic (right to left), at text
  scale 1.3 and on a 360 × 640 phone, without overflow; the comparison MUST scroll sideways with the
  labels fixed when it doesn't fit.
- **FR-032**: Every message MUST be localized; the server's raw text MUST never show.
- **FR-033**: The full name, phone, country, application contents and saved programmes MUST NOT
  appear in logs or crash reports.
- **FR-034**: A university or programme missing from the catalogue when next loaded MUST be removed
  from the selection and the comparison with a notice, and handled in Saved as the Edge Cases say. On
  Review, one removed university is named and several are counted (Maro, 2026-11-12: name one, count
  many).

### Key Entities

- **Selection**: one programme (name, level, department, field, the record the student started from)
  and 1–5 universities, each with that university's own record of the programme (FR-003a picks it
  when there are several). Lives on the phone.
- **Application draft**: the selection plus full name, phone (with its country code) and country,
  for one send. The country follows the phone's until the student picks one.
- **Country**: one of the server's countries that the app has a name for; the student's country is
  required on every application.
- **Saved programme**: a programme record on the student's account; shown with its university and
  fee.
- **Comparison**: 0–3 programme records, in the order added. Lives on the phone.
- **Past application**: what the student already applied for (programme and university), read to
  warn about duplicates.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A signed-in student can go from a programme's details to a sent application for 3
  universities in under 2 minutes, filling nothing the account already holds.
- **SC-002**: In 100% of test sends, the server accepts one application carrying every selected
  university and the programme, and the Sent screen lists the same universities.
- **SC-003**: In 100% of guest → sign-in and guest → create-account runs, the form opens with the
  same programme and universities the guest selected.
- **SC-004**: After a failed or offline send, 100% of the selection and form values are still
  there and Try again sends them unchanged.
- **SC-005**: A heart tap shows its new state in under 0.2 s; a refused change rolls back with a
  message every time.
- **SC-006**: Programmes saved on one phone appear on another phone after signing in, in 100% of
  checks.
- **SC-007**: Up to 3 programmes can be compared side by side in English and Arabic, with no
  overflow at text scale 1.3 on a 360 × 640 phone.
- **SC-008**: Every loading, empty, error and offline state in this spec can be reached and shows
  its frame.
- **SC-009**: No personal data from the form appears in any log line or crash report.
- **SC-010**: In 100% of test sends, the application carries the country shown on the form and the
  server accepts it; a country the server rejects returns the student to the form with the field
  marked.

## Assumptions

- The account's phone comes with the sign-in reply, as registered (an account the app created
  gets back its "+" and country code; checked 2026-11-10); the app keeps it with the student's
  details so the form can be filled.
  A number starting with "+" and a known code is split into code and number; otherwise the digits
  fill the number field (a leading 0 dropped, as registration does) and the picker starts on +20.
- The full name's 101-character maximum fits two of registration's 50-character names and the
  space between them, so an account's own name is always accepted.
- "Already applied" uses the same matching rule as the selection (FR-002) on the past
  application's programme and university.
- The heart and compare buttons on P.1 are the only places to save or add to compare outside the
  Saved list (the frames draw no others).
- The "Removed from Saved" message with Undo has no frame; it reuses F.7 / F.8's message style.
- "Change" on AP.6 sends the student to Explore to find another programme; the switch itself
  happens through AP.2.
- The comparison keeps programmes in the order they were added; F.2 replaces it.
- No new notification, payment or document step is part of applying.

## Dependencies

- **Real API responses before building** (CLAUDE.md §5): the save, remove and list calls for
  favourites, the apply call and the past-applications call MUST be captured on the dev server,
  for every scenario in this spec (success, already saved, not saved, unknown programme, no
  session, validation errors, duplicate application), before their data layer is written. Capturing
  needs a test account: Maro is asked first (his credentials or a throwaway account).
- **What the server records as the programme**: each university has its own record of the
  programme. Since 2026-11-21 the application carries one department and, for every university,
  that university's own programme record; the server refuses a record outside the department
  (research R16).
- **The country**: since 2026-11-22 the dev server accepts a country code on the application and
  lists its countries (capture of 2026-11-22; research R17). Which code form the server means
  (it accepted several) and what it still rejects are open questions to the backend
  (backend-note); the app sends the two-letter code from the server's own list. The list's reply
  on prod is not captured with an account yet.
- **One application per send** (Clarifications, plan): live on dev since 2026-11-21. Every send
  creates its own application (an exact repeat creates another; the server doesn't check) and
  `Application/mine` lists them newest first, an empty list when there are none. The list is no
  longer PROVISIONAL. Remaining release blockers: capturing the new contract on prod, and prod's
  `Wishlist` untested with an account. The country code and the one-department rule no longer
  block (Clarifications, 2026-11-22).
- **Prod**: the prod API documentation lists the favourites and programme endpoints since
  2026-11-10; whether prod answers them as dev does is unconfirmed. CLAUDE.md §15's 005 blocker
  stays until it is checked. If prod doesn't answer the favourites endpoint by release, 006 can't
  ship to the stores (no switch hides favourites; Clarifications, 2026-11-10).
- **Spec 005**: P.1, U.7, Explore, the catalogue data, G.3 / G.4, the sign-in return path and the
  guest tabs are reused; this branch is stacked on `005-university-discovery` (PR #6, open).
- **Spec 003**: the sign-in and create-account flows, the country-code picker (A.13's sheet) and
  the phone rules are reused.
- **Frame review**: Maro reviews the Claude-drawn frames, and approves frames for the parts with
  none (the "Already applied" warning, the left-the-catalogue notice, the Country field and its
  sheet), before release.
- **Spec 007** replaces the Applications placeholder that "Go to Applications" opens.

## Out of Scope

- My applications list and status, and uploading documents as part of applying (spec 007).
- Notifications, in-app or push (spec 008); 4.3's "Turn on notifications" card is left out.
- Payments.
- Favourite universities.
- Keeping favourites, the selection or the comparison after the app is closed, or offline favourites.
- Applying to several programmes in one application.
- Sharing a programme (P.1's share button stays hidden).
- Changes to the student's account details from the form.
